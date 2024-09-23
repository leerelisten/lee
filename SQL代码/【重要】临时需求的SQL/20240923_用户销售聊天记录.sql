
SET hive.execution.engine = tez;
WITH buycourse AS
( -- 用户+归属期次对应的订单数和金额，不考虑退 费
	SELECT  a.user_id
	       ,a.owner_class 
	       ,MIN(a.pay_time) pay_time -- 如果同一期支付多次 只取首次支付成功时间
	       ,SUM(b.pay_num) pay_num
	       ,SUM(b.pay_sum) pay_sum
	FROM dw.tdlive_xiaoe_order_dt a
	JOIN
	(
		SELECT  xe_id
		       ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN '太极'
		             WHEN trim(goods_name) LIKE '%唤活养生%' THEN '养生'
		             WHEN trim(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
		             WHEN trim(goods_name) rlike '(系统课|试学课)$|形韵课' THEN '古典舞' END AS cat
		       ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN if(trim(goods_name) LIKE '%21天%',0.5,1.0)
		             WHEN trim(goods_name) LIKE '%唤活养生%' THEN 1.0
		             WHEN trim(goods_name) LIKE '%瑜伽%' THEN 1.0
		             WHEN trim(goods_name) rlike '系统课$|形韵课' THEN 1.0
		             WHEN trim(goods_name) rlike '试学课$' THEN 0.25  ELSE 0.0 END  AS pay_num
		       ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN if(trim(goods_name) LIKE '%21天%',999,1980)
		             WHEN trim(goods_name) rlike '唤活养生|形韵课|瑜伽' THEN 1980
		             WHEN trim(goods_name) rlike '系统课$' THEN 3980
		             WHEN trim(goods_name) rlike '试学课$' THEN 999  ELSE 0 END     AS pay_sum
		FROM dw.tdlive_xiaoe_special
		WHERE goods_name not rlike '测试|定金|占座|老学员|回放'
		AND goods_name rlike '筑基'
		AND price_high > 19900 
	) b
	ON a.resource_id = b.xe_id
	WHERE a.dt = '${datebuf}'
	AND to_date(a.pay_time) <= '${datebuf}' 
	AND a.resource_type IN (8, 100008)
	AND a.order_state IN (1, 10, 11)
	AND a.price > 0
	AND a.xiaoe_order_type != '开放API导入订单'
	AND b.xe_id is not null
	GROUP BY  a.user_id
	         ,a.owner_class
) , user_1 AS
(
	SELECT  xt.member_id
	       ,xt.goods_name
	       ,substr(trim(xt.goods_name),2,7)                           AS goods
	       ,case when xt.goods_name rlike '八段锦' then '八段锦'
		   		 when xt.goods_name rlike '晨课' then '晨课'
				 when xt.goods_name rlike '5天训练营' then '5天体验课'
		   		else '老体验课' end AS cat_2
	       ,xt.updated_at
	       ,xt.cat
	       ,xt.platform_name
	       ,xt.pos
	       ,xt.price
	       ,xt.unionid
	       ,xt.phone
	       ,xt.sales_id
	       ,xt.sales_name
	       ,xt.department
	       ,xt.user_group
	       ,p.corp_userid
	FROM dw.dwd_xt_user AS xt
	LEFT JOIN dw.tdlive_place_sales AS p
	ON xt.sales_id = p.id
	WHERE xt.dt = '${datebuf}'
	AND xt.member_status = 1
	AND xt.trade_state IN ('SUCCESS', 'PREPARE')
	AND xt.sales_id > 0
	AND xt.cat = '太极'
	AND substr(trim(xt.goods_name), 2, 7) IN 
					(	'240801期'
						,'240803期'
						,'240805期'
						,'240807期'
						,'240809期'
						,'240811期'
						,'240813期'
						,'240815期'
						,'240817期'
						,'240819期'
						,'240821期'
						,'240823期'
						,'240825期'
						,'240827期'
						,'240829期'
						,'240831期'
						) 
) , message_1 AS
(
	SELECT  c.userid
	       ,c.ex_userid
	       ,c.ex_unionid
	       ,m.botid
	       ,m.messageid
	       ,m.source
	       ,m.td_imbotid
	       ,m.td_imcontactid
	       ,CONCAT(m.td_imbotid,m.td_imcontactid) AS chatid -- 新增字段：chatid，由 td_imbotid 和 td_imcontactid 组成，表示同一个私聊
	       ,m.td_externaluserid
	       ,m.messagetype
	       ,m.td_role
	       ,m.td_botuserid
	       ,m.td_usercontactname
	       ,m.datetime
	       ,m.dt
	       ,m.payload
	FROM dw.tdlive_place_contact AS c
	LEFT JOIN dw.lexue_message AS m
	ON m.td_botuserid = c.userid AND m.td_externaluserid = c.ex_userid
	LEFT JOIN user_1
	ON user_1.corp_userid = c.userid
	WHERE m.sourcetype = 'juzi' -- 条件1：消息来源为 juzi
	AND m.imroomid = '' -- 条件2：群聊 ID 为空，即为私聊
	AND m.td_imbotid LIKE '1688%' -- 销售微信ID以 '1688' 开头
	AND m.td_imcontactid LIKE '788%' -- 客户微信ID以 '788' 开头
	AND m.td_botuserid IN --限制有效销售企微账户
 ('XiaoTang5198', 'XiaoTang0246', 'XiaoTang5279', 'XiaoTang0870', 'XiaoTang3564', 'XiaoTang3005', 'XiaoTang7582', 'XiaoTang0946', 'XiaoTang9741', 'xiaotang4904', 'xiaotang9616', 'XiaoTang76125', 'XiaoTang0870', 'xiaotang3564', 'xiaotang8236', 'xiaotang8925', 'xiaotang9953', 'xiaotang80946', 'xiaotang4401', 'XiaoTang2328', 'XiaoTang2040', 'XiaoTang5995', 'XiaoTang2527', 'XiaoTang2410', 'XiaoTang6138', 'XiaoTang3863', 'XiaoTang2175', 'XiaoTang0377', 'XiaoTang2040', 'xiaotang9353', 'xiaotang0345', 'xiaotang2410', 'xiaotang8851', 'xiaotang0172', 'xiaotang3828', 'xiaotang6467', 'xiaotang0377', 'xiaotang3199', 'xiaotang7100')
	AND m.dt BETWEEN '${start}' AND '${end}' --限制聊天时间范围
 
) , mid AS
(
	SELECT  a.goods_name
	       ,a.member_id
	       ,a.xe_id
	       ,a.platform_name
	       ,a.pos
	       ,a.price
	       ,a.mobile
	       ,a.link_type_v2
	       ,a.h5_id
	       ,split(regexp_replace(trim(a.sales_name),'[0-9]号|[0-9]',''),'（')[0] AS sales_name
	       ,a.department
	       ,a.user_group
		--    ,a.sales_name
	       ,a.created_at
	       ,a.is_get_ticket
	       ,nvl(b.pay_time,'') pay_time
	       ,nvl(b.pay_num,0) pay_num
	       ,nvl(b.pay_sum,0) pay_sum
	       ,1                                                           AS user_num

	       ,nvl(case when a.goods_name rlike '八段锦|5天训练营' and b.pay_time is not null
				then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 22,pay_num,0) -- 改为直播结束后30分钟
			    
				when a.goods_name rlike '晨课' and b.pay_time is not null 
			    then if(b.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 8.5,pay_num,0) -- 0910起有晨课班,时间节点为早上8.30
			    
				when a.goods_name not rlike '八段锦|5天训练营|晨课' and b.pay_time is not null
			  	then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < if(substr(a.goods_name,2,6)>='240903',21.5,(20.5+5/6)),pay_num,0) -- 0903期之后改为21:30
			ELSE 0 end,0) as pay_num_D4
			
		   ,nvl(case when a.goods_name rlike '八段锦|5天训练营' and b.pay_time is not null
				then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 22,pay_sum,0)
				
				when a.goods_name rlike '晨课' and b.pay_time is not null 
			    then if(b.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 8.5,pay_num,0) -- 0910起有晨课班,时间节点为早上8.30
				
				when a.goods_name not rlike '八段锦|5天训练营|晨课' and b.pay_time is not null
			  	then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < if(substr(a.goods_name,2,6)>='240903',21.5,(20.5+5/6)),pay_sum,0)
			ELSE 0 end,0) as pay_sum_D4
		   ,case when a.goods_name rlike '八段锦' then '八段锦'
		   		 when a.goods_name rlike '晨课' then '晨课'
				 when a.goods_name rlike '5天训练营' then '5天体验课'
		   		else '老体验课' end  AS cat_2
	       ,substr(a.goods_name,2,7)                                    AS goods_name_period
	       ,p.corp_userid
	       ,m.botid
	       ,m.messageid
	       ,m.source
	       ,m.td_imbotid
	       ,m.td_imcontactid
	       ,CONCAT(m.td_imbotid,m.td_imcontactid)                       AS chatid -- 新增字段：chatid，由 td_imbotid 和 td_imcontactid 组成，表示同一个私聊
	       ,m.td_externaluserid
	       ,m.messagetype
	       ,m.td_role
	       ,m.td_botuserid
	       ,m.td_usercontactname
	       ,m.datetime
	       ,m.dt
	       ,m.payload
	       ,CASE WHEN m.dt BETWEEN date_sub(to_date(concat_ws('-','20' || substr(goods_name,2,2),substr(goods_name,4,2),substr(goods_name,6,2))),2) AND date_sub(to_date(concat_ws('-','20' || substr(goods_name,2,2),substr(goods_name,4,2),substr(goods_name,6,2))),1) THEN '接量期'
	             WHEN m.dt BETWEEN to_date(concat_ws('-','20' || substr(goods_name,2,2),substr(goods_name,4,2),substr(goods_name,6,2))) AND date_add(to_date(concat_ws('-','20' || substr(goods_name,2,2),substr(goods_name,4,2),substr(goods_name,6,2))),3) THEN '行课期'
	             WHEN m.dt BETWEEN date_add(to_date(concat_ws('-','20' || substr(goods_name,2,2),substr(goods_name,4,2),substr(goods_name,6,2))),4) AND date_add(to_date(concat_ws('-','20' || substr(goods_name,2,2),substr(goods_name,4,2),substr(goods_name,6,2))),6) THEN '销转期'  ELSE '未在阶段范围内' -- 不在任何一个阶段范围内的情况
	             END                                                    AS period_stage
	FROM dw.dwd_xt_user a
	LEFT JOIN buycourse b -- 付费数据
	ON a.xe_id = b.user_id AND a.special_id = b.owner_class 
	LEFT JOIN dw.tdlive_place_sales AS p
	ON a.sales_id = p.id
	LEFT JOIN message_1 AS m
	ON p.corp_userid = m.userid
	WHERE a.dt = '${datebuf}'
	and a.member_status = 1
	AND a.trade_state IN ('SUCCESS', 'PREPARE')
	AND a.sales_id > 0
	AND a.cat = '太极'
	AND substr(trim(a.goods_name), 2, 7) IN 
			(	'240801期'
				,'240803期'
				,'240805期'
				,'240807期'
				,'240809期'
				,'240811期'
				,'240813期'
				,'240815期'
				,'240817期'
				,'240819期'
				,'240821期'
				,'240823期'
				,'240825期'
				,'240827期'
				,'240829期'
				,'240831期'
				) 
)
SELECT  cat_2
       ,goods_name_period
       ,goods_name
       ,period_stage
       ,platform_name
       ,pos
       ,department
	   ,user_group
	   ,sales_name
	--    ,chatid
	--    ,botid
	--    ,source
	--    ,td_botuserid
       ,SUM(member_id)                                     AS user_num
       ,SUM(pay_num_D4)                                    AS pay_num_D4
       ,SUM(pay_sum_D4)                                    AS pay_sum_D4
       ,SUM(pay_num)                                       AS pay_num
       ,SUM(pay_sum)                                       AS pay_sum
       ,SUM(CASE WHEN td_role = 'boter' THEN 1 ELSE 0 END) AS sales_message_count -- 计算销售的消息数量
       ,SUM(CASE WHEN td_role = 'user' THEN 1 ELSE 0 END)  AS user_message_count -- 计算用户的消息数量
FROM mid
GROUP BY  cat_2
         ,goods_name_period
         ,goods_name
         ,period_stage
         ,platform_name
         ,pos
         ,department
		 ,user_group
		 ,sales_name