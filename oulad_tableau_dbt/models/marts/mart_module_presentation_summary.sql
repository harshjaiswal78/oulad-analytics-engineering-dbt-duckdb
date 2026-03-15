select
    concat(code_module, '-', code_presentation) as module_presentation_key,
    code_module,
    code_presentation,
    presentation_year,
    presentation_cycle,
    count(*) as students,
    sum(is_pass) as passed_students,
    sum(is_withdrawn) as withdrawn_students,
    1.0 * sum(is_pass) / nullif(count(*), 0) as pass_rate,
    1.0 * sum(is_withdrawn) / nullif(count(*), 0) as withdrawal_rate,
    avg(avg_assessment_score) as avg_student_assessment_score,
    avg(total_weighted_score) as avg_total_weighted_score,
    avg(total_clicks) as avg_total_clicks,
    avg(active_days) as avg_active_days,
    avg(on_time_submission_rate) as avg_on_time_submission_rate
from {{ ref('mart_student_outcomes') }}
group by 1,2,3,4,5
