{{ config(severity='warn') }}

select
  a.code_module,
  a.code_presentation,
  a.id_assessment,
  a.assessment_date,
  c.module_presentation_length
from {{ ref('stg_assessments') }} a
join {{ ref('stg_courses') }} c
  on a.code_module = c.code_module
 and a.code_presentation = c.code_presentation
where a.assessment_date is not null
  and (a.assessment_date < 0 or a.assessment_date > c.module_presentation_length)
