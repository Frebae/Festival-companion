-- =====================================================================
-- Festival Buddy – accounts en vrienden toevoegen
-- =====================================================================
-- Uitvoeren in Supabase: Dashboard > SQL Editor > plak dit bestand > Run
-- (of met de Supabase CLI: `supabase db push`).
--
-- Tabellen:
--   profiles      gebruikersnaam en weergavenaam per account
--   friendships   vriendschapsverzoeken en vriendschappen
--
-- Beveiliging:
--   * Row Level Security staat aan op alle tabellen.
--   * De app mag tabellen alleen LEZEN, en alleen de eigen rijen.
--   * Zoeken en vrienden toevoegen gaat via de functies onderaan.
--     Die controleren wie je bent (auth.uid()) en beperken misbruik.
--   * Er is geen lijst met alle gebruikers: zoeken geeft maximaal
--     10 resultaten en pas vanaf 3 tekens.
-- =====================================================================

create schema if not exists private;

-- ---------------------------------------------------------------------
-- 1. Tabellen
-- ---------------------------------------------------------------------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  -- 3 t/m 20 tekens: kleine letters, cijfers, punt en underscore.
  username text not null unique check (username ~ '^[a-z0-9._]{3,20}$'),
  display_name text not null
    check (char_length(btrim(display_name)) between 2 and 30),
  created_at timestamptz not null default now()
);

create table public.friendships (
  id uuid primary key default gen_random_uuid(),
  requester_id uuid not null references public.profiles (id) on delete cascade,
  addressee_id uuid not null references public.profiles (id) on delete cascade,
  status text not null default 'pending' check (status in ('pending', 'accepted')),
  created_at timestamptz not null default now(),
  accepted_at timestamptz,
  constraint geen_vriendschap_met_jezelf check (requester_id <> addressee_id)
);

-- Eén rij per paar, wie het verzoek ook stuurde: geen dubbele verzoeken.
create unique index friendships_een_per_paar
  on public.friendships (least(requester_id, addressee_id),
                         greatest(requester_id, addressee_id));

-- Telt pogingen voor rate limiting. Niemand kan dit lezen.
create table private.rate_limit_events (
  id bigint generated always as identity primary key,
  user_id uuid not null,
  action text not null,
  created_at timestamptz not null default now()
);
create index rate_limit_events_zoek
  on private.rate_limit_events (user_id, action, created_at);

-- ---------------------------------------------------------------------
-- 2. Profiel aanmaken bij registreren
-- ---------------------------------------------------------------------
-- De app stuurt bij het registreren 'username' en 'display_name' mee.
-- Klopt de gebruikersnaam niet of is hij al bezet, dan mislukt het
-- registreren helemaal (er komt dan ook geen half account).

create or replace function private.maak_profiel_voor_nieuwe_gebruiker()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  naam text := lower(btrim(coalesce(new.raw_user_meta_data ->> 'username', '')));
  weergave text := btrim(coalesce(new.raw_user_meta_data ->> 'display_name', ''));
begin
  if char_length(weergave) < 2 then
    weergave := naam;
  end if;
  insert into public.profiles (id, username, display_name)
  values (new.id, naam, left(weergave, 30));
  return new;
end;
$$;

create trigger maak_profiel_na_registratie
  after insert on auth.users
  for each row execute function private.maak_profiel_voor_nieuwe_gebruiker();

-- ---------------------------------------------------------------------
-- 3. Hulpfuncties (schema private, niet via de API aan te roepen)
-- ---------------------------------------------------------------------

-- Heb ik een verzoek of vriendschap met de ander?
create or replace function private.heeft_relatie_met(ander uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.friendships f
    where (f.requester_id = auth.uid() and f.addressee_id = ander)
       or (f.requester_id = ander and f.addressee_id = auth.uid())
  );
$$;

-- Gooit een fout als iemand een actie te vaak doet.
create or replace function private.controleer_limiet(
  actie text, maximum int, periode interval
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select count(*) from private.rate_limit_events
      where user_id = auth.uid() and action = actie
        and created_at > now() - periode) >= maximum then
    raise exception 'te_veel_pogingen' using errcode = 'P0001';
  end if;
  insert into private.rate_limit_events (user_id, action) values (auth.uid(), actie);
end;
$$;

-- Moet ingelogd zijn, anders fout.
create or replace function private.vereis_login()
returns uuid
language plpgsql
stable
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'niet_ingelogd' using errcode = 'P0001';
  end if;
  return auth.uid();
end;
$$;

-- ---------------------------------------------------------------------
-- 4. Row Level Security: wie mag welke rijen LEZEN
-- ---------------------------------------------------------------------

alter table public.profiles    enable row level security;
alter table public.friendships enable row level security;
alter table private.rate_limit_events enable row level security;

-- Je eigen profiel, en profielen van mensen met wie je een verzoek of
-- vriendschap hebt. Andere gebruikers vind je alleen via search_users.
create policy "profiel lezen: zelf en relaties"
  on public.profiles for select to authenticated
  using (id = auth.uid() or private.heeft_relatie_met(id));

create policy "alleen eigen verzoeken en vriendschappen lezen"
  on public.friendships for select to authenticated
  using (requester_id = auth.uid() or addressee_id = auth.uid());

-- Rechten: standaard niets, daarna alleen lezen (RLS filtert de rijen).
revoke all on public.profiles, public.friendships from anon, authenticated;
grant select on public.profiles, public.friendships to authenticated;

