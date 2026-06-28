-- ============================================================
-- TaskShift - Supabase schema (Build Task 1.2-1.5)
-- Source: PLAN.md data model. Eloundou 2024 full_labelset.tsv.
-- Run this FIRST in Supabase SQL Editor.
-- ============================================================
-- LOAD ORDER (after this script):
--   1. roles   -> import roles.csv  (or run roles.sql, 923 rows)
--   2. tasks   -> import tasks.csv  (19,265 rows)
--   3. run 03_compute_t_i.sql       (sets t_i = 1/N per onet_code)
--   4. run 04_verify.sql            (sanity checks)
--
-- MVP SECURITY NOTE:
-- No login. RLS is enabled with permissive (true) policies so Lovable
-- (anon key) and n8n (service role) can read/write out of the box.
-- This is a deliberate Track B MVP shortcut, matching the PLAN decision
-- "Login/RLS not required". REPLACE these policies before any real use.
-- Plain email is never stored; only email_hash (Move 4 email protection).
-- ============================================================

-- clean slate (dev only)
drop table if exists scores cascade;
drop table if exists tasks cascade;
drop table if exists roles cascade;
drop table if exists users cascade;

-- ---------- users ----------
create table users (
  id                      uuid primary key default gen_random_uuid(),
  name                    text,
  designation             text,
  role_description_typed  text,
  email_hash              text,
  created_at              timestamptz not null default now()
);
create unique index if not exists users_email_hash_key on users (email_hash);

-- ---------- roles ----------
create table roles (
  id           uuid primary key default gen_random_uuid(),
  onet_code    text not null,
  onet_title   text
);
create unique index if not exists roles_onet_code_key on roles (onet_code);

-- ---------- tasks ----------
-- One row per task. No JSON blobs (PLAN non-negotiable).
-- t_i, user_weight, m_i, h_i, d_i start NULL; filled later.
create table tasks (
  id              uuid primary key default gen_random_uuid(),
  onet_code       text not null,
  onet_task_id    text,
  description     text,
  task_type       text,                              -- Core / Supplemental / NULL (1312 blank in Eloundou)
  t_i             numeric,                           -- even split 1/N, set by 03_compute_t_i.sql
  user_weight     numeric,                           -- load-bearing link, user-entered real-week weight
  c_i             numeric not null,                  -- Eloundou human_labels: E0=0, E1=0.5, E2=1.0
  c_i_source      text not null default 'eloundou',  -- 'eloundou' or 'model_flagged'
  m_i             numeric,                           -- user enters 0 / 0.5 / 1
  h_i             numeric,                           -- model judgement (human necessity)
  d_i             numeric,                           -- model judgement (demand elasticity)
  flagged         boolean not null default false      -- true if c_i is model-assigned
);
create index if not exists tasks_onet_code_idx on tasks (onet_code);
create unique index if not exists tasks_onet_code_task_id_key on tasks (onet_code, onet_task_id);

-- ---------- scores ----------
create table scores (
  id                  uuid primary key default gen_random_uuid(),
  user_email_hash     text,                           -- links to user without storing plain email
  onet_code           text,
  realised_exposure   numeric,                        -- sum(user_weight * c_i * m_i)
  displacement_risk   numeric,                        -- sum(user_weight * c_i * m_i * h_i * d_i)
  ai_native_role      text,                           -- generated reframing
  roadmap_text        text,                           -- generated climb-toward roadmap
  created_at          timestamptz not null default now()
);
create index if not exists scores_user_email_hash_idx on scores (user_email_hash);
create index if not exists scores_onet_code_idx on scores (onet_code);

-- ---------- RLS: MVP permissive (see note above) ----------
alter table users  enable row level security;
alter table roles enable row level security;
alter table tasks enable row level security;
alter table scores enable row level security;

create policy "mvp_all_users"  on users  for all using (true) with check (true);
create policy "mvp_all_roles"  on roles  for all using (true) with check (true);
create policy "mvp_all_tasks"  on tasks  for all using (true) with check (true);
create policy "mvp_all_scores" on scores for all using (true) with check (true);
