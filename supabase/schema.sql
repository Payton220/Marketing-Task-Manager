-- Marketing Task Manager: full schema. Paste into Supabase > SQL Editor > Run.
create extension if not exists pgcrypto;

create table members (
  id uuid primary key default gen_random_uuid(),
  auth_user_id uuid unique references auth.users(id) on delete cascade,
  name text, email text, role text default 'Member',
  created_at timestamptz default now()
);
create table programs (
  id uuid primary key default gen_random_uuid(),
  name text not null, status text default 'Not Started', description text,
  created_at timestamptz default now()
);
create table campaigns (
  id uuid primary key default gen_random_uuid(),
  name text not null, status text default 'Not Started', priority text default 'Medium',
  program_id uuid references programs(id) on delete set null, description text,
  created_at timestamptz default now()
);
create table tasks (
  id uuid primary key default gen_random_uuid(),
  name text not null, status text default 'Not Started', priority text default 'Medium',
  campaign_id uuid references campaigns(id) on delete set null,
  assignee_id uuid references members(id) on delete set null,
  due_date date, description text, channel text,
  created_at timestamptz default now()
);
create table task_assignees (
  id uuid primary key default gen_random_uuid(),
  task_id uuid references tasks(id) on delete cascade,
  member_id uuid references members(id) on delete cascade,
  unique (task_id, member_id)
);
create table subtasks (
  id uuid primary key default gen_random_uuid(),
  task_id uuid references tasks(id) on delete cascade,
  name text not null, completed boolean default false, position int default 0,
  created_at timestamptz default now()
);
create table social_accounts (
  id uuid primary key default gen_random_uuid(),
  platform text, handle text, label text,
  created_at timestamptz default now()
);
create table posts (
  id uuid primary key default gen_random_uuid(),
  caption text default '', platform text default 'Instagram', image_url text,
  post_date date,
  account_id uuid references social_accounts(id) on delete set null,
  account_handle text,
  campaign_id uuid references campaigns(id) on delete set null,
  task_id uuid references tasks(id) on delete set null,
  collab_brands text,
  created_by uuid references members(id) on delete set null,
  created_at timestamptz default now()
);
create table post_images (
  id uuid primary key default gen_random_uuid(),
  post_id uuid references posts(id) on delete cascade,
  image_url text, position int default 0,
  created_at timestamptz default now()
);
create table event_types (
  id uuid primary key default gen_random_uuid(),
  name text not null unique, color text default '#5a5d63',
  created_at timestamptz default now()
);
create table events (
  id uuid primary key default gen_random_uuid(),
  title text not null, event_date date, end_date date, location text, description text,
  event_type text, assignee_id uuid references members(id) on delete set null,
  created_at timestamptz default now()
);
create table calendar_notes (
  id uuid primary key default gen_random_uuid(),
  note_date date, note text,
  created_by uuid references members(id) on delete set null,
  created_at timestamptz default now()
);

insert into event_types (name, color) values
 ('Tradeshow','#d4420a'),('Expo','#c47a30'),('Sponsorship','#6b8ccc'),
 ('Industry Event','#4a9e60'),('Conference','#a07acc'),('Other','#5a5d63');

-- New signups get a members row, always as 'Member'.
create or replace function handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into members (auth_user_id, name, email, role)
  values (new.id, coalesce(new.raw_user_meta_data->>'name', split_part(new.email,'@',1)), new.email, 'Member')
  on conflict (auth_user_id) do nothing;
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function handle_new_user();

-- Row Level Security: signed-in users only.
do $$ declare t text; begin
  foreach t in array array['members','programs','campaigns','tasks','task_assignees','subtasks',
    'social_accounts','posts','post_images','event_types','events','calendar_notes'] loop
    execute format('alter table %I enable row level security', t);
    execute format('create policy "auth all" on %I for all to authenticated using (true) with check (true)', t);
  end loop;
end $$;

-- Image storage
insert into storage.buckets (id, name, public) values ('post-images','post-images',true)
  on conflict (id) do nothing;
create policy "auth upload post-images" on storage.objects for insert to authenticated with check (bucket_id='post-images');
create policy "auth read post-images"   on storage.objects for select to authenticated using (bucket_id='post-images');
create policy "auth delete post-images" on storage.objects for delete to authenticated using (bucket_id='post-images');
create policy "public read post-images" on storage.objects for select to anon using (bucket_id='post-images');

-- AFTER you sign up in the app, run this with YOUR email to become Admin:
-- update members set role = 'Admin' where email = 'you@example.com';
