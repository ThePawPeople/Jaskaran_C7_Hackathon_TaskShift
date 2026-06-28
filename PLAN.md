# PLAN - Track B TaskShift Build

> Goal: build the minimum working TaskShift tool before the hackathon deadline.
> Deadline: 7:30 PM Tallinn / 10:00 PM IST, Sun 28 Jun 2026.
> Operating principle: ship the behavioural proof, not a perfect platform.

## Read This First

This plan is written for an implementation agent. Do not re-litigate the product direction unless a build blocker proves the plan impossible.

Track B (TaskShift) was already chosen over Tracks A and C. Moves 1-4 are complete. The build now exists to support Move 5: two real users, at least one cold, with behavioural evidence.

## Build Strategy

Build the thinnest working version:

1. Supabase stores `users`, `roles`, `tasks`, and `scores`.
2. Eloundou 2024 `full_labelset.tsv` is the task database. No O*NET API. No Firecrawl. No scraping.
3. Lovable gives the user three screens: intake, task re-weighting, result.
4. n8n handles orchestration: role match, task fetch, model judgement, score calculation, save result.
5. Groq/OpenAI handles only probabilistic steps: role matching, `h_i`, `d_i`, and roadmap generation.
6. If any integration stalls, cut scope using the cut-scope ladder below.

## Open These Tabs

| Tab | Purpose |
|---|---|
| Supabase project | Create tables, import task data, inspect rows |
| Lovable project | Build UI screens |
| n8n | Build orchestration workflow |
| Groq/OpenAI console | Confirm API key and model call |
| Track B folder | Reference Move 1-4 files and source TSVs |
| Discord / WhatsApp | Recruit cold user and coordinate testing |
| Hackathon submission page | Keep final format visible |

## Non-Negotiable Decisions

| Topic | Decision |
|---|---|
| Track | Track B: TaskShift |
| Task source | Eloundou 2024 TSV is the task database |
| O*NET API | Do not use |
| Firecrawl | Do not use |
| Task storage | Rows, not JSON blobs |
| `c_i` source | Eloundou `human_labels` |
| `t_i` source | Even split `1/N`, because Eloundou has no task importance weights |
| `user_weight` | User-entered real-week weight, load-bearing link |
| `m_i` source | User input, human in the loop |
| `h_i` and `d_i` source | Model judgement |
| Score formula | Deterministic code, not model-generated |
| Email | Hash or protect, do not expose in URL/logs |
| Login/RLS | Not required for Track B MVP; defend no-login choice |

## Source Files

| File | Use |
|---|---|
| `Move 1 - Nikhita session.md` | Warm-user evidence and climb-toward tasks |
| `Move 2 - Derive the need.md` | Needs, tools, Eloundou-as-database decision |
| `Move 3 - Honesty boundary.md` | Lookup vs judgement boundary and degrade rule |
| `Move 4 - Schema and email protection.md` | Data model and email protection |
| `transport_planner_19-3099.01.tsv` | 22 transport planner task rows for MVP seed |
| `sample_100_rows.tsv` | Eloundou sample for column names |
| `../NoCode Path_Hackathon_Handbook.md` | Submission source of truth |

## System Architecture

| Layer | System | What It Does |
|---|---|---|
| Input | Lovable intake form | Collects name, designation, email, role description |
| Process | n8n | Orchestrates role match, task pull, model calls, score calculation |
| Memory | Supabase | Stores users, roles, tasks, scores |
| Brain | Groq/OpenAI | Matches role, assigns `h_i`/`d_i`, writes roadmap |
| Output | Lovable results page + optional email | Shows score, AI-native role, roadmap |

If you delete Lovable, users cannot interact with the tool. If you delete n8n, the workflow has no orchestrator. If you delete Supabase, the tool cannot remember users, tasks, or scores. If you delete Groq/OpenAI, role matching, `h_i`, `d_i`, and roadmap generation must be hardcoded. Secrets live in server-side credentials, not prompts or client-side fields.

## Data Model

### `users`

| Field | Type | Notes |
|---|---|---|
| `id` | uuid | primary key |
| `name` | text | user name |
| `designation` | text | job title |
| `role_description_typed` | text | messy user input |
| `email_hash` | text | protected email |
| `created_at` | timestamp | submission time |

### `roles`

