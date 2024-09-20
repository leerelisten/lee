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
	-- AND to_date(a.pay_time) >= '2024-07-01'
	AND a.resource_type IN (8, 100008)
	AND a.order_state IN (1, 10, 11)
	AND a.price > 0
	AND a.xiaoe_order_type != '开放API导入订单'  -- 创建订单：crm后台创建的商品订单，通过API导入小鹅通，不能收两遍钱
	and b.xe_id is not null
	group by a.user_id
	       ,a.owner_class
) ,tmp1 as ( 
			    SELECT m.member_id 
			    FROM dw.tdlive_xiaoe_special_member_relation m   -- 记录用户id+专栏id+领课时间的表，对应CRM-训练营学员管理-详情-班级信息
			    LEFT JOIN dw.tdlive_xiaoe_special xs 
			    ON m.special_xe_id = xs.xe_id 
			    WHERE xs.goods_name LIKE '%训练营%' 
			    AND xs.goods_name NOT LIKE '%老学员%'    -- 购买正价课后又上体验课叫XXX老学员XXX
			    AND xs.goods_name LIKE '%太极%' 
			    AND xs.goods_name NOT LIKE '%测试%' 
			    AND m.member_sales_id NOT IN (0, 303) 
			    GROUP BY m.member_id 
			    HAVING COUNT(1) > 1
    			)
