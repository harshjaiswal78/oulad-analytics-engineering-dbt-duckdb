select
  code_module,
  code_presentation,
  count(*) as row_count
from {{ ref('stg_courses') }}
group by 1,2
having count(*) > 1
