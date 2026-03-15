select
    si.code_module,
    si.code_presentation,
    si.id_student,
    si.gender,
    si.region,
    si.highest_education,
    si.imd_band,
    si.age_band,
    si.num_of_prev_attempts,
    si.studied_credits,
    si.disability,
    si.final_result,
    sr.date_registration,
    sr.date_unregistration,
    c.presentation_year,
    c.presentation_cycle,
    c.module_presentation_length,
    concat(si.code_module, '-', si.code_presentation, '-', cast(si.id_student as varchar)) as student_module_key,
    case when si.final_result = 'Withdrawn' then 1 else 0 end as is_withdrawn,
    case when si.final_result in ('Pass', 'Distinction') then 1 else 0 end as is_pass
from {{ ref('stg_student_info') }} si
left join {{ ref('stg_student_registration') }} sr
    on si.code_module = sr.code_module
   and si.code_presentation = sr.code_presentation
   and si.id_student = sr.id_student
left join {{ ref('stg_courses') }} c
    on si.code_module = c.code_module
   and si.code_presentation = c.code_presentation