, cost AS
(
	SELECT  costid         AS cost_id
	       ,d_date
	       ,SUM(cost)      AS cost
	       ,SUM(cost_real) AS cost_real
	FROM da.da_course_daily_cost_by_adid
	WHERE dt = '${datebuf}'
	and case when pos = '头条直播付费流' and price = '1元' then  d_date >= '2024-07-05'
		else d_date >= '2024-05-28' end 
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
) , cost2 AS
(
	select 	 pos
			,d_date
			,sum(cost) cost
			,sum(cost_real) cost_real
	from da.da_course_daily_cost_by_adid
	where dt = '${datebuf}'
	and pos = '头条直播付费流'
	and price = '1元'
	and cat = '太极'
	AND d_date >= '2024-05-28'
	and d_date < '2024-07-05'
	group by pos
			,d_date
) , user_num2 AS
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
	and to_date(created_at) < '2024-07-05'
	and cat = '太极'
	and pos = '头条直播付费流'
	and price = '1元'
	GROUP BY  pos
	         ,to_date(created_at)
) , cac2 AS
(
	SELECT  a.pos
	       ,a.d_date
	       ,nvl(a.cost/b.num,0)      AS cac
	       ,nvl(a.cost_real/b.num,0) AS cac_real
	FROM cost2 a
	LEFT JOIN user_num2 b
	ON a.pos = b.pos AND a.d_date = b.d_date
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
		   ,a.cost_id
		   ,a.sucai_id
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
		   		else '老体验课' end  as cat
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
		   ,if(e.member_id is null,'新用户','老用户') old_user
		   ,if(f.ex_unionid is not null,1,0) wx_rel_status_fix
		   ,if(f.ex_unionid is not null and unix_timestamp(f.created_at)-unix_timestamp(a.created_at)<=300,1,0) wx_active_fix
	FROM dw.dwd_xt_user a
	LEFT JOIN buycourse b -- 付费数据
	ON a.xe_id = b.user_id AND a.special_id = b.owner_class -- AND a.cat = b.cat
	
	LEFT JOIN cac c -- 【重要】消耗数据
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
	left join (-- 判断是否重复，新老用户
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
			AND m.member_id IN (select * from tmp1)
		) t
		where rnum > 1
	) e 
	on e.member_id = a.member_id
	and e.special_id = a.special_id
	left join (-- 取加微时间，比较加微时间、立即提交时间是否5min以内
		select  a.ex_unionid
		        -- ,b.id
		        ,min(a.created_at) as created_at -- 取用户微信的首次加微时间(旧逻辑)
		from dw.tdlive_place_contact a 
		left join dw.tdlive_place_sales b 
		on a.userid = b.corp_userid
		where a.ex_unionid is not null 
		and a.ex_unionid <> ''
		group by a.ex_unionid
		        -- ,b.id
	) f 
	on a.unionid = f.ex_unionid 
	WHERE a.dt = '${datebuf}'
	AND a.member_status = 1
	AND a.trade_state IN ('SUCCESS', 'PREPARE')
	AND a.sales_id > 0
	-- AND to_date(a.created_at) >= '2024-07-01'
	AND substr(a.goods_name, 2, 6) >= '${start}'   -- 240617和240903
	AND substr(a.goods_name, 2, 6) <= '${end}'   
	and a.goods_name rlike '太极'
	and case when a.pos = '头条直播付费流' and a.price = '1元' then to_date(a.created_at) >= '2024-07-05'   -- 用户提交表单时间在7月5日之后
			else 1 = 1 end 
	
	union all 
	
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
		   ,a.cost_id
		   ,a.sucai_id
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
			  when a.goods_name not rlike '八段锦|5天训练营' and b.pay_time is not null
			  	then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < if(substr(a.goods_name,2,6)>='240903',21.5,(20.5+5/6)),pay_num,0) -- 0903期之后改为21:30
			ELSE 0 end,0) as pay_num_D4
		   ,nvl(case when a.goods_name rlike '八段锦|5天训练营' and b.pay_time is not null
				then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 22,pay_sum,0)
			  when a.goods_name not rlike '八段锦|5天训练营' and b.pay_time is not null
			  	then if(b.pay_time > to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2))) and ((to_unix_timestamp(b.pay_time)-to_unix_timestamp(to_date(concat_ws('-','2024',substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < if(substr(a.goods_name,2,6)>='240903',21.5,(20.5+5/6)),pay_sum,0)
			ELSE 0 end,0) as pay_sum_D4
		   ,case when a.goods_name rlike '八段锦' then '八段锦'
		   		 when a.goods_name rlike '5天训练营' then '5天体验课'
		   		else '老体验课' end  as cat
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
		   ,if(e.member_id is null,'新用户','老用户') old_user
		   ,if(f.ex_unionid is not null,1,0) wx_rel_status_fix
		   ,if(f.ex_unionid is not null and unix_timestamp(f.created_at)-unix_timestamp(a.created_at)<=300,1,0) wx_active_fix
	FROM dw.dwd_xt_user a
	LEFT JOIN buycourse b -- 付费数据
	ON a.xe_id = b.user_id AND a.special_id = b.owner_class -- AND a.cat = b.cat
	
	LEFT JOIN cac2 c -- 消耗数据
	ON c.pos = a.pos AND c.d_date = to_date(a.created_at)
	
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
			AND m.member_id IN (select * from tmp1)
		) t
		where rnum > 1
	) e -- 判断是否重复
	on e.member_id = a.member_id
	and e.special_id = a.special_id
	left join (
		select  a.ex_unionid
		        -- ,b.id
		        ,min(a.created_at) as created_at -- 取用户微信的首次加微时间(旧逻辑)
		from dw.tdlive_place_contact a 
		left join dw.tdlive_place_sales b 
		on a.userid = b.corp_userid
		where a.ex_unionid is not null 
		and a.ex_unionid <> ''
		group by a.ex_unionid
		        -- ,b.id
	) f 
	on a.unionid = f.ex_unionid 

	WHERE a.dt = '${datebuf}'
	AND a.member_status = 1
	AND a.trade_state IN ('SUCCESS', 'PREPARE')
	AND a.sales_id > 0
	AND substr(a.goods_name, 2, 6) >= '${start}' 
	AND substr(a.goods_name, 2, 6) <= '${end}' 
	and a.goods_name rlike '太极'
	and case when a.pos = '头条直播付费流' and a.price = '1元' then to_date(a.created_at) < '2024-07-05'  -- 用户提交表单时间在7月5日之前
			else 1 <> 1 end 
)
,mid2 as 
(
	select case GROUPING__ID    -- GROUPING_ID按照Select的所有维度顺序
					when 255 then '1.1_品类x期次'
					when 254 then '1.2_品类x期次x新老用户'
					when 31 then '2.1_品类x期次x渠道x版位x价格'
					when 30 then '2.2_品类x期次x渠道x版位x价格x新老用户'
					when 29 then '3.1品类x期次x渠道x版位x价格x素材'
					when 28 then '3.2_品类x期次x渠道x版位x价格x素材x新老用户'
					when 27 then '4.1_品类x期次x渠道x版位x价格x账户'
					when 26 then '4.2_品类x期次x渠道x版位x价格x账户x新老用户'
					when 23 then '5.1_品类x期次x渠道x版位x价格xH5_id'
					when 22 then '5.2_品类x期次x渠道x版位x价格xH5_idx新老用户'
					when 15 then '6.1_品类x期次x渠道x版位x价格x链路'
					when 14 then '6.2_品类x期次x渠道x版位x价格x链路x新老用户'
			end as group_type
			,cat
			,goods_name_period
			,platform_name
			,pos
			,price
			,link_type_v2
			,h5_id
			,cost_id
			,sucai_id
			-- ,mobile
			-- ,sales_name
			-- ,user_group
			-- ,department
			,old_user
			,SUM(cac) as cost 
			,SUM(cac_real) as cost_real 
			--,nvl(SUM(cac_real)/SUM(user_num),0) as cac_real
			,SUM(user_num) as user_num
			,sum(pay_num_D4) as pay_num_D4
			--,nvl(sum(pay_num_D4)/SUM(user_num),0) as conv_D4
			,sum(pay_sum_D4) as pay_sum_D4
			--,nvl(sum(pay_sum_D4) / SUM(cac_real),0) as roi_D4
			,sum(pay_num) as pay_num 
			--,nvl(sum(pay_num)/SUM(user_num),0) as conv
			,sum(pay_sum) as pay_sum
			--,nvl(sum(pay_sum) / SUM(cac_real),0) as roi 
			--,sum(wx_rel_status)/ SUM(user_num) as wx_rate
			--,sum(wx_active)/ SUM(user_num) as wx_active_rate
			,sum(wx_rel_status_fix) as wx_rel_status_fix-- / SUM(user_num) as wx_fix_rate
			,sum(wx_active_fix)     as wx_active_fix    -- / SUM(user_num) as wx_active_fix_rate
			,sum(ifcollect)         as ifcollect        -- / SUM(user_num) as collect_rate 
			,sum(collect_active)    as collect_active   -- / SUM(user_num) as collect_active_rate
			-- ,sum(ifcome0)/sum(user_num) ifcome0_rate
			-- ,sum(ifok0) /sum(user_num) ifok0_rate
			-- ,sum(ifcome1) /sum(user_num) ifcome1_rate
			-- ,sum(ifok1) /sum(user_num) ifok1_rate
			-- ,sum(ifcome2) /sum(user_num) ifcome2_rate
			-- ,sum(ifok2) /sum(user_num) ifok2_rate
			-- ,sum(ifcome3) /sum(user_num) ifcome3_rate
			-- ,sum(ifok3) /sum(user_num) ifok3_rate
			-- ,sum(ifcome4) /sum(user_num) ifcome4_rate
			-- ,sum(ifok4) /sum(user_num) ifok4_rate
			-- ,sum(ifcome5) /sum(user_num) ifcome5_rate
			-- ,sum(ifok5) /sum(user_num) ifok5_rate
	from mid 
	where substr(goods_name_period,1,6) >= '${start}'
	and substr(goods_name_period,1,6) not in ('240624','240710')
	group by cat
			,goods_name_period
			,platform_name
			,pos
			,price
			,link_type_v2
			,h5_id
			,cost_id
			,sucai_id
			-- ,mobile
			-- ,sales_name
			-- ,user_group
			-- ,department
			,old_user
	grouping sets (
			(cat,goods_name_period) -- 期次
			,(cat,goods_name_period,old_user) -- 期次x新老用户
			-- ,(cat,goods_name_period,platform_name)
			-- ,(cat,goods_name_period,platform_name,pos)
			,(cat,goods_name_period,platform_name,pos,price) -- 期次x版位x价格
			,(cat,goods_name_period,platform_name,pos,price,old_user) -- 期次x版位x价格x新老用户
			,(cat,goods_name_period,platform_name,pos,price,link_type_v2) -- 期次x版位x价格x链路
			,(cat,goods_name_period,platform_name,pos,price,link_type_v2,old_user) -- 期次x版位x价格x链路x新老用户
			,(cat,goods_name_period,platform_name,pos,price,cost_id) -- 期次x版位x价格x账户
			,(cat,goods_name_period,platform_name,pos,price,cost_id,old_user) -- 期次x版位x价格x账户x新老用户
			,(cat,goods_name_period,platform_name,pos,price,sucai_id) -- 期次x版位x价格x素材
			,(cat,goods_name_period,platform_name,pos,price,sucai_id,old_user) -- 期次x版位x价格x素材x新老用户
			,(cat,goods_name_period,platform_name,pos,price,h5_id) -- 期次x版位x价格xh5
			,(cat,goods_name_period,platform_name,pos,price,h5_id,old_user) -- 期次x版位x价格xh5x新老用户
			)
)

			
SELECT  group_type
       ,cat
       ,goods_name_period
       ,platform_name
       ,pos
       ,price
       ,link_type_v2
       ,h5_id
       ,cost_id
       ,sucai_id
	   ,old_user
	   ,cost 
	   ,cost_real 
	   --,cac_real
	   ,user_num
	   ,pay_num_D4
	   --,conv_D4
	   ,pay_sum_D4
	   --,roi_D4
	   ,pay_num 
	   --,conv
	   ,pay_sum
	   --,roi 
	   --,wx_rate
	   --,wx_active_rate
	   ,wx_rel_status_fix   --,wx_fix_rate
	   ,wx_active_fix       --,wx_active_fix_rate
	   ,ifcollect           --,collect_rate 
	   ,collect_active      --,collect_active_rate
	   --,ifcome0_rate
	   --,ifok0_rate
	   --,ifcome1_rate
	   --,ifok1_rate
	   --,ifcome2_rate
	   --,ifok2_rate
	   --,ifcome3_rate
	   --,ifok3_rate
	   --,ifcome4_rate
	   --,ifok4_rate
	   --,ifcome5_rate
	   --,ifok5_rate
	   ---- 用加微率计算
	   /*,cast('${ratio1}' as float) as ratio1 -- 销售做功参数1
	   ,wx_active_fix_rate / cac_real * 100 as customer_quality_wx -- 例子质量
	   ,wx_fix_rate / wx_active_fix_rate - 1 as sales_efficient_wx -- 销售做功
	   ,roi_D4 / ( 1 + cast('${ratio1}' as float ) * ( wx_fix_rate / wx_active_fix_rate - 1) )   as roi_D4_fix_wx -- 剔除销售做功的修正D4ROI,暂时用的参数为0.5
	   ,(roi_D4 / ( 1 + cast('${ratio1}' as float ) * ( wx_fix_rate / wx_active_fix_rate - 1) )) / (wx_active_fix_rate / cac_real * 100 ) as rate_wx
	   ,avg(roi_D4 / ( 1 + cast('${ratio1}' as float ) * ( wx_fix_rate / wx_active_fix_rate - 1) ) ) 
	   			over (PARTITION by group_type,cat,platform_name,pos,price,link_type_v2,h5_id,cost_id,sucai_id,old_user 
						order by goods_name_period rows between 4 PRECEDING and CURRENT row ) 							as roi_D4_fix_5_period_AVG_wx -- 修正D4ROI-5期移动平均
	   ,stddev(roi_D4 / ( 1 + cast('${ratio1}' as float ) * ( wx_fix_rate / wx_active_fix_rate - 1) ) ) 
	   			over (PARTITION by group_type,cat,platform_name,pos,price,link_type_v2,h5_id,cost_id,sucai_id,old_user 
						order by goods_name_period rows between 4 PRECEDING and CURRENT row ) 							as roi_D4_fix_5_period_STDEV_wx -- 修正D4ROI-5期标准差
	   ,stddev(roi_D4 / ( 1 + cast('${ratio1}' as float ) * ( wx_fix_rate / wx_active_fix_rate - 1) ) ) 
	   			over (PARTITION by group_type,cat,platform_name,pos,price,link_type_v2,h5_id,cost_id,sucai_id,old_user 
						order by goods_name_period rows between 4 PRECEDING and CURRENT row ) 
		/ avg(roi_D4 / ( 1 + cast('${ratio1}' as float ) * ( wx_fix_rate / wx_active_fix_rate - 1) ) ) 
	   			over (PARTITION by group_type,cat,platform_name,pos,price,link_type_v2,h5_id,cost_id,sucai_id,old_user 
						order by goods_name_period rows between 4 PRECEDING and CURRENT row ) 							as roi_D4_fix_5_period_CV_wx -- 修正D4ROI-5期变异系数
	   ---- 尝试按照问卷计算
	   ,cast('${ratio2}' as float) as ratio2 -- 销售做功参数2
	   ,collect_active_rate / cac_real * 100 as customer_quality_collect -- 例子质量
	   ,collect_rate / collect_active_rate - 1 as sales_efficient_collect -- 销售做功
	   ,roi_D4 / (1 + cast('${ratio2}' as float) * (collect_rate / collect_active_rate - 1) ) as roi_D4_fix_collect -- 剔除销售做功的修正D4ROI,暂时用的参数为0.5
	   ,(roi_D4 / (1 + cast('${ratio2}' as float) * (collect_rate / collect_active_rate - 1) )) / (collect_active_rate / cac_real * 100) rate_collect
	   ,avg(roi_D4 / (1 + cast('${ratio2}' as float) * (collect_rate / collect_active_rate - 1) ) ) 
	   			over (PARTITION by group_type,cat,platform_name,pos,price,link_type_v2,h5_id,cost_id,sucai_id,old_user 
						order by goods_name_period rows between 4 PRECEDING and CURRENT row ) 							as roi_D4_fix_5_period_AVG_collect -- 修正D4ROI-5期移动平均
	   ,stddev(roi_D4 / (1 + cast('${ratio2}' as float) * (collect_rate / collect_active_rate - 1) ) ) 
	   			over (PARTITION by group_type,cat,platform_name,pos,price,link_type_v2,h5_id,cost_id,sucai_id,old_user 
						order by goods_name_period rows between 4 PRECEDING and CURRENT row ) 							as roi_D4_fix_5_period_STDEV_collect -- 修正D4ROI-5期标准差
	   ,stddev(roi_D4 / (1 + cast('${ratio2}' as float) * (collect_rate / collect_active_rate - 1) ) ) 
	   			over (PARTITION by group_type,cat,platform_name,pos,price,link_type_v2,h5_id,cost_id,sucai_id,old_user 
						order by goods_name_period rows between 4 PRECEDING and CURRENT row ) 
		/ avg(roi_D4 / (1 + cast('${ratio2}' as float) * (collect_rate / collect_active_rate - 1) ) ) 
	   			over (PARTITION by group_type,cat,platform_name,pos,price,link_type_v2,h5_id,cost_id,sucai_id,old_user 
						order by goods_name_period rows between 4 PRECEDING and CURRENT row ) 							as roi_D4_fix_5_period_CV_collect -- 修正D4ROI-5期变异系数
	   ,cast('${ratio3}' as float) as ratio3 -- 加权参数3
	   ,cast('${ratio4}' as float) as ratio4 -- 销售做功参数4
	   ,(wx_active_fix_rate * cast('${ratio3}' as float) + collect_active_rate * (1 - cast('${ratio3}' as float))) / cac_real * 100 as customer_quality_weight
	   ,(wx_fix_rate / wx_active_fix_rate - 1 ) * cast('${ratio3}' as float) + (collect_rate / collect_active_rate - 1 ) * (1 - cast('${ratio3}' as float)) as sales_efficient_weight
	   ,roi_D4 / (1+ cast('${ratio4}' as float ) * (wx_fix_rate / wx_active_fix_rate - 1 ) * cast('${ratio3}' as float) + (collect_rate / collect_active_rate - 1 ) * (1 - cast('${ratio3}' as float))) as roi_D4_fix_weight
	   ,(roi_D4 / (1+ cast('${ratio4}' as float ) * (wx_fix_rate / wx_active_fix_rate - 1 ) * cast('${ratio3}' as float) + (collect_rate / collect_active_rate - 1 ) * (1 - cast('${ratio3}' as float)))) / ((wx_active_fix_rate * cast('${ratio3}' as float) + collect_active_rate * (1 - cast('${ratio3}' as float))) / cac_real * 100) as weight_rate
	   ,avg(roi_D4 / (1+ cast('${ratio4}' as float ) * (wx_fix_rate / wx_active_fix_rate - 1 ) * cast('${ratio3}' as float) + (collect_rate / collect_active_rate - 1 ) * (1 - cast('${ratio3}' as float)))) 
	   			over (PARTITION by group_type,cat,platform_name,pos,price,link_type_v2,h5_id,cost_id,sucai_id,old_user 
						order by goods_name_period rows between 4 PRECEDING and CURRENT row ) 							as roi_D4_fix_5_period_AVG_weight -- 修正D4ROI-5期移动平均
	   ,stddev(roi_D4 / (1+ cast('${ratio4}' as float ) * (wx_fix_rate / wx_active_fix_rate - 1 ) * cast('${ratio3}' as float) + (collect_rate / collect_active_rate - 1 ) * (1 - cast('${ratio3}' as float)))) 
	   			over (PARTITION by group_type,cat,platform_name,pos,price,link_type_v2,h5_id,cost_id,sucai_id,old_user 
						order by goods_name_period rows between 4 PRECEDING and CURRENT row ) 							as roi_D4_fix_5_period_STDEV_weight -- 修正D4ROI-5期标准差
	   ,stddev(roi_D4 / (1+ cast('${ratio4}' as float ) * (wx_fix_rate / wx_active_fix_rate - 1 ) * cast('${ratio3}' as float) + (collect_rate / collect_active_rate - 1 ) * (1 - cast('${ratio3}' as float)))) 
	   			over (PARTITION by group_type,cat,platform_name,pos,price,link_type_v2,h5_id,cost_id,sucai_id,old_user 
						order by goods_name_period rows between 4 PRECEDING and CURRENT row ) 
		/ avg(roi_D4 / (1+ cast('${ratio4}' as float ) * (wx_fix_rate / wx_active_fix_rate - 1 ) * cast('${ratio3}' as float) + (collect_rate / collect_active_rate - 1 ) * (1 - cast('${ratio3}' as float)))) 
	   			over (PARTITION by group_type,cat,platform_name,pos,price,link_type_v2,h5_id,cost_id,sucai_id,old_user 
						order by goods_name_period rows between 4 PRECEDING and CURRENT row ) 							as roi_D4_fix_5_period_CV_weight -- 修正D4ROI-5期变异系数
	   ,ROW_NUMBER() over(PARTITION by group_type,cat,platform_name,pos,price,link_type_v2,h5_id,cost_id,sucai_id,old_user 
	   						order by goods_name_period) as rnum 
		*/
