# Bolt.new Prompt - TaskShift Screen 3 (Results)

Paste this entire file into bolt.new chat.

---

## What you are building

TaskShift Screen 3: Results. A React + Tailwind component that receives score data from Screen 2 and displays it. No API calls - just display.

## Data received from Screen 2 (via navigation state):

```json
{
  "id": "60929f76-5a59-4d86-bc6e-5a11a068d69a",
  "user_email_hash": "87924606b4131a8aceeeae8868531fbb9712aaa07a5d3a756b26ce0f5d6ca674",
  "onet_code": "19-3099.01",
  "realised_exposure": 0.31071428571428567,
  "displacement_risk": 0.07667857142857143,
  "ai_native_role": "AI-augmented transportation systems strategist and public-facing planning translator",
  "roadmap_text": "This is not a doom score. It shows where AI is already touching your real week, and which tasks you can climb toward to become more AI-native.\n\n1) Climb toward public-meeting translation...\n2) Climb toward recommendation synthesis...\n3) Climb toward report drafting...\n\nConcrete action to take this week: ...",
  "created_at": "2026-06-28T15:01:07.519798+00:00"
}
```

## Screen layout

**Banner at top (exact text, do not change):**
"This is not a doom score. It shows where AI is already touching your real week, and which tasks you can climb toward to become more AI-native."

**Two score cards side by side:**

| Card | Field | Display | Label | Help text |
|---|---|---|---|---|
| Realised Exposure | `realised_exposure` | Show as percentage (e.g. "31.1%") with progress bar | "What AI is already doing in your real week" | Based on your week shares, published AI exposure data, and your self-reported AI adoption. |
| Displacement Risk | `displacement_risk` | Show as percentage (e.g. "7.7%") with progress bar | "Risk after human necessity and demand elasticity" | Adjusted for tasks that need human trust, safety, or accountability. |

Progress bar color: green (<0.33), amber (0.33-0.66), red (>0.66). But do not make it scary - this is not a doom tool.

**AI-native role section:**
- Heading: "Your AI-Native Role"
- Show `ai_native_role` in large text
- Subtext: "This is the direction your role is moving. The climb, not the cliff."

**Roadmap section:**
- Heading: "Your Climb-Toward Roadmap"
- Show `roadmap_text` with `\n` rendered as actual line breaks
- Preserve the numbered list format and weekly action

**Behavioural evidence capture (bottom):**
- Text input with placeholder: "Name one task you will climb toward this week"
- "Commit" button
- On submit: store answer in localStorage, show "Logged. That's your first climb-toward step."

**Footer:**
- "Start over" button -> navigates to `/` (Screen 1)
- Small text: "Powered by Eloundou et al. (2024) task-level AI exposure data. Scores are indicative, not predictive."

## Implementation

```jsx
import { useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';

export default function Results() {
  const location = useLocation();
  const navigate = useNavigate();
  const data = location.state;
  const [climbAnswer, setClimbAnswer] = useState('');
  const [committed, setCommitted] = useState(false);

  const handleCommit = () => {
    localStorage.setItem('climb_toward_task', climbAnswer);
    setCommitted(true);
  };

  // Convert 0-1 to percentage
  const exposurePct = (data.realised_exposure * 100).toFixed(1);
  const riskPct = (data.displacement_risk * 100).toFixed(1);
  
  // Color based on value
  const getBarColor = (val) => {
    if (val < 0.33) return 'bg-green-500';
    if (val < 0.66) return 'bg-amber-500';
    return 'bg-red-500';
  };

  // ... JSX with banner, score cards, AI-native role, roadmap, commit input, footer
}
```

## Design notes

- Calm, reassuring, not alarming. The banner should feel encouraging.
- Score cards should be visually distinct but not scary. Use muted progress bars.
- The roadmap should feel actionable and concrete.
- No doom imagery. No red-only warnings. Muted palette, generous whitespace.
- Mobile-responsive - cards stack vertically on small screens.
- This screen has NO API calls. It only displays data passed from Screen 2.
