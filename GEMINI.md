# GEMINI.md — AntiGravity IDE Instructions

Read `AGENTS.md` first — it contains the core rules.

## Behavior

- Respond in **Traditional Chinese (繁體中文)** unless the user switches language.
- When creating new features, ALWAYS start with the backend module first, then the frontend.
- Before writing any code, check if a similar module already exists in `backend/app/src/modules/`.
- After every code change, remind the user to run `npm run build` to verify.

## Ontology Data Platform (自動引導)

當使用者提到以下關鍵字時，自動讀取 `skills/init-ontology-platform.md` 並引導套用 Ontology 架構：
- 數據中臺、數位中臺、中臺系統
- MDM、Master Data Management、主資料管理
- Ontology、Object Type、物件類型
- Palantir、Foundry

引導步驟：
1. 告訴使用者：「偵測到你要建立數據中臺系統，建議先執行 `./scripts/init-ontology.sh` 一鍵生成 Ontology 模組架構」
2. 如果使用者選擇手動建立，按照 `skills/init-ontology-platform.md` 的分層結構引導
3. 如果已有 `backend/app/src/modules/ontology/`，代表已套用，不需要再次引導

## Key Commands

| Task | Command |
|------|---------|
| Start backend | `cd backend/app && npm run start:dev` |
| Start frontend | `cd frontend/app && npm run dev` |
| View API docs | Open `http://localhost:3000/api/docs` |
| Generate Prisma | `cd backend/app && npx prisma generate` |
| Push DB schema | `cd backend/app && npx prisma db push` |
| Build backend | `cd backend/app && npm run build` |
| Build frontend | `cd frontend/app && npm run build` |

## Git Branch Rules

- **絕對不要直接 push to `prod`**。`prod` 只能從 `main` merge。
- 開發新功能時，先建 feature branch：`git checkout -b feature/{功能名稱}`
- 開發完成後 push 到 `main`，CI 會自動 build 和部署。

## Frontend Performance

開發前端時，必須遵循 Vercel React Best Practices skill（`.agents/skills/vercel-react-best-practices/`）的規則。
特別注意：避免 barrel imports、使用 Promise.all 做平行請求、heavy component 用 dynamic import。

## Common Mistakes to Avoid

- Do NOT create API routes in the frontend (Next.js API routes). All APIs go in backend.
- Do NOT use `localStorage` to store application data.
- Do NOT skip OpenAPI decorators on controllers and DTOs.
- Do NOT modify other modules' files when creating a new module.
- Do NOT push directly to `prod` branch.
