# Bolt.new - TaskShift Full App (One-Shot Prompt)

Paste this entire file into bolt.new chat. It builds all 3 screens as one React app with routing and API calls.

---

## What you are building

TaskShift: a 3-screen React + Tailwind app that shows professionals how much AI is already touching their real work week, and which tasks they can climb toward to become more AI-native.

**Tech stack:** React + react-router-dom + Tailwind CSS. Single-page app with 3 routes.

**Routes:**
- `/` - Screen 1: Intake form
- `/tasks` - Screen 2: Task weighting table
- `/results` - Screen 3: Results display

**No Supabase direct connection.** All data flows through two n8n webhooks (URLs hardcoded below).

**Design:** Calm, professional, not playful. Muted palette (slate/stone base, teal or indigo accent). No doom framing. Mobile-responsive. No login.

---

## App setup

```jsx
// App.jsx
import { BrowserRouter, Routes, Route } from 'react-router-dom';
import Intake from './screens/Intake';
import TaskWeighting from './screens/TaskWeighting';
import Results from './screens/Results';

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/" element={<Intake />} />
        <Route path="/tasks" element={<TaskWeighting />} />
        <Route path="/results" element={<Results />} />
      </Routes>
    </BrowserRouter>
  );
}
```

---

## Screen 1 - Intake (`/`)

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

**On submit - POST to:** `https://n8n.thepawpeople.eu/webhook/intake`

Body:
```json
{ "name": "...", "designation": "...", "email": "...", "role_description": "..." }
```

**Expected response (200 OK):**
```json
{
  "email_hash": "2fa723b50b9659fd8431bb8c7c515b8cb9188fd193019d4a077a79fcb92f2cf1",
  "onet_code": "19-3099.03",
  "onet_title": "Urban and Regional Planners",
  "confidence": 0.86,
  "reason": "A transportation planner in Dublin transport planning aligns closely...",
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

**On success:** navigate to `/tasks` passing `{ ...responseData, designation: formData.designation }` as state.

**Loading state:** "Matching your role and pulling your tasks..." with spinner (5-15 seconds).

**On error:** show inline "Something went wrong on our end. Try again." Keep form values. Retry button.

**Implementation:**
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
      navigate('/tasks', { state: { ...data, designation: formData.designation } });
    } catch (err) {
      setError('Something went wrong on our end. Try again.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-slate-50 flex items-center justify-center p-4">
      <div className="max-w-lg w-full bg-white rounded-xl shadow-sm p-8">
        <h1 className="text-2xl font-bold text-slate-800 mb-2">TaskShift</h1>
        <p className="text-sm text-slate-600 mb-6">This is not a doom score. It shows where AI is already touching your real week, and which tasks you can climb toward to become more AI-native.</p>
        {error && <div className="bg-red-50 text-red-700 p-3 rounded-lg mb-4">{error}</div>}
        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label className="block text-sm font-medium text-slate-700 mb-1">Name</label>
            <input type="text" required value={formData.name} onChange={e => setFormData({...formData, name: e.target.value})} placeholder="Your name" className="w-full border border-slate-300 rounded-lg p-2.5" />
          </div>
          <div>
            <label className="block text-sm font-medium text-slate-700 mb-1">Designation</label>
            <input type="text" required value={formData.designation} onChange={e => setFormData({...formData, designation: e.target.value})} placeholder="e.g. Senior Transport Planner" className="w-full border border-slate-300 rounded-lg p-2.5" />
          </div>
          <div>
            <label className="block text-sm font-medium text-slate-700 mb-1">Email</label>
            <input type="email" required value={formData.email} onChange={e => setFormData({...formData, email: e.target.value})} placeholder="you@example.com" className="w-full border border-slate-300 rounded-lg p-2.5" />
            <p className="text-xs text-slate-500 mt-1">We never store your raw email. It is hashed before saving.</p>
          </div>
          <div>
            <label className="block text-sm font-medium text-slate-700 mb-1">Role description</label>
            <textarea required value={formData.role_description} onChange={e => setFormData({...formData, role_description: e.target.value})} placeholder="Describe what you actually do day to day..." className="w-full border border-slate-300 rounded-lg p-2.5 min-h-[100px]" />
            <p className="text-xs text-slate-500 mt-1">The richer your description, the better the role match.</p>
          </div>
          <button type="submit" disabled={loading} className="w-full bg-teal-600 text-white py-3 rounded-lg font-medium hover:bg-teal-700 disabled:opacity-50">
            {loading ? 'Matching your role and pulling your tasks...' : 'See my tasks'}
          </button>
        </form>
      </div>
    </div>
  );
}
```

