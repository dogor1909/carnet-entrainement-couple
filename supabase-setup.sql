-- Carnet Couple : synchronisation sécurisée via une fonction RPC Supabase.
-- À coller dans Supabase > SQL Editor > New query, puis Run.

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.couple_sync_store (
  room_id uuid primary key,
  secret_hash bytea not null,
  payload jsonb not null default '{"checks":{},"notes":{},"logs":[],"_syncMeta":{}}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.couple_sync_store enable row level security;
revoke all on table public.couple_sync_store from anon, authenticated;

create or replace function public.couple_sync(
  p_room_id uuid,
  p_secret text,
  p_payload jsonb default null,
  p_write boolean default false
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions, pg_temp
as $$
declare
  v_hash bytea;
  v_payload jsonb;
  v_updated timestamptz;
begin
  if p_room_id is null or p_secret is null or length(p_secret) < 16 then
    return jsonb_build_object('ok', false, 'error', 'invalid_input');
  end if;

  if p_write then
    insert into public.couple_sync_store(room_id, secret_hash, payload, updated_at)
    values (
      p_room_id,
      extensions.digest(convert_to(p_secret, 'UTF8'), 'sha256'),
      coalesce(p_payload, '{"checks":{},"notes":{},"logs":[],"_syncMeta":{}}'::jsonb),
      now()
    )
    on conflict (room_id) do nothing;
  end if;

  select secret_hash, payload, updated_at
    into v_hash, v_payload, v_updated
    from public.couple_sync_store
   where room_id = p_room_id;

  if not found then
    return jsonb_build_object('ok', false, 'error', 'not_found');
  end if;

  if v_hash <> extensions.digest(convert_to(p_secret, 'UTF8'), 'sha256') then
    return jsonb_build_object('ok', false, 'error', 'bad_secret');
  end if;

  if p_write then
    update public.couple_sync_store
       set payload = coalesce(p_payload, payload),
           updated_at = now()
     where room_id = p_room_id
     returning payload, updated_at into v_payload, v_updated;
  end if;

  return jsonb_build_object(
    'ok', true,
    'payload', v_payload,
    'updated_at', v_updated
  );
end;
$$;

revoke all on function public.couple_sync(uuid, text, jsonb, boolean) from public;
grant execute on function public.couple_sync(uuid, text, jsonb, boolean) to anon, authenticated;
