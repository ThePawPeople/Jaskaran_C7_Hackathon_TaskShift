# BUILD - n8n Workflow (TaskShift)

> Node-by-node build guide for the n8n orchestration layer.
> Model provider: OpenAI (gpt-4o-mini). DB: Supabase node. Brain: HTTP Request (raw wire).
> Two separate workflows because there is a human-in-the-loop pause between intake and scoring.

## CRITICAL - c_i mapping (fix before Supabase import)

`PLAN.md` says `E0=0, E1=1, E2=0.5`. That is wrong and inverts every score.
Use: **`E0=0, E1=0.5, E2=1.0`** (matches CONTEXT.md and the TSV alpha/beta/gamma structure).
c_i = how much AI can already do the task. E2 = high exposure = 1.0.

## Reorder vs PLAN.md

PLAN lists save-score (3.10) before roadmap (3.11). The `scores` table has `ai_native_role` and `roadmap_text` columns, so you must generate the roadmap BEFORE the insert. Guide below does: calc scores -> roadmap -> insert score.

## Credentials to set up first

1. **OpenAI API** credential (used by HTTP Request nodes). Key in server-side credentials, never in a prompt or client field.
2. **Supabase API** credential: Project URL + `service_role` key (not the anon key, so RLS is bypassed; the plan explicitly defers login/RLS for MVP).

Two workflows: **A. Intake** and **B. Score**.

---

## Workflow A - TaskShift Intake - STATUS: WORKING

Trigger: Lovable intake form submits name, designation, email, role description.
Output: Lovable receives the task bundle for the matched role (role match + 22 tasks).

### A1. Webhook
- Method: POST
- Path: `taskshift-intake`
- Respond: **Using 'Respond to Webhook' Node** (so we can return the bundle at the end)
- Expected body: `{ name, designation, email, role_description }`

### A2. Code - Hash email
- Mode: JavaScript
- Connects from: A1
- Note: n8n Form trigger field names are capitalised (Name, Designation, Email, 'Role Decription'). 'Role Decription' has a typo in the form label. Update the form label to 'Role Description' and this key to match when convenient.
- Code:
```js
// Load Node's built-in crypto module for hashing
const crypto = require('crypto');

// n8n Form trigger outputs these fields: Name, Designation, Email,
// 'Role Decription' (note the typo in the form label), submittedAt, formMode.
const data = $input.first().json;

// Pull the raw email from the intake form (kept in working memory only, never written to logs/URLs)
const email = data.Email;

// SHA-256 hash the email. Same input always produces the same 64-char hex string.
// This is the protected identifier we store instead of the plain email.
const email_hash = crypto.createHash('sha256').update(email).digest('hex');

// Pass everything forward to the next node:
// - email_hash goes to Supabase (Node 3, currently empty)
// - role_description goes to the OpenAI role match (Node 4)
// - email stays here only, never persisted
return { json: {
  name: data.Name,
  designation: data.Designation,
  email: email,
  email_hash: email_hash,
  role_description: data['Role Decription']
}};
```

### A3. Supabase - Insert user
- Resource: Row, Operation: Create, Table: `users`
- Connects from: A2
- Columns to send: `name` = {{ $json.name }}, `designation` = {{ $json.designation }}, `role_description_typed` = {{ $json.role_description }}, `email_hash` = {{ $json.email_hash }}, `created_at` = {{ $now }}

### A4. HTTP Request - OpenAI role match
- Method: POST
- URL: `https://api.openai.com/v1/chat/completions`
- Auth: OpenAI API credential
- Body (JSON):
```json
{
  "model": "gpt-4o-mini",
  "temperature": 0.2,
  "response_format": { "type": "json_object" },
  "messages": [
    { "role": "system", "content": "You match a user's job to an O*NET occupation. Return JSON only. Schema: {\"onet_code\": string, \"onet_title\": string, \"confidence\": number, \"reason\": string}. For this MVP, if the user is a transport planner or works in transport, planning, urban mobility, or infrastructure, return onet_code \"19-3099.01\" and onet_title \"Transportation Planners\". confidence is 0 to 1." },
    { "role": "user", "content": "Designation: {{ $json.designation }}\nRole description: {{ $json.role_description }}" }
  ]
}
```
- Connects from: A3

### A5. Code - Parse role match
- Connects from: A4
- Code:
```js
const content = $json.choices[0].message.content;
const parsed = JSON.parse(content);
return { json: { onet_code: parsed.onet_code, onet_title: parsed.onet_title, confidence: parsed.confidence, reason: parsed.reason } };
```

