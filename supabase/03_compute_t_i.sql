-- ============================================================
-- TaskShift - compute t_i = 1/N per onet_code (Build Task 1.10)
-- Run AFTER roles.csv + tasks.csv are imported.
-- Eloundou has no task importance weights, so even split within
-- each role. For 19-3099.01 (22 tasks) each t_i becomes 1/22.
-- Safe to re-run.
-- ============================================================

with counts as (
  select onet_code, count(*)::numeric as n
  from tasks
  group by onet_code
)
update tasks t
set t_i = 1.0 / c.n
from counts c
where t.onet_code = c.onet_code;
