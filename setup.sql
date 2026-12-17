-- Change both secrets before running. Room code is shared by the four families only.
create table if not exists public.bmx4_settings (room text primary key, pin text not null);
insert into public.bmx4_settings values ('REPLACE_WITH_LONG_RANDOM_ROOM_CODE','REPLACE_WITH_ADMIN_PASSWORD') on conflict do nothing;
create table if not exists public.bmx4_votes (day date not null, child text not null check(child in ('서율','권율','한결','나솔')), primary key(day,child));
create table if not exists public.bmx4_lessons (day date primary key, time text not null, place text not null, memo text not null default '');
alter table public.bmx4_settings enable row level security;
alter table public.bmx4_votes enable row level security;
alter table public.bmx4_lessons enable row level security;
revoke all on public.bmx4_settings,public.bmx4_votes,public.bmx4_lessons from anon,authenticated;
create or replace function public.bmx4_read(room text) returns jsonb language plpgsql security definer set search_path='' as $$ begin
if not exists(select 1 from public.bmx4_settings s where s.room=$1) then raise exception 'invalid room'; end if;
return jsonb_build_object('votes',coalesce((select jsonb_object_agg(v.day,v.children) from (select day,jsonb_agg(child) children from public.bmx4_votes group by day) v),'{}'::jsonb),'lessons',coalesce((select jsonb_object_agg(l.day,jsonb_build_object('time',l.time,'place',l.place,'memo',l.memo)) from public.bmx4_lessons l),'{}'::jsonb)); end; $$;
create or replace function public.bmx4_vote(room text,day date,child text,available boolean) returns jsonb language plpgsql security definer set search_path='' as $$ begin
perform public.bmx4_read($1); if extract(dow from $2) not in (0,6) or $3 not in ('서율','권율','한결','나솔') then raise exception 'invalid vote'; end if;
perform pg_catalog.pg_advisory_xact_lock(741102,($2-date '2000-01-01')::int);
if $4 then insert into public.bmx4_votes values($2,$3) on conflict do nothing; else delete from public.bmx4_votes v where v.day=$2 and v.child=$3; end if; return public.bmx4_read($1); end; $$;
create or replace function public.bmx4_lesson(room text,day date,admin_pin text,lesson_time text,place text,memo text,remove boolean) returns jsonb language plpgsql security definer set search_path='' as $$ begin
if not exists(select 1 from public.bmx4_settings s where s.room=$1 and s.pin=$3) then raise exception 'invalid admin'; end if;
if extract(dow from $2) not in (0,6) then raise exception 'invalid day'; end if;
perform pg_catalog.pg_advisory_xact_lock(741102,($2-date '2000-01-01')::int);
if $7 then delete from public.bmx4_lessons l where l.day=$2; else
if (select count(*) from public.bmx4_votes v where v.day=$2)<>4 or $4 !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$' or length(trim($5)) not between 1 and 120 or length($6)>300 then raise exception 'invalid lesson'; end if;
insert into public.bmx4_lessons values($2,$4,$5,$6) on conflict on constraint bmx4_lessons_pkey do update set time=excluded.time,place=excluded.place,memo=excluded.memo; end if; return public.bmx4_read($1); end; $$;
revoke all on function public.bmx4_read(text),public.bmx4_vote(text,date,text,boolean),public.bmx4_lesson(text,date,text,text,text,text,boolean) from public;
grant execute on function public.bmx4_read(text),public.bmx4_vote(text,date,text,boolean),public.bmx4_lesson(text,date,text,text,text,text,boolean) to anon,authenticated;
