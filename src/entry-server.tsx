import { renderToString } from 'react-dom/server';
import { StaticRouter } from 'react-router-dom/server';

import { AppRoutes } from './App';

// Lazy sections below the fold are not awaited here, so the rendered HTML
// holds the navigation and hero. The client hydrates and loads the rest.
export const render = (url: string): string =>
  renderToString(
    <StaticRouter location={url}>
      <AppRoutes />
    </StaticRouter>
  );
