with sales_list as 
(SELECT substr(goods_name,2,7) AS goods_name_period,
       department,
       split(regexp_replace(trim(sales_name),'[0-9]号|[0-9]|[a-zA-Z]',''),'（')[0] AS sales_name,
       count(1) as user_num
FROM dw.dwd_xt_user
WHERE dt = '2024-11-24'
  AND department LIKE '销售_部'
  AND substr(goods_name,2,6) >= '241020'
  AND substr(goods_name,2,6) <= '241123'
  AND goods_name rlike '太极'
  AND sales_id > 0
  AND member_status = 1
  AND trade_state IN ('SUCCESS',
                      'PREPARE')
GROUP BY substr(goods_name,2,7),
         department,
         split(regexp_replace(trim(sales_name),'[0-9]号|[0-9]|[a-zA-Z]',''),'（')[0]
having count(1) >= 30
)
select goods_name_period,department,count(sales_name) sales_num,avg(user_num) as avg_user_num
from sales_list
group by goods_name_period,department
;

select *
from app.c_app_course_period_sales_dashboard
where dt = '2024-11-24'
  AND department LIKE '销售_部'
  and grouptype rlike '^2'
  AND substr(goods_name,2,6) >= '241020'
  AND substr(goods_name,2,6) <= '241123'
  AND goods_name rlike '太极'
  and user_num > 0
;