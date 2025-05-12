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
  and dt <= '2025-05-08'
  and user_num > 30
  and grouptype = '1_期次x销售'
;

drop table if exists tmp2;
create temporary table if not exists tmp2 as
select t1.*
     , lag(t2.sales_level)
           over (partition by regexp_replace(t2.sales_name, '[a-zA-Z]', ''),t1.goods_name order by t2.goods_name asc) as past_sales_level
     , lag(t2.goods_name)
           over (partition by regexp_replace(t2.sales_name, '[a-zA-Z]', ''),t1.goods_name order by t2.goods_name asc) as past_goods_name
from tmp1 t1
left join tmp1 t2
on regexp_replace(t1.sales_name, '[a-zA-Z]', '') = regexp_replace(t2.sales_name, '[a-zA-Z]', '')
    and datediff(to_date(concat('20', substr(t1.goods_name, 2, 2), '-', substr(t1.goods_name, 4, 2), '-',
                                substr(t1.goods_name, 6, 2)))
            , to_date(concat('20', substr(t2.goods_name, 2, 2), '-', substr(t2.goods_name, 4, 2), '-',
                             substr(t2.goods_name, 6, 2)))
        ) >= 12
where t1.rn = 1
;

drop table if exists result1;
create temporary table if not exists result1 as
select a.*, b.past_sales_level, c.`ai_r-squared` as ai_r_squared
from app.c_app_course_period_sale_deliver_dashboard a
left join (
              select *
              from (
                       select *
                            , row_number() over (partition by goods_name,sales_name order by past_goods_name desc) as rn2
                       from tmp2
                   ) t1
              where rn2 = 1
          ) b
on regexp_replace(a.sales_name, '[a-zA-Z]', '') = b.sales_name
    and a.goods_name = b.goods_name
left join (
              select concat(goods_name, '期') as goods_name, `ai_r-squared`
              from ods.ods_xiaoe_sale_goal_dashboard
          ) c
on c.goods_name = substr(a.goods_name, 2, 7)
where a.dt <= '2025-05-08'
  and a.dt >= '2025-02-20'
  and a.dt = date_add(to_date(concat('20', substr(a.goods_name, 2, 2), '-', substr(a.goods_name, 4, 2), '-',
                                     substr(a.goods_name, 6, 2))), 7)
  and a.grouptype = '6_海内外x期次x品类x部门x组x销售'
  and a.user_num > 30
  and a.department rlike 'X部|AI'
  and a.goods_name rlike '武当秘传太极养生功•5天训练营'
  and substr(a.goods_name, 2, 6) >= '250220'
  and substr(a.goods_name, 2, 6) <= '250508'
;

select *
from result1
;