### A6. Supabase - Get tasks
- Resource: Row, Operation: Get, Table: `tasks`
- Connects from: A5
- Filter: `onet_code` equals {{ $json.onet_code }}
- Returns one item per task row (22 for 19-3099.01)

### A7. Set (Edit Fields) - Assemble task bundle
- Connects from: A6
- Fields to set:
  - `onet_code` = {{ $('A5').first().json.onet_code }}
  - `onet_title` = {{ $('A5').first().json.onet_title }}
  - `tasks` = {{ $json }} (the array of task items from A6, each already has onet_task_id, description, task_type, t_i, c_i, c_i_source, flagged)
- Note: if A6 returns multiple items, enable "Keep Only Set" and use an expression that maps the items to the fields Lovable needs: `{{ $('A6').all().map(i => ({ onet_task_id: i.json.onet_task_id, description: i.json.description, task_type: i.json.task_type, t_i: i.json.t_i, c_i: i.json.c_i, c_i_source: i.json.c_i_source, flagged: i.json.flagged })) }}`

### A8. Respond to Webhook
- Connects from: A7
- Response body: the assembled bundle `{ onet_code, onet_title, tasks: [...] }`

**Lovable then renders the task-weighting screen. User edits `user_weight` and enters `m_i` per task, then POSTs to Workflow B.**

---

## Workflow B - TaskShift Score

Trigger: Lovable submits adjusted weights and adoption.
Output: Lovable receives scores, AI-native role, roadmap, flags.

### B1. Webhook
- Method: POST
- Path: `taskshift-score`
- Respond: Using 'Respond to Webhook' Node
- Expected body:
```json
{
  "email_hash": "...",
  "onet_code": "19-3099.01",
  "onet_title": "Transportation Planners",
  "designation": "...",
  "tasks": [
    { "onet_task_id": "16952", "description": "...", "c_i": 0.5, "c_i_source": "eloundou", "flagged": false, "user_weight": 0.1, "m_i": 0.5 }
  ]
}
```
Note: Lovable echoes back `c_i`, `c_i_source`, `flagged` from the bundle it received, plus the user-entered `user_weight` and `m_i`. This avoids a second Supabase read.

### B2. HTTP Request - OpenAI h_i / d_i
- Method: POST, URL: `https://api.openai.com/v1/chat/completions`, Auth: OpenAI API
- Connects from: B1
- Body (JSON). The user content injects the task list (onet_task_id + description only):
```json
{
  "model": "gpt-4o-mini",
  "temperature": 0.2,
  "response_format": { "type": "json_object" },
  "messages": [
    { "role": "system", "content": "You assign two scores per task. h_i = human necessity: how much trust, safety, legality, or client accountability keep a human in the loop (0 to 1). d_i = demand elasticity: whether cheaper AI output expands demand for this task rather than replacing it (0 to 1). Return JSON only: {\"tasks\": [{\"onet_task_id\": string, \"h_i\": number, \"d_i\": number, \"reason\": string}]}. Use the exact onet_task_id values provided." },
    { "role": "user", "content": "Tasks:\n{{ JSON.stringify($json.body.tasks.map(t => ({ onet_task_id: t.onet_task_id, description: t.description }))) }}" }
  ]
}
```

### B3. Code - Merge + calculate scores (deterministic)
- Connects from: B2
- This is the deterministic core. The model never computes the formula.
- Code:
```js
const tasks = $('B1').first().json.body.tasks;
const modelResp = JSON.parse($json.choices[0].message.content);
const modelArr = modelResp.tasks || modelResp;
const byId = {};
for (const m of modelArr) byId[String(m.onet_task_id)] = m;

let rows = tasks.map(t => {
  const mid = byId[String(t.onet_task_id)] || {};
  const h_i = mid.h_i === undefined ? 0.5 : Number(mid.h_i);
  const d_i = mid.d_i === undefined ? 0.5 : Number(mid.d_i);
  const incomplete = mid.h_i === undefined || mid.d_i === undefined;
  return {
    onet_task_id: t.onet_task_id,
    description: t.description,
    c_i: Number(t.c_i) || 0,
    m_i: Number(t.m_i) || 0,
    user_weight: Number(t.user_weight) || 0,
    h_i, d_i, incomplete,
    c_i_source: t.c_i_source, flagged: t.flagged
  };
});

// Normalise user_weight to sum to 1. Blank -> even split.
const totalW = rows.reduce((s, r) => s + r.user_weight, 0);
rows = rows.map(r => {
  const uw = totalW > 0 ? r.user_weight / totalW : 1 / rows.length;
  return { ...r, user_weight_norm: uw };
});

let realised_exposure = 0;
let displacement_risk = 0;
for (const r of rows) {
  realised_exposure += r.user_weight_norm * r.c_i * r.m_i;
  displacement_risk += r.user_weight_norm * r.c_i * r.m_i * r.h_i * r.d_i;
}

// Climb-toward: high human necessity (h_i), low current AI use (c_i * m_i).
const climb_toward = [...rows]
  .sort((a, b) => (b.h_i - a.h_i) || ((a.c_i * a.m_i) - (b.c_i * b.m_i)))
  .slice(0, 3)
  .map(r => ({ onet_task_id: r.onet_task_id, description: r.description, h_i: r.h_i, current_exposure: r.c_i * r.m_i }));

const any_incomplete = rows.some(r => r.incomplete);
const flagged_tasks = rows.filter(r => r.c_i_source === 'model_flagged' || r.flagged).map(r => r.onet_task_id);

return [{ json: {
  email_hash: $('B1').first().json.body.email_hash,
  onet_code: $('B1').first().json.body.onet_code,
  onet_title: $('B1').first().json.body.onet_title,
  designation: $('B1').first().json.body.designation,
  realised_exposure,
  displacement_risk,
  scored_tasks: rows,
  climb_toward,
  any_incomplete,
  flagged_tasks
}}];
```

