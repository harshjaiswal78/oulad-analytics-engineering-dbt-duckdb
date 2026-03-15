select
    code_module,
    code_presentation,
    cast(substr(code_presentation, 1, 4) as integer) as presentation_year,
    right(code_presentation, 1) as presentation_cycle,
    cast(module_presentation_length as integer) as module_presentation_length
from {{ source('raw', 'courses') }}
