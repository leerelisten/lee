set hive.execution.engine=tez;

WITH t1 as (
select    
		    d_goods_name_period   period--期次 
           ,count(distinct if(((length(trim(mobile)) = 11) is not null and d_if1yuan_order  = 1),id,null)) user_1 ---支付1元且有手机号总例子数  
           ,count(distinct if(d_ifwx_alldays = 1,id,null)) user_2 --12天内主动加微例子数
           from dw.tdlive_place_member_parse
           where dt=date_sub(current_date,1)
           and d_goods_name_period IN('231009期','231011期','231013期','231015期')
		   and d_cat  ='太极'
		   and d_platform_big ='头条'
		   group by d_goods_name_period--期次 
					  	)			  
,t2 as 
(
select    
		    d_goods_name_period   period--期次 
           ,count(distinct a.id) user_3 --销售追回加微例子数
           from (
		   select id
		         ,d_goods_name_period
		   from dw.tdlive_place_member_parse
           where dt=date_sub(current_date,1)
           and d_goods_name_period IN('231009期','231011期','231013期','231015期')
		   and d_cat ='太极'
		   and d_platform_big ='头条'
		   and ((length(trim(mobile)) = 11))is not null
		   and d_if1yuan_order  = 1
		   and d_ifwx_alldays = 0 
		   ) a
		inner join    
	   (
	SELECT  id
	FROM dw.tdlive_place_member_parse
	WHERE dt = date_sub(current_date,1)
	AND d_if1yuan_order = 1
	AND d_goods_name is not null
	AND id not IN ( SELECT id FROM da.da_course_crm_userinfo WHERE dt = date_sub(current_date,1))	   
	) b 
	on a.id = b.id
	group by d_goods_name_period
	)
	
select
	t1.period
	,sum(user_1) user_1
	,sum(user_2) user_2
	,sum(user_3) user_3
	,sum(user_2)/sum(user_1)  user_4
	,sum(user_3)/sum(user_1)  user_5
	from t1 
	left join t2
	on t1.period =t2.period
	group by t1.period