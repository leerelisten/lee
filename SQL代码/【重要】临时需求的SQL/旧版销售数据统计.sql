set hive.execution.engine = tez;
drop table if exists special;
create temporary table special AS
SELECT xe_id AS special_id
     , regexp_replace(goods_name,'【2024','【24') as goods_name
     , price_high
FROM dw.tdlive_xiaoe_special
WHERE is_deleted = '0'
  AND xe_app_id = 'appkphtrc9e6132'
  AND resource_type IN ('6', '100006')
  AND goods_name rlike '【.*期】.*知否知否.*'
;
drop table if exists new_user;
create temporary table new_user AS
SELECT a.id as member_id
     , a.xe_id
     , a.special_id
     , a.department
     , a.user_group
     , a.sales_id
     , a.is_get_ticket
     , a.h5_id
     , a.platform
    , SPLIT(REGEXP_REPLACE(TRIM(b.name), '[0-9]号|[0-9]', ''), '（')[0] as sales_name
    , a.wx_relation_status
,a.is_xiaoe_form
FROM dw.tdlive_xiaoe_member a
left join dw.tdlive_place_sales b
on a.sales_id = b.id
WHERE xe_app_id = 'appkphtrc9e6132'
  AND special_id IN (
                        SELECT special_id
                        FROM special
                    )
;
drop table if exists temp_user;
create temporary table temp_user AS

SELECT m.id as member_id
     , m.xe_id
     , m.special_id
     , s.department
     , s.user_group
     , m.sales_id
     , m.is_get_ticket
     , m.h5_id
     , m.platform
, SPLIT(REGEXP_REPLACE(TRIM(s.name), '[0-9]号|[0-9]', ''), '（')[0] as sales_name
,xm.wx_relation_status
,xm.is_xiaoe_form
FROM dw.tdlive_place_member m
     LEFT JOIN dw.tdlive_place_order o
     ON m.id = o.member_id
     LEFT JOIN dw.tdlive_xiaoe_member xm
     ON xm.id = m.id
     LEFT JOIN dw.tdlive_place_sales s
     ON s.id = m.sales_id
WHERE m.mobile <> ''
  AND m.special_id IN (
                          SELECT special_id
                          FROM special
                      )
  AND o.special_id IN (
                          SELECT special_id
                          FROM special
                      )
  AND xm.id is null
  AND trade_state = 'PREPARE'
-- ORDER BY m.id DESC
;
drop table if exists all_user;
create temporary table all_user AS

SELECT *
FROM new_user
UNION ALL
SELECT *
FROM temp_user
;
-- ,all_user as
-- (
-- 	select 	 a.member_id
-- 			    ,b.xe_id
-- 			    ,a.special_id
-- 			    ,a.department
-- 			    ,a.user_group
-- 			    ,a.sales_id
-- 			    ,b.is_get_ticket
-- 			    ,a.h5_id
-- 			    ,a.platform
-- 	from dw.tdlive_place_order a
--   left join dw.tdlive_place_member b
--   on a.member_id = b.id
-- 	where a.trade_state in ('SUCCESS','PREPARE')
--   and a.member_status = 1
-- 	and a.sales_id > 0
--   and special_id in (select special_id from special)
-- )
drop table if exists course;
create temporary table course AS

SELECT a.id
     , a.member_id
     , a.resource_id
     , a.total_play_time
     , a.sale_status
     , b.title
     , b.alive_start_at
     , b.alive_stop_at
     , xs.label_name
FROM dw.tdlive_xiaoe_special_course a
     LEFT JOIN dw.tdlive_xiaoe_live b
     ON a.resource_id = b.xe_id
     left join dw.tdlive_xiaoe_special xs
     on xs.xe_id = b.xe_id
WHERE a.special_xe_id IN (
                             SELECT special_id
                             FROM special
                         )
  AND a.total_play_time >= 60
  AND xs.label_name rlike 'D[0-7]'
  AND a.member_id IN (
                         SELECT member_id
                         FROM all_user
                     )
;
drop table if exists payment;
create temporary table payment AS

SELECT price
     , refund_money / 100 as refund_money
     , order_state
     , order_type
     , parent_orderno
     , xe_app_id
     , user_id
     , owner_class
     , unit_price / 100   as unit_price
FROM dw.tdlive_xiaoe_order
WHERE user_id IN (
                     SELECT xe_id
                     FROM all_user
                 )
  AND resource_type IN ('6', '100006', '8', '100008')
  AND xiaoe_order_type <> '开放API导入订单'
  AND order_state IN ('1', '11', '10')
  AND resource_id in (
                        select xe_id
                        from dw.tdlive_xiaoe_special
                        where goods_name rlike '迪迪老师·零基础·古典舞系统课|零基础·古典舞系统课·试学课|古典舞·形韵课'
                    )
--   and owner_class in ( select special_id from all_user )
  AND price > '100'
