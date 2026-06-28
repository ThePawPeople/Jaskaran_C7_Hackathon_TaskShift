# Bolt.new Prompt - TaskShift Screen 2 (Task Weighting)

Paste this entire file into bolt.new chat.

---

## What you are building

TaskShift Screen 2: Task Weighting. A React + Tailwind component that receives task data from Screen 1, lets the user edit weights and AI adoption per task, then POSTs to an n8n webhook and navigates to Screen 3.

## Data received from Screen 1 (via navigation state):

```json
{
  "email_hash": "2fa723b50b9659fd8431bb8c7c515b8cb9188fd193019d4a077a79fcb92f2cf1",
  "onet_code": "19-3099.03",
  "onet_title": "Urban and Regional Planners",
  "confidence": 0.86,
  "reason": "...",
  "designation": "transportation planner",
  "tasks": [
    {
      "onet_task_id": "16939",
      "description": "Define or update information such as urban boundaries or classification of roadways.",
      "task_type": "Supplemental",
      "t_i": 0.045454545454545456,
      "c_i": 1,
      "c_i_source": "eloundou",
      "flagged": false,
      "onet_code": "19-3099.01"
    }
  ]
}
```

## Screen layout

**Header:**
- Matched role: **<onet_title>** (<onet_code>)
- Match confidence: <confidence> (show as percentage)
- Match reason: <reason> (small text)
- If confidence < 0.5, show a yellow note: "Low confidence match. You can still proceed - results are indicative."

**Instructions block:**
> Enter how much of your real week you spend on each task (user_weight). Then mark how much AI is already doing each one for you (m_i). This is what makes the score personal.

**Task table - one row per task:**

| Column | Source | Editable? | Notes |
|---|---|---|---|
| Task | `description` | No | Wrap long text |
| Type | `task_type` | No | Badge: Core (blue), Supplemental (grey) |
| AI exposure | `c_i` | No | Show as: 1=High, 0.5=Medium, 0=None |
| Week share (user_weight) | default to `t_i` | Yes, number input | 0 to 1, step 0.05. Helper: "% of your real week" |
| AI adoption (m_i) | default to 0 | Yes, dropdown | 0 = No AI, 0.5 = Some AI, 1 = Fully AI |
| Flag | `flagged` or `c_i_source` | No | If flagged=true or c_i_source="model_flagged", show orange warning icon with tooltip: "AI exposure inferred by model, not from published data" |

**Below the table:**
- Show live sum of user_weight values. If sum not between 0.9 and 1.1, warn: "Week shares should sum to roughly 1. Current sum: X.XX"

**Submit button:** "Calculate my score"

## API call - on button click

POST to `https://n8n.thepawpeople.eu/webhook/score`

Send this JSON body:
```json
{
  "email_hash": "<from Screen 1 state>",
  "onet_code": "<from Screen 1 state>",
  "onet_title": "<from Screen 1 state>",
  "designation": "<from Screen 1 state>",
  "tasks": [
    {
      "onet_task_id": "<task.onet_task_id>",
      "description": "<task.description>",
      "c_i": <task.c_i as number>,
      "c_i_source": "<task.c_i_source>",
      "flagged": <task.flagged>,
      "user_weight": <user-entered value as number, default t_i>,
      "m_i": <user-entered value as number, default 0>
    }
  ]
}
```

## Expected response shape (200 OK):
```json
{
  "id": "uuid-string",
  "user_email_hash": "string",
  "onet_code": "19-3099.01",
  "realised_exposure": 0.31,
  "displacement_risk": 0.077,
  "ai_native_role": "AI-augmented transportation systems strategist and public-facing planning translator",
  "roadmap_text": "This is not a doom score. It shows where AI is already touching your real week...\n\n1) Climb toward...\n2) Climb toward...\n3) Climb toward...\n\nConcrete action to take this week: ...",
  "created_at": "2026-06-28T15:01:07.519798+00:00"
}
```

## Implementation

```jsx
import { useState } from 'react';
import { useNavigate, useLocation } from 'react-router-dom';

export default function TaskWeighting() {
  const navigate = useNavigate();
  const location = useLocation();
  const data = location.state;
  
  // Initialize task weights with t_i defaults, m_i defaults to 0
  const [taskEdits, setTaskEdits] = useState(
    data.tasks.map(t => ({ ...t, user_weight: t.t_i, m_i: 0 }))
  );
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  const handleSubmit = async () => {
    setLoading(true);
    setError(null);
    try {
      const body = {
        email_hash: data.email_hash,
        onet_code: data.onet_code,
        onet_title: data.onet_title,
        designation: data.designation,
        tasks: taskEdits.map(t => ({
          onet_task_id: t.onet_task_id,
          description: t.description,
          c_i: Number(t.c_i),
          c_i_source: t.c_i_source,
          flagged: t.flagged,
          user_weight: Number(t.user_weight) || 0,
          m_i: Number(t.m_i) || 0
        }))
      };
      const response = await fetch('https://n8n.thepawpeople.eu/webhook/score', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body)
      });
      if (!response.ok) throw new Error('Request failed');
      const result = await response.json();
      navigate('/results', { state: result });
    } catch (err) {
      setError('Calculation failed. Your weights were not saved. Try again.');
    } finally {
      setLoading(false);
    }
  };

  // ... table JSX with editable user_weight and m_i fields, submit button, loading, error
}
```

## Critical implementation notes

- `user_weight` and `m_i` MUST be sent as **numbers**, not strings. Use `Number()` or `parseFloat()`.
- The `c_i` value MUST be passed through from the task data as-is (do not modify it).
- The `description` field MUST be passed through (the score webhook needs it for the roadmap).
- Keep table values intact on error (don't reset the form).

## State passing to Screen 3

Navigate to `/results` with the full response from the webhook.

## Design notes

- Same palette as Screen 1: slate/stone base, teal or indigo accent.
- Table should be scannable. Scrollable if long.
- Loading state: "Calculating your scores and building your climb-toward roadmap..." (10-30 seconds expected).
- Error: inline, with retry button, keep table values.
- Mobile-responsive - table can become cards on small screens.
