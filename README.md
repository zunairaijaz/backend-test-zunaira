# SaaS DB-as-Code (Postgres/Supabase)

## How to run
1. `npx supabase@latest start`
2. `npx supabase@latest migration up --include-all`
3. Seed:
   - `for /f "usebackq delims=" %i in (\`docker ps -q --filter "name=supabase_db"\`) do set DBID=%i`
   - `type seed\001_seed_core.sql | docker exec -i %DBID% psql -U postgres -d postgres -f -`
   - `type seed\010_seed_demo_tenant.sql | docker exec -i %DBID% psql -U postgres -d postgres -f -`

## Schema highlights
- **Multi-tenant** via `organizations` + `org_members (role: owner/admin/member/billing/viewer)`
- **Tenant key** on every domain table: `org_id`
- **RLS helpers**: `is_org_member(org_id)`, `has_org_role(org_id, roles[])`
- **Policies**: members read; admins/owner manage; billing manages subscriptions
- **Secrets**: API keys stored as SHA-256 **hashes** only
- **Audit**: `audit_logs` readable by admins; clients can’t write to it
- **Webhooks**: endpoints + event queue per org

## Folder layout
- `supabase/migrations/` — all tables, indexes, RLS
- `seed/` — demo users/org/projects
- `.github/workflows/db-ci.yml` — (optional) CI to apply migrations in PRs
