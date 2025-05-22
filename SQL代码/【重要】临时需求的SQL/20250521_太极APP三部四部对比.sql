SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;


drop table if exists cost_real;
create temporary table if not exists cost_real as
select d_date
     , cost_id
     , price
     , sum(cost_real) as cost_real
from da.da_course_daily_cost_by_adid
where dt = '2025-05-21'
  and pos = '抖音信息流下载'
  and d_date >= '2025-04-29'
group by d_date, cost_id, price
;

drop table if exists user_rnum;
create temporary table if not exists user_rnum as
select a.special_id
     , a.created_at
     , a.member_id
     , row_number() over (partition by special_id,member_id order by created_at asc) as rnum
from dws.dws_sale_camping_user_day a
where dt = '2025-05-21'
  and substr(goods_name, 2, 6) >= '250430'
  and substr(goods_name, 2, 6) <= '250520'
  and goods_name rlike '武当秘传'
;

drop table if exists user_detail;
create temporary table if not exists user_detail as
select a.*, b.rnum
from dws.dws_sale_camping_user_day a
left join user_rnum b
on a.special_id = b.special_id
    and a.member_id = b.member_id
    and a.created_at = b.created_at
where a.dt = '2025-05-21'
  and substr(a.goods_name, 2, 6) >= '250430'
  and substr(a.goods_name, 2, 6) <= '250520'
  and a.pos = '抖音信息流下载'
  and a.price = '9.9元'
  and a.goods_name rlike '武当秘传'
  and a.member_status = 1
  and a.trade_state in ('SUCCESS', 'PREPARE')
  and a.sales_id > 0
;

drop table if exists user_num;
create temporary table if not exists user_num as
select to_date(a.created_at) as d_date
     , a.price
     , a.cost_id2
     , count(a.member_id)    as user_num
from user_detail a
group by to_date(a.created_at), a.price, a.cost_id2
;
drop table if exists cac;
create temporary table if not exists cac as
select a.d_date
     , a.price
     , a.cost_id2
     , b.cost_real / a.user_num as cac
from user_num a
left join cost_real b
on a.d_date = b.d_date
    and a.cost_id2 = b.cost_id
    and a.price = b.price
;

drop table if exists result1_250521;
create temporary table if not exists result1_250521 as
select b.cac as cost_real
     , d.app_name
     , a.*
     , c.sex
     , c.city_level
     , c.age_level
     , c.work
     , c.taiji_interest
     , c.taiji_influence
from user_detail a
left join cac b
on a.d_date = b.d_date
    and a.price = b.price
    and a.cost_id2 = b.cost_id2
left join (
              select *
              from app.c_app_course_xt_user_profile
              where dt = '2025-05-21'
                and substr(goods_name, 2, 6) >= '250430'
                and substr(goods_name, 2, 6) <= '250520'
                and goods_name rlike '武当秘传'
          ) c
on c.goods_name = a.goods_name
    and c.member_id = a.member_id
left join (

              select *, row_number() over (partition by member_id,special_id order by id asc) as rnum
              from ods.ods_ai_parse_app_name
              where dt >= '2025-04-30'
          ) d
on d.special_id = a.special_id
    and d.member_id = a.member_id
    and d.rnum = a.rnum
where substr(a.goods_name, 2, 6) >= '250502'
;


select *
from result1_250521
;
