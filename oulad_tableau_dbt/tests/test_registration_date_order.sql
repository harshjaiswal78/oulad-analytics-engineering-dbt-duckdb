select *
from {{ ref('stg_student_registration') }}
where date_registration is not null
  and date_unregistration is not null
  and date_unregistration < date_registration