revoke all on schema private from public, anon;
grant usage on schema private to authenticated;  -- nodig voor de policies
revoke all on all tables in schema private from public, anon, authenticated;
revoke execute on all functions in schema private from public, anon, authenticated;
grant execute on function private.heeft_relatie_met(uuid) to authenticated;

-- ---------------------------------------------------------------------
-- 5. Functies die de app aanroept (supabase.rpc('naam'))
-- ---------------------------------------------------------------------

-- Zoek gebruikers op (het begin van) hun gebruikersnaam.
-- Geeft ook terug wat jouw relatie met die persoon is.
create or replace function public.search_users(p_query text)
returns table (
  user_id uuid,
  username text,
  display_name text,
  relation text   -- 'friend', 'outgoing', 'incoming' of 'none'
)
language plpgsql
security definer
set search_path = ''
as $$
declare
  ik uuid := private.vereis_login();
  term text := lower(btrim(coalesce(p_query, '')));
begin
  term := regexp_replace(term, '^@', '');
  -- Alleen toegestane tekens; zo kan niemand met % of _ "alles" opvragen.
  if term !~ '^[a-z0-9._]{3,20}$' then
    return;
  end if;

  perform private.controleer_limiet('zoeken', 60, interval '1 minute');

  return query
    select p.id, p.username, p.display_name,
           case
             when f.status = 'accepted' then 'friend'
             when f.requester_id = ik then 'outgoing'
             when f.addressee_id = ik then 'incoming'
             else 'none'
           end
    from public.profiles p
    left join public.friendships f
      on (f.requester_id = ik and f.addressee_id = p.id)
      or (f.requester_id = p.id and f.addressee_id = ik)
    where p.id <> ik
      and left(p.username, char_length(term)) = term
    order by p.username
    limit 10;
end;
$$;

-- Stuur een vriendschapsverzoek. Geeft een korte status terug.
create or replace function public.send_friend_request(p_user_id uuid)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  ik uuid := private.vereis_login();
  bestaand public.friendships;
begin
  perform private.controleer_limiet('verzoek', 20, interval '1 hour');

  if p_user_id = ik then
    return 'eigen_account';
  end if;
  if not exists (select 1 from public.profiles where id = p_user_id) then
    return 'niet_gevonden';
  end if;

  select * into bestaand from public.friendships f
  where (f.requester_id = ik and f.addressee_id = p_user_id)
     or (f.requester_id = p_user_id and f.addressee_id = ik);

  if found then
    if bestaand.status = 'accepted' then
      return 'al_vrienden';
    elsif bestaand.requester_id = ik then
      return 'al_verstuurd';
    else
      return 'verzoek_van_hen_open';
    end if;
  end if;

  if (select count(*) from public.friendships f
      where f.requester_id = ik and f.status = 'pending') >= 30 then
    return 'te_veel_open_verzoeken';
  end if;

  insert into public.friendships (requester_id, addressee_id) values (ik, p_user_id);
  return 'verstuurd';
end;
$$;

-- Accepteren (true) of weigeren (false). Alleen de ontvanger mag dit.
create or replace function public.respond_to_friend_request(
  p_request_id uuid, p_accept boolean
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  ik uuid := private.vereis_login();
begin
  if p_accept then
    update public.friendships
       set status = 'accepted', accepted_at = now()
     where id = p_request_id and addressee_id = ik and status = 'pending';
  else
    delete from public.friendships
     where id = p_request_id and addressee_id = ik and status = 'pending';
  end if;

  if not found then
    raise exception 'verzoek_niet_gevonden' using errcode = 'P0001';
  end if;
end;
$$;

-- Mijn vrienden en openstaande verzoeken.
create or replace function public.get_my_friendships()
returns table (
  request_id uuid,
  user_id uuid,
  username text,
  display_name text,
  kind text   -- 'friend', 'incoming' of 'outgoing'
)
language sql
stable
security definer
set search_path = ''
as $$
  select f.id, ander.id, ander.username, ander.display_name,
         case
           when f.status = 'accepted' then 'friend'
           when f.addressee_id = auth.uid() then 'incoming'
           else 'outgoing'
         end
  from public.friendships f
  join public.profiles ander
    on ander.id = case when f.requester_id = auth.uid()
                       then f.addressee_id else f.requester_id end
  where auth.uid() in (f.requester_id, f.addressee_id)
  order by ander.display_name;
$$;

-- Alleen ingelogde gebruikers mogen deze functies aanroepen.
revoke execute on function
  public.search_users(text), public.send_friend_request(uuid),
  public.respond_to_friend_request(uuid, boolean), public.get_my_friendships()
  from public, anon;
grant execute on function
  public.search_users(text), public.send_friend_request(uuid),
  public.respond_to_friend_request(uuid, boolean), public.get_my_friendships()
  to authenticated;

-- Deze tabellen hoeven niet via Supabase Realtime: de app haalt ze op.
do $$
declare
  t text;
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    foreach t in array array['profiles', 'friendships'] loop
      if exists (select 1 from pg_publication_tables
                 where pubname = 'supabase_realtime'
                   and schemaname = 'public' and tablename = t) then
        execute format('alter publication supabase_realtime drop table public.%I', t);
      end if;
    end loop;
  end if;
end;
$$;
