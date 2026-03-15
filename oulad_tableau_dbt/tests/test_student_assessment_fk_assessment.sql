select sa.*
from {{ ref('stg_student_assessment') }} sa
left join {{ ref('stg_assessments') }} a
  on sa.id_assessment = a.id_assessment
where a.id_assessment is null
