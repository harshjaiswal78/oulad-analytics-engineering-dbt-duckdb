select
    code_module,
    code_presentation,
    cast(id_assessment as integer) as id_assessment,
    assessment_type,
    cast(date as integer) as assessment_date,
    cast(weight as double) as weight
from {{ source('raw', 'assessments') }}