| Field | Type | Notes |
|---|---|---|
| `id` | uuid | primary key |
| `onet_code` | text | e.g. `19-3099.01` |
| `onet_title` | text | e.g. `Transportation Planners` |

### `tasks`

| Field | Type | Notes |
|---|---|---|
| `id` | uuid | primary key |
| `onet_code` | text | links to `roles.onet_code` |
| `onet_task_id` | text | from Eloundou `Task ID` |
| `description` | text | from Eloundou `Task` |
| `task_type` | text | Core / Supplemental |
| `t_i` | numeric | even split `1/N` |
| `user_weight` | numeric | load-bearing link, user-entered real-week weight |
| `c_i` | numeric | Eloundou `human_labels`: E0=0, E1=0.5, E2=1.0 |
| `c_i_source` | text | `eloundou` or `model_flagged` |
| `m_i` | numeric | user enters 0 / 0.5 / 1 |
| `h_i` | numeric | model judgement |
| `d_i` | numeric | model judgement |
| `flagged` | boolean | true if `c_i` is model-assigned |

### `scores`

| Field | Type | Notes |
|---|---|---|
| `id` | uuid | primary key |
| `user_email_hash` | text | links to user without storing plain email |
| `onet_code` | text | links to role |
| `realised_exposure` | numeric | `sum(user_weight * c_i * m_i)` |
| `displacement_risk` | numeric | `sum(user_weight * c_i * m_i * h_i * d_i)` |
| `ai_native_role` | text | generated reframing |
| `roadmap_text` | text | generated climb-toward roadmap |
| `created_at` | timestamp | score time |

## Build Task 1 - Supabase

| Step | Task | Done When |
|---|---|---|
| 1.1 | Create or open Supabase project | Dashboard open |
| 1.2 | Create `users` table | Columns match data model |
| 1.3 | Create `roles` table | `onet_code`, `onet_title` exist |
| 1.4 | Create `tasks` table | One row per task, no JSON blobs |
| 1.5 | Create `scores` table | Score fields exist |
| 1.6 | Insert role `19-3099.01 Transportation Planners` | Role visible |
| 1.7 | Import 22 transport planner tasks first | Query returns 22 rows |
| 1.8 | Convert `human_labels` to `c_i` | E0=0, E1=0.5, E2=1.0 |
| 1.9 | Set `c_i_source = eloundou` | All seeded rows have source |
| 1.10 | Set `t_i = 1/N` | For 22 transport planner rows, each starts at `1/22` |

### Supabase Verification

Run or visually verify:

```sql
select count(*) from tasks where onet_code = '19-3099.01';
```

Expected result for MVP seed: `22`.

## Build Task 2 - Lovable UI

| Step | Screen | Requirements |
|---|---|---|
| 2.1 | Intake | name, designation, email, role description |
| 2.2 | Task weighting | show task rows, user edits `user_weight`, user enters `m_i` |
| 2.3 | Results | realised exposure, displacement risk, AI-native role, roadmap |
| 2.4 | Flags | show if any `c_i` is model-assigned |
| 2.5 | Copy | use climb-toward framing, not doom framing |

### Lovable UI Copy

Use this framing:

```text
This is not a doom score. It shows where AI is already touching your real week, and which tasks you can climb toward to become more AI-native.
```

## Build Task 3 - n8n Workflow - DONE + VERIFIED

Two workflows built and tested end-to-end. Model: OpenAI gpt-4o-mini (not Groq). See `BUILD - n8n workflow.md` for node-by-node config and `context.md` "n8n Handoff" for status.

| Step | Node | Purpose | Status |
|---|---|---|---|
| 3.1 | Webhook | Receive Lovable intake | DONE |
| 3.2 | Hash email | Protect captured email | DONE (SHA-256, crypto env var) |
| 3.3 | Supabase insert | Save user | DONE (Continue on Fail ON) |
| 3.4 | Model call | Match role description to `onet_code` | DONE (loosened, any O*NET role) |
| 3.5 | Supabase query | Pull tasks by `onet_code` prefix | DONE (HTTP Request, LIKE filter) |
| 3.6 | Return response | Send task bundle to Lovable | DONE (Respond to Webhook) |
| 3.7 | Webhook 2 | Receive adjusted `user_weight` and `m_i` | DONE |
| 3.8 | Model call | Assign `h_i` and `d_i` per task | DONE |
| 3.9 | Code node | Calculate scores deterministically | DONE (ScoreCalc) |
| 3.10 | Supabase insert | Save score | DONE |
| 3.11 | Model call | Generate AI-native role and roadmap | DONE |
| 3.12 | Results response | Send/show roadmap | DONE (email skipped, results on Screen 3) |

