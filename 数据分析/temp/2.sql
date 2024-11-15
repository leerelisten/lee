select *
from dw.dws_sale_questionnaire_day
where dt = '2024-11-13'
and taiji_interest <> ''
order by collect_time asc
limit 100