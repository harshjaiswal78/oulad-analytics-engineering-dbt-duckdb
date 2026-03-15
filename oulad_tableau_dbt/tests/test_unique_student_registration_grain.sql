select
  code_module,
  code_presentation,
  id_student,
  count(*) as row_count
from {{ ref('stg_student_registration') }}
group by 1,2,3
having count(*) > 1
