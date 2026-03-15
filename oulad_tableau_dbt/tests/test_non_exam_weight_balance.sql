{{ config(severity='warn') }}

with agg as (
  select
    code_module,
    code_presentation,
    sum(case when assessment_type <> 'Exam' then weight else 0 end) as non_exam_weight_sum
  from {{ ref('stg_assessments') }}
  group by 1,2
)
select *
from agg
where non_exam_weight_sum < 99
   or non_exam_weight_sum > 101
