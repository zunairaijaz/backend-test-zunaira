create table if not exists public.audit_logs (
  id bigserial primary key,
  org_id uuid references public.organizations(id) on delete cascade,
  actor_user_id uuid references public.users(id),
  action text not null,
  entity text,
  entity_id uuid,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.webhook_endpoints (
  id uuid primary key default uuid_generate_v4(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  url text not null,
  secret bytea not null,
  status webhook_status not null default 'active',
  created_at timestamptz not null default now()
);

create table if not exists public.webhook_events (
  id uuid primary key default uuid_generate_v4(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  type text not null,
  payload jsonb not null,
  attempt_count int not null default 0,
  last_attempt_at timestamptz,
  delivered_at timestamptz,
  created_at timestamptz not null default now()
);
