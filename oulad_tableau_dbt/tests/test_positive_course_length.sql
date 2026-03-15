select *
from {{ ref('stg_courses') }}
where module_presentation_length <= 0
