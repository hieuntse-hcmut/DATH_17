# Smart Campus

Smart Campus is a three-role online learning platform for the CO3103 project. It supports course authoring and approval, enrolment, learning progress, timed quizzes, course discussion, in-app notifications, and a Learning Analytics / Early Warning dashboard for lecturers.

## Quick start (Windows)

Prerequisites: Docker Desktop, Java 21+, Node.js/npm.

1. Run `./run-local.ps1` from PowerShell. It creates/uses a local JWT key outside the repository, starts MySQL, backend, and frontend, and checks both health endpoints.
2. Open `http://localhost:5173`. The API health check is at `http://localhost:8080/api/health`; Swagger is at `http://localhost:8080/swagger-ui.html` when `SWAGGER_ENABLED=true`.

For manual startup and the full backend test instructions, see [backend/README.md](backend/README.md).

## Demo data

Use the tracked SQL seed scripts only against a disposable local database. `seed-local.sql` provides Admin, Lecturer, Student, published/draft/archived courses, lessons, enrolments, quizzes, discussion, and analytics scenarios. `set-demo-password.sql` sets the local-only demo password to `123456` for the documented demo accounts; do not use it in production.

| Role | Username |
| --- | --- |
| Administrator | `admin` |
| Lecturer | `lecturer01` |
| Student | `student01` |

## Verification

```powershell
cd backend
.\mvnw.cmd test     # requires Docker Desktop; 170 tests currently pass

cd ..\frontend
npm run build
```

## Deployment

The frontend deployment is configured for Vercel (including SPA route rewrites) at `https://dath-17-frontend.vercel.app`. Set `VITE_API_URL` in the Vercel environment to the deployed API URL. The backend needs `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, and `JWT_SECRET`; never commit those values. For the production `compose.yaml`, create a local `.env` containing `DB_PASSWORD`, `MYSQL_ROOT_PASSWORD`, and `JWT_SECRET`. The configured CORS policy permits localhost plus the production and preview Vercel domains.

## Repository map

- `frontend/` — React 19, TypeScript, Vite, Tailwind, React Query.
- `backend/` — Spring Boot 4.1.1, Java 21, MySQL 8.4, Flyway, JWT/RBAC.
- `docs/` — requirements, ERD, design conventions, and test matrix.
- `backend/dev-data/` and `backend/deploy-data/` — controlled sample/demo data.
