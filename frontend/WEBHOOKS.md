# Webhook Contracts - n8n <-> Lovable

> These are the two HTTP contracts between Lovable and n8n. Lovable sends, n8n receives and responds. Build n8n workflows to match these exactly. If either side changes a field, update this file and the other side.

## Webhook 1 - Intake

**Lovable -> n8n**

| | |
|---|---|
| Method | POST |
| URL | `VITE_WEBHOOK_1_URL` (n8n webhook production URL) |
| Content-Type | application/json |

**Request body (Lovable sends):**

```json
{
  "name": "Nikhita Rodeja",
  "designation": "Senior Transport Planner",
  "email": "nikhita@example.com",
  "role_description": "I plan transport systems for urban areas, run traffic models, write policy recommendations, present at public hearings..."
}
```

**n8n does (PLAN steps 3.2-3.5):**
1. Hash email (SHA-256) -> `email_hash`. Never store raw email.
2. Insert into `users` table: name, designation, role_description_typed, email_hash. Return the `user_id`.
3. Model call (Groq): match role_description to onet_code. Use Role Match Prompt from PLAN.md Build Task 4. Default to `19-3099.01` if transport/planning/urban mobility role.
4. Query `tasks` table: `select * from tasks where onet_code = '<matched_code>'`. Returns 22 rows for 19-3099.01.

**Response body (n8n returns, 200 OK):**

```json
{
  "user_id": "uuid-from-users-table",
  "onet_code": "19-3099.01",
  "onet_title": "Transportation Planners",
  "confidence": 0.85,
  "match_reason": "Description matches transportation planning tasks.",
  "tasks": [
    {
      "onet_task_id": "16952",
      "description": "Recommend transportation system improvements or projects...",
      "task_type": "Core",
      "t_i": 0.04545454545454545455,
      "c_i": 0.5,
      "c_i_source": "eloundou",
      "flagged": false
    }
  ]
}
```

**Error response (n8n returns, 500):**

```json
{
  "error": "human-readable message"
}
```

---

## Webhook 2 - Task Weighting and Score

**Lovable -> n8n**

| | |
|---|---|
| Method | POST |
| URL | `VITE_WEBHOOK_2_URL` (n8n webhook 2 production URL) |
| Content-Type | application/json |

**Request body (Lovable sends):**

```json
{
  "user_id": "uuid-from-webhook-1-response",
  "email": "nikhita@example.com",
  "onet_code": "19-3099.01",
  "tasks": [
    {
      "onet_task_id": "16952",
      "user_weight": 0.10,
      "m_i": 0.5
    },
    {
      "onet_task_id": "16953",
      "user_weight": 0.05,
      "m_i": 0
    }
  ]
}
```

**n8n does (PLAN steps 3.8-3.11):**
1. Model call (Groq): for each task, assign `h_i` (human necessity) and `d_i` (demand elasticity). Use h_i/d_i Prompt from PLAN.md Build Task 4.
2. Update `tasks` rows: set `user_weight`, `m_i`, `h_i`, `d_i` for each task by onet_task_id.
3. Code node: calculate scores deterministically.
   - Normalise user_weight to sum to 1 (if blank, use t_i as even split).
   - `realised_exposure = sum(user_weight * c_i * m_i)`
   - `displacement_risk = sum(user_weight * c_i * m_i * h_i * d_i)`
   - If h_i or d_i missing, default to 0.5 and flag.
4. Model call (Groq): generate ai_native_role and roadmap_text. Use Roadmap Prompt from PLAN.md Build Task 4.
5. Insert into `scores` table: user_email_hash (re-hash email), onet_code, realised_exposure, displacement_risk, ai_native_role, roadmap_text.
6. Collect flags: any task where `c_i_source = 'model_flagged'` or `flagged = true`.

**Response body (n8n returns, 200 OK):**

```json
{
  "realised_exposure": 0.234,
  "displacement_risk": 0.089,
  "ai_native_role": "AI-Augmented Transport Strategy Lead",
  "roadmap_text": "Your role is shifting from manual modelling toward AI-assisted scenario planning...\n\nThis week: pick one task to climb toward...",
  "flags": [
    {
      "onet_task_id": "12345",
      "description": "Some task not in Eloundou, inferred by model.",
      "reason": "AI exposure was inferred by the model, not from published Eloundou data."
    }
  ]
}
```

If no flags, return `"flags": []`.

**Error response (n8n returns, 500):**

```json
{
  "error": "human-readable message"
}
```

---

## Sequence diagram

```
Lovable Screen 1 (Intake form)
  |
  | POST webhook 1: name, designation, email, role_description
  v
n8n: hash email -> insert user -> model role match -> query tasks
  |
  | 200 OK: user_id, onet_code, onet_title, confidence, tasks[]
  v
Lovable Screen 2 (Task weighting table)
  |
  | POST webhook 2: user_id, email, onet_code, tasks[{onet_task_id, user_weight, m_i}]
  v
n8n: model h_i/d_i -> update tasks -> compute scores -> model roadmap -> insert score
  |
  | 200 OK: realised_exposure, displacement_risk, ai_native_role, roadmap_text, flags[]
  v
Lovable Screen 3 (Results)
```
