{{ config(severity='warn') }}

select *
from {{ ref('mart_student_outcomes') }}
where final_result = 'Withdrawn'
  and date_unregistration is null
