create or replace function public.is_org_member(p_org uuid)
returns boolean language sql stable as $$
  select exists (
    select 1 from public.org_members m
    where m.org_id = p_org and m.user_id = auth.uid()
  );
$$;

create or replace function public.has_org_role(p_org uuid, p_role role_key[])
returns boolean language sql stable as $$
  select exists (
    select 1 from public.org_members m
    where m.org_id = p_org and m.user_id = auth.uid()
      and m.role = any(p_role)
  );
$$;

alter table public.users enable row level security;
alter table public.organizations enable row level security;
alter table public.org_members enable row level security;
alter table public.user_preferences enable row level security;
alter table public.projects enable row level security;
alter table public.items enable row level security;
alter table public.api_keys enable row level security;
alter table public.subscriptions enable row level security;
alter table public.audit_logs enable row level security;
alter table public.webhook_endpoints enable row level security;
alter table public.webhook_events enable row level security;

create policy "users_select_self" on public.users for select using (id = auth.uid());
create policy "users_update_self" on public.users for update using (id = auth.uid());

create policy "orgs_select_member" on public.organizations for select using (public.is_org_member(id));
create policy "orgs_update_admins" on public.organizations for update using (public.has_org_role(id, array['owner','admin']::role_key[]));

create policy "org_members_select_member" on public.org_members for select using (public.is_org_member(org_id));
create policy "org_members_insert_admins" on public.org_members for insert with check (public.has_org_role(org_id, array['owner','admin']::role_key[]));
create policy "org_members_update_admins" on public.org_members for update using (public.has_org_role(org_id, array['owner','admin']::role_key[]));
create policy "org_members_delete_admins" on public.org_members for delete using (public.has_org_role(org_id, array['owner','admin']::role_key[]));

create policy "prefs_self_rw" on public.user_preferences for all using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "projects_read_member"  on public.projects for select using (public.is_org_member(org_id));
create policy "projects_write_admins" on public.projects for insert with check (public.has_org_role(org_id, array['owner','admin','member']::role_key[]));
create policy "projects_update_admins" on public.projects for update using (public.has_org_role(org_id, array['owner','admin','member']::role_key[]));
create policy "projects_delete_admins" on public.projects for delete using (public.has_org_role(org_id, array['owner','admin']::role_key[]));

create policy "items_read_member" on public.items for select using (public.is_org_member(org_id));
create policy "items_write_members" on public.items for insert with check (public.has_org_role(org_id, array['owner','admin','member']::role_key[]));
create policy "items_update_members" on public.items for update using (public.has_org_role(org_id, array['owner','admin','member']::role_key[]));
create policy "items_delete_admins" on public.items for delete using (public.has_org_role(org_id, array['owner','admin']::role_key[]));

create policy "api_keys_read_admins" on public.api_keys for select using (public.has_org_role(org_id, array['owner','admin']::role_key[]));
create policy "api_keys_write_admins" on public.api_keys for all using (public.has_org_role(org_id, array['owner','admin']::role_key[])) with check (public.has_org_role(org_id, array['owner','admin']::role_key[]));

create policy "subs_read_member" on public.subscriptions for select using (public.is_org_member(org_id));
create policy "subs_write_billing" on public.subscriptions for all using (public.has_org_role(org_id, array['owner','admin','billing']::role_key[])) with check (public.has_org_role(org_id, array['owner','admin','billing']::role_key[]));

create policy "audit_read_admins" on public.audit_logs for select using (public.has_org_role(org_id, array['owner','admin']::role_key[]));

create policy "webhooks_admins_all" on public.webhook_endpoints for all using (public.has_org_role(org_id, array['owner','admin']::role_key[])) with check (public.has_org_role(org_id, array['owner','admin']::role_key[]));
create policy "webhook_events_read_member" on public.webhook_events for select using (public.is_org_member(org_id));

revoke insert, update, delete on public.audit_logs from public;
revoke insert, update, delete on public.webhook_events from public;
