# TaskShift - 100x Cohort 7 Hackathon

> How exposed is my job to AI, personally, not as a population average?

TaskShift shows professionals how much AI is already touching their real work week, and which tasks they can climb toward to become more AI-native.

## Live App

https://taskshift-ai-exposur-57e7.bolt.host

## Architecture

```
Bolt.new (React UI) -> n8n (orchestration) -> Supabase (memory) + OpenAI (brain)
```

- **Frontend:** 3-screen React app (intake form, task weighting table, results)
- **n8n:** Two workflows (intake -> role match + tasks, score -> h_i/d_i + scores + roadmap)
- **Supabase:** 4 tables (users, roles, tasks, scores) with 19,265 tasks from Eloundou 2024
- **OpenAI:** gpt-4o-mini for role matching, h_i/d_i judgement, roadmap generation

## Data Source

Eloundou et al. (2024) full_labelset.tsv - 923 O*NET roles, 19,265 tasks with human-labelled AI exposure (E0/E1/E2 -> 0/0.5/1.0).

## Score Formula

- **Realised Exposure** = sum(user_weight * c_i * m_i) - what AI is already doing in your real week
- **Displacement Risk** = sum(user_weight * c_i * m_i * h_i * d_i) - risk after human necessity and demand elasticity

## The Five i-Variables

| Variable | Meaning | Source |
|---|---|---|
| t_i | Task importance (even split 1/N) | Computed |
| user_weight | Real week share | User input (load-bearing) |
| c_i | AI exposure (0/0.5/1.0) | Eloundou 2024 human_labels |
| m_i | AI adoption in user's workflow | User input (human in loop) |
| h_i | Human necessity | Model judgement |
| d_i | Demand elasticity | Model judgement |

## Repo Structure

```
├── PLAN.md                    - Build runbook
├── context.md                 - Project context and handoff
├── BUILD - n8n workflow.md    - Node-by-node n8n config
├── Move 1-5 .md               - Five moves evidence
├── frontend/                  - Bolt.new screen prompts (FULL_APP.md)
└── supabase/                  - Schema and data import scripts
```

## Tech Stack

- **Frontend:** React + Tailwind + react-router-dom (bolt.new)
- **Orchestration:** n8n (self-hosted at n8n.thepawpeople.eu)
- **Database:** Supabase (PostgreSQL)
- **Model:** OpenAI gpt-4o-mini

## Honesty Boundary

- Lookups (deterministic): t_i, c_i
- Human in loop: m_i
- Model judgements: h_i, d_i
- Score formula: deterministic code, never model-generated
- Degrade rule: flag inferred c_i, one score, flags visible

## Built by

Jaskaran Singh Saluja | 100x Cohort 7 | Track B
