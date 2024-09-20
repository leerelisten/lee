SET hive.execution.engine = tez;
WITH buycourse AS
( -- 用户+归属期次对应的订单数和金额，不考虑退费
	SELECT  a.user_id
	       ,a.owner_class
	    --    ,b.cat -- 不使用自定义的品类，只使用用户小鹅通id+专栏id
	       ,min(a.pay_time) pay_time -- 如果同一期支付多次 只取首次支付成功时间
	       ,sum(b.pay_num) pay_num
	       ,sum(b.pay_sum) pay_sum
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
	and b.xe_id is not null
	group by a.user_id
	       ,a.owner_class
) , cost AS
(
	SELECT  costid         AS cost_id
	       ,d_date
	       ,SUM(cost)      AS cost
	       ,SUM(cost_real) AS cost_real
	FROM da.da_course_daily_cost_by_adid
	WHERE dt = '${datebuf}'
	and d_date >= '2024-05-28'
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
	       ,a.is_get_ticket
	       ,nvl(b.pay_time,'') pay_time
	       ,nvl(b.pay_num,0) pay_num
	       ,nvl(b.pay_sum,0) pay_sum
	       ,nvl(c.cac,0) cac
	       ,nvl(c.cac_real,0) cac_real
		   ,1 as user_num 
		   
		    ,nvl(case when a.goods_name rlike '八段锦|5天训练营' and b.pay_time is not null
				then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 22,pay_num,0) -- 改为直播结束后30分钟
			    
				when a.goods_name rlike '晨课' and b.pay_time is not null 
			    then if(b.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 8.5,pay_num,0) -- 0910起有晨课班,时间节点为早上8.30
			    
				when a.goods_name not rlike '八段锦|5天训练营' and b.pay_time is not null
			  	then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < if(substr(a.goods_name,2,6)>='240903',21.5,(20.5+5/6)),pay_num,0) -- 0903期之后改为21:30
			ELSE 0 end,0) as pay_num_D4
		   
		   ,nvl(case when a.goods_name rlike '八段锦|5天训练营' and b.pay_time is not null
				then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 22,pay_sum,0)
				
				when a.goods_name rlike '晨课' and b.pay_time is not null 
			    then if(b.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 8.5,pay_num,0) -- 0910起有晨课班,时间节点为早上8.30
				
				when a.goods_name not rlike '八段锦|5天训练营' and b.pay_time is not null
			  	then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < if(substr(a.goods_name,2,6)>='240903',21.5,(20.5+5/6)),pay_sum,0)
			ELSE 0 end,0) as pay_sum_D4
		   
		    ,case when a.goods_name rlike '八段锦' then '八段锦'
		   		  when a.goods_name rlike '晨课' then '晨课'
				  when a.goods_name rlike '5天训练营' then '5天体验课'
		   		else '老体验课' end  as cat
		   		
		   
		    -- ,nvl(case when goods_name rlike '八段锦' and b.pay_time is not null
			-- 	then if(b.pay_time > to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2))) 
			-- 			and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 >= 22
			-- 					and (to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 <= 24
			-- 				)
			-- 	,pay_num,0)
			--   when goods_name not rlike '八段锦' and b.pay_time is not null
			--   	then if(b.pay_time > to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2))) 
			-- 			and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 >= (21+2/6)
			-- 					and (to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 <= 24
			-- 				)
			-- 	,pay_num,0)
			-- ELSE 0 end,0) as pay_num_D4_1
		    -- ,nvl(case when goods_name rlike '八段锦' and b.pay_time is not null
			-- 	then if(b.pay_time > to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2))) 
			-- 			and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 >= 22
			-- 					and (to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 <= 24
			-- 				
			-- 				)
			-- 	,pay_sum,0)
			--   when goods_name not rlike '八段锦' and b.pay_time is not null
			--   	then if(b.pay_time > to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2))) 
			-- 			and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 >=(21+2/6)
			-- 					and (to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 <= 24
			-- 				)
			-- 	,pay_sum,0)
			-- ELSE 0 end,0) as pay_sum_D4_1
		   
		   
		   ,substr(a.goods_name,2,7) as goods_name_period
		   ,if(a.wx_rel_status in (2,3),1,0) wx_rel_status
		   ,if(a.wx_rel_status in (2,3) and unix_timestamp(a.wx_add_time)-unix_timestamp(a.created_at)<=300,1,0) wx_active
		   ,a.ifcollect
		   ,if(a.ifcollect = 1 and unix_timestamp(a.collect_time)-unix_timestamp(a.wx_add_time)<=3600,1,0) collect_active
		   ,nvl(d.ifcome0,0) ifcome0
		   ,nvl(d.ifok0,0) ifok0
		   ,nvl(d.ifcome1,0) ifcome1
		   ,nvl(d.ifok1,0) ifok1
		   ,nvl(d.ifcome2,0) ifcome2
		   ,nvl(d.ifok2,0) ifok2
		   ,nvl(d.ifcome3,0) ifcome3
		   ,nvl(d.ifok3,0) ifok3 
		   ,nvl(d.ifcome4,0) ifcome4
		   ,nvl(d.ifok4,0) ifok4 
		   ,nvl(d.ifcome5,0) ifcome5
		   ,nvl(d.ifok5,0) ifok5
		   ,if(e.member_id is null,0,1) old_user
		   ,if(a.wx_rel_status in (2,3),1,0) wx_rel_status_3
	FROM dw.dwd_xt_user a
	LEFT JOIN buycourse b -- 付费数据
	ON a.xe_id = b.user_id AND a.special_id = b.owner_class -- AND a.cat = b.cat
	LEFT JOIN cac c -- 消耗数据
	ON c.cost_id = a.cost_id AND c.d_date = to_date(a.created_at)
	left join (
		select   id
                ,goods_id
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
        from da.da_course_user_class_records
        where dt = '${datebuf}'
        group by id
                ,goods_id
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
	)d -- 上课数据
	on d.id = a.member_id
	and d.goods_id = a.special_id 
	left join (
		select	 member_id
				,special_id
		from (
			SELECT  m.special_xe_id as special_id
       				,m.member_id
       				,ROW_NUMBER() over(PARTITION BY m.member_id ORDER BY  m.addtime asc) AS rnum
			FROM dw.tdlive_xiaoe_special_member_relation m -- 学员和专栏关系
			LEFT JOIN dw.tdlive_xiaoe_special xs
			ON m.special_xe_id = xs.xe_id
			WHERE xs.goods_name LIKE '%训练营%'
			AND xs.goods_name NOT LIKE '%老学员%'
			AND xs.goods_name LIKE '%太极%'
			AND xs.goods_name NOT LIKE '%测试%'
			AND m.member_sales_id NOT IN (0, 303)
			AND m.member_id IN ( 
			    SELECT m.member_id 
			    FROM dw.tdlive_xiaoe_special_member_relation m 
			    LEFT JOIN dw.tdlive_xiaoe_special xs 
			    ON m.special_xe_id = xs.xe_id 
			    WHERE xs.goods_name LIKE '%训练营%' 
			    AND xs.goods_name NOT LIKE '%老学员%' 
			    AND xs.goods_name LIKE '%太极%' 
			    AND xs.goods_name NOT LIKE '%测试%' 
			    AND m.member_sales_id NOT IN (0, 303) 
			    GROUP BY m.member_id 
			    HAVING COUNT(1) > 1
    			)
		) t
		where rnum > 1
	) e -- 判断是否重复
	on e.member_id = a.member_id and e.special_id = a.special_id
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
	WHERE a.dt = '${datebuf}'
	AND a.member_status = 1
	AND a.trade_state IN ('SUCCESS', 'PREPARE')
	AND a.sales_id > 0
	-- AND to_date(a.created_at) >= '2024-07-01'
	AND substr(a.goods_name, 2, 6) >= '240601'    -- 东雷20240825注：期次限制
	and a.goods_name rlike '太极'
)
-- case GROUPING__ID 
--  				when 127 then '品类x期次'
--  				when 63 then '品类x期次x渠道'
-- 				when 31 then '品类x期次x渠道x版位'
-- 				when 15 then '品类x期次x渠道x版位x价格'
-- 			    when 7 then '品类x期次x渠道x版位x价格x手机号'
-- 				when 0 then '品类x期次x渠道x版位x价格x手机号x销售x组别x部门'
-- 				when 4 then '品类x期次x渠道x版位x价格x手机号x销售x部门'
-- 				when 6 then '品类x期次x渠道x版位x价格x手机号x部门'				
-- 		 end as group_type
select 	 GROUPING__ID
		,cat
		,goods_name_period
		,platform_name
		,pos
		-- ,price
		-- ,mobile
		,sales_name
		,user_group
		,department
		--,old_user
		,SUM(cac) as cost 
		,SUM(cac_real) as cost_real 
		,SUM(user_num) as user_num
		,sum(pay_num_D4) as pay_num_D4
		,sum(pay_sum_D4) as pay_sum_D4
		,nvl(sum(pay_sum_D4) / SUM(cac_real),0) as roi_D4
		,sum(pay_num) as pay_num 
		,sum(pay_sum) as pay_sum
		,nvl(sum(pay_sum) / SUM(cac_real),0) as roi 
		,sum(wx_rel_status) / SUM(user_num) as wx_rate
		,sum(wx_active) / SUM(user_num) as wx_active_rate
		,sum(ifcollect) / SUM(user_num) as collect_rate 
		,sum(collect_active) / SUM(user_num) as collect_active_rate
		,sum(ifcome0) /sum(user_num) ifcome0_rate
		,sum(ifok0) /sum(user_num) ifok0_rate
		,sum(ifcome1) /sum(user_num) ifcome1_rate
		,sum(ifok1) /sum(user_num) ifok1_rate
		,sum(ifcome2) /sum(user_num) ifcome2_rate
		,sum(ifok2) /sum(user_num) ifok2_rate
		,sum(ifcome3) /sum(user_num) ifcome3_rate
		,sum(ifok3) /sum(user_num) ifok3_rate
		,sum(ifcome4) /sum(user_num) ifcome4_rate
		,sum(ifok4) /sum(user_num) ifok4_rate
		,sum(ifcome5) /sum(user_num) ifcome5_rate
		,sum(ifok5) /sum(user_num) ifok5_rate
		,sum(wx_rel_status_3)/SUM(user_num) as wx_3_rate