FROM mid2
;






------------------------------------------------------------------------- 20240822头条直播付费流 ------------------------------------------------------------------------- 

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
) , cost2 AS
(
	select 	 pos
			,d_date
			,sum(cost) cost
			,sum(cost_real) cost_real
	from da.da_course_daily_cost_by_adid
	where dt = '${datebuf}'
	and pos = '头条直播付费流'
	and price = '1元'
	and cat = '太极'
	group by pos
			,d_date
) , user_num2 AS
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
	and pos = '头条直播付费流'
	and price = '1元'
	GROUP BY  pos
	         ,to_date(created_at)
) , cac2 AS
(
	SELECT  a.pos
	       ,a.d_date
	       ,nvl(a.cost/b.num,0)      AS cac
	       ,nvl(a.cost_real/b.num,0) AS cac_real
	FROM cost2 a
	LEFT JOIN user_num2 b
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
	and a.goods_name rlike '太极'
	and a.pos = '头条直播付费流'
	and a.price = '1元'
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
group by cat
		,goods_name_period
		,platform_name
		,pos
;



----- 性别
with user_profile AS --取用户问卷明细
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
	WHERE dt = '${datebuf}'
	and d_date > '2024-04-28' 
	and form_name = '【武当秘传】养生太极入学登记'
)


select a.goods_name,a.platform_name,a.pos,a.price,a.h5_id,a.cost_id,nvl(b.sex,'未填写') sex,count(*)
from dwd_xt_user a 
left join user_profile b 
on a.member_id = b.member_id
and a.goods_name = b.goods_name
where a.dt = '${datebuf}'
AND a.member_status = 1
AND a.trade_state IN ('SUCCESS', 'PREPARE')
AND a.sales_id > 0		
and a.goods_name rlike '太极养生'
and substr(a.goods_name,2,6) >= '240617'
and a.platform_name = '抖音'
and a.pos = '头条直播付费流'
and a.price = '1元'
group by a.goods_name,a.platform_name,a.pos,a.price,a.h5_id,a.cost_id,nvl(b.sex,'未填写')





明根林 '1797548147688457
明根林 '1800360014353481
明根林 '1796114459692458
明根林 '1796114459052043
张巧 '1797548340225033
张巧 '1797548338466889
张巧 '1797548342292778
张巧 '1797548340880409
利柔敏 '1797548050773066
朱萍萍 '1797548052104281
朱萍萍 '1797548149683204
张湾 '1777359559985165
张湾 '1801820706806851
张湾 '1801820707617963
张湾 '1801820768689161