### B4. HTTP Request - OpenAI roadmap
- Method: POST, URL: `https://api.openai.com/v1/chat/completions`, Auth: OpenAI API
- Connects from: B3
- Body (JSON):
```json
{
  "model": "gpt-4o-mini",
  "temperature": 0.4,
  "response_format": { "type": "json_object" },
  "messages": [
    { "role": "system", "content": "You write a climb-toward roadmap. Never doom framing. Return JSON only: {\"ai_native_role\": string, \"roadmap_text\": string}. ai_native_role is an AI-native reframing of the user's role. roadmap_text must contain: three climb-toward tasks, and one concrete action to take this week. Open the roadmap_text with this line: 'This is not a doom score. It shows where AI is already touching your real week, and which tasks you can climb toward to become more AI-native.'" },
    { "role": "user", "content": "Role: {{ $json.designation }} ({{ $json.onet_title }})\nRealised exposure: {{ $json.realised_exposure }}\nDisplacement risk: {{ $json.displacement_risk }}\nTop climb-toward tasks: {{ JSON.stringify($json.climb_toward) }}" }
  ]
}
```

### B5. Code - Parse roadmap
- Connects from: B4
- Code:
```js
const parsed = JSON.parse($json.choices[0].message.content);
return { json: {
  ...$('B3').first().json,
  ai_native_role: parsed.ai_native_role,
  roadmap_text: parsed.roadmap_text
}};
```

### B6. Supabase - Insert score
- Resource: Row, Operation: Create, Table: `scores`
- Connects from: B5
- Columns: `user_email_hash` = {{ $json.email_hash }}, `onet_code` = {{ $json.onet_code }}, `realised_exposure` = {{ $json.realised_exposure }}, `displacement_risk` = {{ $json.displacement_risk }}, `ai_native_role` = {{ $json.ai_native_role }}, `roadmap_text` = {{ $json.roadmap_text }}, `created_at` = {{ $now }}

### B7. Respond to Webhook
- Connects from: B6
- Response body:
```json
{
  "realised_exposure": "{{ $json.realised_exposure }}",
  "displacement_risk": "{{ $json.displacement_risk }}",
  "ai_native_role": "{{ $json.ai_native_role }}",
  "roadmap_text": "{{ $json.roadmap_text }}",
  "climb_toward": "{{ $json.climb_toward }}",
  "flagged_tasks": "{{ $json.flagged_tasks }}",
  "any_incomplete": "{{ $json.any_incomplete }}"
}
```

Email node is skipped per cut-scope ladder; roadmap shows on the Lovable results page.

---

## Verification (one full run)

1. POST intake to `taskshift-intake` with a transport planner role -> response contains `onet_code 19-3099.01` and 22 task rows.
2. POST score to `taskshift-score` with adjusted weights and m_i -> response contains non-empty `realised_exposure`, `displacement_risk`, `ai_native_role`, `roadmap_text`.
3. Supabase: one `users` row, one `scores` row.

## What breaks if you delete each system

- Webhook: Lovable cannot reach the workflow.
- OpenAI nodes: role match, h_i/d_i, roadmap must be hardcoded or mocked (cut-scope ladder).
- Code (B3): the deterministic score formula disappears; nothing computes realised_exposure / displacement_risk.
- Supabase: tool cannot remember users, tasks, or scores.
- Secrets: OpenAI key and Supabase service_role live in n8n credentials, never in prompts or Lovable client fields.
