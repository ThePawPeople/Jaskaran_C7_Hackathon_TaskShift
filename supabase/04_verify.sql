-- ============================================================
-- TaskShift - verification (Build Task 1 verification)
-- Run after 03_compute_t_i.sql. Expected values noted inline.
-- ============================================================

-- Total task rows.  EXPECT: 19265
select count(*) as total_tasks from tasks;

-- Total roles.       EXPECT: 923
select count(*) as total_roles from roles;

-- MVP seed role.     EXPECT: 22
select count(*) as tp_tasks from tasks where onet_code = '19-3099.01';

-- 19-3099.01 even split. EXPECT: t_i = 1/22 = 0.0454545..., same for all 22 rows
select onet_code, count(*), min(t_i), max(t_i), 1.0/22 as expected_t_i
from tasks
where onet_code = '19-3099.01'
group by onet_code;

-- c_i distribution.  EXPECT: 0.0 -> 10256, 0.5 -> 2862, 1.0 -> 6147
select c_i, count(*) from tasks group by c_i order by c_i;

-- c_i_source + flagged sanity. EXPECT: all 'eloundou', none flagged
select c_i_source, flagged, count(*) from tasks group by c_i_source, flagged;

-- Personal columns must be NULL after seed (filled at runtime).
-- EXPECT: all four counts = 19265 (i.e. every row is null)
select
  count(*) filter (where user_weight is null) as null_user_weight,
  count(*) filter (where m_i is null)         as null_m_i,
  count(*) filter (where h_i is null)         as null_h_i,
  count(*) filter (where d_i is null)         as null_d_i
from tasks;

-- Spot-check a transport planner row (Task 16952).
select onet_code, onet_task_id, task_type, c_i, c_i_source, t_i, flagged
from tasks
where onet_code = '19-3099.01' and onet_task_id = '16952';

-- The exact query the PLAN calls out as the gate before opening Lovable:
-- select * from tasks where onet_code = '19-3099.01';
-- EXPECT: 22 rows.
