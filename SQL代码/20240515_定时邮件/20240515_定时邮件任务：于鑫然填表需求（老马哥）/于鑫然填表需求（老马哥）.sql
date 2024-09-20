SELECT  "期次"
       ,"例子数"
	   ,"老例子占比"
       ,"50+占比"
       ,"二线以上占比"
       ,"主动加微率"
       ,"问卷填写率"
       ,"主动问卷率"
       ,"D1到课率"
       ,"D1完课率"
       ,"领券率"
       ,"转化率"
;

SET hive.execution.engine = tez;
--目前限制了期次>=240502期，后续可以改成动态时间范围（30天等）
--只统计付费流（目前只有头条直播）例子

WITH douyin_live AS
--筛选所有头条直播版位的用户id和加微状态
(
	SELECT  id
	       ,d_ifwx_alldays
		   ,'new_user' as user_type
	FROM dw.tdlive_place_member_parse
	WHERE dt = date_sub(current_date, 1)
	AND d_pos IN ('头条直播付费流') 
	union ALL
	SELECT  id
       	   ,0 as d_ifwx_alldays
       	   ,'old_user' as user_type
	FROM dw.tdlive_place_member_history_parse
	WHERE dt = date_sub(current_date, 1)
	AND d_pos IN ('头条直播付费流') 
) , user_info AS
--用户id和期次信息，并合并上表的加微状态
(
	SELECT  regexp_replace(trim(goods_name),'【2024','【24') goods_name
	       ,t1.id
	       ,CASE WHEN t1.is_get_ticket = 1 THEN '1否'
	             WHEN t1.is_get_ticket = 2 THEN '2是'  ELSE t1.is_get_ticket END is_get_ticket
	       ,t2.name
	       ,t1.xe_id
	       ,t1.unionid
	       ,t1.platform
	       ,t1.h5_id
	       ,t4.d_ifwx_alldays
	       ,t4.user_type
	FROM dw.tdlive_xiaoe_member t1
	LEFT JOIN dw.tdlive_place_sales t2
	ON t1.sales_id = t2.id
	LEFT JOIN dw.tdlive_xiaoe_special t3
	ON t1.special_id = t3.xe_id
	LEFT JOIN douyin_live t4
	ON t4.id = t1.id
	WHERE t1.xe_app_id IN ('appcafhwq5q8671', 'appkphtrc9e6132')
	AND t3.goods_name LIKE '%知否知否%训练营%'
	AND t3.goods_name not LIKE '%测试%'
	AND t4.id is not null
	AND to_date(concat('20', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 2, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 4, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 6, 2))) >= to_date('2024-05-02') 
	UNION ALL
	--临时用户池中的例子
	SELECT  regexp_replace(trim(goods_name),'【2024','【24') goods_name
	       ,t1.id
	       ,CASE WHEN t1.is_get_ticket = 1 THEN '1否'
	             WHEN t1.is_get_ticket = 2 THEN '2是'  ELSE t1.is_get_ticket END is_get_ticket
	       ,t3.name
	       ,t1.xe_id
	       ,t1.unionid
	       ,t1.platform
	       ,t1.h5_id
	       ,t6.d_ifwx_alldays
	       ,t6.user_type
	FROM dw.tdlive_place_member t1
	LEFT JOIN dw.tdlive_place_order t2
	ON t2.member_id = t1.id
	LEFT JOIN dw.tdlive_place_sales t3
	ON t1.sales_id = t3.id
	LEFT JOIN dw.tdlive_xiaoe_special t4
	ON t1.special_id = t4.xe_id
	LEFT JOIN dw.tdlive_place_h5 t5
	ON t1.h5_id = t5.id
	LEFT JOIN douyin_live t6
	ON t6.id = t1.id
	WHERE t2.trade_state = 'PREPARE'
	AND t1.mobile <> ''
	AND t6.id is not null
	AND t5.bussiness_line IN ('appcafhwq5q8671', 'appkphtrc9e6132')
	AND t4.goods_name LIKE '%知否知否%训练营%'
	AND t4.goods_name not LIKE '%测试%'
	AND to_date(concat('20', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 2, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 4, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 6, 2))) >= to_date('2024-05-02') 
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
		AND to_date(pay_time) >= to_date('2024-05-02')
		AND resource_type IN (6, 8, 100008)
		AND order_state IN (1, 11)
		AND xiaoe_order_type != '开放API导入订单'
		AND resource_id IN ( SELECT xe_id FROM dw.tdlive_xiaoe_special WHERE goods_name LIKE '%形韵课%' AND price_high > 19900 )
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
	AND to_date(concat('20', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 2, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 4, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 6, 2))) >= to_date('2024-05-02') 
	AND goods_name LIKE '%知否知否%训练营%'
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
	       ,ifcome1 ifcome1 --D1到课
	       ,ifok1 ifok1 --D1完课
	FROM da.da_course_user_behavior
	WHERE dt = date_sub(current_date, 1)
	AND to_date(concat('20', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 2, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 4, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 6, 2))) >= to_date('2024-05-02') 
) , tmp AS
--关联上述表格
(
	SELECT  t1.*
	       ,1 AS num --例子数
		   ,if(t1.user_type = 'old_user',1,0) as old_num --老例子
	       ,nvl(t3.if_level2,0) if_level2 --是否二线以上城市
	       ,nvl(t3.if_age50,0) if_age50 --是否50+
	       ,if(t3.id is not null ,1,0) ifcollect --是否填问卷
	       ,if(t2.id is not null,1,0) ifbuy --是否转化
	       ,if(t4.wx = 2,1,0) wx --是否主动加微
	       ,if(t4.collect = 2,1,0) collect --是否主动填问卷
	       ,nvl(t4.ifcome1,0) ifcome1 --D1到课
	       ,nvl(t4.ifok1,0) ifok1 --D1完课
	FROM user_info t1
	LEFT JOIN buycourse t2
	ON t1.id = t2.id
	LEFT JOIN collect t3
	ON t3.id = t1.id
	LEFT JOIN behavior t4
	ON t4.id = t1.id AND t4.goods_name = t1.goods_name
	WHERE t1.name not LIKE '%测试%' 
)
--结果计算
SELECT  goods_name
	   ,sum(num) num --例子数
	   ,sum(old_num)/sum(num) old_rate --老例子占比
       ,SUM(if(if_age50 = 1,1,0))/SUM(num) if_age50 --50+占比，分母为全部例子
       ,SUM(if(if_level2 = 1,1,0))/SUM(num) if_level2 --二线以上城市占比，分母为全部例子
       ,SUM(if(wx = 1,1,0))/SUM(if(d_ifwx_alldays = 1,num,0)) if_wx --主动加微占比，分母为所有加微例子
       ,SUM(if(ifcollect = 1,1,0))/SUM(if(d_ifwx_alldays = 1,num,0)) if_collect --填问卷占比，分母为所有加微例子
       ,SUM(if(collect = 1,1,0))/SUM(if(d_ifwx_alldays = 1,num,0)) collect --主动填问卷占比，分母为所有加微例子
       ,SUM(if(ifcome1 = 1,1,0))/SUM(num) ifcome1 --D1到课率，分母为所有例子
       ,SUM(if(ifok1 = 1,1,0))/SUM(num) ifok1 --D1完课，分母为所有例子
       ,SUM(if(is_get_ticket = '2是',1,0))/SUM(num) if_ticket --领券率，分母为所有例子
       ,SUM(if(ifbuy = 1,1,0))/SUM(num) ifbuy --转化率，分母为所有例子
FROM tmp
GROUP BY  goods_name
;