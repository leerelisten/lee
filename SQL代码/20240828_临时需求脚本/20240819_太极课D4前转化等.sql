
SET hive.execution.engine = tez;
WITH buycourse AS
( -- 用户+归属期次对应的订单数和金额，不考虑退 费
	SELECT  a.user_id
	       ,a.owner_class
	       ,b.cat
	       ,a.pay_time
	       ,b.pay_num
	       ,b.pay_sum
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
		AND goods_name rlike '筑基|唤活养生|瑜伽|形韵课|(系统课|试学课)$'
		AND price_high > 19900 
	) b
	ON a.resource_id = b.xe_id
	WHERE a.dt = '2024-08-18'
	AND to_date(a.pay_time) <= '2024-08-18'
	-- AND to_date(a.pay_time) >= '2024-07-01'
	AND a.resource_type IN (8, 100008)
	AND a.order_state IN (1, 10, 11)
	AND a.price > 0
	AND a.xiaoe_order_type != '开放API导入订单' 
) , cost AS
(
	SELECT  costid         AS cost_id
	       ,d_date
	       ,SUM(cost)      AS cost
	       ,SUM(cost_real) AS cost_real
	FROM da.da_course_daily_cost_by_adid
	WHERE dt >= '2024-07-01'
	GROUP BY  costid
	         ,d_date
) , user_num AS
(
	SELECT  cost_id
	       ,to_date(created_at) AS d_date
	       ,COUNT(*) num
	FROM dw.dwd_xt_user
	WHERE dt = '2024-08-18'
	AND member_status = 1
	AND trade_state IN ('SUCCESS', 'PREPARE')
	AND sales_id > 0
	AND to_date(created_at) >= '2024-07-01'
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
) , mid AS
(
	SELECT  a.goods_name
	       ,a.member_id
	       ,a.xe_id
	    --    ,COALESCE(a.platform_name,t2.platform) as platform_name
	    --    ,COALESCE(a.pos,t2.d_pos) as pos
	    --    ,COALESCE(a.price,t2.price) as price
	    --    ,COALESCE(a.mobile,t2.mobile) as mobile
	    --    ,COALESCE(a.link_type_v2,t2.link_type_v2) as link_type_v2
		   ,a.platform_name
		   ,a.pos
		   ,a.price
		   ,a.mobile
		   ,a.link_type_v2
	       ,a.h5_id
	       ,split(regexp_replace(trim(a.sales_name),'[0-9]',''),'（')[0] as sales_name
	       ,a.department
	       ,a.user_group
	       ,a.created_at
	       ,a.wx_rel_status
	       ,a.is_get_ticket
	       ,a.ifcollect
	       ,nvl(b.pay_time,'') pay_time
	       ,nvl(b.pay_num,0) pay_num
	       ,nvl(b.pay_sum,0) pay_sum
	       ,nvl(c.cac,0) cac
	       ,nvl(c.cac_real,0) cac_real
		   ,1 as user_num 
		   ,nvl(case when goods_name rlike '八段锦' and b.pay_time is not null
				then if(b.pay_time > to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2))) and (to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 < 21.5,pay_num,0)
			  when goods_name not rlike '八段锦' and b.pay_time is not null
			  	then if(b.pay_time > to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2))) and (to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 < 20+5/6,pay_num,0)
			ELSE 0 end,0) as pay_num_D4
		   ,nvl(case when goods_name rlike '八段锦' and b.pay_time is not null
				then if(b.pay_time > to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2))) and (to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 < 21.5,pay_sum,0)
			  when goods_name not rlike '八段锦' and b.pay_time is not null
			  	then if(b.pay_time > to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2))) and (to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 < 20+5/6,pay_sum,0)
			ELSE 0 end,0) as pay_sum_D4
		   ,if(goods_name rlike '八段锦','八段锦','老体验课') as cat
		   ,substr(goods_name,2,7) as goods_name_period
	FROM dw.dwd_xt_user a
	LEFT JOIN buycourse b
	ON a.xe_id = b.user_id AND a.special_id = b.owner_class AND a.cat = b.cat
	LEFT JOIN cac c
	ON c.cost_id = a.cost_id AND c.d_date = to_date(a.created_at)
	-- LEFT JOIN
	-- (
	-- 	SELECT  cost_id -- 账户id
	-- 	       ,d_cat -- 品类
	-- 	       ,case when d_platform = '腾讯pcad' then '腾讯' else d_platform end as platform -- 渠道
	-- 	       ,price -- 价格
	-- 	       ,case when collect_phone_type in ('收集手机号','收号','有号','授号','小程序授权手机号') then '有手机号'
	-- 				 when collect_phone_type in ('无','无号','无手机号') then '无手机号' 
    --               else '无手机号' end as mobile-- 收集手机号 -- 手机手机号类型
	-- 	       ,concat(nvl(price, ''), nvl(collect_phone_type, '')) as link_type_v1 -- 链路类型(旧)
    --            ,case when d_linktype = '小程序' then '小程序加微'
    --               when d_linktype = '新一键' then '新一键授权'
    --               when d_linktype = '获客' then '获客助手'
    --               else d_linktype end as link_type_v2 -- 链路类型(新),获客助手等
	-- 	       ,d_pos -- 版位
	-- 	       ,operation_agent -- 代理
	-- 	       ,ad_method -- 自投/代投
	-- 	       ,full_version_name -- 完整名称
	-- 	FROM
	-- 	(
	-- 		SELECT  *
	-- 		       ,ROW_NUMBER() over(PARTITION BY cost_id ORDER BY  updated_at DESC) AS rnum
	-- 		FROM dw.tdlive_dim_place_costname
	-- 		WHERE dt = date_sub(current_date,1)
	-- 	) tmp
	-- 	WHERE rnum = 1
	-- ) t2
	-- ON a.cost_id = t2.cost_id
	WHERE a.dt = '2024-08-18'
	AND a.member_status = 1
	AND a.trade_state IN ('SUCCESS', 'PREPARE')
	AND a.sales_id > 0
	-- AND to_date(a.created_at) >= '2024-07-01'
	AND substr(a.goods_name, 2, 6) > '240701' 
	and goods_name rlike '太极'
)
-- select 	 case GROUPING__ID 
-- 				when 15 then '1_类别x期次'
-- 				when 7 then '2_类别x期次x渠道'
-- 				when 3 then '3_类别x期次x渠道x版位'
-- 				when 1 then '4_类别x期次x渠道x版位x价格'
-- 				when 0 then '5_类别x期次x渠道x版位x价格x手机号' end as group_type
select 	 case GROUPING__ID 
 				when 127 then '品类x期次'
 				when 63 then '品类x期次x渠道'
				when 31 then '品类x期次x渠道x版位'
				when 15 then '品类x期次x渠道x版位x价格'
			    when 7 then '品类x期次x渠道x版位x价格x手机号'
				when 0 then '品类x期次x渠道x版位x价格x手机号x销售x组别x部门'
				when 4 then '品类x期次x渠道x版位x价格x手机号x销售x部门'
				when 6 then '品类x期次x渠道x版位x价格x手机号x部门'				
		 end as group_type
		,cat
		,goods_name_period
		,platform_name
		,pos
		,price
		,mobile
		,sales_name
		,user_group
		,department
		,SUM(cac) as cost 
		,SUM(cac_real) as cost_real 
		,SUM(user_num) as user_num
		,sum(pay_num_D4) as pay_num_D4
		,sum(pay_sum_D4) as pay_sum_D4
		,nvl(sum(pay_sum_D4) / SUM(cac_real),0) as roi_D4
		,sum(pay_num) as pay_num 
		,sum(pay_sum) as pay_sum
		,nvl(sum(pay_sum) / SUM(cac_real),0) as roi 
from mid 
group by cat
		,goods_name_period
		,platform_name
		,pos
		,price
		,mobile
		,sales_name
		,user_group
		,department
grouping sets (
		 (cat,goods_name_period)
		,(cat,goods_name_period,platform_name)
		,(cat,goods_name_period,platform_name,pos)
		,(cat,goods_name_period,platform_name,pos,price)
		,(cat,goods_name_period,platform_name,pos,price,mobile)
		,(cat,goods_name_period,platform_name,pos,price,mobile,sales_name,user_group,department)
		,(cat,goods_name_period,platform_name,pos,price,mobile,user_group,department)
		,(cat,goods_name_period,platform_name,pos,price,mobile,department)
		)







