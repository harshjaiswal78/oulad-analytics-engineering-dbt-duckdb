with assessment_agg as (
    select
        code_module,
        code_presentation,
        id_student,
        count(*) as submitted_assessments,
        sum(case when assessment_type = 'Exam' then 1 else 0 end) as submitted_exams,
        avg(score) as avg_assessment_score,
        sum(weighted_score) as total_weighted_score,
        avg(is_assessment_pass) as assessment_pass_rate,
        avg(is_on_time_submission) as on_time_submission_rate
    from {{ ref('int_student_assessment_performance') }}
    group by 1,2,3
)
select
    e.student_module_key,
    e.code_module,
    e.code_presentation,
    e.id_student,
    e.gender,
    e.region,
    e.highest_education,
    e.imd_band,
    e.age_band,
    e.num_of_prev_attempts,
    e.studied_credits,
    e.disability,
    e.final_result,
    e.date_registration,
    e.date_unregistration,
    e.presentation_year,
    e.presentation_cycle,
    e.module_presentation_length,
    e.is_withdrawn,
    e.is_pass,
    coalesce(a.submitted_assessments, 0) as submitted_assessments,
    coalesce(a.submitted_exams, 0) as submitted_exams,
    a.avg_assessment_score,
    coalesce(a.total_weighted_score, 0) as total_weighted_score,
    a.assessment_pass_rate,
    a.on_time_submission_rate,
    coalesce(v.interaction_rows, 0) as interaction_rows,
    coalesce(v.active_days, 0) as active_days,
    coalesce(v.total_clicks, 0) as total_clicks,
    coalesce(v.prestart_clicks, 0) as prestart_clicks,
    coalesce(v.forum_clicks, 0) as forum_clicks,
    coalesce(v.quiz_clicks, 0) as quiz_clicks,
    coalesce(v.resource_clicks, 0) as resource_clicks,
    coalesce(v.content_clicks, 0) as content_clicks,
    coalesce(v.other_clicks, 0) as other_clicks
from {{ ref('int_student_module_enrollment') }} e
left join assessment_agg a
    on e.code_module = a.code_module
   and e.code_presentation = a.code_presentation
   and e.id_student = a.id_student
left join {{ ref('int_student_vle_activity') }} v
    on e.code_module = v.code_module
   and e.code_presentation = v.code_presentation
   and e.id_student = v.id_student