;
drop table if exists user_num;
create temporary table user_num as
SELECT special_id
     --  ,department
     --  ,user_group
     --  ,sales_id
     , COUNT(distinct if(platform <> 'share', member_id, null)) AS user_num
     , COUNT(distinct if(is_get_ticket = 2, member_id, null))   as ticket_num
    ,COUNT(distinct if(is_xiaoe_form = 2, member_id, null))   as form_num
    ,COUNT(distinct if(wx_relation_status in (2,3), member_id, null))   as wx_num
,COUNT(distinct if(wx_relation_status in (3), member_id, null))   as wx_single_num
FROM all_user
group by special_id
;
drop table if exists course_num;
create temporary table course_num as

select special_id
     -- ,department
     -- ,user_group
     ,count(distinct sales_name) as sales_num
     , sum(if(label_name = 'D0' and t2.member_id is not null, 1, 0))                                            d0_come
     , sum(if(label_name = 'D0' and t2.member_id is not null and
              total_play_time / (unix_timestamp(alive_stop_at) - unix_timestamp(alive_start_at)) >= 0.6, 1, 0)) d0_done
     , sum(if(label_name = 'D1' and t2.member_id is not null, 1, 0))                                            d1_come
     , sum(if(label_name = 'D1' and t2.member_id is not null and
              total_play_time / (unix_timestamp(alive_stop_at) - unix_timestamp(alive_start_at)) >= 0.6, 1, 0)) d1_done
     , sum(if(label_name = 'D2' and t2.member_id is not null, 1, 0))                                            d2_come
     , sum(if(label_name = 'D2' and t2.member_id is not null and
              total_play_time / (unix_timestamp(alive_stop_at) - unix_timestamp(alive_start_at)) >= 0.6, 1, 0)) d2_done
     , sum(if(label_name = 'D3' and t2.member_id is not null, 1, 0))                                            d3_come
     , sum(if(label_name = 'D3' and t2.member_id is not null and
              total_play_time / (unix_timestamp(alive_stop_at) - unix_timestamp(alive_start_at)) >= 0.6, 1, 0)) d3_done
     , sum(if(label_name = 'D4' and t2.member_id is not null, 1, 0))                                            d4_come
     , sum(if(label_name = 'D4' and t2.member_id is not null and
              total_play_time / (unix_timestamp(alive_stop_at) - unix_timestamp(alive_start_at)) >= 0.6, 1, 0)) d4_done
     , sum(if(label_name = 'D5' and t2.member_id is not null, 1, 0))                                            d5_come
     , sum(if(label_name = 'D5' and t2.member_id is not null and
              total_play_time / (unix_timestamp(alive_stop_at) - unix_timestamp(alive_start_at)) >= 0.6, 1, 0)) d5_done
     , sum(if(label_name = 'D6' and t2.member_id is not null, 1, 0))                                            d6_come
     , sum(if(label_name = 'D6' and t2.member_id is not null and
              total_play_time / (unix_timestamp(alive_stop_at) - unix_timestamp(alive_start_at)) >= 0.6, 1, 0)) d6_done
     , sum(if(label_name = 'D7' and t2.member_id is not null, 1, 0))                                            d7_come
     , sum(if(label_name = 'D7' and t2.member_id is not null and
              total_play_time / (unix_timestamp(alive_stop_at) - unix_timestamp(alive_start_at)) >= 0.6, 1, 0)) d7_done
from all_user t1
     left join course t2
     on t1.member_id = t2.member_id
group by special_id
;
drop table if exists pay_num;
create temporary table pay_num as

select t1.special_id
     -- ,department
     -- ,user_group
     -- ,sales_id
     , sum(case when unit_price = 999 then 0.5 else 1 end) as pay_num
     , sum(price)                                          as pay_sum
     , sum(refund_money)                                   as refund_sum
     , sum(if(refund_money > 0 and refund_money not in (4000,2000),case when unit_price = 999 then 0.5 else 1 end,0)) as refund_num
from all_user t1
     join payment t2
     on t1.xe_id = t2.user_id
group by t1.special_id
;
SELECT t0.goods_name
     , t1.user_num
     ,t2.sales_num
     , t2.d0_come
     , t2.d0_done
     , t2.d1_come
     , t2.d1_done
     , t2.d2_come
     , t2.d2_done
     , t2.d3_come
     , t2.d3_done
     , t2.d4_come
     , t2.d4_done
     , t2.d5_come
     , t2.d5_done
     , t2.d6_come
     , t2.d6_done
     , t2.d7_come
     , t2.d7_done
     , t1.ticket_num
     , t1.form_num
     , t1.wx_num
     , t1.wx_single_num
     , t3.pay_num
     , concat(round(t3.pay_num / t1.user_num * 100, 2), '%')   as conv_rate
     , t3.pay_sum
     , t3.refund_num
     , concat(round(t3.refund_num / t3.pay_num * 100, 2), '%') as refund_rate
FROM special t0
     LEFT JOIN user_num t1
     ON t1.special_id = t0.special_id
     LEFT JOIN course_num t2
     ON t2.special_id = t0.special_id
     LEFT JOIN pay_num t3
     ON t3.special_id = t0.special_id
where t0.goods_name not like '%测试%'
;

select s.goods_name,a.xe_id,a.member_id
from all_user a
    left join special s on a.special_id = s.special_id
where s.goods_name not like '%测试%'