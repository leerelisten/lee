-- set hive.execution.engine = tez;
WITH special AS
(
	SELECT  xe_id AS special_id
	       ,goods_name
	       ,price_high
	FROM dw.tdlive_xiaoe_special
	WHERE is_deleted = '0'
	AND xe_app_id = 'appcafhwq5q8671'
	AND resource_type IN ('6', '100006')
	AND substr(goods_name,2,6) >= '240926'
	and substr(goods_name,2,6) <= '241024'
)
-- , new_user AS
-- (
-- 	SELECT  id
-- 	       ,xe_id
-- 	       ,special_id
-- 	       ,department
-- 	       ,user_group
-- 	       ,sales_id
-- 	       ,is_get_ticket
-- 	       ,h5_id
-- 	       ,platform
-- 	FROM dw.tdlive_xiaoe_member
-- 	WHERE xe_app_id = 'appcafhwq5q8671'
-- 	AND special_id IN ( SELECT special_id FROM special)
-- -- 	ORDER BY created_at desc, department asc, user_group ASC
-- ), temp_user AS
-- (
-- 	SELECT  m.id
-- 	       ,m.xe_id
-- 	       ,m.special_id
-- 	       ,s.department
-- 	       ,s.user_group
-- 	       ,m.sales_id
-- 	       ,m.is_get_ticket
-- 	       ,m.h5_id
-- 	       ,m.platform
-- 	FROM dw.tdlive_place_member m
-- 	LEFT JOIN dw.tdlive_place_order o
-- 	ON m.id = o.member_id
-- 	LEFT JOIN dw.tdlive_xiaoe_member xm
-- 	ON xm.id = m.id
-- 	LEFT JOIN dw.tdlive_place_sales s
-- 	ON s.id = m.sales_id
-- 	WHERE m.mobile <> ''
-- 	AND m.special_id IN ( SELECT special_id FROM special)
-- 	AND o.special_id IN ( SELECT special_id FROM special)
-- 	AND xm.id is null
-- 	AND trade_state = 'PREPARE'
-- 	ORDER BY m.id DESC
-- )
--  , all_user AS
-- (
-- 	SELECT  *
-- 	FROM new_user
-- 	UNION ALL
-- 	SELECT  *
-- 	FROM temp_user
-- )
,all_user as
(
	select 	 a.member_id
			    ,b.xe_id
			    ,a.special_id
			    ,a.department
			    ,a.user_group
			    ,a.sales_id
			    ,b.is_get_ticket
			    ,a.h5_id
			    ,a.platform
	from dw.tdlive_place_order a
  left join dw.tdlive_place_member b
  on a.member_id = b.id
	where a.trade_state in ('SUCCESS','PREPARE')
  and a.member_status = 1
	and a.sales_id > 0
  and a.special_id in (select special_id from special)
)
, course AS
(
	SELECT  a.id
	       ,a.member_id
	       ,a.resource_id
	       ,a.total_play_time
	       ,a.sale_status
	       ,b.title
	       ,b.alive_start_at
	       ,b.alive_stop_at
         ,xs.label_name
	FROM dw.tdlive_xiaoe_special_course a
	LEFT JOIN dw.tdlive_xiaoe_live b
	ON a.resource_id = b.xe_id
  left join dw.tdlive_xiaoe_special xs
  on xs.xe_id = b.xe_id
	WHERE a.special_xe_id IN ( SELECT special_id FROM special)
	AND a.total_play_time >= 60
	AND b.title LIKE '%第%'
	AND a.member_id IN ( SELECT member_id FROM all_user)
) , payment AS
(
	SELECT  price
	       ,refund_money
	       ,order_state
	       ,order_type
	       ,parent_orderno
	       ,xe_app_id
         ,user_id
         ,owner_class
	FROM dw.tdlive_xiaoe_order
	WHERE user_id IN ( SELECT xe_id FROM all_user)
	AND resource_type IN ('6', '100006', '8', '100008')
	AND xiaoe_order_type <> '开放API导入订单'
	AND order_state IN ('1', '11', '10')
  -- and special_id in ( select xe_id from tdlive_xiaoe_special where goods_name like '%筑基%' )
  and owner_class in ( select special_id from all_user )
	AND price > '100'
)
,user_num as
(SELECT  special_id
      --  ,department
      --  ,user_group
      --  ,sales_id
       ,COUNT(distinct if(platform <> 'share',member_id,null)) AS user_num
       ,COUNT(distinct if(is_get_ticket = 2,member_id,null)) as ticket_num
FROM all_user
group by special_id
)
,coure_num as
(
  select special_id
        -- ,department
        -- ,user_group
        -- ,sales_id
        ,sum(if(label_name = 'D1' and t2.member_id is not null,1,0)) d1_come
        ,sum(if(label_name = 'D1' and t2.member_id is not null and total_play_time/(unix_timestamp(alive_stop_at)-unix_timestamp(alive_start_at))>=0.6,1,0)) d1_done
        ,sum(if(label_name = 'D2' and t2.member_id is not null,1,0)) d2_come
        ,sum(if(label_name = 'D2' and t2.member_id is not null and total_play_time/(unix_timestamp(alive_stop_at)-unix_timestamp(alive_start_at))>=0.6,1,0)) d2_done
        ,sum(if(label_name = 'D3' and t2.member_id is not null,1,0)) d3_come
        ,sum(if(label_name = 'D3' and t2.member_id is not null and total_play_time/(unix_timestamp(alive_stop_at)-unix_timestamp(alive_start_at))>=0.6,1,0)) d3_done
        ,sum(if(label_name = 'D4' and t2.member_id is not null,1,0)) d4_come
        ,sum(if(label_name = 'D4' and t2.member_id is not null and total_play_time/(unix_timestamp(alive_stop_at)-unix_timestamp(alive_start_at))>=0.6,1,0)) d4_done
        ,sum(if(label_name = 'D5' and t2.member_id is not null,1,0)) d5_come
        ,sum(if(label_name = 'D5' and t2.member_id is not null and total_play_time/(unix_timestamp(alive_stop_at)-unix_timestamp(alive_start_at))>=0.6,1,0)) d5_done
  from all_user t1
  left join course t2
  on t1.member_id = t2.member_id
  group by special_id
)
,pay_num as
(
  select t1.special_id
        -- ,department
        -- ,user_group
        -- ,sales_id
        ,sum(case when price in (999,3999) then 0.5 when price in (1980,5980) then 1 end) as pay_num
        ,sum(case when price in (999,3999) then 999 when price in (1980,5980) then 1980 end) as pay_sum
        ,sum(case when price in (999,3999) and price - refund_money/100 = 0 then 0.5 when price in (1980,5980) and price - refund_money/100 = 0 then 1 end) as refund_num
  from all_user t1
  join payment t2
  on t1.xe_id = t2.user_id
  group by t1.special_id
)
SELECT  t0.goods_name
       ,t1.user_num
       ,t2.d1_come
       ,t2.d1_done
       ,t2.d2_come
       ,t2.d2_done
       ,t2.d3_come
       ,t2.d3_done
       ,t2.d4_come
       ,t2.d4_done
       ,t2.d5_come
       ,t2.d5_done
       ,t1.ticket_num
       ,t3.pay_num
       ,concat(round(t3.pay_num/t1.user_num*100,2),'%') as conv_rate
	     ,t3.pay_sum
       ,t3.refund_num
       ,concat(round(t3.refund_num/t3.pay_num*100,2),'%') as refund_rate
FROM special t0
LEFT JOIN user_num t1
ON t1.special_id = t0.special_id
LEFT JOIN coure_num t2
ON t2.special_id = t0.special_id
LEFT JOIN pay_num t3
ON t3.special_id = t0.special_id