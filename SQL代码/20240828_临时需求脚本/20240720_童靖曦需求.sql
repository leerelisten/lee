set hive.execution.engine = tez;
WITH user_info AS -- 用户信息xiaoe_member,place_member+place_order
(
	SELECT  regexp_replace(trim(goods_name),'【2024','【24') goods_name
	       ,t1.id
	       ,CASE WHEN t1.is_get_ticket = 1 THEN '1否'
	             WHEN t1.is_get_ticket = 2 THEN '2是'  ELSE t1.is_get_ticket END is_get_ticket
	       ,split(regexp_replace(t2.name,'[0-9]',''),'_')[0]         AS sales_name
	       ,CASE WHEN t2.department = 100 THEN '其他'
	             WHEN t2.department = 200 THEN '教学服务部'
	             WHEN t2.department = 300 THEN '北京内容'
	             WHEN t2.department = 400 THEN '销售一部'
	             WHEN t2.department = 500 THEN '销售二部'
	             WHEN t2.department = 600 THEN '武汉内容'  ELSE '其他' END AS department
	       ,CASE WHEN t2.user_group = 401 THEN '杨烨A组'
	             WHEN t2.user_group = 402 THEN '叶建民B组'
	             WHEN t2.user_group = 403 THEN '李普球C组'
	             WHEN t2.user_group = 404 THEN '刘坤D组'
	             WHEN t2.user_group = 405 THEN '陈桑榆E组'
	             WHEN t2.user_group = 406 THEN '赵子豪F组'
	             WHEN t2.user_group = 407 THEN '尉中哲G组'
	             WHEN t2.user_group = 408 THEN '夏栋粱H组'
	             WHEN t2.user_group = 409 THEN '黄凯芬I组'
	             WHEN t2.user_group = 410 THEN '金科J组'
	             WHEN t2.user_group = 413 THEN '李京K组(离职)'
	             WHEN t2.user_group = 412 THEN '龙星明L组'
	             WHEN t2.user_group = 414 THEN '向怡M组'
	             WHEN t2.user_group = 415 THEN '尼加提N组'
	             WHEN t2.user_group = 416 THEN '朱宇航P组'
	             WHEN t2.user_group = 417 THEN '鞠超O组'
	             WHEN t2.user_group = 418 THEN '形体组'
	             WHEN t2.user_group = 419 THEN '宋少波Q组'
	             WHEN t2.user_group = 420 THEN '何平R组'
	             WHEN t2.user_group = 421 THEN '王闯S组'
	             WHEN t2.user_group = 422 THEN '吴迎港T组'
	             WHEN t2.user_group = 423 THEN '付世伟U组'
	             WHEN t2.user_group = 424 THEN '红美Y组'
	             WHEN t2.user_group = 425 THEN '李媛V组'
	             WHEN t2.user_group = 426 THEN '许浩X组'
	             WHEN t2.user_group = 427 THEN '艾文佳W组'
	             WHEN t2.user_group = 428 THEN '成冠Z组'
	             WHEN t2.user_group = 429 THEN '曹玉飞A2组'
	             WHEN t2.user_group = 430 THEN '陈靖彪Z组'
	             WHEN t2.user_group = 431 THEN '刘闯A6组'
	             WHEN t2.user_group = 432 THEN '邹娣AA组'
	             WHEN t2.user_group = 433 THEN '王原野W组'
	             WHEN t2.user_group = 434 THEN '董文旗D组'
	             WHEN t2.user_group = 435 THEN '詹微Z组'
	             WHEN t2.user_group = 436 THEN '熊雪亚X组'
	             WHEN t2.user_group = 501 THEN '舞蹈组'
	             WHEN t2.user_group = 502 THEN '钢琴组'
	             WHEN t2.user_group = 503 THEN '张勇小组'
	             WHEN t2.user_group = 504 THEN '余华谦小组'
	             WHEN t2.user_group = 505 THEN '危立聪小组'
	             WHEN t2.user_group = 506 THEN '康鑫组'
	             WHEN t2.user_group = 507 THEN '李树慧组'
	             WHEN t2.user_group = 508 THEN '王文一组'
	             WHEN t2.user_group = 509 THEN '杨西跃组'
	             WHEN t2.user_group = 510 THEN '蒋鹏组'
	             WHEN t2.user_group = 511 THEN '黄家安组'
	             WHEN t2.user_group = 512 THEN '刘洋组'
	             WHEN t2.user_group = 513 THEN '廖成组'
	             WHEN t2.user_group = 514 THEN '孙万军组'
	             WHEN t2.user_group = 515 THEN '周卫组'
	             WHEN t2.user_group = 516 THEN '范铭劲组'
	             WHEN t2.user_group = 517 THEN '聂羽组'
	             WHEN t2.user_group = 518 THEN '沈倩文组'
	             WHEN t2.user_group = 519 THEN '龙泽林组'
	             WHEN t2.user_group = 520 THEN '李铭组'
	             WHEN t2.user_group = 521 THEN '杨俊峰组'
	             WHEN t2.user_group = 522 THEN '吴昊小组'
	             WHEN t2.user_group = 523 THEN '章其明组'
	             WHEN t2.user_group = 524 THEN '杨小浒小组'
	             WHEN t2.user_group = 525 THEN '郑巍槐组'
	             WHEN t2.user_group = 526 THEN '刘雅静组'
	             WHEN t2.user_group = 527 THEN '姜申组'
	             WHEN t2.user_group = 528 THEN '陈雪萍组'  ELSE '其他' END AS user_group
	       ,t1.xe_id
	       ,t1.unionid
	       ,t1.platform
	       ,t1.h5_id
	       ,t1.special_id
          ,case when t1.p_source ='' OR t1.p_source is null then '无'
				  else t1.p_source
			    end p_source
			--为匹配手工h5维表中的p_source为空的定义为“无”的情况
	        ,case when t1.platform ='douyin' and t1.report_link like '%live%' then 'live'
				  else '无'
			end live
			--为匹配手工h5维表中头条渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
		    ,case when t1.platform ='baidu'
		          then
				    case when t1.report_link like '%a_id=ss%' then 'a_id=ss'
		                 when t1.report_link like '%a_id=xxl%' then 'a_id=xxl'
                         else '无' end
                  else '无'
			end a_id
			--为匹配手工h5维表中百度渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
			,case when t1.platform ='wx' and t1.report_link like '%form_type=2%' then 'form_type=2'
				  else '无'
			end form_type
			--为匹配手工h5维表中腾讯渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
	FROM dw.tdlive_xiaoe_member t1
	LEFT JOIN dw.tdlive_place_sales t2
	ON t1.sales_id = t2.id
	LEFT JOIN dw.tdlive_xiaoe_special t3
	ON t1.special_id = t3.xe_id
	WHERE t1.xe_app_id IN ('appcafhwq5q8671', 'appkphtrc9e6132')
	AND t3.goods_name LIKE '%武当秘传%'
	AND t3.goods_name not LIKE '%测试%'
	AND to_date(concat('20', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 2, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 4, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 6, 2))) >= to_date('2024-06-01')
