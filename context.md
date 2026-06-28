# Track B - TaskShift | Hackathon Context

> 100x Cohort 7 No-Code Hackathon | Track B: TaskShift
> Sprint: 10 PM IST Sat 27 Jun 2026 to 10 PM IST Sun 28 Jun 2026
> Time now: ~6:15 PM Tallinn / ~8:45 PM IST | Deadline: 7:30 PM Tallinn / 10:00 PM IST | ~1.25h remaining
> Agent: 7.4. ai-mentor.md

## Track Selection
Track B (TaskShift) was chosen over Tracks A (BillShield) and C (Build the Coach) despite higher build cost. Owner's call. Track B addresses the core question: how exposed is my job to AI, personally, not as a population average. This is the question Jaskaran most needs answered for his own career (Dublin job search) and the one with the strongest evidence base (Eloundou 2024 published data).

## Current State
SUBMITTED. Moves 1, 2, 3, 4 complete. Move 1 behavioural verdict closed. Build phase: SUPABASE DONE, N8N DONE + VERIFIED, BOLT.NEW APP SUBMITTED. Move 5 (cold user) PENDING - tool live, cold user not yet run.

**Submission links:**
- Bolt.new app (live): https://taskshift-ai-exposur-57e7.bolt.host
- GitHub repo: https://github.com/ThePawPeople/Jaskaran_C7_Hackathon_TaskShift
- Google Docs submission: https://docs.google.com/document/d/1ugSd89-5ThVR81x3_tMeWTlwvm1qzD9_xIudjtZVzBs/edit

**Supabase: DONE + VERIFIED.** 4 tables (users, roles, tasks, scores) live with MVP permissive RLS. 923 roles + 19,265 tasks imported from Eloundou full_labelset.tsv. c_i mapped E0=0, E1=0.5, E2=1.0. t_i=1/N set per onet_code.

**n8n: DONE + VERIFIED.** Two workflows built and tested end-to-end via curl. Model: OpenAI gpt-4o-mini. See "n8n Handoff" below.

**Bolt.new app: SUBMITTED.** 3-screen React app with routing + API calls. Built from FULL_APP.md prompt. Screens: intake form, task weighting table, results display. Connected to both n8n production webhooks.

**NEXT: Move 5 (cold user) + GitHub update + Google Docs Move 5 data.**

## The Five Moves - Status
1. Move 1 (by-hand score) - DONE + CLOSED. Nikhita session captured. Behavioural verdict closed 12:58 IST: three concrete climb-toward tasks for Malta project (design solutions for congestion, priority issue list, data pattern digging).
2. Move 2 (derive need before tool) - DONE. Four needs mapped to stack.
3. Move 3 (honesty boundary, hand-drawn) - DONE. Diagram drawn, photographed, simplified degrade rule.
4. Move 4 (schema + email protection, hand-drawn) - DONE. Four-entity model locked, diagram drawn and photographed.
5. Move 5 (two real users, one cold, behavioural) - PENDING. Cold user not confirmed.

## The Four-Entity Schema (Move 4 - Locked)
- USER (personal): id, name, designation, role_description_typed, email (hashed), created_at
- ROLE (population): id, onet_code, onet_title
- TASK (population + personal): id, onet_code, onet_task_id, description, task_type, t_i (even split 1/N), user_weight (LOAD-BEARING), c_i (Eloundou E0/E1/E2 -> 0/0.5/1.0), c_i_source, m_i (user), h_i (model), d_i (model), flagged
- SCORE (output): id, user_email, onet_code, realised_exposure, displacement_risk, ai_native_role, roadmap_text
- Links: USER <-> ROLE via sessions. ROLE <-> TASK via onet_code. USER + ROLE -> SCORE via user_email + onet_code.

## Data Source (Unblock) - DONE
Eloundou 2024 full_labelset.tsv IS the task database (loaded). c_i = human_labels (E0=0, E1=0.5, E2=1.0). t_i = 1/N even split, user overrides with user_weight. Degrade rule: if a user task is not in Eloundou, flag it, model assigns c_i, c_i_source = model_flagged.

## Key Decisions
- Track B chosen despite higher build cost. Owner's call.
- Subject A (warm): Nikhita Rodeja, Senior Transport Planner, Dublin (wife)
- Subject B (cold): recruited on cohort Discord
- Build on O*NET 19-3099.01 (22 tasks, 2023 update)
- Arup name redacted in submission
- c_i anchored to Eloundou 2024 human_labels (published, task-level)
- m_i user-provided (human in loop). h_i, d_i model judgements.
- Degrade: one score, flags visible on inferred tasks. No dual-score.
- Tasks are rows, not JSON. All five i-variables are columns on the task row.
- Architecture: Lovable -> n8n -> Supabase (PLAN arch, not direct)

## The Three Climb-Toward Tasks (Move 1)
1. Reviewing others' work + handover (~22.5% of week, 0 AI)
2. Critical thinking / business development (~8%, partial)
3. In-person client + site visits (~14% combined, 0 AI)

