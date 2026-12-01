import { showAlert } from '../AppAlert';

// "Why?" beside imported wines still waiting for intel or a value — Your Full
// Cellar List and Cellar Statistics show the same pop-up.
export function explainImportIntel() {
  showAlert({
    title: 'Why imported wines are filled one at a time',
    body: "Every wine Vinster values needs a paid lookup with Wine-Searcher. To keep Vinster free, each account has a daily allowance of lookups, and a large import could use several days' worth in one go. So each imported wine gets its intel when you open its wine card.",
  });
}