-- 	AND to_date(concat('20', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 2, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 4, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 6, 2))) <= to_date('2024-06-15') 
	UNION ALL
	 --临时用户池中的例子
	SELECT  regexp_replace(trim(goods_name),'【2024','【24') goods_name
	       ,t1.id
	       ,CASE WHEN t1.is_get_ticket = 1 THEN '1否'
	             WHEN t1.is_get_ticket = 2 THEN '2是'  ELSE t1.is_get_ticket END is_get_ticket
	       ,split(regexp_replace(t3.name,'[0-9]',''),'_')[0]         AS sales_name
	       ,CASE WHEN t3.department = 100 THEN '其他'
	             WHEN t3.department = 200 THEN '教学服务部'
	             WHEN t3.department = 300 THEN '北京内容'
	             WHEN t3.department = 400 THEN '销售一部'
	             WHEN t3.department = 500 THEN '销售二部'
	             WHEN t3.department = 600 THEN '武汉内容'  ELSE '其他' END AS department
	       ,CASE WHEN t3.user_group = 401 THEN '杨烨A组'
	             WHEN t3.user_group = 402 THEN '叶建民B组'
	             WHEN t3.user_group = 403 THEN '李普球C组'
	             WHEN t3.user_group = 404 THEN '刘坤D组'
	             WHEN t3.user_group = 405 THEN '陈桑榆E组'
	             WHEN t3.user_group = 406 THEN '赵子豪F组'
	             WHEN t3.user_group = 407 THEN '尉中哲G组'
	             WHEN t3.user_group = 408 THEN '夏栋粱H组'
	             WHEN t3.user_group = 409 THEN '黄凯芬I组'
	             WHEN t3.user_group = 410 THEN '金科J组'
	             WHEN t3.user_group = 413 THEN '李京K组(离职)'
	             WHEN t3.user_group = 412 THEN '龙星明L组'
	             WHEN t3.user_group = 414 THEN '向怡M组'
	             WHEN t3.user_group = 415 THEN '尼加提N组'
	             WHEN t3.user_group = 416 THEN '朱宇航P组'
	             WHEN t3.user_group = 417 THEN '鞠超O组'
	             WHEN t3.user_group = 418 THEN '形体组'
	             WHEN t3.user_group = 419 THEN '宋少波Q组'
	             WHEN t3.user_group = 420 THEN '何平R组'
	             WHEN t3.user_group = 421 THEN '王闯S组'
	             WHEN t3.user_group = 422 THEN '吴迎港T组'
	             WHEN t3.user_group = 423 THEN '付世伟U组'
	             WHEN t3.user_group = 424 THEN '红美Y组'
	             WHEN t3.user_group = 425 THEN '李媛V组'
	             WHEN t3.user_group = 426 THEN '许浩X组'
	             WHEN t3.user_group = 427 THEN '艾文佳W组'
	             WHEN t3.user_group = 428 THEN '成冠Z组'
	             WHEN t3.user_group = 429 THEN '曹玉飞A2组'
	             WHEN t3.user_group = 430 THEN '陈靖彪Z组'
	             WHEN t3.user_group = 431 THEN '刘闯A6组'
	             WHEN t3.user_group = 432 THEN '邹娣AA组'
	             WHEN t3.user_group = 433 THEN '王原野W组'
	             WHEN t3.user_group = 434 THEN '董文旗D组'
	             WHEN t3.user_group = 435 THEN '詹微Z组'
	             WHEN t3.user_group = 436 THEN '熊雪亚X组'
	             WHEN t3.user_group = 501 THEN '舞蹈组'
	             WHEN t3.user_group = 502 THEN '钢琴组'
	             WHEN t3.user_group = 503 THEN '张勇小组'
	             WHEN t3.user_group = 504 THEN '余华谦小组'
	             WHEN t3.user_group = 505 THEN '危立聪小组'
	             WHEN t3.user_group = 506 THEN '康鑫组'
	             WHEN t3.user_group = 507 THEN '李树慧组'
	             WHEN t3.user_group = 508 THEN '王文一组'
	             WHEN t3.user_group = 509 THEN '杨西跃组'
	             WHEN t3.user_group = 510 THEN '蒋鹏组'
	             WHEN t3.user_group = 511 THEN '黄家安组'
	             WHEN t3.user_group = 512 THEN '刘洋组'
	             WHEN t3.user_group = 513 THEN '廖成组'
	             WHEN t3.user_group = 514 THEN '孙万军组'
	             WHEN t3.user_group = 515 THEN '周卫组'
	             WHEN t3.user_group = 516 THEN '范铭劲组'
	             WHEN t3.user_group = 517 THEN '聂羽组'
	             WHEN t3.user_group = 518 THEN '沈倩文组'
	             WHEN t3.user_group = 519 THEN '龙泽林组'
	             WHEN t3.user_group = 520 THEN '李铭组'
	             WHEN t3.user_group = 521 THEN '杨俊峰组'
	             WHEN t3.user_group = 522 THEN '吴昊小组'
	             WHEN t3.user_group = 523 THEN '章其明组'
	             WHEN t3.user_group = 524 THEN '杨小浒小组'
	             WHEN t3.user_group = 525 THEN '郑巍槐组'
	             WHEN t3.user_group = 526 THEN '刘雅静组'
	             WHEN t3.user_group = 527 THEN '姜申组'
	             WHEN t3.user_group = 528 THEN '陈雪萍组'  ELSE '其他' END AS user_group
	       ,t1.xe_id
	       ,t1.unionid
	       ,t1.platform
	       ,t1.h5_id
	       ,t1.special_id
           ,case when t1.p_source ='' OR t1.p_source is null then '无'
				  else t1.p_source
			    end p_source
			--为匹配手工h5维表中的p_source为空的定义为“无”的情况
	        ,case when t1.platform ='douyin' and t1.report_link like '%live%' then 'live'
				  else '无'
			end live
			--为匹配手工h5维表中头条渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
		    ,case when t1.platform ='baidu'
		          then
				    case when t1.report_link like '%a_id=ss%' then 'a_id=ss'
		                 when t1.report_link like '%a_id=xxl%' then 'a_id=xxl'
                         else '无' end
                  else '无'
			end a_id
			--为匹配手工h5维表中百度渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
			,case when t1.platform ='wx' and t1.report_link like '%form_type=2%' then 'form_type=2'
				  else '无'
			end form_type
			--为匹配手工h5维表中腾讯渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
	FROM dw.tdlive_place_member t1
	LEFT JOIN dw.tdlive_place_order t2
	ON t2.member_id = t1.id
	LEFT JOIN dw.tdlive_place_sales t3
	ON t1.sales_id = t3.id
	LEFT JOIN dw.tdlive_xiaoe_special t4
	ON t1.special_id = t4.xe_id
	LEFT JOIN dw.tdlive_place_h5 t5
	ON t1.h5_id = t5.id
	WHERE t2.trade_state = 'PREPARE'
	AND t1.mobile <> ''
	AND t5.bussiness_line IN ('appcafhwq5q8671', 'appkphtrc9e6132')
	AND t4.goods_name LIKE '%武当秘传%'
	AND t4.goods_name not LIKE '%测试%'
	AND to_date(concat('20', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 2, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 4, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 6, 2))) >= to_date('2024-06-01')
