SET hive.execution.engine = tez;
WITH tab_1 AS
(
	SELECT  id
	       ,goods_name
	       ,name
	       ,unionid
	       ,platform
	       ,MIN(created_at) created_at
	FROM
	(
		SELECT  t1.id
		       ,t2.goods_name
		       ,t3.name
		       ,t1.unionid
		       ,t1.created_at
		       ,t1.platform
		FROM
		(
			SELECT  id
			       ,sales_id
			       ,special_id
			       ,unionid
			       ,created_at
			       ,platform
			FROM dw.tdlive_xiaoe_member -- CRM-用户管理
			WHERE to_date(created_at) >= '2023-01-01' 
		) t1
		LEFT JOIN
		(
			SELECT  xe_id
			       ,goods_name
			FROM dw.tdlive_xiaoe_special
		) t2
		ON t1.special_id = t2.xe_id
		LEFT JOIN
		(
			SELECT  id
			       ,name
			FROM dw.tdlive_place_sales
		) t3
		ON t1.sales_id = t3.id
		WHERE substr(trim(t2.goods_name), 2, 6) >= '240101' 
		UNION ALL
		SELECT  t1.id
		       ,t3.goods_name
		       ,t4.name
		       ,t1.unionid
		       ,t1.created_at
		       ,t1.platform
		FROM dw.tdlive_place_member t1
		LEFT JOIN dw.tdlive_place_order t2
		ON t2.member_id = t1.id
		LEFT JOIN dw.tdlive_xiaoe_special t3
		ON t1.special_id = t3.xe_id
		LEFT JOIN dw.tdlive_place_sales t4
		ON t1.sales_id = t4.id
		WHERE t2.trade_state = 'PREPARE'
		AND t1.mobile <> ''
		AND substr(trim(t3.goods_name), 2, 6) >= '240101' 
	) tt
	GROUP BY  id
	         ,goods_name
	         ,name
	         ,unionid
	         ,platform
), tab_2 AS
(
	SELECT  goods_name
	       ,name
	FROM tab_1
	GROUP BY  goods_name
	         ,name
	HAVING COUNT(id) > 40
) , tab_3 AS
(
	SELECT  b.id
	FROM
	(
		SELECT  user_id
		FROM dw.tdlive_xiaoe_order
		WHERE to_date(pay_time) <= date_sub(current_date, 1)
		AND resource_type IN (6, 8, 100008)
		AND order_state IN (1, 10, 11)
		AND xiaoe_order_type != '开放API导入订单'
		AND resource_id IN ( SELECT xe_id FROM dw.tdlive_xiaoe_special WHERE goods_name LIKE '%武当%28天%' AND price_high > 19900 )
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
) , tab_4 AS
(
	SELECT  d_goods_name_period
	       ,d_platform_big
	       ,SUM(if(m_cost_real > 0,m_cost_real,0)) AS cost
	FROM app.c_app_course_roi_behavior_by_period_add_olduser
	WHERE dt = date_sub(current_date, 1)
	AND d_grouptype = '3_期次x品类x渠道'
	AND d_cat = '太极'
	GROUP BY  d_goods_name_period
	         ,d_platform_big
) , r1 AS
(
	SELECT  t1.goods_name
	       ,CASE WHEN t1.platform = 'baidu' THEN '百度'
	             WHEN t1.platform = 'douyin' THEN '抖音'
	             WHEN t1.platform = 'kuaishou' THEN '快手'
	             WHEN t1.platform IN ('wx','wxpcad','manual','tencent','wxyoulianghui') THEN '腾讯' END AS platform_1
	       ,COUNT(t1.id)                                                                              AS user_num
	       ,SUM(if(t2.id is not null,1,0))                                                            AS pay_num
	FROM tab_1 t1
	LEFT JOIN tab_3 t2
	ON t1.id = t2.id
	WHERE concat(t1.goods_name, '_', t1.name) IN ( SELECT concat(goods_name, '_', name) name_1 FROM tab_2)
	AND goods_name LIKE '【%期】%武当%'
	AND t1.platform IN ('baidu', 'douyin', 'kuaishou', 'wx', 'wxpcad', 'manual', 'tencent')
	GROUP BY  goods_name
	         ,CASE WHEN t1.platform = 'baidu' THEN '百度'
	             WHEN t1.platform = 'douyin' THEN '抖音'
	             WHEN t1.platform = 'kuaishou' THEN '快手'
	             WHEN t1.platform IN ('wx','wxpcad','manual','tencent','wxyoulianghui') THEN '腾讯' END
)
SELECT  r1.*
       ,r2.cost
FROM r1
LEFT JOIN tab_4 r2
ON r1.goods_name = r2.d_goods_name_period AND r1.platform_1 = r2.d_platform_big