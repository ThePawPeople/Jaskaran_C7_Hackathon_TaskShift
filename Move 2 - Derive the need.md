# Move 2: Derive the Need Before the Tool

> Written before first build step. Each capability traces to a named need, then to a tool.
> Updated 2026-06-28 with locked boundary decisions and Eloundou 2024 as c_i source.

## The five formula variables and their sources (locked)

| Var | What it is | Source | Derivation | Deterministic? |
|---|---|---|---|---|
| t_i | Share of work time on task i | Eloundou TSV task bundle (default, even split 1/N) + user re-weight (override) | Eloundou TSV provides the task list per occupation. t_i defaults to even split across the bundle. User adjusts to their real week via user_weight. Eloundou has no importance weights. | Deterministic |
| c_i | Capability score: 1 = model alone doubles speed, 0.5 = needs tools, 0 = cannot | Eloundou et al. 2024, "GPTs are GPTs", human_labels column (public on OpenAI GitHub) | Lookup per task: E0 = 0, E1 = 1, E2 = 0.5. Anchored to published human annotations, not GPT-4 labels (which are fragile per arxiv 2605.15474) | Deterministic |
| m_i | Mode weight: 1 = automated in real usage, 0.5 = only augments, 0 = not used | User self-report (human in the loop) | User answers per task: "Is a model actually doing this in your real work right now?" | Human judgement (not deterministic, not model) |
| h_i | Human-necessity discount: trust, safety, law keep a human in the loop | Model judgement per task | Model assesses task description for human-trust/safety/legal requirements | Probabilistic |
| d_i | Demand-elasticity factor: cheaper output grows the market | Model judgement per task | Model assesses whether cheaper AI output would grow demand for this task | Probabilistic |

2 deterministic, 1 human judgement, 2 probabilistic. The model does not judge its own adoption (m_i is human in the loop). The model judges task properties (h_i, d_i) where it has less bias than the user.

c_i mapping from Eloundou human_labels:
- E0 = no exposure = c_i 0 (model cannot do it)
- E1 = direct exposure via chat = c_i 1 (model alone can double speed)
- E2 = exposure via LLM-powered software = c_i 0.5 (needs extra tools)

## DATA SOURCE: Eloundou 2024 TSV is the task database (no O*NET API needed)

Eloundou et al. 2024 "GPTs are GPTs" crawled O*NET tasks and attached capability labels (human_labels). The full_labelset.tsv IS the task database for this tool. It contains:
- O*NET-SOC Code (occupation code, e.g. 19-3099.01)
- Task ID (unique per task)
- Task description
- Task Type (Core / Supplemental)
- Title (occupation title)
- human_labels (capability score: E0/E1/E2)

No O*NET API key required. No firecrawler. No scraping. The full Eloundou TSV (19,265 rows) loads into Supabase as the TASK table. When a user enters a role, the model matches their description to an O*NET-SOC Code, and we filter the TASK table by that code to pull the task bundle.

Data files saved:
- 100-row sample: `sample_100_rows.tsv`
- Transport Planner 22 tasks: `transport_planner_19-3099.01.tsv`
- Full dataset (19,265 rows) available at: github.com/openai/GPTs-are-GPTs/blob/main/data/full_labelset.tsv

Transport Planner (19-3099.01) c_i distribution from Eloundou:
- E0 (c_i = 0): 1 task (Participate in public meetings/hearings)
- E1 (c_i = 1): 8 tasks
- E2 (c_i = 0.5): 13 tasks

---

## E2E process with needs and tools mapped

| Step | What happens | Need named first | Tool mapped |
|---|---|---|---|
| 1 | Person enters name, email, job keywords/description | Give a person something to touch | Lovable (form) |
| 1b | Store the person's details and submitted role | Remember across time | Supabase |
| 2 | Keywords extracted from messy role description, matched to O*NET-SOC Code | Generate from a mess | Groq / OpenAI |
| 3 | Task bundle pulled from Eloundou TSV in Supabase, filtered by O*NET-SOC Code, with default weights (even split) | React to an event (form submit triggers the lookup) | n8n |
| 3b | Task bundle and default weights stored against the person | Remember across time | Supabase |
| 4 | User reviews and adjusts task weights on screen, can zero irrelevant tasks | Give a person something to touch | Lovable (interactive table) |
| 5 | User resubmits adjusted weights | Give a person something to touch + React to an event | Lovable (resubmit button) + n8n (reacts to resubmit) |
| 6 | AI model assigns mode weight, human necessity, demand elasticity per task | Generate from a mess | Groq / OpenAI |
| 7 | Displacement score computed from the formula: sum of (t_i * c_i * m_i * h_i * d_i) | React to an event (deterministic calculation in the workflow) | n8n |
| 8 | AI-native version of the role and roadmap generated | Generate from a mess | Groq / OpenAI |
| 9 | All three displayed on one screen: where they stand, AI-native role, roadmap | Give a person something to touch | Lovable (results screen) |
| 10 | Email unlocks the roadmap | Remember across time (check email) + React to an event | Supabase + n8n |

---

## Submission format (exact headings from the track)

> MOVE 2: DERIVE THE NEED BEFORE THE TOOL
>
> Remember across time -> Supabase. Stores the person's name, email, submitted role, the Eloundou task bundle with default weights (even split), the user's adjusted weights, and the final displacement score. The full Eloundou 2024 TSV (19,265 rows) is loaded into Supabase as the TASK table - this IS the task database, no O*NET API required. The email is the key that unlocks the roadmap, so it must be stored and checked.
>
> React to an event -> n8n. Two events: (1) form submit triggers the model to match role description to O*NET-SOC Code, then pulls the task bundle from Eloundou TSV in Supabase filtered by that code, (2) resubmit of adjusted weights triggers the score calculation. The displacement formula runs as deterministic logic inside the n8n workflow, not as a model call.
>
> Generate from a mess -> Groq / OpenAI. Three generation steps: (1) extract keywords from a messy role description, (2) assign mode weight, human necessity, and demand elasticity judgements per task, (3) generate the AI-native version of the role and the climb-toward roadmap from the scored task list.
>
> Give a person something to touch -> Lovable. Three screens: (1) intake form for name, email, role description, (2) interactive task-weight table where the user adjusts or zeroes weights, (3) results screen showing where they stand, the AI-native role, and the roadmap on one page.
