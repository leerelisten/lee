SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;
set hive.execution.engine = tez;

drop table if exists tmp1;
create temporary table if not exists tmp1 as
select goods_name
     , department
     , user_group
     , regexp_replace(sales_name, '[a-zA-Z]', '')                                                                                    as sales_name
     , user_num
     , sales_level
     , dt
     , row_number() over (partition by goods_name,department,user_group,regexp_replace(sales_name, '[a-zA-Z]', '') order by dt desc) as rn
from app.c_app_course_period_sales_result_dashboard
where dt >= '2025-02-20'
  and dt <= '2025-04-28'
  and user_num > 30
  and grouptype = '1_期次x销售'
;

drop table if exists tmp2;
create temporary table if not exists tmp2 as
select *
     , lag(sales_level)
           over (partition by regexp_replace(sales_name, '[a-zA-Z]', '') order by goods_name asc) as past_sales_level
from tmp1
where rn = 1
;

select a.*, b.past_sales_level, c.`ai_r-squared` as ai_r_squared
from app.c_app_course_period_sale_deliver_dashboard a
left join tmp2 b
on regexp_replace(a.sales_name,'[a-zA-Z]','') = b.sales_name
    and a.goods_name = b.goods_name
left join (
              select concat(goods_name, '期') as goods_name, `ai_r-squared`
              from ods.ods_xiaoe_sale_goal_dashboard
          ) c
on c.goods_name = substr(a.goods_name, 2, 7)
where a.dt <= '2025-04-28'
  and a.dt >= '2025-02-20'
  and a.dt = date_add(to_date(concat('20',substr(a.goods_name,2,2),'-',substr(a.goods_name,4,2),'-',substr(a.goods_name,6,2))), 7)
  and a.grouptype = '6_海内外x期次x品类x部门x组x销售'
  and a.user_num > 30
and a.department rlike 'X部|AI'
and a.goods_name rlike '武当秘传太极养生功•5天训练营'
and substr(a.goods_name,2,6) >= '250220'
and substr(a.goods_name,2,6) <= '250424'
;