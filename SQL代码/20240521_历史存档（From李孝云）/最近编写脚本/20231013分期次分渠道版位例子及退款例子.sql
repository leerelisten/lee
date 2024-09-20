select
"期次"
,"渠道"
,"版位"
,"总例子数"
,"总退款例子数"
,"未添加微信退款例子"
,"重复报名退款例子"
,"未添加微信退款占比总例子"
,"重复报名退款占比总例子"；

set hive.execution.engine=tez;

with t1 as (
select    
		    d_goods_name_period   period--期次 
           ,d_platform_big        platform   -- 渠道
		   ,d_pos                 pos --版位
           ,count(distinct id ) user_1 ---总例子数   
           from dw.tdlive_place_member_parse
           where ((length(trim(mobile)) = 11) is not null  OR d_ifwx_alldays = 1 )
           and dt=date_sub(current_date,1)
           and d_created_dt >= '2023-09-19' and d_created_dt<=date_sub(current_date,1)
		   group by   d_goods_name_period--期次 
                      ,d_platform_big-- 渠道
		              ,d_pos--版位 
					  )
		   
,t2 as (
        select
		         d_goods_name_period  period--期次 
                 ,d_platform_big      platform   -- 渠道
		         ,d_pos               pos --版位
				 ,count( distinct member_id) user_2 ---总退款例子数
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
OR d_ifwx_alldays = 1 )
and dt=date_sub(current_date,1)
and d_created_dt >= '2023-09-19' and d_created_dt<=date_sub(current_date,1)
   )  b on a.member_id = b.id 
		group by  d_goods_name_period--期次 
                 ,d_platform_big-- 渠道
		         ,d_pos--版位
		)

,t3 as (
       select
	            d_goods_name_period    period--期次 
		        ,d_platform_big        platform   -- 渠道
		        ,d_pos                 pos --版位
				,count( distinct member_id) user_3 --重复报名导致退款例子数
       from
       (select 
		member_id
		from dw.tdlive_place_order 
		where updated_at >= '2023-09-19' and updated_at<=date_sub(current_date,1)
		and refunds=1)  a
		inner join 
        (select
		id
		,d_goods_name_period
		,d_platform_big
		,d_pos 
        from dw.tdlive_place_member_history_parse
        where dt=date_sub(current_date,1)
        and  d_created_dt  <= date_sub(current_date,1)
        ) b on a.member_id = b.id 
		group by d_goods_name_period
		        ,d_platform_big
		        ,d_pos
				)
				
	

 ,t4 as (
 select 
           d_goods_name_period      period--期次 
           ,d_platform_big          platform   -- 渠道
		   ,d_pos                   pos --版位
		   ,count( distinct member_id) user_4 --24小时内未添加微信退款例子数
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
		
select 
t1.period
,t1.platform
,t1.pos
,sum(user_1) user_1 --总例子
,sum(user_2) user_2 --总退款例子
--sum(user_3) user_3
,sum(user_4) user_4 --未添加微信退款例子
--sum(user_3)/sum(user_1) user_5
,sum(user_2)-sum(user_4) user_7 --计算重复退款例子数(总退款例子数-未添加微信且退款)
,sum(user_4)/sum(user_1) user_6 -- 未添加微信退款占比总例子
,(sum(user_2)-sum(user_4))/sum(user_1) user__8 ---重复报名退款占比总例子
from t1
left join 
t2
on t1.period =t2.period and  t1.platform=t2.platform and t1.pos=t2.pos 
left join 
t3
on  t1.period =t3.period and  t1.platform=t3.platform and t1.pos=t3.pos
left join
t4 
on  t1.period =t4.period and  t1.platform=t4.platform and t1.pos=t4.pos
group by t1.period,t1.platform,t1.pos


		
		
		
		
		