-- 	AND to_date(concat('20', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 2, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 4, 2), '-', substr(regexp_replace(trim(goods_name), '【2024', '【24'), 6, 2))) <= to_date('2024-06-15') 
) 
, user_behavior AS -- 用户行为，到课完课、加微问卷
(
	SELECT  id
	       ,goods_id
	       ,ifcollect
	       ,col2 wx --主动加微
	       ,col3 collect --主动问卷
	       ,ifcome0
	       ,ifok0
	       ,ifcome1
	       ,ifok1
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
	AND id IN ( SELECT id FROM user_info) 
) 
, buy_course AS --正价课订单
(
	SELECT  b.id
	       ,owner_class
	       ,onum
	       ,pnum
	FROM
	(
		SELECT  t1.user_id
		       ,t1.owner_class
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
		) t2
		ON t1.resource_id = t2.xe_id
		WHERE to_date(pay_time) <= date_sub(current_date, 1)
		AND to_date(pay_time) >= '2024-01-01'
		AND resource_type IN (6, 100006, 8, 100008)
		AND order_state IN (1, 10, 11)
		AND xiaoe_order_type != '开放API导入订单'
		GROUP BY  user_id
		         ,owner_class
	) a
	LEFT JOIN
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
	         ,onum
	         ,pnum
)
, new_user_parse AS -- 用户解析表，获取用户的版位、价格、加微状态
(
	SELECT  id
	       ,CASE WHEN d_link_type_v2 LIKE '0元%' THEN '0元'
	             WHEN d_link_type_v2 LIKE '1元%' THEN '1元'
	             WHEN d_link_type_v2 LIKE '6元%' THEN '6元'
	             WHEN d_link_type_v2 LIKE '9.9元%' THEN '9.9元'  ELSE '无' END AS linktype
	       ,d_ifwx_alldays
	       ,d_pos
	       ,d_created_dt
	FROM dw.tdlive_place_member_parse
	WHERE dt = date_sub(current_date, 1)
	AND id IN ( SELECT id FROM user_info) 
)
, old_user_parse AS -- 老用户解析表，获取用户的版位、价格、加微状态
(
	SELECT  t1.id
	       ,CASE WHEN t1.d_link_type_v2 LIKE '0元%' THEN '0元'
	             WHEN t1.d_link_type_v2 LIKE '1元%' THEN '1元'
	             WHEN t1.d_link_type_v2 LIKE '6元%' THEN '6元'
	             WHEN t1.d_link_type_v2 LIKE '9.9元%' THEN '9.9元'  ELSE '无' END AS linktype
	       ,0
	       ,t1.d_pos
	       ,t1.d_created_dt
	FROM dw.tdlive_place_member_history_parse t1
	LEFT JOIN
	(
		SELECT  id
		FROM new_user_parse
	) t2
	ON t1.id = t2.id
	WHERE t1.dt = date_sub(current_date, 1)
	AND t1.id IN ( SELECT id FROM user_info)
	AND t2.id is null 
) 
, user_price AS -- 合并用户的版位、价格、加微状态
(
	SELECT  *
	FROM new_user_parse
	UNION ALL
	SELECT  *
	FROM old_user_parse
) 
, mid AS
(
	SELECT  t1.goods_name -- 专栏
	       ,t1.id -- 用户ID
	       ,t1.is_get_ticket -- 是否领券
	       ,t1.sales_name -- 销售姓名
	       ,t1.department -- 部门
	       ,t1.user_group -- 组
	       ,t1.xe_id -- 用户小鹅通ID
	       ,t1.unionid -- 微信unionid
	       ,t1.platform --渠道
	       ,t1.h5_id
	       ,t1.special_id -- 专栏id
	       ,t4.d_ifwx_alldays -- 是否加微
	       ,t2.ifcollect -- 填问卷
	       ,t2.wx -- 主动加微
	       ,t2.collect -- 主动问卷
	       ,t2.ifcome0
	       ,t2.ifok0
	       ,t2.ifcome1
	       ,t2.ifok1
	       ,t2.ifcome2
	       ,t2.ifok2
	       ,t2.ifcome3
	       ,t2.ifok3
	       ,t2.ifcome4
	       ,t2.ifok4
	       ,t2.ifcome5
	       ,t2.ifok5
	       ,nvl(t3.onum,0) onum
	       ,nvl(t3.pnum,0) pnum
	       ,t4.linktype -- 1元/0元
	       ,t4.d_pos -- 版位
	       ,t4.d_created_dt -- 领课日期
           ,t1.p_source
           ,concat(live,'-',a_id,'-',form_type) dbt_live_aid_formtype -- 匹配参数
	FROM user_info t1
	LEFT JOIN user_behavior t2
	ON t1.id = t2.id AND t1.special_id = t2.goods_id
	LEFT JOIN buy_course t3
	ON t1.id = t3.id AND t1.special_id = t3.owner_class
	LEFT JOIN user_price t4
	ON t1.id = t4.id
)
, mid_v1 as -- 关联手工维表
(
    select t1.goods_name -- 专栏
	       ,t1.id -- 用户ID
	       ,t1.is_get_ticket -- 是否领券
	       ,t1.sales_name -- 销售姓名
	       ,t1.department -- 部门
	       ,t1.user_group -- 组
	       ,t1.xe_id -- 用户小鹅通ID
	       ,t1.unionid -- 微信unionid
	       ,t1.platform --渠道
	       ,t1.h5_id
	       ,t1.special_id -- 专栏id
	       ,t1.d_ifwx_alldays -- 是否加微
	       ,t1.ifcollect -- 填问卷
	       ,t1.wx -- 主动加微
	       ,t1.collect -- 主动问卷
	       ,t1.ifcome0
	       ,t1.ifok0
	       ,t1.ifcome1
	       ,t1.ifok1
	       ,t1.ifcome2
	       ,t1.ifok2
	       ,t1.ifcome3
	       ,t1.ifok3
	       ,t1.ifcome4
	       ,t1.ifok4
	       ,t1.ifcome5
	       ,t1.ifok5
	       ,t1.onum -- 正价课订单数
	       ,t1.pnum -- 正价课金额
	       ,nvl(t1.linktype,t2.linktype) as linktype -- 1元/0元
	       ,nvl(t1.d_pos,t2.d_pos) as d_pos -- 版位
	       ,t1.d_created_dt -- 领课日期
	       ,t1.p_source
	       ,t1.dbt_live_aid_formtype
    from mid t1
    left join 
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
                       WHEN p_source = '9' THEN '009'  ELSE p_source 
                END p_source
        FROM dim.tdlive_place_h5_history
        WHERE from_unixtime(unix_timestamp(updated_at, 'yyyy/MM/dd'), 'yyyy-MM-dd') = '2024-05-15' 
    ) t2
    ON t1.platform = t2.platform 
    AND t1.h5_id = t2.h5_id 
    AND t1.p_source = t2.p_source 
    AND t1.dbt_live_aid_formtype = t2.dbt_live_aid_formtype
    where t2.h5_id <= '295'
)
,mid_v2 as -- 关联线上维表
(
    SELECT  t1.goods_name -- 专栏
	       ,t1.id -- 用户ID
	       ,t1.is_get_ticket -- 是否领券
	       ,t1.sales_name -- 销售姓名
	       ,t1.department -- 部门
	       ,t1.user_group -- 组
	       ,t1.xe_id -- 用户小鹅通ID
	       ,t1.unionid -- 微信unionid
	       ,t1.platform --渠道
	       ,t1.h5_id
	       ,t1.special_id -- 专栏id
	       ,t1.d_ifwx_alldays -- 是否加微
	       ,t1.ifcollect -- 填问卷
	       ,t1.wx -- 主动加微
	       ,t1.collect -- 主动问卷
	       ,t1.ifcome0
	       ,t1.ifok0
	       ,t1.ifcome1
	       ,t1.ifok1
	       ,t1.ifcome2
	       ,t1.ifok2
	       ,t1.ifcome3
	       ,t1.ifok3
	       ,t1.ifcome4
	       ,t1.ifok4
	       ,t1.ifcome5
	       ,t1.ifok5
	       ,t1.onum -- 正价课订单数
	       ,t1.pnum -- 正价课金额，元
	       ,nvl(t1.linktype,t2.linktype) linktype-- 1元/0元
	       ,nvl(t1.d_pos,t2.d_pos) as d_pos -- 版位
	       ,t1.d_created_dt -- 领课日期
	       ,t1.p_source
	       ,t1.dbt_live_aid_formtype
    FROM mid  t1
    left join 
    (
        SELECT  h5_id
            ,category --品类信息
            ,platform --渠道信息
            ,platform_section as d_pos --版位信息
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
                ,cast(CASE WHEN pmod(price,100) = 0 THEN cast(round(price/100,0) AS string) ELSE cast(round(price/100,2) AS string) END AS string) linktype
                ,ROW_NUMBER() OVER (PARTITION BY h5_id ORDER BY  updated_at DESC) row_1 --取更新后的最新一条
            FROM dw.tdlive_dim_place_h5
            WHERE to_date(created_at) >= '2024-05-15'
        )tt
        WHERE row_1 = 1 
    )t2
    ON t1.h5_id = t2.h5_id
    where t2.h5_id is not null
    and t2.h5_id >= '296'
)
SELECT  *
FROM
(
	SELECT  *
	FROM mid_v1
	UNION ALL
	SELECT  *
	FROM mid_v2
) t1
where goods_name in (
     '【240601期】•武当秘传太极养生功训练营'
    ,'【240603期】•武当秘传太极养生功训练营'
    ,'【240605期】•武当秘传太极养生功训练营'
    ,'【240607期】•武当秘传太极养生功训练营'
    ,'【240609期】•武当秘传太极养生功训练营'
    ,'【240611期】•武当秘传太极养生功训练营'
    ,'【240613期】•武当秘传太极养生功训练营'
    ,'【240615期】•武当秘传太极养生功训练营'
    ,'【240617期】•武当秘传太极养生功训练营'
    ,'【240619期】•武当秘传太极养生功训练营'
    -- ,'【240621期】•武当秘传太极养生功训练营'
    -- ,'【240623期】•武当秘传太极养生功训练营'
    -- ,'【240625期】•武当秘传太极养生功训练营'
    -- ,'【240627期】•武当秘传太极养生功训练营'
    -- ,'【240629期】•武当秘传太极养生功训练营'
    -- ,'【240701期】•武当秘传太极养生功训练营'
    -- ,'【240703期】•武当秘传太极养生功训练营'
    -- ,'【240705期】•武当秘传太极养生功训练营'
    -- ,'【240707期】•武当秘传太极养生功训练营'
    -- ,'【240709期】•武当秘传太极养生功训练营'
    -- ,'【240710期】•武当秘传太极养生功训练营'
    -- ,'【240711期】•武当秘传太极养生功训练营'
    -- ,'【240713期】•武当秘传太极养生功训练营'
    -- ,'【240715期】•武当秘传太极养生功训练营'
    -- ,'【240717期】•武当秘传太极养生功训练营'
    -- ,'【240719期】•武当秘传太极养生功训练营'
) -- 需要分段跑数，hive单次只能下载10万条数据
;