### n8n Verification - PASSED

One complete test run produces:

1. One `users` row - VERIFIED via Supabase REST API query.
2. 22 task rows returned for `19-3099.01` - VERIFIED (prefix query returns 22, c_i sorted desc).
3. One `scores` row - VERIFIED (id returned in Workflow B response).
4. Non-empty `realised_exposure`, `displacement_risk`, `ai_native_role`, and `roadmap_text` - VERIFIED via curl: realised_exposure=0.31, displacement_risk=0.077, full roadmap_text with 3 climb-toward tasks + weekly action.

## Build Task 4 - Model Prompts

### Role Match Prompt

Input: user designation and role description.

Return JSON only:

```json
{
  "onet_code": "19-3099.01",
  "onet_title": "Transportation Planners",
  "confidence": 0.0,
  "reason": "short reason"
}
```

For the MVP, default to `19-3099.01` if the user is a transport planner or transport/planning/urban mobility role.

### `h_i` and `d_i` Prompt

Input: task list with descriptions.

Return JSON only:

```json
[
  {
    "onet_task_id": "16952",
    "h_i": 0.7,
    "d_i": 0.6,
    "reason": "short reason"
  }
]
```

Definition:

| Variable | Meaning |
|---|---|
| `h_i` | Human necessity: how much trust, safety, legality, client accountability keep a human in the loop |
| `d_i` | Demand elasticity: whether cheaper AI output expands demand for this task |

### Roadmap Prompt

Input: scored task list, top climb-toward tasks, user role.

Output:

1. AI-native version of the role.
2. Three climb-toward tasks.
3. One action this week.
4. Non-doom framing.

## Build Task 5 - Score Logic

| Formula | Meaning |
|---|---|
| `realised_exposure = sum(user_weight * c_i * m_i)` | What AI is already doing in the user's real week |
| `displacement_risk = sum(user_weight * c_i * m_i * h_i * d_i)` | Risk after human necessity and demand elasticity |

Rules:

1. Normalise `user_weight` to sum to 1.
2. If `user_weight` is blank, use even split.
3. If `h_i` or `d_i` is missing, default to 0.5 and flag incomplete.
4. Do not let the model compute the formula. n8n or deterministic code computes it.
5. Show flags when `c_i_source = model_flagged`.

## Build Task 6 - Move 5 Evidence

| Person | Required Evidence |
|---|---|
| Nikhita | Already closed: Malta project tasks named |
| Cold user | Must run tool and name one task they will climb toward |

Cold user script:

```text
Can you run this tool for your role? I only need one behavioural signal: after seeing the result, name one task you will climb toward this week, or tell me the output was useless.
```

## Cut-Scope Ladder

| If Time Breaks | Cut This |
|---|---|
| Full Eloundou import too slow | Use only 22 transport planner rows |
| n8n too slow | Calculate score inside Lovable or manually for demo |
| Email too slow | Show roadmap on results page and write email protection as intended design |
| Role matching too slow | Hardcode `19-3099.01` for MVP |
| `h_i`/`d_i` too slow | Use fixed defaults and state probabilistic layer is mocked |
| Cold user unavailable | Ask cohort Discord again, use fastest available professional |

## Definition Of Done

| Area | Done When |
|---|---|
| Move 1 | Nikhita behavioural verdict recorded |
| Move 2 | Eloundou TSV explicitly named as task database |
| Move 3 | Honesty boundary photo pasted manually |
| Move 4 | Schema photo pasted manually |
| Build | User can enter role, see tasks, adjust weights, get result |
| Move 5 | Cold user gives behavioural evidence |
| Submission | All five moves filled in with links/photos/results |

## Immediate Next Step

Start with Supabase. Do not open Lovable until tables exist and 22 transport planner tasks can be queried by:

```sql
select * from tasks where onet_code = '19-3099.01';
```

Expected result: 22 task rows.
