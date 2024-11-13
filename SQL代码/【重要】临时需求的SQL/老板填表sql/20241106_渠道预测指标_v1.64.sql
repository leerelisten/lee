set hive.execution.engine = tez;
WITH buycourse AS
( -- 用户+归属期次对应的订单数和金额，不考虑退费
	SELECT  a.user_id
	       ,a.owner_class
	       ,min(a.pay_time) pay_time -- 如果同一期支付多次 只取首次支付成功时间
	       ,sum(b.pay_num) pay_num
	       ,sum(b.pay_sum) pay_sum
	FROM dw.tdlive_xiaoe_order_dt a
	JOIN
	(
		SELECT  xe_id
		       , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN '太极'
                         WHEN TRIM(goods_name) LIKE '%唤活养生%' THEN '养生'
                          WHEN TRIM(goods_name) LIKE '%变美%' THEN '中医变美'
                         WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
                         WHEN TRIM(goods_name) RLIKE '(系统课|试学课)$|形韵课' THEN '古典舞' END AS cat
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%', 0.5, 1.0)
                         WHEN TRIM(goods_name) LIKE '%唤活养生%' THEN 1.0
                         WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN 1.0
                         WHEN TRIM(goods_name) LIKE '%变美%' THEN 1.0
                         WHEN TRIM(goods_name) RLIKE '系统课$|形韵课' THEN 1.0
                         WHEN TRIM(goods_name) RLIKE '试学课$' THEN 0.25
                         ELSE 0.0 END                                                            AS pay_num
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%', 999, 1980)
                         WHEN TRIM(goods_name) RLIKE '唤活养生|形韵课|瑜伽' THEN 1980
                         WHEN TRIM(goods_name) RLIKE '系统课$' THEN 3980
                         WHEN TRIM(goods_name) LIKE '%变美%' THEN 1980
                         WHEN TRIM(goods_name) RLIKE '试学课$' THEN 999
                         ELSE 0 END                                                              AS pay_sum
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
)

,tmp1 as (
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
, cost AS
(
	SELECT  cost_id         AS cost_id
	       ,d_date
	       ,SUM(cost)      AS cost
	       ,SUM(cost_real) AS cost_real
	FROM da.da_course_daily_cost_by_adid
	WHERE dt = '${datebuf}'
	and case when pos = '头条直播付费流' and price = '1元' then  d_date >= '2024-07-05'
		else d_date >= '2024-05-28' end
	GROUP BY  cost_id
	         ,d_date
)
, users_1 as -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
(
       select   *
				,CASE WHEN a.pos = '本地推直播' THEN '直播一组-本地推直播'
                      WHEN a.pos = '腾讯视频号直播付费流' THEN '直播二组-视频号直播'
                      WHEN a.pos = '千川直播' THEN '直播三组-千川直播'
                      WHEN a.pos = '抖加' THEN '直播一组-抖加'
                      WHEN a.pos = '小店随心推' THEN '直播一组-小店随心推'
                      ELSE nvl(a.cost_id, '9999') END             AS cost_id2
               ,CASE WHEN a.pos IN ('千川直播', '腾讯视频号直播付费流', '本地推直播','抖加','小店随心推') THEN CONCAT_WS('-',
                                                                                                CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                                SUBSTR(a.goods_name, 4, 2),
                                                                                                SUBSTR(a.goods_name, 6, 2))
                ELSE TO_DATE(a.created_at) END AS d_date
			--    ,to_date(a.created_at) as d_date -- 如果消耗为空用这个
       from dw.dwd_xt_user a
       where a.dt = '${datebuf}'
       and to_date(concat('20', substr(a.goods_name, 2, 2), '-', substr(a.goods_name, 4, 2), '-', substr(a.goods_name, 6, 2))) >= '2024-05-01'
       and a.created_at >= '2024-05-01'
       and a.goods_name not like '%测试%'
       and (a.platform_name != '小糖私域' OR a.pos != '私域群活码')   -- 20241113 剔除私域群活码
)
, user_num AS
(
	SELECT  cost_id2
	       ,d_date
	       ,COUNT(*) num
	FROM users_1
	WHERE member_status = 1
	AND trade_state IN ('SUCCESS', 'PREPARE')
	AND sales_id > 0
	GROUP BY  cost_id2
	         ,d_date
)
, cac AS
(
	SELECT  a.cost_id
	       ,a.d_date
	       ,nvl(a.cost/b.num,0)      AS cac
	       ,nvl(a.cost_real/b.num,0) AS cac_real
	FROM cost a
	LEFT JOIN user_num b
	ON a.cost_id = b.cost_id2 
	AND a.d_date = b.d_date
)
, mid AS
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
		   ,a.cost_id2
		   ,a.sucai_id
	       ,split(regexp_replace(trim(a.sales_name),'[0-9]',''),'（')[0] as sales_name
	       ,a.department
	       ,a.user_group
	       ,a.created_at
	       ,a.is_get_ticket
	       ,nvl(b.pay_time,'') pay_time
	       ,nvl(b.pay_num,0) pay_num
	       ,nvl(b.pay_sum,0) pay_sum
	       ,CASE
           -- 11.12日调整KOL定价
                   WHEN TO_DATE(a.created_at) >= '2024-11-12' AND a.platform_name = '非标' AND
	                    a.pos = 'KOL直播' THEN 80
		   -- 11.04日调整非标版位定价
				   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos NOT IN ('KOL直播', '花螺直播', '达人KOC') THEN 50
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos = 'KOL直播' THEN 100
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos = '花螺直播' THEN 80
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos = '达人KOC' THEN 60
		   -- 之前逻辑
                   WHEN a.platform_name = '非标' AND a.pos NOT IN ('花螺直播', 'KOL直播', '糖豆信息流', '达人KOC') THEN 50
                   WHEN a.pos IN ('花螺直播', 'KOL直播') THEN if(to_date(a.created_at) >= '2024-10-16',100,120)
                   WHEN a.pos = '糖豆信息流' THEN 50
				   WHEN a.pos = '达人KOC' THEN 80
                   WHEN a.platform_name = '小糖私域' THEN 50
				   WHEN a.pos = '腾讯地推' THEN 50
				   WHEN a.platform_name = '分销合作' THEN 50
                   ELSE NVL(c.cac, 0) END                                                    AS cac
           ,CASE
           -- 11.12日调整KOL定价
                   WHEN TO_DATE(a.created_at) >= '2024-11-12' AND a.platform_name = '非标' AND
	                    a.pos = 'KOL直播' THEN 80
		   -- 11.04日调整非标版位定价
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos NOT IN ('KOL直播', '花螺直播', '达人KOC') THEN 50
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos = 'KOL直播' THEN 100
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos = '花螺直播' THEN 80
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos = '达人KOC' THEN 60
            -- 之前逻辑
                   WHEN a.platform_name = '非标' AND a.pos NOT IN ('花螺直播', 'KOL直播', '糖豆信息流', '达人KOC') THEN 50
                   WHEN a.pos IN ('花螺直播', 'KOL直播') THEN if(to_date(a.created_at) >= '2024-10-16',100,120)
                   WHEN a.pos = '糖豆信息流' THEN 50
				   WHEN a.pos = '达人KOC' THEN 80
                   WHEN a.platform_name = '小糖私域' THEN 50
				   WHEN a.pos = '腾讯地推' THEN 50
				   WHEN a.platform_name = '分销合作' THEN 50
                   ELSE NVL(c.cac_real, 0) END                                               AS cac_real
		   ,1 as user_num

		   , NVL(CASE
                       -- 24.09.29更新，从0930期开始接下来要跑的“线上训练营”的版本d4是7点55上课，9点57下课哈
                       WHEN a.goods_name RLIKE '线上训练营' AND SUBSTR(a.goods_name, 2, 6) >= '240930' AND
                            b.pay_time IS NOT NULL
                           THEN IF(b.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) -
                                            3 * 24 * 3600) < 79020
                           , b.pay_num, 0) -- 9点57后30分钟 -- 20241016计算时不在延后30分钟by远远
                       WHEN a.goods_name RLIKE '八段锦|5天训练营' AND b.pay_time IS NOT NULL
                           THEN IF(b.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < 21.5
                           , b.pay_num, 0) 
                       WHEN a.goods_name NOT RLIKE '八段锦|5天训练营' AND b.pay_time IS NOT NULL
                           THEN IF(b.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20.5 + 1 / 3)
                           , b.pay_num, 0)
                       WHEN a.goods_name RLIKE '晨课' AND b.pay_time IS NOT NULL
                           THEN IF(b.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < 8.5
                           , b.pay_num, 0) -- 0910起有晨课班,时间节点为早上8.30
                       ELSE 0 END, 0)                                                        AS pay_num_D4
             , NVL(CASE
                       WHEN a.goods_name RLIKE '线上训练营' AND SUBSTR(a.goods_name, 2, 6) >= '240930' AND
                            b.pay_time IS NOT NULL
                           THEN IF(b.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) -
                                            3 * 24 * 3600) < 79020
                           , b.pay_sum, 0) -- 9点57后30分钟
                       WHEN a.goods_name RLIKE '八段锦|5天训练营' AND b.pay_time IS NOT NULL
                           THEN IF(b.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < 21.5
                           , b.pay_sum, 0)
                       WHEN a.goods_name NOT RLIKE '八段锦|5天训练营' AND b.pay_time IS NOT NULL
                           THEN IF(b.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20.5 + 1 / 3)
                           , b.pay_sum, 0)
                       WHEN a.goods_name RLIKE '晨课' AND b.pay_time IS NOT NULL
                           THEN IF(b.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < 8.5
                           , b.pay_sum, 0) -- 0910起有晨课班,时间节点为早上8.30
                       ELSE 0 END, 0)                                                        AS pay_sum_D4

		   ,case when a.goods_name rlike '八段锦' then '八段锦'
		   		 when a.goods_name rlike '晨课' then '晨课'
				 when a.goods_name rlike '5天训练营' then '5天体验课'
				 when a.goods_name rlike '线上训练营' then '线上训练营'
		   		else '老体验课' end  as cat
		   ,substr(a.goods_name,2,7) as goods_name_period
		   
		   ,if(a.trade_state IN ('SUCCESS', 'PREPARE') AND a.sales_id > 0,1,0) exp_user_status
		   ,if(a.wx_rel_status in (2,3,4),1,0) wx_rel_status_new
		   ,if(a.wx_rel_status in (2,3,4) and unix_timestamp(a.wx_add_time)-unix_timestamp(a.created_at)<=300,1,0) wx_active_new
		   ,a.member_status   -- 东雷20241024 23点注：重要，后面处理要用
		   
		   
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
		   ,nvl(g.interest,0) interest
		   ,nvl(g.influence,0) influence
	       ,nvl(g.sex,0) sex
	       ,nvl(g.age,0) age
	       ,a.d_date
	FROM users_1 a
	LEFT JOIN buycourse b -- 付费数据
	ON a.xe_id = b.user_id AND a.special_id = b.owner_class -- AND a.cat = b.cat
	LEFT JOIN cac c -- 消耗数据
	ON c.cost_id = a.cost_id2 AND c.d_date = a.d_date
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
		        ,min(a.created_at) as created_at -- 取用户微信的首次加微时间(旧逻辑)
		from dw.tdlive_place_contact a
		left join dw.tdlive_place_sales b
		on a.userid = b.corp_userid
		where a.ex_unionid is not null
		and a.ex_unionid <> ''
		group by a.ex_unionid
	) f
	on a.unionid = f.ex_unionid
	left join (
		select 	 member_id
				,goods_name
				,if(taiji_interest in ('曾经线上或线下学习过太极，计划提高','知道太极养生对健康的帮助，想学习太极'),1,0) interest   
				,if(taiji_influence in ('有时影响生活，需要调理改善','影响不大，或已经找到改善方式'),1,0) influence
				,if(sex = '女',1,0) sex
				,if(age_level in ('56-60岁','66-70岁','71岁及以上','51-55岁','61-65岁'),1,0) age
		from app.c_app_course_xt_user_profile
		where dt = '${datebuf}'
		) g --问卷
	on a.member_id = g.member_id
	and a.goods_name = g.goods_name
	WHERE a.dt = '${datebuf}'
	-- AND a.member_status = 1
	AND a.trade_state IN ('SUCCESS', 'PREPARE')
	AND a.sales_id > 0
	AND substr(a.goods_name, 2, 6) >= '${start}'
	AND substr(a.goods_name, 2, 6) <= '${end}'
	and a.goods_name rlike '太极'
)




