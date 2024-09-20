SET hive.execution.engine = tez;
WITH tab_1 AS -- 用户基础信息
(
	SELECT  t1.id
	       ,t1.goods_name
		   ,t1.special_id
	       ,split(regexp_replace(t1.name,'[0-9]',''),'_')[0] AS name
	       ,t1.unionid
	       ,t1.platform
	       ,t1.h5_id
	       ,t1.p_source
	       ,concat(live,'-',a_id,'-',form_type) dbt_live_aid_formtype -- 匹配参数
	       ,MIN(t1.created_at) created_at
	FROM
	(
		SELECT  t1.id
		       ,t2.goods_name
		       ,t3.name
		       ,t1.unionid
		       ,t1.created_at
		       ,t1.platform
		       ,t1.h5_id
		       ,t1.p_source
		       ,t1.live
		       ,t1.a_id
		       ,t1.form_type
			     ,t1.special_id
		FROM
		(
			SELECT  id
			       ,sales_id
			       ,special_id
			       ,unionid
			       ,created_at
			       ,platform
			       ,h5_id
			       ,CASE WHEN p_source = '' OR p_source is null THEN '无'  ELSE p_source END p_source --为匹配手工h5维表中的p_source为空的定义为“无”的情况
			       ,CASE WHEN platform = 'douyin' AND report_link LIKE '%live%' THEN 'live'  ELSE '无' END live --为匹配手工h5维表中头条渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
			       ,CASE WHEN platform = 'baidu' THEN CASE
			             WHEN report_link LIKE '%a_id=ss%' THEN 'a_id=ss'
			             WHEN report_link LIKE '%a_id=xxl%' THEN 'a_id=xxl'  ELSE '无' END  ELSE '无' END a_id --为匹配手工h5维表中百度渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
			       ,CASE WHEN platform = 'wx' AND report_link LIKE '%form_type=2%' THEN 'form_type=2'  ELSE '无' END form_type --为匹配手工h5维表中腾讯渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
			FROM dw.tdlive_xiaoe_member -- CRM-用户管理
			WHERE to_date(created_at) >= '2022-01-01' 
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
		WHERE t2.goods_name LIKE '【%期】%武当%'
		AND t2.goods_name not LIKE '%八段%'
		AND t1.sales_id > 0 
		UNION ALL
		SELECT  t1.id
		       ,t3.goods_name
		       ,t4.name
		       ,t1.unionid
		       ,t1.created_at
		       ,t1.platform
		       ,t1.h5_id
		       ,CASE WHEN t1.p_source = '' OR t1.p_source is null THEN '无'  ELSE t1.p_source END p_source --为匹配手工h5维表中的p_source为空的定义为“无”的情况
		       ,CASE WHEN t1.platform = 'douyin' AND t1.report_link LIKE '%live%' THEN 'live'  ELSE '无' END live --为匹配手工h5维表中头条渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
		       ,CASE WHEN t1.platform = 'baidu' THEN CASE
		             WHEN t1.report_link LIKE '%a_id=ss%' THEN 'a_id=ss'
		             WHEN t1.report_link LIKE '%a_id=xxl%' THEN 'a_id=xxl'  ELSE '无' END  ELSE '无' END a_id --为匹配手工h5维表中百度渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
		       ,CASE WHEN t1.platform = 'wx' AND t1.report_link LIKE '%form_type=2%' THEN 'form_type=2'  ELSE '无' END form_type --为匹配手工h5维表中腾讯渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
			   ,t1.special_id
		FROM dw.tdlive_place_member t1
		LEFT JOIN dw.tdlive_place_order t2
		ON t2.member_id = t1.id
		LEFT JOIN dw.tdlive_xiaoe_special t3
		ON t1.special_id = t3.xe_id
		LEFT JOIN dw.tdlive_place_sales t4
		ON t1.sales_id = t4.id
		WHERE t2.trade_state = 'PREPARE'
		AND t1.mobile <> ''
		AND t1.sales_id > 0
		AND to_date(t1.created_at) >= '2022-01-01'
		AND t3.goods_name LIKE '【%期】%武当%'
		AND t3.goods_name not LIKE '%八段%' 
	) t1
	WHERE t1.name is not null
	AND t1.name not LIKE '%测试%'
	GROUP BY  t1.id
	         ,t1.goods_name
			 ,t1.special_id
	         ,split(regexp_replace(t1.name,'[0-9]',''),'_')[0]
	         ,t1.unionid
	         ,t1.platform
	         ,t1.h5_id
	         ,t1.p_source
	         ,concat(live,'-',a_id,'-',form_type)
) , tab_2 AS -- 剔除接量小于40的销售
(
	SELECT  goods_name
	       ,name
	FROM tab_1
	GROUP BY  goods_name
	         ,name
	HAVING COUNT(id) > 40
) , tab_3 AS -- 订单和金额
(
	SELECT  b.id
	       ,owner_class
	       ,pay_num
	       ,pay_sum
	FROM
	(
		SELECT  user_id
		       ,owner_class
		       ,SUM(case WHEN price IN (999,3999) THEN 0.5 WHEN price IN (1980,5980) THEN 1.0 end)  AS pay_num
		       ,SUM(case WHEN price IN (999,3999) THEN 999 WHEN price IN (1980,5980) THEN 1980 end) AS pay_sum
		FROM dw.tdlive_xiaoe_order
		WHERE to_date(pay_time) <= date_sub(current_date, 1)
		AND resource_type IN (6, 100006, 8, 100008)
		AND order_state IN (1, 10, 11)
		AND xiaoe_order_type != '开放API导入订单'
		AND resource_id IN ( SELECT xe_id FROM dw.tdlive_xiaoe_special WHERE goods_name LIKE '%筑基%' AND goods_name not LIKE '%定金%' AND price_high > 19900 )
		GROUP BY  user_id
		         ,owner_class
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
	         ,owner_class
	         ,pay_num
	         ,pay_sum
) , tab_4 AS
(
	SELECT  d_date
	       ,d_cat
	       ,d_platform_big
	       ,d_pos
	       ,CASE WHEN d_linktype LIKE '0元%' THEN '0元'
		             WHEN d_linktype LIKE '1元%' THEN '1元'
		             WHEN d_linktype LIKE '6元%' THEN '6元'
		             WHEN d_linktype LIKE '9.9元%' THEN '9.9元'  ELSE '无' END AS linktype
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
	         ,d_pos
	         ,CASE WHEN d_linktype LIKE '0元%' THEN '0元'
		             WHEN d_linktype LIKE '1元%' THEN '1元'
		             WHEN d_linktype LIKE '6元%' THEN '6元'
		             WHEN d_linktype LIKE '9.9元%' THEN '9.9元'  ELSE '无' END
) , mid AS
(
	SELECT  t1.id
	       ,t1.goods_name
	       ,t1.name
	       ,t1.unionid
	       ,t1.platform
	       ,t1.h5_id
	       ,t1.p_source
	       ,t2.d_pos
	       ,t2.linktype
	       ,t1.created_at
	       ,t1.special_id
	FROM tab_1 t1
	LEFT JOIN
	(
		SELECT  platform --渠道参数
		       ,h5_id
		       ,dbt_live_aid_formtype --组合参数
		       ,platform_type --渠道信息
		       ,d_pos --版位信息
		       ,d_cat --品类信息
		       ,CASE WHEN link_type LIKE '0元%' THEN '0元'
		             WHEN link_type LIKE '1元%' THEN '1元'
		             WHEN link_type LIKE '6元%' THEN '6元'
		             WHEN link_type LIKE '9.9元%' THEN '9.9元'  ELSE '无' END AS linktype --链路类型
		       ,CASE WHEN p_source = '1' THEN '001'
		             WHEN p_source = '2' THEN '002'
		             WHEN p_source = '3' THEN '003'
		             WHEN p_source = '4' THEN '004'
		             WHEN p_source = '5' THEN '005'
		             WHEN p_source = '6' THEN '006'
		             WHEN p_source = '7' THEN '007'
		             WHEN p_source = '8' THEN '008'
		             WHEN p_source = '9' THEN '009'  ELSE p_source END p_source
		FROM dim.tdlive_place_h5_history
		WHERE from_unixtime(unix_timestamp(updated_at, 'yyyy/MM/dd'), 'yyyy-MM-dd') = '2024-05-15' 
	) t2
	ON t1.platform = t2.platform AND t1.h5_id = t2.h5_id AND t1.p_source = t2.p_source AND t1.dbt_live_aid_formtype = t2.dbt_live_aid_formtype
	WHERE t2.h5_id <= '295' 
	UNION ALL
	SELECT  t1.id
	       ,t1.goods_name
	       ,t1.name
	       ,t1.unionid
	       ,t1.platform
	       ,t1.h5_id
	       ,t1.p_source
	       ,t2.d_pos
	       ,t2.linktype
	       ,t1.created_at
	       ,t1.special_id
	FROM tab_1 t1
	LEFT JOIN
	(
		SELECT  h5_id
		       ,category --品类信息
		       ,platform --渠道信息
		       ,platform_section AS d_pos --版位信息
		       ,linktype --链路类型
		FROM
		(
			SELECT  h5_id
			       ,category
			       ,CASE WHEN platform = 'douyin' THEN '抖音'
			             WHEN platform IN ('wx','wxpcad','wxyoulianghui') THEN '腾讯'
			             WHEN platform = 'baidu' THEN '百度'
			             WHEN platform = 'oppo' THEN 'oppo'
			             WHEN platform = 'vivo' THEN 'vivo'
			             WHEN platform = 'kuaishou' THEN '快手'
			             WHEN platform = 'ximalaya' THEN '喜马拉雅'
			             WHEN platform = 'huawei' THEN '华为'
			             WHEN platform = 'feibiao' THEN '非标'
			             WHEN platform = 'sdkjuhe' THEN 'SDK聚合'
			             WHEN platform = 'tangdouapp' THEN '糖豆'
			             WHEN platform = 'share' THEN '前段转介绍'
			             WHEN platform = 'staff_share' THEN '后端转介绍'
			             WHEN platform = 'other' THEN '其他'
			             WHEN platform = 'manual' THEN '导入'  ELSE platform END platform
			       ,CASE WHEN platform_section = '腾讯视频号付费流' THEN '腾讯视频号直播付费流'
			             WHEN platform_section = '腾讯视频号免费流' THEN '腾讯视频号直播免费流'
			             WHEN platform_section = '腾讯视频号直播' THEN '腾讯视频号直播免费流'
			             WHEN platform_section = '腾讯视频号' THEN '腾讯视频号信息流'  ELSE platform_section END platform_section
			       ,concat(CASE WHEN pmod(price,100) = 0 THEN cast(round(price/100,0) AS int) ELSE cast(round(price/100,2) AS string) end,'元') linktype
			       ,ROW_NUMBER() OVER (PARTITION BY h5_id ORDER BY  updated_at DESC) row_1 --取更新后的最新一条
			FROM dw.tdlive_dim_place_h5
			WHERE to_date(created_at) >= '2024-05-15' 
		)tt
		WHERE row_1 = 1 
	)t2
	ON t1.h5_id = t2.h5_id
	WHERE t2.h5_id >= '296' 
) , r1 AS
(
	SELECT  to_date(created_at)                                                                       AS day1
	       ,CASE WHEN t1.platform = 'baidu' THEN '百度'
	             WHEN t1.platform = 'douyin' THEN '抖音'
	             WHEN t1.platform = 'kuaishou' THEN '快手'
	             WHEN t1.platform IN ('wx','wxpcad','manual','tencent','wxyoulianghui') THEN '腾讯' END AS platform_1
	       ,t1.d_pos
	       ,t1.linktype
	       ,COUNT(t1.id)                                                                              AS user_num
	       ,SUM(if(t2.id is not null,t2.pay_num,0))                                                   AS pay_num
	       ,SUM(if(t2.id is not null,t2.pay_sum,0))                                                   AS pay_sum
	FROM mid t1
	LEFT JOIN tab_3 t2
	ON t1.id = t2.id AND t1.special_id = t2.owner_class
	WHERE concat(t1.goods_name, '_', t1.name) IN ( SELECT concat(goods_name, '_', name) name_1 FROM tab_2)
	AND t1.goods_name LIKE '【%期】%武当%'
	AND t1.goods_name not LIKE '%八段%'
	AND t1.platform IN ('baidu', 'douyin', 'kuaishou', 'wx', 'wxpcad', 'manual', 'tencent', 'wxyoulianghui')
	and to_date(created_at)  >= '2024-04-01'
	GROUP BY  to_date(created_at)
	         ,CASE WHEN t1.platform = 'baidu' THEN '百度'
	             WHEN t1.platform = 'douyin' THEN '抖音'
	             WHEN t1.platform = 'kuaishou' THEN '快手'
	             WHEN t1.platform IN ('wx','wxpcad','manual','tencent','wxyoulianghui') THEN '腾讯' END
	         ,d_pos
	         ,t1.linktype
)
SELECT  r1.*
       ,r2.sum_1 -- 账面消耗 
       ,r2.sum_2 -- 实际消耗
       ,r2.sum_3 -- 曝光
       ,r2.sum_4 -- 点击
FROM r1
LEFT JOIN tab_4 r2
ON r1.day1 = r2.d_date AND r1.platform_1 = r2.d_platform_big AND r1.d_pos = r2.d_pos and r1.linktype = r2.linktype