---

## Screen 2 - Task Weighting (`/tasks`)

**Receives from Screen 1 (via navigation state):** `{ email_hash, onet_code, onet_title, confidence, reason, tasks, designation }`

**Header:**
- Matched role: **<onet_title>** (<onet_code>)
- Match confidence: <confidence> as percentage
- Match reason: <reason>
- If confidence < 0.5: yellow note "Low confidence match. You can still proceed - results are indicative."

**Instructions:** "Enter how much of your real week you spend on each task (user_weight). Then mark how much AI is already doing each one for you (m_i). This is what makes the score personal."

**Task table - one row per task:**

| Column | Editable | Notes |
|---|---|---|
| Task description | No | Wrap text |
| Type | No | Badge: Core (blue), Supplemental (grey) |
| AI exposure | No | 1=High, 0.5=Medium, 0=None |
| Week share (user_weight) | Yes, number input | Default to t_i, 0 to 1, step 0.05 |
| AI adoption (m_i) | Yes, dropdown | 0=No AI, 0.5=Some AI, 1=Fully AI |
| Flag | No | If flagged=true or c_i_source="model_flagged": orange warning icon "AI exposure inferred by model" |

**Below table:** live sum of user_weight. If not 0.9-1.1: "Week shares should sum to roughly 1. Current sum: X.XX"

**Submit button:** "Calculate my score"

**On submit - POST to:** `https://n8n.thepawpeople.eu/webhook/score`

Body:
```json
{
  "email_hash": "<from state>",
  "onet_code": "<from state>",
  "onet_title": "<from state>",
  "designation": "<from state>",
  "tasks": [
    {
      "onet_task_id": "...",
      "description": "...",
      "c_i": 1,
      "c_i_source": "eloundou",
      "flagged": false,
      "user_weight": 0.1,
      "m_i": 0.5
    }
  ]
}
```

**Expected response (200 OK):**
```json
{
  "id": "uuid",
  "user_email_hash": "...",
  "onet_code": "19-3099.01",
  "realised_exposure": 0.31,
  "displacement_risk": 0.077,
  "ai_native_role": "AI-augmented transportation systems strategist...",
  "roadmap_text": "This is not a doom score...\n\n1) Climb toward...\n2)...\n3)...\n\nConcrete action: ...",
  "created_at": "2026-06-28T15:01:07.519798+00:00"
}
```

**On success:** navigate to `/results` with the response as state.

**Loading:** "Calculating your scores and building your climb-toward roadmap..." (10-30 seconds).

**On error:** inline "Calculation failed. Try again." Keep table values. Retry button.

