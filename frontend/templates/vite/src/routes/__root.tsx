import { createRootRoute, createRoute, Outlet, Link } from '@tanstack/react-router';
import { HomePage } from '../pages/Home';

const rootRoute = createRootRoute({
  component: () => (
    <div className="min-h-screen">
      <nav className="border-b p-4">
        <Link to="/" className="text-lg font-bold">
          LIMO Platform
        </Link>
      </nav>
      <Outlet />
    </div>
  ),
});

const indexRoute = createRoute({
  getParentRoute: () => rootRoute,
  path: '/',
  component: HomePage,
});

export const routeTree = rootRoute.addChildren([indexRoute]);
