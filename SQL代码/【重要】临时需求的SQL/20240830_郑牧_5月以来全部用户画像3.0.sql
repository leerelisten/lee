SET hive.execution.engine = tez;
WITH buycourse AS
( -- 用户+归属期次对应的订单数和金额，不考虑退 费
	SELECT  a.user_id
	       ,a.owner_class -- , b.cat -- 不使用自定义的品类，只使用用户小鹅通id+专栏id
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
	WHERE a.dt = '2024-08-30'
	AND to_date(a.pay_time) <= '2024-08-30' -- AND to_date(a.pay_time) >= '2024-07-01'
	AND a.resource_type IN (8, 100008)
	AND a.order_state IN (1, 10, 11)
	AND a.price > 0
	AND a.xiaoe_order_type != '开放API导入订单'
	AND b.xe_id is not null
	GROUP BY  a.user_id
	         ,a.owner_class
) , cost AS
(
	SELECT  costid         AS cost_id
	       ,d_date
	       ,SUM(cost)      AS cost
	       ,SUM(cost_real) AS cost_real
	FROM da.da_course_daily_cost_by_adid
	WHERE dt = '2024-08-30'
	AND d_date >= '2024-05-28'
	GROUP BY  costid
	         ,d_date
) , user_num AS
(
	SELECT  cost_id
	       ,to_date(created_at) AS d_date
	       ,COUNT(*) num
	FROM dw.dwd_xt_user
	WHERE dt = '2024-08-30'
	AND member_status = 1
	AND trade_state IN ('SUCCESS', 'PREPARE')
	AND sales_id > 0
	AND to_date(created_at) >= '2024-05-28'
	GROUP BY  cost_id
	         ,to_date(created_at)
) , cac AS
(
	SELECT  a.cost_id
	       ,a.d_date
	       ,nvl(a.cost/b.num,0)      AS cac
	       ,nvl(a.cost_real/b.num,0) AS cac_real
	FROM cost a
	LEFT JOIN user_num b
	ON a.cost_id = b.cost_id AND a.d_date = b.d_date
) , user_profile AS --取用户问卷明细
(
	SELECT  member_id
	       ,goods_name
	       ,nvl(form_name,'未填写') form_name --问卷名称
	       ,nvl(form_cat,'未填写') form_cat --问卷品类
 -- , nvl(extra_original, '未填写') extra_original 
	       ,nvl(sex,'未填写') sex --性别
	       ,nvl(address,'未填写') address --地址
	       ,nvl(city_level,'未填写') city_level --城市等级
	       ,nvl(age,'未填写') age --年龄
	       ,nvl(age_level,'未填写') age_level --年龄层
	       ,nvl(work,'未填写') work --职业
	       ,nvl(taiji_exp,'未填写') taiji_exp --太极学习历史
	       ,nvl(taiji_basic,'未填写') taiji_basic --太极学习基础
	       ,nvl(taiji_hope,'未填写') taiji_hope --太极核心问题
	       ,nvl(taiji_cause,'未填写') taiji_cause --太极学习原因
	FROM app.c_app_course_xt_user_profile
	WHERE dt = '2024-08-28'
	and d_date > '2024-04-28' 
) , mid AS
(
	SELECT  a.goods_name
	       ,a.member_id
	       ,a.xe_id
	       ,a.cat
	       ,a.platform_name
	       ,a.pos
	       ,a.price
	       ,a.mobile
	       ,a.link_type_v2
	       ,a.h5_id
	       ,split(regexp_replace(trim(a.sales_name),'[0-9]',''),'（')[0] AS sales_name
	       ,a.department
	       ,a.user_group
	       ,a.created_at
	       ,a.is_get_ticket
	       ,nvl(b.pay_time,'') pay_time
	       ,nvl(b.pay_num,0) pay_num
	       ,nvl(b.pay_sum,0) pay_sum
	       ,nvl(c.cac,0) cac
	       ,nvl(c.cac_real,0) cac_real
	       ,1                                                           AS user_num
	       ,nvl(case WHEN a.goods_name rlike '八段锦' AND b.pay_time is not null THEN if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) AND ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 22,pay_num,0) -- 改为直播结束后30分 钟
 WHEN a.goods_name not rlike '八段锦' AND b.pay_time is not null THEN if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) AND ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < (20.5+5/6),pay_num,0) ELSE 0 end,0) AS pay_num_D4
	       ,nvl(case WHEN a.goods_name rlike '八段锦' AND b.pay_time is not null THEN if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) AND ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 22,pay_sum,0) WHEN a.goods_name not rlike '八段锦' AND b.pay_time is not null THEN if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) AND ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < (20.5+5/6),pay_sum,0) ELSE 0 end,0) AS pay_sum_D4 -- , if(a.goods_name rlike '八段锦', '八段锦', '老体验课') AS cat
