SET hive.execution.engine = tez;
--只统糖豆app渠道例子

WITH tangdou AS
--筛选所有头条直播版位的用户id和加微状态
(
	SELECT  id
           ,d_pos
	       ,d_ifwx_alldays,d_created_dt
	FROM dw.tdlive_place_member_parse
	WHERE dt = date_sub(current_date, 1)
	AND d_platform_big = '糖豆APP'
) , user_info AS
--用户id和期次信息，并合并上表的加微状态
(
	SELECT  regexp_replace(trim(goods_name),'【2024','【24') goods_name
	       ,t1.id
	       ,CASE WHEN t1.is_get_ticket = 1 THEN '1否'
	             WHEN t1.is_get_ticket = 2 THEN '2是'  ELSE t1.is_get_ticket END is_get_ticket
           ,CASE WHEN t1.wx_relation_status = 1 THEN '1未添加微信'
		         WHEN t1.wx_relation_status = 2 THEN '2已添加微信'
		         WHEN t1.wx_relation_status = 3 THEN '3单向好友'  
		   		 ELSE t1.wx_relation_status END 					wx_relation_status
	       ,t2.name
	       ,t1.xe_id
	       ,t1.unionid
	       ,t1.platform
	       ,t1.h5_id
	       ,t4.d_ifwx_alldays
           ,t4.d_pos
           ,t4.d_created_dt
	FROM dw.tdlive_xiaoe_member t1
	LEFT JOIN dw.tdlive_place_sales t2
	ON t1.sales_id = t2.id
	LEFT JOIN dw.tdlive_xiaoe_special t3
	ON t1.special_id = t3.xe_id
	LEFT JOIN tangdou t4
	ON t4.id = t1.id
	WHERE t1.xe_app_id IN ('appcafhwq5q8671', 'appkphtrc9e6132')
	AND t3.goods_name LIKE '%武当秘传%'
	AND t3.goods_name not LIKE '%测试%'
	AND t4.id is not null
	AND to_date(concat('20', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 2, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 4, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 6, 2))) >= to_date('2024-04-01') 
	UNION ALL
	--临时用户池中的例子
	SELECT  regexp_replace(trim(goods_name),'【2024','【24') goods_name
	       ,t1.id
	       ,CASE WHEN t1.is_get_ticket = 1 THEN '1否'
	             WHEN t1.is_get_ticket = 2 THEN '2是'  ELSE t1.is_get_ticket END is_get_ticket
           ,'空'
	       ,t3.name
	       ,t1.xe_id
	       ,t1.unionid
	       ,t1.platform
	       ,t1.h5_id
	       ,t6.d_ifwx_alldays
           ,t6.d_pos
           ,t6.d_created_dt
	FROM dw.tdlive_place_member t1
	LEFT JOIN dw.tdlive_place_order t2
	ON t2.member_id = t1.id
	LEFT JOIN dw.tdlive_place_sales t3
	ON t1.sales_id = t3.id
	LEFT JOIN dw.tdlive_xiaoe_special t4
	ON t1.special_id = t4.xe_id
	LEFT JOIN dw.tdlive_place_h5 t5
	ON t1.h5_id = t5.id
	LEFT JOIN tangdou t6
	ON t6.id = t1.id
	WHERE t2.trade_state = 'PREPARE'
	AND t1.mobile <> ''
	AND t6.id is not null
	AND t5.bussiness_line IN ('appcafhwq5q8671', 'appkphtrc9e6132')
	AND t4.goods_name LIKE '%武当秘传%'
	AND t4.goods_name not LIKE '%测试%'
	AND to_date(concat('20', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 2, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 4, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 6, 2))) >= to_date('2024-04-01') 
), buycourse AS
--用户id和付费订单，目前均为形韵课订单
(
	SELECT  b.id
	       ,SUM(xe_id_1) xe_id_1
	       ,SUM(a.yuan) yuan
	FROM
	(
		SELECT  user_id
		       ,COUNT(DISTINCT IF(price > 0,xe_id,NULL)) xe_id_1
		       ,SUM(price - refund_money / 100) yuan
		FROM dw.tdlive_xiaoe_order
		WHERE to_date(pay_time) <= date_sub(current_date, 1)
		AND to_date(pay_time) >= to_date('2024-04-01')
		AND resource_type IN (6, 8, 100008)
		AND order_state IN (1, 11)
		AND xiaoe_order_type != '开放API导入订单'
		AND resource_id IN ( SELECT xe_id FROM dw.tdlive_xiaoe_special WHERE goods_name LIKE '%28天%' AND price_high > 19900 )
		GROUP BY  user_id
	) a
	JOIN
	(
		SELECT  xe_id
		       ,id
		FROM dw.tdlive_xiaoe_member
		GROUP BY  xe_id
		         ,id
	) b
	ON a.user_id = b.xe_id
	GROUP BY  b.id
), collect AS
--用户是否为二线城市及以上、用户是否为50+
(
	SELECT  id
	       ,regexp_replace(trim(goods_name),'【2024','【24') goods_name
	       ,MAX(if(collect_city_level IN ('一线城市','新一线城市','二线城市'),1,0)) if_level2
	       ,MAX(if(substr(get_json_object(regexp_replace(extra,'9、您的age区间','age'),'$.age'),0,1) >= 5,1,0)) if_age50
	FROM da.da_course_crm_userinfo
	WHERE dt = date_sub(current_date, 1)
	AND sales_name NOT LIKE '%水军%'
	AND to_date(concat('20', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 2, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 4, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 6, 2))) >= to_date('2024-04-01') 
	AND goods_name LIKE '%武当秘传%'
	AND goods_name not LIKE '%测试%'
	GROUP BY  id
	         ,regexp_replace(trim(goods_name),'【2024','【24')
), behavior AS
--主动加微、主动问卷、D1到课完课信息
(
	SELECT  id
	       ,regexp_replace(trim(goods_name),'【2024','【24') goods_name
	       ,col2 wx --主动加微
	       ,col3 collect --主动问卷
	       ,ifcome1  --D1到课
	       ,ifok1  --D1完课
           ,ifcome2  
	       ,ifok2  
           ,ifcome3  
	       ,ifok3  
           ,ifcome4  
	       ,ifok4  
           ,ifcome5  
	       ,ifok5   
	FROM da.da_course_user_behavior
	WHERE dt = date_sub(current_date, 1)
	AND to_date(concat('20', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 2, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 4, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 6, 2))) >= to_date('2024-04-01') 
) 
-- , tmp AS
--关联上述表格

