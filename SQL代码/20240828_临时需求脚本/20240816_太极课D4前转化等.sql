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
	LEFT JOIN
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
	WHERE a.dt = '${datebuf}'
	AND to_date(a.pay_time) <= '${datebuf}'
	AND to_date(a.pay_time) >= '2024-07-01'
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
	WHERE dt = '${datebuf}'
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
	       ,d.platform_name
	       ,d.pos
	       ,d.price
	       ,d.mobile
	       ,d.link_type_v2
	       ,a.h5_id
    	   ,a.cost_id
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
	LEFT JOIN
	(
		SELECT  h5_id
		       ,category as cat --品类信息
		       ,platform --渠道信息
		       ,pos --版位信息

               ,link_type_v2 --链路类型-新
			   ,platform_name
			   ,mobile
			   ,price
		FROM
		(
			SELECT  h5_id
			       ,category
                   ,platform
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
			             WHEN platform = 'manual' THEN '导入'   
						 WHEN platform = 'wxmp' THEN '腾讯公众号关注' ELSE platform END platform_name -- 20240808 添加腾讯公众号关注渠道，与肖傲沟通和腾讯区分开来
			       ,CASE WHEN platform_section = '腾讯视频号付费流' THEN '腾讯视频号直播付费流'
			             WHEN platform_section = '腾讯视频号免费流' THEN '腾讯视频号直播免费流'
			             WHEN platform_section = '腾讯视频号直播' THEN '腾讯视频号直播免费流'
			             WHEN platform_section = '腾讯视频号' AND platform IN ('wx','wxpcad','wxyoulianghui') THEN '腾讯视频号信息流'  ELSE platform_section END as pos -- 20240808 腾讯公众号关注渠道的腾讯视频号不做映射处理，与肖傲确认，和腾讯渠道下面的腾讯视频号是两码事
			       ,concat(cast(CASE WHEN pmod(price,100) = 0 THEN cast(round(price/100,0) AS int) ELSE cast(round(price/100,2) AS string) END AS string),'元',if(mobile_show IN(1,2),'有手机号','无手机号')) link_type
                   ,case link_type when 1 then '小程序加微' when 2 then '获客助手' when 3 then '企微活码' when 4 then '新一键授权' when 5 then '小程序投放' else '无' end as link_type_v2
				   ,if(mobile_show IN(1,2),'有手机号','无手机号') mobile
				   ,concat(cast(CASE WHEN pmod(price,100) = 0 THEN cast(round(price/100,0) AS int) ELSE cast(round(price/100,2) AS string) END AS string),'元') price
			       ,ROW_NUMBER() OVER (PARTITION BY h5_id ORDER BY  updated_at DESC) row_1 --取更新后的最新一条
			FROM dw.tdlive_dim_place_h5
			WHERE to_date(updated_at) <= '${datebuf}'
		)tt
		WHERE row_1 = 1
	) d
	ON a.h5_id = d.h5_id
	WHERE a.dt = '${datebuf}'
	AND a.member_status = 1
	AND a.trade_state IN ('SUCCESS', 'PREPARE')
	AND a.sales_id > 0
	AND to_date(a.created_at) >= '2024-07-01'
	AND substr(a.goods_name, 2, 6) > '240701' 
	and goods_name rlike '八段锦'
)
select 	 a.cat
		,a.goods_name_period
		,a.platform_name
		,a.pos
		,a.price 
		,a.mobile
		,a.link_type_v2
		,a.cost_id
		,b.full_version_name
		,SUM(a.cac) as cost 
		,SUM(a.cac_real) as cost_real 
		,SUM(a.user_num) as user_num
		,sum(a.pay_num_D4) as pay_num_D4
		,sum(a.pay_sum_D4) as pay_sum_D4
		,nvl(sum(a.pay_sum_D4) / SUM(a.cac_real),0) as roi_D4
		,sum(a.pay_num) as pay_num 
		,sum(a.pay_sum) as pay_sum
		,nvl(sum(a.pay_sum) / SUM(a.cac_real),0) as roi 
from mid a 
left join (
		SELECT  cost_id -- 账户id
		       ,full_version_name -- 完整名称
		FROM
		(
			SELECT  *
			       ,ROW_NUMBER() over(PARTITION BY cost_id ORDER BY  updated_at DESC) AS rnum
			FROM dw.tdlive_dim_place_costname
			WHERE dt = date_sub(current_date,1)
		) tmp
		WHERE rnum = 1
	) b
on a.cost_id = b.cost_id 
group by a.cat
		,a.goods_name_period
		,a.platform_name
		,a.pos
		,a.price 
		,a.mobile
		,a.link_type_v2
		,a.cost_id
		,b.full_version_name
;

