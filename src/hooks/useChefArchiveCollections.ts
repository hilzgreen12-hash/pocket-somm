import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useAuth } from './useAuth';
import {
  addChefItemToCollection,
  createChefArchiveCollection,
  deleteChefArchiveCollection,
  listAllChefArchiveMemberships,
  listChefArchiveCollections,
  removeChefItemFromCollection,
  renameChefArchiveCollection,
  setLabelSessionStarred,
  setPairingSessionStarred,
} from '../api/chefArchiveCollections';

export function useChefArchiveCollections() {
  const { session } = useAuth();
  const userId = session?.user.id ?? '';
  const qc = useQueryClient();

  const { data: collections = [], isLoading } = useQuery({
    queryKey: ['chef-archive-collections', userId],
    queryFn: () => listChefArchiveCollections(userId),
    enabled: !!userId,
  });

  const { data: memberships = [] } = useQuery({
    queryKey: ['chef-archive-memberships', userId],
    queryFn: () => listAllChefArchiveMemberships(userId),
    enabled: !!userId,
  });

  const create = useMutation({
    mutationFn: (name: string) => {
      if (!userId) throw new Error('Sign in required');
      return createChefArchiveCollection(userId, name);
    },
    onSuccess: () => qc.invalidateQueries({ queryKey: ['chef-archive-collections', userId] }),
  });

  const rename = useMutation({
    mutationFn: ({ id, name }: { id: string; name: string }) => renameChefArchiveCollection(id, name),
    onSuccess: () => qc.invalidateQueries({ queryKey: ['chef-archive-collections', userId] }),
  });

  const remove = useMutation({
    mutationFn: (id: string) => deleteChefArchiveCollection(id),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['chef-archive-collections', userId] });
      qc.invalidateQueries({ queryKey: ['chef-archive-memberships', userId] });
    },
  });

  // Folder add/remove used to wait for the save AND two refetches before the
  // pop-up's tick or the folder count changed — slow on a weak connection
  // (owner, 2026-12-07). Patch both caches at once; roll back on failure.
  const colKey = ['chef-archive-collections', userId];
  const memKey = ['chef-archive-memberships', userId];
  type ItemVars = { collectionId: string; itemType: 'label' | 'pairing'; itemId: string };
  type Snapshot = { cols: unknown; mems: unknown };
  async function applyOptimistic(v: ItemVars, delta: 1 | -1): Promise<Snapshot> {
    await Promise.all([qc.cancelQueries({ queryKey: colKey }), qc.cancelQueries({ queryKey: memKey })]);
    const snap: Snapshot = { cols: qc.getQueryData(colKey), mems: qc.getQueryData(memKey) };
    const field = v.itemType === 'label' ? 'label_session_id' : 'pairing_session_id';
    qc.setQueryData(memKey, (old: any[] | undefined) => {
      const rows = old ?? [];
      if (delta < 0) return rows.filter((m) => !(m.collection_id === v.collectionId && m[field] === v.itemId));
      return [...rows, { collection_id: v.collectionId, label_session_id: v.itemType === 'label' ? v.itemId : null, pairing_session_id: v.itemType === 'pairing' ? v.itemId : null }];
    });
    qc.setQueryData(colKey, (old: any[] | undefined) =>
      old?.map((c) => (c.id === v.collectionId ? { ...c, item_count: Math.max(0, (c.item_count ?? 0) + delta) } : c)));
    return snap;
  }
  function rollback(ctx: Snapshot | undefined) {
    if (!ctx) return;
    qc.setQueryData(colKey, ctx.cols);
    qc.setQueryData(memKey, ctx.mems);
  }
  function settle() {
    qc.invalidateQueries({ queryKey: colKey });
    qc.invalidateQueries({ queryKey: memKey });
  }

  const addItem = useMutation({
    mutationFn: ({
      collectionId,
      itemType,
      itemId,
    }: {
      collectionId: string;
      itemType: 'label' | 'pairing';
      itemId: string;
    }) => addChefItemToCollection(collectionId, itemType, itemId),
    // Optimistic: the tick and folder count change on tap; the save follows.
    onMutate: (v) => applyOptimistic(v, +1),
    onError: (_e, _v, ctx) => rollback(ctx),
    onSettled: settle,
  });

  const removeItem = useMutation({
    mutationFn: ({
      collectionId,
      itemType,
      itemId,
    }: {
      collectionId: string;
      itemType: 'label' | 'pairing';
      itemId: string;
    }) => removeChefItemFromCollection(collectionId, itemType, itemId),
    onMutate: (v) => applyOptimistic(v, -1),
    onError: (_e, _v, ctx) => rollback(ctx),
    onSettled: settle,
  });

  // Map session_id → Set of collection_ids so the UI can show folder badges
  // and filter the unified feed quickly. Keys are prefixed with type so a
  // label and pairing with colliding ids don't merge.
  const membershipMap = new Map<string, Set<string>>();
  for (const m of memberships) {
    const key = m.label_session_id ? `label:${m.label_session_id}` : `pairing:${m.pairing_session_id}`;
    const set = membershipMap.get(key) ?? new Set<string>();
    set.add(m.collection_id);
    membershipMap.set(key, set);
  }

  // Toggle starred state on a session; invalidates the chef session query
  // so the unified feed and Favourites virtual folder refresh immediately.
  const toggleStar = useMutation({
    mutationFn: ({
      itemType,
      itemId,
      starred,
    }: {
      itemType: 'label' | 'pairing';
      itemId: string;
      starred: boolean;
    }) =>
      itemType === 'label'
        ? setLabelSessionStarred(itemId, starred)
        : setPairingSessionStarred(itemId, starred),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['chef-label-sessions', userId] });
      qc.invalidateQueries({ queryKey: ['chef-pairing-sessions', userId] });
    },
  });

  return {
    collections,
    isLoading,
    memberships,
    membershipMap,
    create,
    rename,
    remove,
    addItem,
    removeItem,
    toggleStar,
  };
}
