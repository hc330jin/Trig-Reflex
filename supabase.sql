-- Run once in the Supabase SQL editor. Public scores, no direct public writes.
create table if not exists public.leaderboard (
 id bigint generated always as identity primary key,
 nickname text not null check (char_length(nickname) between 1 and 24),
 score integer not null check (score between 0 and 15000),
 seconds numeric not null check (seconds > 0 and seconds <= 86400),
 created_at timestamptz not null default now()
);
alter table public.leaderboard enable row level security;
revoke all on public.leaderboard from anon, authenticated;
grant select on public.leaderboard to anon, authenticated;
create policy "public score read" on public.leaderboard for select to anon, authenticated using (true);
create or replace function public.submit_score(p_nickname text, p_score integer, p_seconds numeric)
returns void language plpgsql security definer set search_path = '' as $$
begin
 if p_nickname is null or char_length(trim(p_nickname)) not between 1 and 24 or p_score is null or p_score not between 0 and 15000 or p_seconds is null or p_seconds <= 0 or p_seconds > 86400 then
  raise exception 'Invalid score';
 end if;
 insert into public.leaderboard(nickname,score,seconds) values(trim(p_nickname),p_score,p_seconds);
end; $$;
revoke all on function public.submit_score(text,integer,numeric) from public;
grant execute on function public.submit_score(text,integer,numeric) to anon, authenticated;