**Implementation:**
```jsx
import { useState } from 'react';
import { useNavigate, useLocation } from 'react-router-dom';

export default function TaskWeighting() {
  const navigate = useNavigate();
  const location = useLocation();
  const data = location.state;

  if (!data || !data.tasks) {
    return <div className="p-8 text-center">No task data. <button onClick={() => navigate('/')}>Start over</button></div>;
  }

  const [tasks, setTasks] = useState(
    data.tasks.map(t => ({ ...t, user_weight: t.t_i, m_i: 0 }))
  );
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  const sumWeight = tasks.reduce((s, t) => s + (Number(t.user_weight) || 0), 0);

  const handleSubmit = async () => {
    setLoading(true);
    setError(null);
    try {
      const body = {
        email_hash: data.email_hash,
        onet_code: data.onet_code,
        onet_title: data.onet_title,
        designation: data.designation,
        tasks: tasks.map(t => ({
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

  const exposureLabel = (c) => c === 1 ? 'High' : c === 0.5 ? 'Medium' : c === 0 ? 'None' : String(c);

  return (
    <div className="min-h-screen bg-slate-50 p-4">
      <div className="max-w-4xl mx-auto">
        <div className="bg-white rounded-xl shadow-sm p-6 mb-4">
          <h1 className="text-xl font-bold text-slate-800">Matched role: {data.onet_title}</h1>
          <p className="text-sm text-slate-600">Code: {data.onet_code} | Confidence: {(data.confidence * 100).toFixed(0)}%</p>
          <p className="text-xs text-slate-500 mt-1">{data.reason}</p>
          {data.confidence < 0.5 && <div className="bg-amber-50 text-amber-800 p-2 rounded mt-2 text-sm">Low confidence match. You can still proceed - results are indicative.</div>}
        </div>

        <p className="text-sm text-slate-600 mb-3">Enter how much of your real week you spend on each task (user_weight). Then mark how much AI is already doing each one for you (m_i). This is what makes the score personal.</p>

        {error && <div className="bg-red-50 text-red-700 p-3 rounded-lg mb-4">{error}</div>}

        <div className="bg-white rounded-xl shadow-sm overflow-hidden">
          <table className="w-full text-sm">
            <thead className="bg-slate-100 text-slate-700">
              <tr>
                <th className="p-3 text-left">Task</th>
                <th className="p-3 text-left">Type</th>
                <th className="p-3 text-left">AI exposure</th>
                <th className="p-3 text-left">Week share</th>
                <th className="p-3 text-left">AI adoption</th>
              </tr>
            </thead>
            <tbody>
              {tasks.map((t, i) => (
                <tr key={t.onet_task_id} className="border-t border-slate-100">
                  <td className="p-3 max-w-xs">{t.description}</td>
                  <td className="p-3"><span className={`px-2 py-0.5 rounded text-xs ${t.task_type === 'Core' ? 'bg-blue-100 text-blue-700' : 'bg-slate-200 text-slate-600'}`}>{t.task_type || '-'}</span></td>
                  <td className="p-3">{exposureLabel(t.c_i)}</td>
                  <td className="p-3"><input type="number" step="0.05" min="0" max="1" value={t.user_weight} onChange={e => { const next = [...tasks]; next[i].user_weight = e.target.value; setTasks(next); }} className="w-20 border border-slate-300 rounded p-1.5" /></td>
                  <td className="p-3"><select value={t.m_i} onChange={e => { const next = [...tasks]; next[i].m_i = e.target.value; setTasks(next); }} className="border border-slate-300 rounded p-1.5"><option value={0}>No AI</option><option value={0.5}>Some AI</option><option value={1}>Fully AI</option></select></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <div className="mt-3 text-sm text-slate-600">
          Sum of week shares: {sumWeight.toFixed(2)}
          {(sumWeight < 0.9 || sumWeight > 1.1) && <span className="text-amber-600 ml-2">Week shares should sum to roughly 1.</span>}
        </div>

        <button onClick={handleSubmit} disabled={loading} className="mt-4 w-full bg-teal-600 text-white py-3 rounded-lg font-medium hover:bg-teal-700 disabled:opacity-50">
          {loading ? 'Calculating your scores and building your climb-toward roadmap...' : 'Calculate my score'}
        </button>
      </div>
    </div>
  );
}
```

**CRITICAL:** `user_weight` and `m_i` must be sent as numbers (use `Number()`). `c_i` passed through as-is. `description` included in the POST body.

---

## Screen 3 - Results (`/results`)

**Receives from Screen 2 (via navigation state):** the webhook 2 response.

**No API calls - display only.**

**Layout:**

1. **Banner (exact text):** "This is not a doom score. It shows where AI is already touching your real week, and which tasks you can climb toward to become more AI-native."

2. **Two score cards side by side:**
   - Card 1: "Realised Exposure" = `realised_exposure` as % (e.g. "31.1%") + progress bar + label "What AI is already doing in your real week"
   - Card 2: "Displacement Risk" = `displacement_risk` as % (e.g. "7.7%") + progress bar + label "Risk after human necessity and demand elasticity"
   - Progress bar color: green (<0.33), amber (0.33-0.66), red (>0.66). Not scary.

3. **AI-Native Role section:** heading "Your AI-Native Role", `ai_native_role` in large text, subtext "This is the direction your role is moving. The climb, not the cliff."

4. **Roadmap section:** heading "Your Climb-Toward Roadmap", `roadmap_text` with `\n` as line breaks.

5. **Behavioural capture:** text input "Name one task you will climb toward this week" + "Commit" button. On submit: store in localStorage, show "Logged. That's your first climb-toward step."

6. **Footer:** "Start over" button -> `/`. Small text: "Powered by Eloundou et al. (2024) task-level AI exposure data. Scores are indicative, not predictive."

