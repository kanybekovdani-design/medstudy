-- MedStudy starter schema. Run in Supabase SQL Editor.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  created_at timestamptz not null default now()
);
create table if not exists public.learning_progress (
  user_id uuid not null references auth.users(id) on delete cascade,
  topic_id int not null check (topic_id between 0 and 3),
  completed boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key(user_id, topic_id)
);
create table if not exists public.reviews (
  id bigint generated always as identity primary key,
  user_id uuid references auth.users(id) on delete set null,
  display_name text not null,
  body text not null check (char_length(body) between 8 and 1200),
  rating int not null check (rating between 1 and 5),
  status text not null default 'pending' check (status in ('pending','published','rejected')),
  created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.learning_progress enable row level security;
alter table public.reviews enable row level security;
create policy "profiles own read" on public.profiles for select using (auth.uid() = id);
create policy "profiles own update" on public.profiles for update using (auth.uid() = id);
create policy "progress own all" on public.learning_progress for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "published reviews readable" on public.reviews for select using (status = 'published' or auth.uid() = user_id);
create policy "signed in users submit reviews" on public.reviews for insert to authenticated with check (auth.uid() = user_id and status = 'pending');
-- В этой версии нет платных тарифов и таблицы подписок.
