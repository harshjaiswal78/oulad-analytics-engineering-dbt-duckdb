select m.*
from {{ ref('mart_module_presentation_summary') }} m
left join {{ ref('stg_courses') }} c
  on m.code_module = c.code_module
 and m.code_presentation = c.code_presentation
where c.code_module is null
