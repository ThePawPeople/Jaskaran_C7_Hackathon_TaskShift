# Move 4 - The Data and What You Protect

> Track B - TaskShift | 100x Cohort 7 No-Code Hackathon
> Hand-drawn schema, then photograph and paste below.

## MOVE 4: THE DATA AND WHAT YOU PROTECT

[paste hand-drawn schema here - photo saved as Move 4.png]

### The four entities

**USER (personal)**
- id
- name
- designation
- role_description_typed (what the user typed before O*NET match)
- email (hashed, the key that unlocks the roadmap)
- created_at

**ROLE (population)**
- id
- onet_code (e.g. 19-3099.01)
- onet_title (e.g. Transportation Planners)

**TASK (population + personal on one row, the heart of the tool)**
- id
- onet_code (links to ROLE)
- onet_task_id (from Eloundou)
- description (from Eloundou)
- task_type (Core / Supplemental, from Eloundou)
- t_i (default, even split 1/N, NOT from Eloundou - Eloundou has no importance weights)
- user_weight  <<<< CIRCLE THIS. LOAD-BEARING LINK. User enters real-week weight.
- c_i (capability, from Eloundou human_labels: E0=0, E1=0.5, E2=1.0)
- c_i_source (eloundou | model_flagged)
- m_i (user enters: is a model doing this in your real week? 0 or 1)
- h_i (model judges, 0-1)
- d_i (model judges, 0-1)
- flagged (bool: true if c_i is model-assigned, no Eloundou label)

**SCORE (personal output)**
- id
- user_email (links to USER)
- onet_code (links to ROLE)
- realised_exposure = sum(user_weight * c_i * m_i)
- displacement_risk = sum(user_weight * c_i * m_i * h_i * d_i)
- ai_native_role (text, the reframed role)
- roadmap_text (text, the climb-toward plan)

### Relationships (lines between boxes)
- USER 1 -> many ROLE (one person can check multiple roles over time)
- ROLE 1 -> many TASK (one occupation has a task bundle, e.g. 22 for transport planner, linked via onet_code)
- USER + ROLE -> 1 SCORE (each session produces one verdict, linked via user_email + onet_code)

### What to circle on paper
Task.user_weight. Label it "load-bearing." That single field is the hop that converts the population default (t_i, even split) into a personal estimate based on the user's real week. Delete it and every transport planner gets the same displacement score. That is the reason the tool exists.

## The task-to-personal-weight link

Task.user_weight is the one hop that converts the population default (t_i, even split across the O*NET task bundle) into a personal estimate based on the user's real week. Without it every transport planner gets the same displacement score, which is the exact most-exposed-jobs list this tool exists to beat. That single field is the load-bearing link.

## How I protect the captured email

Email stored hashed in Supabase, used only as the key to unlock the roadmap. Never in URLs, never in logs, no marketing use, no third-party sharing. No login, but the captured email is treated as an account-shaped responsibility.

## Why no login (defend the choice in writing, handbook requires this for Tracks A and B)

Track B captures an email but does not run full accounts. The defence: the tool's value is one session, one verdict, one roadmap. There is no returning dashboard, no multi-user data to isolate, no saved state a second user could leak into. The email exists only to (1) unlock the roadmap so the person has a reason to come back, and (2) act as a lightweight identity so the score is tied to one person, not a session cookie. What it exposes: if the Supabase row is not protected at the application layer, anyone with the email could in theory pull that person's score. Mitigation: hash the email, do not expose a lookup-by-email endpoint, serve the roadmap only through a signed link sent to the email itself. Full row-level security and the two-user isolation test are a Track C requirement, not a Track B one. The handbook says: defend the choice and protect the sensitive thing you store anyway.

## Data source (the unblock)

- Eloundou 2024 full_labelset.tsv IS the task database. It contains O*NET task descriptions, occupation codes, and human_labels (capability scores). No O*NET API needed. No firecrawler. No scraping.
- Load full Eloundou TSV into Supabase TASK table. Filter by onet_code when a user enters a role.
- c_i = numeric conversion of human_labels (E0=0, E1=0.5, E2=1.0)
- t_i defaults to even split (1/N across the task bundle). Eloundou does not have O*NET importance weights, but the user overrides with user_weight anyway, so t_i is just the starting default.
- If a user's real task is not in Eloundou: flag it, model assigns c_i, c_i_source = model_flagged. This is the degrade-honestly rule from Move 3.

## Handoff to build

1. Create four tables in Supabase: users, roles, tasks, scores.
2. Load full Eloundou TSV into tasks table (all occupations). Fields: onet_code, onet_task_id, description, task_type, c_i (converted from human_labels), c_i_source = "eloundou".
3. t_i defaults to even split (1/N) at query time, not stored per row. Or store as 1/N on load.
4. user_weight and m_i are nullable, filled by user on Lovable form.
5. h_i and d_i are nullable, filled by model call.
6. Email stored as hashed column in users table, not plain text.
7. No RLS for MVP (Track B), but application layer must not expose lookup-by-email.
8. Role matching: user types role description, model call matches to onet_code, filter tasks by that code.