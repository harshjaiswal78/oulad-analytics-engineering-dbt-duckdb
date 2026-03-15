with activity_base as (
    select
        sv.code_module,
        sv.code_presentation,
        sv.id_student,
        sv.id_site,
        sv.vle_date,
        sv.sum_click,
        coalesce(v.activity_type, 'unknown') as activity_type
    from {{ ref('stg_student_vle') }} sv
    left join {{ ref('stg_vle') }} v
        on sv.id_site = v.id_site
       and sv.code_module = v.code_module
       and sv.code_presentation = v.code_presentation
)
select
    code_module,
    code_presentation,
    id_student,
    concat(code_module, '-', code_presentation, '-', cast(id_student as varchar)) as student_presentation_key,
    count(*) as interaction_rows,
    count(distinct vle_date) as active_days,
    sum(sum_click) as total_clicks,
    sum(case when vle_date < 0 then sum_click else 0 end) as prestart_clicks,
    sum(case when activity_type = 'forumng' then sum_click else 0 end) as forum_clicks,
    sum(case when activity_type = 'quiz' then sum_click else 0 end) as quiz_clicks,
    sum(case when activity_type = 'resource' then sum_click else 0 end) as resource_clicks,
    sum(case when activity_type = 'oucontent' then sum_click else 0 end) as content_clicks,
    sum(case when activity_type not in ('forumng', 'quiz', 'resource', 'oucontent') then sum_click else 0 end) as other_clicks
from activity_base
group by 1,2,3
