SET hive.execution.engine = tez;
WITH tab_1 AS
(
	SELECT  id
	       ,goods_name
	       ,split(regexp_replace(name,'[0-9]',''),'_')[0] AS name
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
			WHERE to_date(created_at) >= '2023-03-01' 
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
		FROM dw.tdlive_place_member t1  --临时用户池
		LEFT JOIN dw.tdlive_place_order t2
		ON t2.member_id = t1.id
		LEFT JOIN dw.tdlive_xiaoe_special t3
		ON t1.special_id = t3.xe_id
		LEFT JOIN dw.tdlive_place_sales t4
		ON t1.sales_id = t4.id
		WHERE t2.trade_state = 'PREPARE'
		AND t1.mobile <> ''
		AND to_date(t1.created_at) >= '2023-03-01' 
	) tt
	GROUP BY  id
	         ,goods_name
	         ,split(regexp_replace(name,'[0-9]',''),'_')[0]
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
	SELECT  b.id, onum, pnum
	FROM
	(
		SELECT  t1.user_id
				,SUM(t2.onum) AS onum
				,SUM(t2.pnum) AS pnum
		FROM dw.tdlive_xiaoe_order t1 
			LEFT JOIN
			(
				SELECT  xe_id
					   ,CASE WHEN goods_name LIKE '%28天%' THEN 1.0
							 WHEN goods_name LIKE '%21天%' THEN 0.5 END AS onum
					   ,CASE WHEN goods_name LIKE '%28天%' THEN 1980
							 WHEN goods_name LIKE '%21天%' THEN 999 END AS pnum
				FROM dw.tdlive_xiaoe_special
				WHERE goods_name LIKE '%武当%筑基营%'
				AND goods_name not LIKE '%定金%'
				AND price_high > 19900 
			) t2 ON t1.resource_id = t2.xe_id
		WHERE to_date(t1.pay_time) <= date_sub(current_date, 1)
		AND t1.resource_type IN (6, 8, 100008)
		AND t1.order_state IN (1, 10, 11)
		AND t1.xiaoe_order_type != '开放API导入订单'
		GROUP BY  user_id
	) a
	JOIN
	(
		SELECT  xe_id
		       ,id
		FROM dw.tdlive_xiaoe_member
		GROUP BY  xe_id
		         ,id
	) b ON a.user_id = b.xe_id
	GROUP BY  b.id, onum, pnum	
) , tab_4 AS
(
	SELECT  d_date
	       ,d_cat
	       ,d_platform_big
	       --,d_pos
	       ,SUM(m_cost) sum_1 --账面消耗
	       ,SUM(m_cost_real) sum_2 --实际消耗
	       ,SUM(m_dv) sum_3 --曝光
	       ,SUM(m_ck) sum_4 --点击
	FROM da.da_course_adid_cac
	WHERE d_date >= '2024-03-01'
	AND m_cost > 0
	AND d_cat = '太极'
	GROUP BY  d_date
	         ,d_cat
	         ,d_platform_big
	         --,d_pos
) , r1 AS
(
	SELECT  to_date(created_at)                                                                       AS day1
	       ,CASE WHEN t1.platform = 'baidu' THEN '百度'
	             WHEN t1.platform = 'douyin' THEN '抖音'
	             WHEN t1.platform = 'kuaishou' THEN '快手'
	             WHEN t1.platform IN ('wx','wxpcad','tencent','wxyoulianghui') THEN '腾讯' END AS platform_1
	       ,COUNT(t1.id)                                                                                AS user_num
	       ,SUM(if(t2.id is not null,t2.onum,0))                                                        AS pay_num   -- ,SUM(if(t2.id is not null,1,0)) AS pay_num
	       ,SUM(if(t2.id is not null,t2.pnum,0))                                                        AS pay_sum		  
	FROM tab_1 t1
	LEFT JOIN tab_3 t2
	ON t1.id = t2.id
	WHERE concat(t1.goods_name, '_', t1.name) IN ( SELECT concat(goods_name, '_', name) name_1 FROM tab_2)
	AND goods_name LIKE '【%期】%武当%'
	AND t1.platform IN ('baidu', 'douyin', 'kuaishou', 'wx', 'wxpcad', 'tencent','wxyoulianghui')  -- 20240712东雷注：platform新增wxyoulianghui
	GROUP BY  to_date(created_at)
	         ,CASE WHEN t1.platform = 'baidu' THEN '百度'
	               WHEN t1.platform = 'douyin' THEN '抖音'
	               WHEN t1.platform = 'kuaishou' THEN '快手'
	               WHEN t1.platform IN ('wx','wxpcad', 'tencent','wxyoulianghui') THEN '腾讯' END
)
SELECT  r1.*
       ,r2.sum_1, r2.sum_2, r2.sum_3, r2.sum_4
FROM r1
LEFT JOIN tab_4 r2
ON r1.day1 = r2.d_date AND r1.platform_1 = r2.d_platform_big