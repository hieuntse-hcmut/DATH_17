
export default defineConfig([
  # Frontend

# Smart Campus frontend

React 19 + TypeScript + Vite client for Smart Campus. The client includes Student, Lecturer, and Admin routes; Axios attaches the JWT to protected calls and React Query manages server-state caching.

## Run locally

```bash
npm ci
cp .env.example .env
npm run dev
```

On Windows, use `Copy-Item .env.example .env`. Set the API endpoint in `.env`:

```env
VITE_API_URL=http://localhost:8080
```

The API must be running and permit the Vite origin through CORS. The frontend normally starts at `http://localhost:5173`.

## Checks

```bash
npm run build
npm run lint
```

`npm run build` runs TypeScript project checks then creates the production output in `dist/`. `dist/` and `.env` are intentionally not committed.

## Deployment

`vercel.json` rewrites all paths to `index.html`, so direct navigation to protected client routes works on Vercel. Configure `VITE_API_URL` in the Vercel project environment; do not hard-code a deployment URL in source.

## Structure

- `src/routes/` — browser routes and role guards.
- `src/pages/` — feature pages by role.
- `src/services/` — API/query clients.
- `src/components/` — shared UI components.
- `src/i18n/` — Vietnamese and English translations.
