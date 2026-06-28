# Bolt.new Prompt - TaskShift Screen 1 (Intake)

Paste this entire file into bolt.new chat.

---

## What you are building

TaskShift Screen 1: Intake form. A React + Tailwind component that collects user info and POSTs to an n8n webhook, then navigates to Screen 2 with the response.

## Requirements

**Route:** `/`

**Title:** TaskShift - See where AI meets your week

**Subtitle:** This is not a doom score. It shows where AI is already touching your real week, and which tasks you can climb toward to become more AI-native.

**Form fields (all required):**

| Field | Type | Placeholder | Help text |
|---|---|---|---|
| Name | text | Your name | |
| Designation | text | e.g. Senior Transport Planner | Your current job title |
| Email | email | you@example.com | We never store your raw email. It is hashed before saving. |
| Role description | textarea | Describe what you actually do day to day. Mention tools, systems, types of projects, who you work with. | The richer your description, the better the role match. |

**Submit button:** "See my tasks"

## API call - on form submit

POST to `https://n8n.thepawpeople.eu/webhook/intake`

Send this JSON body:
```json
{
  "name": "<name>",
  "designation": "<designation>",
  "email": "<email>",
  "role_description": "<role_description>"
}
```

## Expected response shape (200 OK):
```json
{
  "email_hash": "2fa723b50b9659fd8431bb8c7c515b8cb9188fd193019d4a077a79fcb92f2cf1",
  "onet_code": "19-3099.03",
  "onet_title": "Urban and Regional Planners",
  "confidence": 0.86,
  "reason": "A transportation planner in Dublin transport planning aligns closely with Urban and Regional Planners...",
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

## Implementation

```jsx
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';

export default function Intake() {
  const navigate = useNavigate();
  const [formData, setFormData] = useState({ name: '', designation: '', email: '', role_description: '' });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    setError(null);
    try {
      const response = await fetch('https://n8n.thepawpeople.eu/webhook/intake', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(formData)
      });
      if (!response.ok) throw new Error('Request failed');
      const data = await response.json();
      // Pass the full response + the original designation to Screen 2
      navigate('/tasks', { state: { ...data, designation: formData.designation } });
    } catch (err) {
      setError('Something went wrong on our end. Try again.');
    } finally {
      setLoading(false);
    }
  };

  // ... form JSX with the 4 fields, submit button, loading state, error display
}
```

## State passing to Screen 2

Navigate to `/tasks` with state: `{ email_hash, onet_code, onet_title, confidence, reason, tasks, designation }`

## Design notes

- Calm, professional, not playful. Muted color palette (slate/stone base, teal or indigo accent).
- Loading state: "Matching your role and pulling your tasks..." with spinner (5-15 seconds expected).
- Error: show inline above the form, keep form values filled, offer retry button.
- Mobile-responsive. No login. No auth. Straight into the form.