-- 消耗部分单独算,可以用渠道x价格x版位关联
-- cost AS
-- (
-- 	SELECT  d_goods_name_period
-- 	       ,d_platform_big                                              AS platform
-- 	       ,CASE WHEN d_linktype LIKE '0元%' THEN '0元'
-- 	             WHEN d_linktype LIKE '1元%' THEN '1元'
-- 	             WHEN d_linktype LIKE '6元%' THEN '6元'
-- 	             WHEN d_linktype LIKE '9.9元%' THEN '9.9元'  ELSE '无' END AS linktype
-- 	       ,d_pos
-- 	       ,SUM(if(m_cost_real > 0,m_cost_real,0))                      AS cost
-- 	FROM app.c_app_course_roi_behavior_by_period_add_olduser
-- 	WHERE dt = date_sub(current_date, 1)
-- 	AND d_grouptype = '5_期次x品类x渠道x旧链路x版位' -- AND d_cat = '太极'
-- 	GROUP BY  d_goods_name_period
-- 	         ,d_platform_big
-- 	         ,CASE WHEN d_linktype LIKE '0元%' THEN '0元'
-- 	             WHEN d_linktype LIKE '1元%' THEN '1元'
-- 	             WHEN d_linktype LIKE '6元%' THEN '6元'
-- 	             WHEN d_linktype LIKE '9.9元%' THEN '9.9元'  ELSE '无' END
-- 	         ,d_pos
-- ) 