/*SELECT  cat
       ,goods_name_period
-- select d_date
       ,platform_name
       ,pos
       ,price
       ,SUM(cac)                                                  AS cost
       ,SUM(cac_real)                                             AS cost_real
       ,nvl(SUM(cac_real)/SUM(user_num),0)                        AS cac_real
       ,SUM(user_num)                                             AS user_num
       ,SUM(pay_num_D4)                                           AS pay_num_D4
       ,nvl(SUM(pay_num_D4)/SUM(user_num),0)                      AS conv_D4
       ,SUM(pay_sum_D4)                                           AS pay_sum_D4
       ,nvl(SUM(pay_sum_D4) / SUM(cac_real),0)                    AS roi_D4
       ,SUM(pay_num)                                              AS pay_num
       ,nvl(SUM(pay_num)/SUM(user_num),0)                         AS conv
       ,SUM(pay_sum)                                              AS pay_sum
       ,nvl(SUM(pay_sum) / SUM(cac_real),0)                       AS roi
       -- ,nvl(SUM(wx_rel_status) / SUM(user_num),0)                 AS wx_rate
       -- ,nvl(SUM(wx_active) / SUM(user_num),0)                     AS wx_active_rate
       -- ,nvl(SUM(ifcollect) / SUM(user_num),0)                     AS collect_rate
       -- ,nvl(SUM(collect_active) / SUM(user_num),0)                AS collect_active_rate
       -- ,nvl(SUM(interest) / SUM(if(ifcollect > 0,user_num,0)),0)  AS interest_rate
       -- ,nvl(SUM(influence) / SUM(if(ifcollect > 0,user_num,0)),0) AS influence_rate
       -- ,nvl(SUM(sex) / SUM(if(ifcollect > 0,user_num,0)),0)       AS sex_rate
       -- ,nvl(SUM(age) / SUM(if(ifcollect > 0,user_num,0)),0)       AS age_rate
       ,SUM(wx_rel_status)                                        AS wx_num
       ,SUM(wx_active)                                            AS wx_active
       ,SUM(ifcollect)                                            AS ifcollect
       ,SUM(collect_active)                                       AS collect_active
       ,SUM(interest)                                             AS interest
       ,SUM(influence)                                            AS influence
       ,SUM(sex)                                                  AS sex
       ,SUM(age)                                                  AS age
FROM mid
WHERE substr(goods_name_period, 1, 6) >= '${start}'
AND substr(goods_name_period, 1, 6) NOT IN ('240624', '240710') -- 按期次统计时
-- where d_date >= '2024-09-01' -- 按日统计时
GROUP BY  cat
         ,goods_name_period -- 按期次统计时

-- group by d_date -- 按日统计时
         ,platform_name
         ,pos
         ,price
;*/


