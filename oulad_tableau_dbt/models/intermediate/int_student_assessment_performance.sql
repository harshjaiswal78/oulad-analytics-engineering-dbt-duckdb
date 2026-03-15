select
    sa.id_student,
    a.code_module,
    a.code_presentation,
    sa.id_assessment,
    concat(a.code_module, '-', a.code_presentation, '-', cast(sa.id_student as varchar), '-', cast(sa.id_assessment as varchar)) as assessment_result_key,
    a.assessment_type,
    a.assessment_date,
    a.weight,
    sa.date_submitted,
    sa.is_banked,
    sa.score,
    (sa.score * a.weight) / 100.0 as weighted_score,
    case when sa.score >= 40 then 1 else 0 end as is_assessment_pass,
    case
        when sa.date_submitted is null or a.assessment_date is null then null
        when sa.date_submitted <= a.assessment_date then 1
        else 0
    end as is_on_time_submission
from {{ ref('stg_student_assessment') }} sa
inner join {{ ref('stg_assessments') }} a
    on sa.id_assessment = a.id_assessment