## Candidate Surprises for Move 5
1. Biggest sliding task (policy review) already automated with Copilot agent
2. Resourcing rejected AI-help frame - non-routine, structural not adoption-lag
3. O*NET 19-3099.01 misses PM invoicing, biz dev, direct-report management
4. No AI anxiety expressed - tool's value is leverage, not reassurance

## Honesty Boundary (Move 3 - Locked)
- Lookups: t_i (even split), c_i (Eloundou 2024)
- Human in loop: m_i (user self-reports adoption)
- Model judgements: h_i (human necessity), d_i (demand elasticity)
- Realised exposure: sum(user_weight * c_i * m_i) - no model opinion
- Displacement risk: sum(user_weight * c_i * m_i * h_i * d_i)
- Degrade: flag inferred c_i, one score, flags visible, never silently fill

## Build Handoff
1. Supabase: DONE. 4 tables, 923 roles, 19,265 tasks, t_i computed, verified.
2. n8n: DONE. Both workflows built, tested via curl, endpoints live. See "n8n Handoff".
3. Lovable: NOW. Screen 1 started. Screens 2 + 3 pending. See "Lovable Handoff".
4. Model: OpenAI gpt-4o-mini (not Groq). 3 calls: role match (Workflow A), h_i/d_i + roadmap (Workflow B).
5. Email: hashed by n8n Code node (SHA-256), stored as email_hash in Supabase. Plain email never persisted.

## n8n Handoff (Build Task 3 - DONE + VERIFIED)
Two separate workflows, both active on `n8n.thepawpeople.eu`. Model: OpenAI gpt-4o-mini (not Groq). Built via OpenAI pre-built node (not raw HTTP Request).

### Workflow A - Intake (`/webhook/intake`) - WORKING
| Node | Name | Type | Status |
|---|---|---|---|
| A1 | Webhook | Webhook trigger | DONE. POST, path `intake`, Respond via Respond-to-Webhook node. |
| A2 | HashEmail | Code (JS) | DONE. SHA-256 hashes email via `require('crypto')`. Field-agnostic (handles Name/name, Email/email). Env var `NODE_FUNCTION_ALLOW_BUILTIN=crypto` set in docker-compose. |
| A3 | Create a row | Supabase insert | DONE. Inserts user with name, designation, email_hash, role_description_typed. Continue on Fail ON (handles duplicate email_hash gracefully). created_at auto-fills (do not map). |
| A4 | Message a model | OpenAI (Text) | DONE. gpt-4o-mini, temp 0.2, JSON Object format. Loosened prompt (not transport-only). Matches any O*NET-SOC code. Reads from HashEmail via `$('HashEmail')`. |
| A5 | ParseRole | Code (JS) | DONE. Extracts onet_code, onet_title, confidence, reason. Computes onet_prefix (substring 0,7) for prefix-based task query. |
| A6 | HTTP Request | HTTP Request | DONE. GET to Supabase REST API. URL uses `onet_code=like.{prefix}.*`. Header Auth credential `apikey` = publishable key. Range header 0-15 (top 16 tasks by c_i desc). |
| A7 | Code | Code (JS) | DONE. Aggregates 22 task items into one bundle. References ParseRole via `$('ParseRole')`. |
| A8 | Respond to Webhook | Respond | DONE. Response Body = `{{ $json }}` in expression mode. Returns full bundle to caller. |

Test result (curl): 200 OK, returns `{"onet_code":"19-3099.03","onet_title":"Urban and Regional Planners","confidence":0.88,"tasks":[22 task objects]}`.

### Workflow B - Score (`/webhook-test/score`) - WORKING (test endpoint; production needs re-activate after restart)
| Node | Name | Type | Status |
|---|---|---|---|
| B1 | Webhook | Webhook trigger | DONE. POST, path `score`, Respond via Respond-to-Webhook node. |
| B2 | Message a model | OpenAI (Text) | DONE. gpt-4o-mini, temp 0.2, JSON Object. Assigns h_i (human necessity) and d_i (demand elasticity) per task. |
| B3 | ScoreCalc | Code (JS) | DONE. Deterministic core. Merges model scores with task data, normalises user_weight to sum 1, computes realised_exposure and displacement_risk, extracts climb_toward top 3, flags incomplete/model-flagged tasks. |
| B4 | Message a model | OpenAI (Text) | DONE. gpt-4o-mini, temp 0.4, JSON Object. Generates ai_native_role + roadmap_text. Non-doom framing enforced in system prompt. |
| B5 | ParseRoadmap | Code (JS) | DONE. Parses roadmap JSON, merges with ScoreCalc output via `$('ScoreCalc')`. |
| B6 | SaveScore | Supabase insert | DONE. Inserts into scores table: user_email_hash, onet_code, realised_exposure, displacement_risk, ai_native_role, roadmap_text. created_at auto-fills. |
| B7 | Respond to Webhook | Respond | DONE. Response Body = `{{ $json }}`. Returns full result to caller. |

