// The app shell: header, page tabs and footer.
// The tab is kept in the address (#books, #loans ...) so a refresh stays on it.
import { useEffect, useState } from 'react';
import BooksPage from './pages/BooksPage.jsx';
import CategoriesPage from './pages/CategoriesPage.jsx';
import LoansPage from './pages/LoansPage.jsx';
import MembersPage from './pages/MembersPage.jsx';
import ReportPage from './pages/ReportPage.jsx';

// Put your own group name here: it shows in the footer of every page.
const GROUP_NAME = 'Group 7';

const PAGES = [
  { id: 'books', label: 'Books', Page: BooksPage },
  { id: 'categories', label: 'Categories', Page: CategoriesPage },
  { id: 'members', label: 'Members', Page: MembersPage },
  { id: 'loans', label: 'Loans', Page: LoansPage },
  { id: 'report', label: 'Report', Page: ReportPage },
];

const pageFromHash = () => PAGES.find((p) => p.id === window.location.hash.slice(1))?.id ?? 'books';

export default function App() {
  const [pageId, setPageId] = useState(pageFromHash);

  useEffect(() => {
    const onHashChange = () => setPageId(pageFromHash());
    window.addEventListener('hashchange', onHashChange);
    return () => window.removeEventListener('hashchange', onHashChange);
  }, []);

  const { Page } = PAGES.find((p) => p.id === pageId);

  return (
    <div className="app">
      <header className="header">
        <div className="header-inner">
          <div className="brand">
            <svg className="brand-mark" viewBox="0 0 32 32" aria-hidden="true">
              <rect width="32" height="32" rx="7" fill="#f6f4ef" />
              <path d="M9 8h6a3 3 0 0 1 3 3v13a2 2 0 0 0-2-2H9zM23 8h-3a2 2 0 0 0-2 2v14a2 2 0 0 1 2-2h3z" fill="#134e4a" />
            </svg>
            <div>
              <h1>Library Manager</h1>
              <p>React · Express · Microsoft SQL Server</p>
            </div>
          </div>
          <nav className="nav" aria-label="Pages">
            {PAGES.map((p) => (
              <a key={p.id} href={`#${p.id}`} className={`nav-link${p.id === pageId ? ' nav-active' : ''}`}>
                {p.label}
              </a>
            ))}
          </nav>
        </div>
      </header>

      <main className="main">
        <Page key={pageId} />
      </main>

      <footer className="footer">
        IT304061 Database Implementation · Group Assignment 2 · {GROUP_NAME}
      </footer>
    </div>
  );
}
