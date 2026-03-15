select
    student_module_key,
    code_module,
    code_presentation,
    id_student,
    gender,
    region,
    highest_education,
    imd_band,
    age_band,
    num_of_prev_attempts,
    studied_credits,
    disability,
    final_result,
    is_withdrawn,
    is_pass,
    date_registration,
    date_unregistration,
    presentation_year,
    presentation_cycle,
    module_presentation_length,
    submitted_assessments,
    submitted_exams,
    avg_assessment_score,
    total_weighted_score,
    assessment_pass_rate,
    on_time_submission_rate,
    interaction_rows,
    active_days,
    total_clicks,
    prestart_clicks,
    forum_clicks,
    quiz_clicks,
    resource_clicks,
    content_clicks,
    other_clicks,
    case
        when total_clicks >= 2000 then 'High Engagement'
        when total_clicks >= 750 then 'Medium Engagement'
        else 'Low Engagement'
    end as engagement_band,
    case
        when avg_assessment_score is null then 'No Assessments'
        when avg_assessment_score >= 70 then 'High Score'
        when avg_assessment_score >= 40 then 'Mid Score'
        else 'Low Score'
    end as score_band
from {{ ref('int_student_module_snapshot') }}