Test result (curl): 200 OK, returns `{"realised_exposure":0.31,"displacement_risk":0.077,"ai_native_role":"AI-augmented transportation systems strategist...","roadmap_text":"This is not a doom score..."}`. Score row saved to Supabase.

### n8n Build Notes
- docker-compose at `/Users/jaskaransaluja/n8n-setup/docker-compose.yml`. Env vars: `N8N_HOST=n8n.thepawpeople.eu`, `WEBHOOK_URL=https://n8n.thepawpeople.eu`, `NODE_FUNCTION_ALLOW_BUILTIN=crypto`.
- Webhook path must have NO leading/trailing spaces (causes silent registration failure).
- Supabase node: do not map `created_at` (column auto-fills, empty string causes timestamp error).
- OpenAI node reads from immediate predecessor by default. Use `$('NodeName')` to reference non-adjacent nodes.
- Node 3 (Supabase insert user) has Continue on Fail ON - duplicate email_hash (409) no longer blocks the chain.
- Production webhook registration requires: Active toggle ON + Cmd+S after any change. Toggle OFF then ON if stuck.
- Workflow B production endpoint may need re-activation after n8n restart (toggle OFF, ON, save).

## Lovable Handoff (Build Task 2 - NOW)
Architecture: Lovable -> n8n -> Supabase. Lovable does NOT connect to Supabase. It calls two n8n webhooks.

**Endpoints (both live):**
- Webhook 1 (intake): `https://n8n.thepawpeople.eu/webhook/intake` - POST, returns role match + tasks
- Webhook 2 (score): `https://n8n.thepawpeople.eu/webhook/score` - POST, returns scores + roadmap

**What Lovable builds:**
- Screen 1 (Intake): name, designation, email, role_description -> POST webhook 1. STARTED.
- Screen 2 (Task weighting): task table from webhook 1 response, user edits user_weight + m_i -> POST webhook 2. PENDING.
- Screen 3 (Results): realised_exposure, displacement_risk, ai_native_role, roadmap_text, flags. PENDING.

**Webhook 1 response shape:** `{onet_code, onet_title, confidence, reason, tasks: [{onet_task_id, description, task_type, t_i, c_i, c_i_source, flagged, onet_code}]}`

**Webhook 2 request shape:** `{email_hash, onet_code, onet_title, designation, tasks: [{onet_task_id, description, c_i, c_i_source, flagged, user_weight, m_i}]}`

**Webhook 2 response shape:** `{id, user_email_hash, onet_code, realised_exposure, displacement_risk, ai_native_role, roadmap_text, created_at}`

**Open issue:** Workflow A response does not include `email_hash`. Lovable Screen 2 needs it for the Webhook 2 POST. Options: (a) hash email in browser, (b) update Workflow A Node 7 to include email_hash. Recommend (b) - 1 line change in Node 7.

## Next Steps (Sun, Tallinn time) - REVISED
1. ~1:30 PM - Supabase tables + load Eloundou TSV - DONE
2. ~2:00 PM - n8n Workflow A (intake) - DONE
3. ~4:00 PM - n8n Workflow B (score) - DONE
4. ~6:00 PM - Lovable Screens 2 + 3 - NOW
5. ~7:00 PM - Move 5: run cold user (if available), close Nikhita behavioural verdict, write surprise
6. ~7:30 PM - Submit (deadline 7:30 PM Tallinn = 10 PM IST)

## Blocked By
- Cold Move 5 user not confirmed (BLOCKER for Move 5)
- Move 3 + Move 4 images need manual paste into submission
- Lovable Screens 2 + 3 not built yet
- Workflow B production endpoint may need re-activation after restart

## Files
- [Move 1 - Nikhita session.md](./Move%201%20-%20Nikhita%20session.md) - DONE
- [Move 2 - Derive the need.md](./Move%202%20-%20Derive%20the%20need.md) - DONE
- [Move 3 - Honesty boundary.md](./Move%203%20-%20Honesty%20boundary.md) - DONE
- [Move 4 - Schema and email protection.md](./Move%204%20-%20Schema%20and%20email%20protection.md) - DONE
- [PLAN.md](./PLAN.md) - build runbook for implementation agent
- [full_labelset.tsv](./full_labelset.tsv) - Eloundou 2024 full data (19,265 rows, source of truth)
- [sample_100_rows.tsv](./sample_100_rows.tsv) - Eloundou 2024 sample data
- [transport_planner_19-3099.01.tsv](./transport_planner_19-3099.01.tsv) - Nikhita's 22 O*NET tasks with c_i
- [supabase/](./supabase/) - DONE: 00_schema.sql, roles.csv, tasks.csv, roles.sql, 03_compute_t_i.sql, 04_verify.sql, 05_verify_one_shot.sql, build.py
- [frontend/](./frontend/) - FULL_APP.md (bolt.new prompt), screen prompts, WEBHOOKS.md (n8n contracts). Built at https://taskshift-ai-exposur-57e7.bolt.host
- [NoCode Path_Hackathon_Handbook.md](../NoCode%20Path_Hackathon_Handbook.md) - source of truth
