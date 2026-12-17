-- Run once in a new Supabase project SQL editor.
create table public.forum_topics (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 category text not null check(category in ('Tyupi: The Game','Last Robot','THE FALLEN AGE','General / Általános')),
 author text not null check(char_length(trim(author)) between 1 and 40), title text not null check(char_length(trim(title)) between 1 and 120),
 body text not null check(char_length(trim(body)) between 1 and 3000), created_at timestamptz not null default now());
create table public.forum_replies (
 id uuid primary key default gen_random_uuid(), topic_id uuid not null references public.forum_topics(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade, author text not null check(char_length(trim(author)) between 1 and 40),
 body text not null check(char_length(trim(body)) between 1 and 3000), created_at timestamptz not null default now());
alter table public.forum_topics enable row level security;
alter table public.forum_replies enable row level security;
revoke all on public.forum_topics, public.forum_replies from anon, authenticated;
grant select on public.forum_topics, public.forum_replies to authenticated;
grant insert(user_id,category,author,title,body) on public.forum_topics to authenticated;
grant insert(user_id,topic_id,author,body) on public.forum_replies to authenticated;
create policy topics_read on public.forum_topics for select to authenticated using (true);
create policy replies_read on public.forum_replies for select to authenticated using (true);
create policy topics_write on public.forum_topics for insert to authenticated with check ((select auth.uid())=user_id);
create policy replies_write on public.forum_replies for insert to authenticated with check ((select auth.uid())=user_id);
create index forum_replies_topic_idx on public.forum_replies(topic_id);