SELECT  t1.*
       ,1 AS num --例子数
       ,if(t3.id is not null ,1,0) ifcollect --是否填问卷
       ,if(t4.wx = 2,1,0) wx --是否主动加微
       ,if(t4.collect = 2,1,0) collect --是否主动填问卷
       ,nvl(t4.ifcome1,0) ifcome1 --D1到课
       ,nvl(t4.ifok1,0) ifok1 --D1完课
       ,nvl(t4.ifcome2,0) ifcome2 
       ,nvl(t4.ifok2,0) ifok2 
       ,nvl(t4.ifcome3,0) ifcome3 
       ,nvl(t4.ifok3,0) ifok3 
       ,nvl(t4.ifcome4,0) ifcome4 
       ,nvl(t4.ifok4,0) ifok4 
       ,nvl(t4.ifcome5,0) ifcome5 
       ,nvl(t4.ifok5,0) ifok5 
       ,if(t2.id is not null,1,0) ifbuy --是否转化
       ,nvl(t2.yuan,0) price --实付
FROM user_info t1
LEFT JOIN buycourse t2
ON t1.id = t2.id
LEFT JOIN collect t3
ON t3.id = t1.id
LEFT JOIN behavior t4
ON t4.id = t1.id AND t4.goods_name = t1.goods_name
WHERE t1.name not LIKE '%测试%' 

--结果计算
-- SELECT  goods_name
-- 	   ,sum(num) num --例子数
--        ,SUM(if(if_age50 = 1,1,0))/SUM(num) if_age50 --50+占比，分母为全部例子
--        ,SUM(if(if_level2 = 1,1,0))/SUM(num) if_level2 --二线以上城市占比，分母为全部例子
--        ,SUM(if(wx = 1,1,0))/SUM(if(d_ifwx_alldays = 1,num,0)) if_wx --主动加微占比，分母为所有加微例子
--        ,SUM(if(ifcollect = 1,1,0))/SUM(if(d_ifwx_alldays = 1,num,0)) if_collect --填问卷占比，分母为所有加微例子
--        ,SUM(if(collect = 1,1,0))/SUM(if(d_ifwx_alldays = 1,num,0)) collect --主动填问卷占比，分母为所有加微例子
--        ,SUM(if(ifcome1 = 1,1,0))/SUM(num) ifcome1 --D1到课率，分母为所有例子
--        ,SUM(if(ifok1 = 1,1,0))/SUM(num) ifok1 --D1完课，分母为所有例子
--        ,SUM(if(is_get_ticket = '2是',1,0))/SUM(num) if_ticket --领券率，分母为所有例子
--        ,SUM(if(ifbuy = 1,1,0))/SUM(num) ifbuy --转化率，分母为所有例子
-- FROM tmp
-- GROUP BY  goods_name
;