select
"期次"
,"渠道"
,"版位"
,"加微或有手机号总例子"
,"加微且支付0元 或 有手机号且支付1元总例子"
,"支付1元且有手机号总例子"
,"支付0元且添加微信总例子"
,"总退款例子"
,"24小时内未添加微信退款例子"
,"重复报名退款例子"
,"重复报名退款占比总例子"
,"未添加微信退款占比总例子";

set hive.execution.engine=tez;

with t1 as (
select    
		    d_goods_name_period   period--期次 
           ,d_platform_big        platform   -- 渠道
		   ,d_pos                 pos --版位
           ,count(distinct id ) user_1 ---支付1元且有手机号总例子数   
           from dw.tdlive_place_member_parse
           where (length(trim(mobile)) = 11) is not null  
		   and d_if1yuan_order  = 1 
           and dt=date_sub(current_date,1)
           and d_created_dt >= '2023-09-19' and d_created_dt<=date_sub(current_date,1)
		   group by   d_goods_name_period--期次 
                      ,d_platform_big-- 渠道
		              ,d_pos--版位 
					  )
,t2 as (
select 
		    a.d_goods_name_period   period--期次 
           ,a.d_platform_big        platform  -- 渠道
		   ,a.d_pos                 pos --版位
		   ,count(distinct a.id ) user_2--支付0元且添加微信总例子数
        from 
		(select
		id
		,h5_id
		,d_goods_name_period
		,d_platform_big
		,d_pos
		from dw.tdlive_place_member_parse
		where dt=date_sub(current_date,1)
		and d_created_dt >= '2023-09-19' 
		and d_created_dt<=date_sub(current_date,1)
		and d_ifwx_12days = 1) a
		
		inner join 
		(
        select id
        from dw.tdlive_place_h5	
		where price= 0 ) b
		on a.h5_id=b.id 
		group by a.d_goods_name_period , a.d_platform_big, a.d_pos
		)
		
		
,t3 as (
select 
            a.d_goods_name_period   period--期次 
           ,a.d_platform_big        platform  -- 渠道
		   ,a.d_pos                 pos --版位  
           ,count(distinct if((((length(trim(a.mobile)) = 11) is not null  and  a.d_if1yuan_order  = 1) 
		    OR  (a.d_ifwx_12days = 1 and b.price= 0)),a.id,null)) user_3 --有手机号且支付1元 或 加微且支付0元总例子数
           from 
		   (select
		   id
		   ,h5_id
		   ,d_goods_name_period
		   ,d_platform_big
		   ,d_pos
		   ,mobile
		   ,d_ifwx_alldays
		   ,d_ifwx_12days
		   ,d_if1yuan_order 
		   from dw.tdlive_place_member_parse
           where dt=date_sub(current_date,1)
		   and d_created_dt >= '2023-09-19' 
		   and d_created_dt<=date_sub(current_date,1)
		   ) a
		   full join 
		   (select
		   id
		   ,price
		   from dw.tdlive_place_h5
 		    )   b
		   on a.h5_id=b.id
		   group by a.d_goods_name_period ,a.d_platform_big ,a.d_pos
		   )
	  

			
,t4 as (
select
		         d_goods_name_period  period--期次 
                 ,d_platform_big      platform   -- 渠道
		         ,d_pos               pos --版位
				 ,count( distinct member_id) user_4 ---总退款例子数
		from 
		(select 
		member_id
		from dw.tdlive_place_order 
		where updated_at >= '2023-09-19' and updated_at<=date_sub(current_date,1)
		and refunds=1)  a
		left join  
		(select    
           id
		   ,d_goods_name_period--期次 
           ,d_platform_big-- 渠道
		   ,d_pos--版位 
from dw.tdlive_place_member_parse
where ((length(trim(mobile)) = 11) is not null  
OR d_ifwx_12days = 1 )
and dt=date_sub(current_date,1)
and d_created_dt >= '2023-09-19' and d_created_dt<=date_sub(current_date,1)
   )  b on a.member_id = b.id 
		group by  d_goods_name_period--期次 
                 ,d_platform_big-- 渠道
		         ,d_pos--版位
		)

				
	

 ,t5 as (
select 
           d_goods_name_period      period--期次 
           ,d_platform_big          platform   -- 渠道
		   ,d_pos                   pos --版位
		   ,count( distinct member_id) user_5 --24小时内未添加微信退款例子数
 from 
	(select 
		member_id
		from dw.tdlive_place_order 
		where updated_at >= '2023-09-19' and updated_at<=date_sub(current_date,1)
		and refunds=1)  a
		inner join
        	(select    
           id
		   ,d_goods_name_period--期次 
           ,d_platform_big-- 渠道
		   ,d_pos--版位 
from dw.tdlive_place_member_parse
where (length(trim(mobile)) = 11) is not null   
and d_ifwx_alldays = 0 
and dt=date_sub(current_date,1)
and d_created_dt >= '2023-09-19' and d_created_dt<=date_sub(current_date,1)
   ) b 
		on a.member_id = b.id  
		group by d_goods_name_period--期次 
           ,d_platform_big-- 渠道
		   ,d_pos--版位 
		)
		
,t6	as 	(
select    
		    d_goods_name_period   period--期次 
           ,d_platform_big        platform   -- 渠道
		   ,d_pos                 pos --版位
           ,count(distinct id ) user_6 ---有手机号或加V总例子数   
           from dw.tdlive_place_member_parse
           where ((length(trim(mobile)) = 11) is not null  OR d_ifwx_12days = 1 )
           and dt=date_sub(current_date,1)
           and d_created_dt >= '2023-09-19' and d_created_dt<=date_sub(current_date,1)
		   group by   d_goods_name_period--期次 
                      ,d_platform_big-- 渠道
		              ,d_pos--版位 
					  )
select 
t6.period
,t6.platform
,t6.pos
,sum(user_6) user_6 --加微或有手机号总例子数
,sum(user_3) user_3 --加微且支付0元或有手机号且支付1元总例子
,sum(user_1) user_1 --支付1元且有手机号总退款例子
,sum(user_2) user_2 --支付0元且添加微信总例子
,sum(user_4) user_4 --总退款例子数
,sum(user_5) user_5 --24小时内未添加微信退款例子数
,sum(user_4)-sum(user_5) user_7 --重复报名退款例子数
,(sum(user_4)-sum(user_5))/sum(user_3) user__8 ---重复报名退款占比总例子
,sum(user_5)/sum(user_1) user_9 -- 未添加微信退款占比总例子
from t6
left join 
t3 
on t6.period =t3.period and  t6.platform=t3.platform and t6.pos=t3.pos 
left join 
t1
on t6.period =t1.period and  t6.platform=t1.platform and t6.pos=t1.pos 
left join 
t2
on  t6.period =t2.period and  t6.platform=t2.platform and t6.pos=t2.pos
left join
t4 
on  t6.period =t4.period and  t6.platform=t4.platform and t6.pos=t4.pos
left join
t5
on  t6.period =t5.period and  t6.platform=t5.platform and t6.pos=t5.pos
group by t6.period,t6.platform,t6.pos


		
		
		
		
		