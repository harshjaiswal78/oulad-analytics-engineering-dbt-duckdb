select *
from {{ ref('stg_student_vle') }}
where sum_click < 0
