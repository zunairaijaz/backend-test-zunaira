create index if not exists idx_org_members_user on public.org_members(user_id);
create index if not exists idx_projects_org on public.projects(org_id);
create index if not exists idx_items_project on public.items(project_id);
create index if not exists idx_items_org on public.items(org_id);
create index if not exists idx_api_keys_org on public.api_keys(org_id);
create index if not exists idx_audit_logs_org_created on public.audit_logs(org_id, created_at desc);
create index if not exists idx_webhook_events_org_type on public.webhook_events(org_id, type);

alter table public.organizations
  add constraint organizations_slug_len check (char_length(slug) between 3 and 63);
