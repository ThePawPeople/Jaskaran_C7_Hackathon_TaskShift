# Move 5 - Evidence Capture

> Two real users, at least one cold, with behavioural evidence.
> Status: DONE. Both users ran the live tool. Behavioural signal captured.

## User A - Nikhita (Warm User)

| Field | Value |
|---|---|
| Name | Nikhita Rodeja |
| Role / designation | Senior Transport Planner, Dublin |
| O*NET match returned | 19-3099.01 Transportation Planners (correct) |
| Confidence on role match | 70% (self-reported) |
| Did they complete end-to-end? | Yes |
| Realised exposure reaction | Aligned. 70-80% agreement with the score. |
| Roadmap reaction | Did not read fully. Closed results early. Said "very useful". |
| UX feedback | Weights should be 0-100 or hours, not 0.1 / 0.2 decimals. Hard to estimate week share as a decimal. |
| Behavioural signal | Positive. Validated realised exposure score. Named no new climb-toward task (Move 1 already closed three). |
| Timestamp | 28 Jun 2026, ~19:11 IST |

## User B - Pranjal (Cold User)

| Field | Value |
|---|---|
| Name | Pranjal |
| Role / designation | MMT / derivatives trader |
| O*NET match returned | Investment advisor (wrong - he is a derivatives trader) |
| Confidence on role match | Low (role mismatch) |
| Did they complete end-to-end? | Yes |
| Realised exposure reaction | Rejected scores built on the wrong role match. |
| What landed | Macro trends analysis, market yields, current interest rates tasks. Found these useful and on point. |
| What missed | Displacement risk, AI roadmap, role reframing. All built on the wrong role, so he disagreed with them. |
| Behavioural signal | Named what landed (macro trends analysis). Did not call the tool useless. |
| Timestamp | 28 Jun 2026, ~19:32 IST |

## Behavioural Evidence - Definition of Done

The cold user must do BOTH:
1. Run the tool end-to-end - DONE. Pranjal filled intake, saw tasks, saw results.
2. After seeing results, name ONE task to climb toward OR explicitly say the output was useless - DONE. Pranjal named macro trends analysis as the part that landed. He did not call it useless.

Result: behavioural signal achieved with one cold user.

## Key Findings

1. **Deterministic = trustworthy. Probabilistic role match = the load-bearing failure point.**
   - Nikhita (correct role): 70-80% alignment with scores. Tool worked.
   - Pranjal (wrong role): rejected scores built on bad match, but could still spot the bits that landed.
   - The score formula and honesty boundary held in both cases. The user could tell when the output was built on a wrong match and did not blindly trust it.

2. **The honesty boundary held.** Pranjal did not accept the displacement risk or roadmap because the underlying role was wrong. The tool did not trick him into trusting bad output. This validates the degrade rule design: flags visible, one score, never silently fill the gap.

3. **UX: decimals are the wrong input unit.** Nikhita found 0.1 / 0.2 week-share weights hard to estimate. Users think in hours or percentages, not fractions of 1. MVP 2 should accept 0-100 or hours and normalise server-side.

4. **Roadmap needs prominence.** Nikhita closed the results page before reading the roadmap. The climb-toward framing is the value proposition, but it sat below the scores. Consider surfacing it higher or requiring a scroll.

## Candidate Surprises - Observed

1. Role match is the front-door probabilistic step that determines whether the whole output is trusted. One wrong guess and the scores, displacement risk, and roadmap all become noise to the user.
2. Even with a wrong role match, the deterministic task data (Eloundou c_i) still surfaced tasks the user recognised as relevant (macro trends). The published data layer has value independent of the match layer.
3. Users do not blindly trust AI output. Both users evaluated the results against their own judgement. The tool's value is leverage and signal, not authority.
4. No AI anxiety expressed by either user. The tool's value is leverage, not reassurance. This matches the Move 1 finding with Nikhita.

## Status

- [x] Cold user contacted
- [x] Cold user confirmed
- [x] Cold user ran tool
- [x] Behavioural signal captured (task named or rejected)
- [x] Evidence recorded above
- [x] Warm user ran live tool (Move 1 by-hand verdict already closed)
