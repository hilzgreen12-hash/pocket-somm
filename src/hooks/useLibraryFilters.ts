import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { useAuth } from './useAuth';
import {
  fetchLibraryFilters,
  createLibraryFilter,
  setLibraryFilterItems,
  renameLibraryFilter,
  deleteLibraryFilter,
  type LibraryFilter,
  type LibraryScope,
} from '../api/libraryFilters';

// User-created filters for a library (Label or Lineup). Mirrors useCustomFilters
// but generic over scope.
// `ownerId` (Full Cellar List in a shared cellar, owner 2026-12-17): read that
// owner's filters instead — the database only returns them when the owner
// shared them (mig 184) — and they're read-only here.
export function useLibraryFilters(scope: LibraryScope, opts?: { ownerId?: string | null }) {
  const { session } = useAuth();
  const userId = session?.user.id;
  const ownerUserId = opts?.ownerId || userId;
  const readOnly = !!ownerUserId && ownerUserId !== userId;
  const qc = useQueryClient();
  const key = ['library-filters', ownerUserId, scope];

  const { data: filters = [], isLoading } = useQuery<LibraryFilter[]>({
    queryKey: key,
    queryFn: () => fetchLibraryFilters(ownerUserId!, scope),
    enabled: !!ownerUserId,
  });

  const invalidate = () => qc.invalidateQueries({ queryKey: key });

  const create = useMutation({
    mutationFn: ({ name, itemIds }: { name: string; itemIds: string[] }) =>
      createLibraryFilter(userId!, scope, name, itemIds),
    onSuccess: invalidate,
  });
  const setItems = useMutation({
    mutationFn: ({ filterId, itemIds }: { filterId: string; itemIds: string[] }) =>
      setLibraryFilterItems(filterId, itemIds),
    onSuccess: invalidate,
  });
  const rename = useMutation({
    mutationFn: ({ filterId, name }: { filterId: string; name: string }) =>
      renameLibraryFilter(filterId, name),
    onSuccess: invalidate,
  });
  const remove = useMutation({
    mutationFn: (filterId: string) => deleteLibraryFilter(filterId),
    onSuccess: invalidate,
  });

  return { filters, isLoading, readOnly, create, setItems, rename, remove };
}
