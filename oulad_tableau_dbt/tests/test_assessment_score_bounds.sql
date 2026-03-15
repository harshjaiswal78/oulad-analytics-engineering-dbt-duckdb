select *
from {{ ref('stg_student_assessment') }}
where score < 0 or score > 100