from mid 
group by cat
		,goods_name_period
		,platform_name
		,pos
		-- ,price
		-- ,mobile
		,sales_name
		,user_group
		,department
		--,old_user
grouping sets (
		 (cat,goods_name_period)
		,(cat,goods_name_period,platform_name)
		,(cat,goods_name_period,platform_name,pos)
		,(cat,goods_name_period,platform_name,pos,sales_name,user_group,department)
		)
;

-------------------------------------------- 20240822_头条直播付费流

SET hive.execution.engine = tez;
WITH buycourse AS
( -- 用户+归属期次对应的订单数和金额，不考虑退费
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
		AND goods_name rlike '筑基'
		AND price_high > 19900 
	) b
	ON a.resource_id = b.xe_id
	WHERE a.dt = '${datebuf}'
	AND to_date(a.pay_time) <= '${datebuf}'
	-- AND to_date(a.pay_time) >= '2024-07-01'
	AND a.resource_type IN (8, 100008)
	AND a.order_state IN (1, 10, 11)
	AND a.price > 0
	AND a.xiaoe_order_type != '开放API导入订单' 
	and b.xe_id is not null
) , cost AS
(
	select 	 pos
			,d_date
			,sum(cost) cost
			,sum(cost_real) cost_real
	from da.da_course_daily_cost_by_adid
	where dt = '${datebuf}'
	and pos = '头条直播付费流'
	and cat = '太极'
	group by pos
			,d_date
) , user_num AS
(
	SELECT  pos
	       ,to_date(created_at) AS d_date
	       ,COUNT(*) num
	FROM dw.dwd_xt_user
	WHERE dt = '${datebuf}'
	AND member_status = 1
	AND trade_state IN ('SUCCESS', 'PREPARE')
	AND sales_id > 0
	AND to_date(created_at) >= '2024-05-28'
	and cat = '太极'
	GROUP BY  pos
	         ,to_date(created_at)
) , cac AS
(
	SELECT  a.pos
	       ,a.d_date
	       ,nvl(a.cost/b.num,0)      AS cac
	       ,nvl(a.cost_real/b.num,0) AS cac_real
	FROM cost a
	LEFT JOIN user_num b
	ON a.pos = b.pos AND a.d_date = b.d_date
) , mid AS
(
	SELECT  a.goods_name
		   ,a.platform_name
		   ,a.pos
	       ,nvl(b.pay_time,'') pay_time
	       ,nvl(b.pay_num,0) pay_num
	       ,nvl(b.pay_sum,0) pay_sum
	       ,nvl(c.cac,0) cac
	       ,nvl(c.cac_real,0) cac_real
		   ,1 as user_num 
		   
		   ,nvl(case when a.goods_name rlike '八段锦|5天训练营' and b.pay_time is not null
				then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 22,pay_num,0) -- 改为直播结束后30分钟
			    
				when a.goods_name rlike '晨课' and b.pay_time is not null 
			    then if(b.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 8.5,pay_num,0) -- 0910起有晨课班,时间节点为早上8.30
			    
				when a.goods_name not rlike '八段锦|5天训练营' and b.pay_time is not null
			  	then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < if(substr(a.goods_name,2,6)>='240903',21.5,(20.5+5/6)),pay_num,0) -- 0903期之后改为21:30
			ELSE 0 end,0) as pay_num_D4
		   
		   ,nvl(case when a.goods_name rlike '八段锦|5天训练营' and b.pay_time is not null
				then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 22,pay_sum,0)
				
				when a.goods_name rlike '晨课' and b.pay_time is not null 
			    then if(b.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 8.5,pay_num,0) -- 0910起有晨课班,时间节点为早上8.30
				
				when a.goods_name not rlike '八段锦|5天训练营' and b.pay_time is not null
			  	then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < if(substr(a.goods_name,2,6)>='240903',21.5,(20.5+5/6)),pay_sum,0)
			ELSE 0 end,0) as pay_sum_D4
		   
		   ,case when a.goods_name rlike '八段锦' then '八段锦'
		   		 when a.goods_name rlike '晨课' then '晨课'
				 when a.goods_name rlike '5天训练营' then '5天体验课'
		   		else '老体验课' end  as cat
		   
		   --,nvl(case when goods_name rlike '八段锦|5天训练营' and b.pay_time is not null
			--	then if(b.pay_time > to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2))) and (to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 < 21.5,pay_num,0)
			--  when goods_name not rlike '八段锦|5天训练营' and b.pay_time is not null
			--  	then if(b.pay_time > to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2))) and (to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 < 20+5/6,pay_num,0)
			--ELSE 0 end,0) as pay_num_D4
		   --,nvl(case when goods_name rlike '八段锦|5天训练营' and b.pay_time is not null
			--	then if(b.pay_time > to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2))) and (to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 < 21.5,pay_sum,0)
			--  when goods_name not rlike '八段锦|5天训练营' and b.pay_time is not null
			--  	then if(b.pay_time > to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2))) and (to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(goods_name,4,2),substr(goods_name,6,2)))))/3600-3*24 < 20+5/6,pay_sum,0)
			--ELSE 0 end,0) as pay_sum_D4
		   --,if(goods_name rlike '八段锦','八段锦',if(a.goods_name rlike '5天训练营','5天训练营','老体验课')) as cat
		   
		   
		   
		   ,substr(goods_name,2,7) as goods_name_period
	FROM dw.dwd_xt_user a
	LEFT JOIN buycourse b
	ON a.xe_id = b.user_id 
	AND a.special_id = b.owner_class 
	AND a.cat = b.cat
	LEFT JOIN cac c
	ON c.pos = a.pos 
	AND c.d_date = to_date(a.created_at)
	WHERE a.dt = '${datebuf}'
	AND a.member_status = 1
	AND a.trade_state IN ('SUCCESS', 'PREPARE')
	AND a.sales_id > 0
	AND substr(a.goods_name, 2, 6) >= '240601' 
	and goods_name rlike '太极'
)
select 	 cat
		,goods_name_period
		,platform_name
		,pos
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
where pos = '头条直播付费流'
group by cat
		,goods_name_period
		,platform_name
		,pos
;



