import { createRoot, hydrateRoot } from 'react-dom/client';

import App from './App.tsx';

import './index.css';

const rootElement = document.getElementById('root');
if (rootElement) {
  // Prerendered pages arrive with markup in #root; everything else renders fresh.
  if (rootElement.hasChildNodes()) {
    hydrateRoot(rootElement, <App />);
  } else {
    createRoot(rootElement).render(<App />);
  }
} else {
  throw new Error('Root element not found');
}
