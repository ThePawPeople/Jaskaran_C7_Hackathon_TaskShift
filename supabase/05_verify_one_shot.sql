-- All verification in one result set (Supabase shows only the last query otherwise)
select 'total_tasks' as check, count(*)::text as value from tasks
union all
select 'total_roles', count(*)::text from roles
union all
select 'tp_tasks_19-3099.01', count(*)::text from tasks where onet_code = '19-3099.01'
union all
select 'c_i=0.0 (E0)', count(*)::text from tasks where c_i = 0.0
union all
select 'c_i=0.5 (E1)', count(*)::text from tasks where c_i = 0.5
union all
select 'c_i=1.0 (E2)', count(*)::text from tasks where c_i = 1.0
union all
select 'null_user_weight', count(*)::text from tasks where user_weight is null
union all
select 'null_m_i', count(*)::text from tasks where m_i is null
union all
select 'flagged_true', count(*)::text from tasks where flagged = true
union all
select 'tp_t_i_min=max', (case when min(t_i)=max(t_i) then 'OK' else 'MISMATCH' end) from tasks where onet_code='19-3099.01';
