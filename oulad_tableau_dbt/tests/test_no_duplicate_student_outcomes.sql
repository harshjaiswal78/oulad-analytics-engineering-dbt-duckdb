select
    student_module_key,
    count(*) as row_count
from {{ ref('mart_student_outcomes') }}
group by 1
having count(*) > 1