**Implementation:**
```jsx
import { useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';

export default function Results() {
  const location = useLocation();
  const navigate = useNavigate();
  const data = location.state;

  if (!data) {
    return <div className="p-8 text-center">No results. <button onClick={() => navigate('/')}>Start over</button></div>;
  }

  const [climbAnswer, setClimbAnswer] = useState('');
  const [committed, setCommitted] = useState(false);

  const exposurePct = (data.realised_exposure * 100).toFixed(1);
  const riskPct = (data.displacement_risk * 100).toFixed(1);

  const getBarColor = (val) => {
    if (val < 0.33) return 'bg-green-500';
    if (val < 0.66) return 'bg-amber-500';
    return 'bg-red-500';
  };

  const handleCommit = () => {
    localStorage.setItem('climb_toward_task', climbAnswer);
    setCommitted(true);
  };

  return (
    <div className="min-h-screen bg-slate-50 p-4">
      <div className="max-w-2xl mx-auto">
        <div className="bg-teal-50 border border-teal-200 rounded-xl p-4 mb-6">
          <p className="text-teal-900 text-sm">This is not a doom score. It shows where AI is already touching your real week, and which tasks you can climb toward to become more AI-native.</p>
        </div>

        <div className="grid grid-cols-2 gap-4 mb-6">
          <div className="bg-white rounded-xl shadow-sm p-6">
            <h3 className="text-lg font-bold text-slate-800">{exposurePct}%</h3>
            <p className="text-sm text-slate-600">Realised Exposure</p>
            <p className="text-xs text-slate-500 mt-1">What AI is already doing in your real week</p>
            <div className="mt-3 h-2 bg-slate-200 rounded-full"><div className={`h-2 rounded-full ${getBarColor(data.realised_exposure)}`} style={{ width: `${exposurePct}%` }}></div></div>
          </div>
          <div className="bg-white rounded-xl shadow-sm p-6">
            <h3 className="text-lg font-bold text-slate-800">{riskPct}%</h3>
            <p className="text-sm text-slate-600">Displacement Risk</p>
            <p className="text-xs text-slate-500 mt-1">Risk after human necessity and demand elasticity</p>
            <div className="mt-3 h-2 bg-slate-200 rounded-full"><div className={`h-2 rounded-full ${getBarColor(data.displacement_risk)}`} style={{ width: `${riskPct}%` }}></div></div>
          </div>
        </div>

        <div className="bg-white rounded-xl shadow-sm p-6 mb-6">
          <h3 className="text-lg font-bold text-slate-800 mb-2">Your AI-Native Role</h3>
          <p className="text-xl text-teal-700">{data.ai_native_role}</p>
          <p className="text-sm text-slate-500 mt-2">This is the direction your role is moving. The climb, not the cliff.</p>
        </div>

        <div className="bg-white rounded-xl shadow-sm p-6 mb-6">
          <h3 className="text-lg font-bold text-slate-800 mb-3">Your Climb-Toward Roadmap</h3>
          <div className="text-slate-700 whitespace-pre-line text-sm leading-relaxed">{data.roadmap_text}</div>
        </div>

        <div className="bg-white rounded-xl shadow-sm p-6 mb-6">
          <h3 className="text-lg font-bold text-slate-800 mb-2">Your commitment</h3>
          {committed ? (
            <p className="text-teal-700">Logged. That's your first climb-toward step.</p>
          ) : (
            <div className="flex gap-2">
              <input type="text" value={climbAnswer} onChange={e => setClimbAnswer(e.target.value)} placeholder="Name one task you will climb toward this week" className="flex-1 border border-slate-300 rounded-lg p-2.5" />
              <button onClick={handleCommit} className="bg-teal-600 text-white px-4 rounded-lg">Commit</button>
            </div>
          )}
        </div>

        <div className="text-center">
          <button onClick={() => navigate('/')} className="text-slate-600 underline">Start over</button>
          <p className="text-xs text-slate-400 mt-2">Powered by Eloundou et al. (2024) task-level AI exposure data. Scores are indicative, not predictive.</p>
        </div>
      </div>
    </div>
  );
}
```

---

## Summary

- 3 screens, 2 API calls, react-router-dom for navigation.
- Webhook 1: `https://n8n.thepawpeople.eu/webhook/intake` (intake -> tasks)
- Webhook 2: `https://n8n.thepawpeople.eu/webhook/score` (weights -> scores + roadmap)
- All values sent as numbers, not strings.
- No Supabase direct connection. No login. No auth.
- Mobile-responsive. Muted palette. No doom framing.
