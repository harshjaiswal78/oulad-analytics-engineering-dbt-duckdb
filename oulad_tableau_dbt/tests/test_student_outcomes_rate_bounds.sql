select *
from {{ ref('mart_student_outcomes') }}
where (assessment_pass_rate is not null and (assessment_pass_rate < 0 or assessment_pass_rate > 1))
   or (on_time_submission_rate is not null and (on_time_submission_rate < 0 or on_time_submission_rate > 1))