, substr(a.goods_name, 2, 7) AS goods_name_period
 -- , if(a.wx_rel_status IN (2, 3), 1, 0) wx_rel_status
 -- , if(a.wx_rel_status IN (2, 3) AND unix_timestamp(a.wx_add_time)-unix_timestamp(a.created_at) <= 300, 1, 0) wx_active
 -- , a.ifcollect
 -- , if(a.ifcollect = 1 AND unix_timestamp(a.collect_time)-unix_timestamp(a.wx_add_time) <= 3600, 1, 0) collect_active
 -- , nvl(d.ifcome0, 0) ifcome0
 -- , nvl(d.ifok0, 0) ifok0
 -- , nvl(d.ifcome1, 0) ifcome1
 -- , nvl(d.ifok1, 0) ifok1
 -- , if(e.member_id is null, 0, 1) old_user
	       ,nvl(form_name,'未填写') form_name --问卷名称
	       ,nvl(form_cat,'未填写') form_cat --问卷品类 
	       ,nvl(p.sex,'未填写') sex --性别
	       ,nvl(p.address,'未填写') address --地址
	       ,nvl(p.city_level,'未填写') city_level --城市等级
	       ,nvl(p.age,'未填写') age --年龄
	       ,nvl(p.age_level,'未填写') age_level --年龄层
	       ,nvl(p.work,'未填写') work --职业
	       ,nvl(p.taiji_exp,'未填写') taiji_exp --太极学习历史
	       ,nvl(p.taiji_basic,'未填写') taiji_basic --太极学习基础
	       ,nvl(p.taiji_hope,'未填写') taiji_hope --太极核心问题
	       ,nvl(p.taiji_cause,'未填写') taiji_cause --太极学习原因
	FROM dw.dwd_xt_user a
	LEFT JOIN buycourse b -- 付费数据
	ON a.xe_id = b.user_id AND a.special_id = b.owner_class -- AND a.cat = b.cat
	LEFT JOIN cac c -- 消耗数据
	ON c.cost_id = a.cost_id AND c.d_date = to_date(a.created_at)
	LEFT JOIN user_profile AS p --问卷数据
	ON a.member_id = p.member_id and a.goods_name = p.goods_name
	WHERE a.dt = '2024-08-30'
	AND a.member_status = 1
	AND a.trade_state IN ('SUCCESS', 'PREPARE')
	AND a.sales_id > 0		
	and a.goods_name rlike '太极'
)
,r1 as
(SELECT  
        member_id
       ,created_at
       ,if(goods_name rlike '八段锦','八段锦',if(goods_name rlike '5天训练营','5天训练营','老体验课')) as cat
       ,xe_id
       ,goods_name_period
	   ,goods_name
       ,platform_name
       ,pos
       ,price
       ,mobile
       ,sales_name
       ,user_group
       ,department
-- , old_user
       ,form_name --问卷名称
       ,form_cat --问卷品类
       ,sex --性别
       ,address --地址
       ,city_level --城市等级
       ,age --年龄
       ,age_level --年龄层
       ,work --职业
       ,taiji_exp --太极学习历史
       ,taiji_basic --太极学习基础
       ,taiji_hope --太极核心问题
       ,taiji_cause --太极学习原因
       ,SUM(cac)        AS cost
       ,SUM(cac_real)   AS cost_real
       ,SUM(pay_num_D4) AS pay_num_D4
       ,SUM(pay_sum_D4) AS pay_sum_D4
       ,SUM(pay_num)    AS pay_num
       ,SUM(pay_sum)    AS pay_sum
FROM mid
WHERE substring(goods_name,2,6)>=240502 
-- and substring(goods_name,2,6)<=240502
and goods_name like '%武当秘传太极养生功训练营%'
GROUP BY 
         member_id
       ,created_at
       ,if(goods_name rlike '八段锦','八段锦',if(goods_name rlike '5天训练营','5天训练营','老体验课'))
       ,xe_id
	   ,goods_name_period
       ,goods_name
       ,platform_name
       ,pos
       ,price
       ,mobile
       ,sales_name
       ,user_group
       ,department
         ,form_name --问卷名称
         ,form_cat --问卷品类
         ,sex --性别
         ,address --地址
         ,city_level --城市等级
         ,age --年龄
         ,age_level --年龄层
         ,work --职业
         ,taiji_exp --太极学习历史
         ,taiji_basic --太极学习基础
         ,taiji_hope --太极核心问题
         ,taiji_cause --太极学习原因
)
SELECT  goods_name
       ,form_name
       ,sex
       ,platform_name
       ,pos
       ,price
       ,mobile
       ,COUNT(*)
FROM r1
GROUP BY  goods_name
         ,form_name
         ,sex
         ,platform_name
         ,pos
         ,price
         ,mobile
;