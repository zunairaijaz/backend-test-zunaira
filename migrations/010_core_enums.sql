create type plan_tier as enum ('free', 'pro', 'business', 'enterprise');
create type role_key as enum ('owner', 'admin', 'member', 'viewer', 'billing');
create type api_key_scope as enum ('read', 'write', 'admin');
create type webhook_status as enum ('active', 'disabled');
