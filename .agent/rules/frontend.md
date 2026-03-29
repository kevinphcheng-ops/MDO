# Frontend Rules

**Check `frontend/app/.frontend-stack`** to determine which stack this project uses: `nextjs` or `vite`.

## Shared Rules (Both Stacks)

### Tech Stack (Common)
- **React** ^19
- **TailwindCSS** ^4 — Styling (mandatory)
- **axios** — HTTP client for backend API calls
- **zod** — Data validation
- **zustand** — Global state management

### API Communication
All API calls go through `/api/*` proxy → Backend. Use `axios`:
```typescript
import axios from 'axios';
const { data } = await axios.get('/api/products');
```

### FORBIDDEN (Both Stacks)
- ❌ Direct database access from frontend
- ❌ `localStorage` / `sessionStorage` as data store
- ❌ Hardcoded API URLs (use environment variables)

### Styling
- Use TailwindCSS utility classes exclusively
- No hardcoded hex/rgb colors — use Tailwind color tokens
- No inline `style={{}}` attributes
- Use `clsx` + `tailwind-merge` for conditional classes

### State Management
- **Local state**: `useState`, `useReducer` for component-scoped state
- **Global state**: `zustand` for cross-component state
- **Server data**: `@tanstack/react-query` (Vite) or fetch on mount (Next.js)

---

## Option A: Next.js (App Router)

**Stack**: Next.js ^16, standalone output, SSR/SSG

```
src/app/
├── layout.tsx          # Root layout
├── page.tsx            # Home page
├── {module}/           # Module pages (mirrors backend modules)
│   ├── page.tsx
│   └── [id]/page.tsx
└── globals.css
```

- API proxy via `next.config.ts` rewrites
- ❌ FORBIDDEN: Next.js API routes (`app/api/`) — all API logic in backend
- Docker: standalone build → `node server.js`

---

## Option B: Vite SPA

**Stack**: Vite ^8, @tanstack/react-router, @tanstack/react-query

```
src/
├── main.tsx            # Entry point (router + query client)
├── index.css           # TailwindCSS
├── routes/
│   └── __root.tsx      # Route definitions
├── pages/
│   ├── Home.tsx
│   └── {Module}.tsx    # Module pages (mirrors backend modules)
└── components/         # Shared UI components
```

- API proxy via `vite.config.ts` server.proxy
- Router: `@tanstack/react-router` (type-safe routing)
- Data fetching: `@tanstack/react-query` for caching and deduplication
- Docker: static build → nginx serving `dist/`

---

## Vercel React Best Practices (Mandatory — Both Stacks)

Installed via `init-project.sh`. Provides 65 performance rules.

**CRITICAL rules:**
- **Avoid barrel imports** — import from specific files, not `index.ts` re-exports
- **Use Promise.all for parallel async** — never await sequentially when independent
- **Use dynamic/lazy imports** — for heavy components not needed on initial render
- **Memoize expensive computations** — `useMemo` / `useCallback`
- **Avoid unnecessary re-renders** — don't create objects/arrays inline in JSX props

Full rules: `.agents/skills/vercel-react-best-practices/`

## Component Guidelines

- Search for existing components before creating new ones
- Use composition over creation — extend existing components rather than building from scratch
- Keep components focused — if a component exceeds ~200 lines, split it
