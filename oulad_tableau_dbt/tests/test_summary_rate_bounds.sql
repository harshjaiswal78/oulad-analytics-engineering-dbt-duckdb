select *
from {{ ref('mart_module_presentation_summary') }}
where pass_rate < 0
   or pass_rate > 1
   or withdrawal_rate < 0
   or withdrawal_rate > 1
