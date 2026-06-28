## MOVE 3: THE HONESTY BOUNDARY

[![Honesty Boundary Diagram](https://i.imgur.com/3XQZzvN.jpg)]

Lookups (deterministic):
- t_i: O*NET task bundle defaults, user re-weights to real week
- c_i: Eloundou 2024 human_labels, task-level, published source

Judgements:
- m_i: HUMAN IN THE LOOP. User self-reports: "Is a model actually doing this in your real work right now?" This is a human judgement, not a lookup.
- h_i: MODEL JUDGEMENT. Does this task require human trust, safety, or legal accountability?
- d_i: MODEL JUDGEMENT. Would cheaper AI output grow demand for this task?

Realised exposure formula: sum(t_i * c_i * m_i). Two deterministic lookups + one human judgement.

Displacement risk formula: sum(t_i * c_i * m_i * h_i * d_i). Two deterministic lookups + one human judgement + two model judgements.

On the boundary line itself, circle one hop and write:
- THE MODEL IS NOT ALLOWED TO JUDGE m_i (its own adoption). Only the user can answer whether a model is actually doing the work in their real week. The user is the honest source for adoption, but the user's answer is still a judgement, not a lookup.

Below the diagram, write the degrade-honestly rule:
- When a user's real task has no Eloundou label (role sits at the intersection of multiple occupations, or task is not in O*NET): the tool flags the task as "no published capability data, c_i model-assigned." The user sees which tasks are anchored to a published source and which are inferred. One score, flags visible. The tool never silently fills the gap.

My degrade-honestly rule (stale data, role does not map):
- When a user's real task is not in O*NET or has no Eloundou label (role at intersection of multiple occupations, e.g. transport planner + PM/consultant): the tool flags the task as "no published capability data, c_i model-assigned." The user sees which tasks are anchored to a published source and which are inferred. One score, flags visible. The tool never silently fills the gap.
- When Eloundou labels are stale (2023 data on a 2026 frontier): the tool notes the data vintage in the output and does not claim current-state accuracy. The capability scores are treated as a 2023 snapshot, not a live measurement.

## Why the boundary sits here

The model is most biased on the question of its own adoption (m_i). No study triangulates Nikhita's real adoption with a model's assessment of it. So m_i stays on the user's side of the line, as a human-in-the-loop judgement. The user is the honest source for "is a model doing this", but their answer is still a judgement, not a lookup. The model is less biased on task properties (h_i, d_i) where it reads the task description and assesses structural properties, not its own usage. Those stay on the model's side.

The realised exposure layer (can + is) has no model opinion in it: two lookups plus one human judgement. The displacement layer adds two model judgements on top. A user who distrusts the displacement score can still trust the realised exposure number, because it contains no model opinion.