-- 按h5/cost_id统计头条直播付费流1元


SELECT  cat
       ,goods_name_period
       ,platform_name
       ,pos
       ,price
	--   ,h5_id
	   ,cost_id2
       ,SUM(case when member_status=1 then cac else 0 end) AS cost
       ,SUM(case when member_status=1 then cac_real else 0 end) AS cost_real
       ,nvl(SUM(case when member_status=1 then cac_real else 0 end)/SUM(case when member_status=1 then user_num else 0 end),0) AS cac_real
       ,SUM(case when member_status=1 then user_num else 0 end) AS user_num
       ,SUM(case when member_status=1 then pay_num_D4 else 0 end) AS pay_num_D4
       ,nvl(SUM(case when member_status=1 then pay_num_D4 else 0 end)/SUM(case when member_status=1 then user_num else 0 end),0) AS conv_D4
       ,SUM(case when member_status=1 then pay_sum_D4 else 0 end) AS pay_sum_D4
       ,nvl(SUM(case when member_status=1 then pay_sum_D4 else 0 end) / SUM(case when member_status=1 then cac_real else 0 end),0) AS roi_D4
       ,SUM(case when member_status=1 then pay_num else 0 end) AS pay_num
       ,nvl(SUM(case when member_status=1 then pay_num else 0 end)/SUM(case when member_status=1 then user_num else 0 end),0) AS conv
       ,SUM(case when member_status=1 then pay_sum else 0 end) AS pay_sum
       ,nvl(SUM(case when member_status=1 then pay_sum else 0 end) / SUM(case when member_status=1 then cac_real else 0 end),0) AS roi
       ,SUM(case when member_status=1 then wx_rel_status else 0 end)     AS wx_num    -- 老加微
       ,SUM(case when member_status=1 then wx_active else 0 end)         AS wx_active -- 老主动加微
       ,SUM(case when member_status=1 then ifcollect else 0 end)         AS ifcollect
       ,SUM(case when member_status=1 then collect_active else 0 end)    AS collect_active
       ,SUM(case when member_status=1 then interest else 0 end)          AS interest
       ,SUM(case when member_status=1 then influence else 0 end)         AS influence
       ,SUM(case when member_status=1 then sex else 0 end)               AS sex
       ,SUM(case when member_status=1 then age else 0 end)               AS age
	  
	  
	   ,SUM(case when member_status=1 then wx_rel_status_new else 0 end) AS wx_rel_status_new  -- 新加微
	   ,SUM(case when member_status=1 then wx_active_new else 0 end)     AS wx_active_new      -- 新主动加微
	   
	   ,SUM(exp_user_status)                                      AS exp_user_num              -- 支付成功
FROM mid
WHERE substr(goods_name_period, 1, 6) >= '${start}'
AND substr(goods_name_period, 1, 6) NOT IN ('240624', '240710')
and pos in ('头条直播付费流', '头条信息流','头条信息流(广州)')
and price = '1元'
GROUP BY  cat
		  ,goods_name_period
		  ,platform_name
		  ,pos
		  ,price
		--   ,h5_id
		  ,cost_id2		 
;


