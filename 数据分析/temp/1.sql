with t1 as (
select department,replace(permission,'shuchang@tangdou.com','shuchang@tangdou.com,') as permission
from app.c_app_course_period_sale_deliver_dashboard where dt='2024-11-18'
group by department,permission
)
,t2 as(
select department,email from t1
lateral view explode(split(permission,',')) exploded_table as email
)

select email,department
from t2
where email is not null and email<>''
-- group by email
