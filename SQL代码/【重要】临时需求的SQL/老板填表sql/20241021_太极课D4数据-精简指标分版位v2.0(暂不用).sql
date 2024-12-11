SET hive.execution.engine = tez;
WITH buycourse AS
    ( -- 用户+归属期次对应的订单数和金额，不考虑退费
        SELECT a.user_id
             , a.owner_class
             --    ,b.cat -- 不使用自定义的品类，只使用用户小鹅通id+专栏id
             , MIN(a.pay_time) pay_time -- 如果同一期支付多次 只取首次支付成功时间
             , SUM(b.pay_num)  pay_num
             , SUM(b.pay_sum)  pay_sum
        FROM dw.tdlive_xiaoe_order_dt a
                 JOIN
             (SELECT xe_id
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
              WHERE goods_name NOT RLIKE '测试|定金|占座|老学员|回放'
                AND goods_name RLIKE '筑基'
                AND price_high > 19900) b
             ON a.resource_id = b.xe_id
        WHERE a.dt = '${datebuf}'
          AND TO_DATE(a.pay_time) <= '${datebuf}'
          -- AND to_date(a.pay_time) >= '2024-07-01'
          AND a.resource_type IN (8, 100008)
          AND a.order_state IN (1, 10, 11)
          AND a.price > 0
          AND a.xiaoe_order_type != '开放API导入订单'
          AND b.xe_id IS NOT NULL
        GROUP BY a.user_id
               , a.owner_class)

   , tmp1 AS (SELECT m.member_id
              FROM dw.tdlive_xiaoe_special_member_relation m
                       LEFT JOIN dw.tdlive_xiaoe_special xs
                                 ON m.special_xe_id = xs.xe_id
              WHERE xs.goods_name LIKE '%训练营%'
                AND xs.goods_name NOT LIKE '%老学员%'
                AND xs.goods_name LIKE '%太极%'
                AND xs.goods_name NOT LIKE '%测试%'
                AND m.member_sales_id NOT IN (0, 303)
              GROUP BY m.member_id
              HAVING COUNT(1) > 1)
   , cost AS
    (SELECT cost_id        AS cost_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '${datebuf}'
       AND CASE
               WHEN (pos = '头条直播付费流' AND price = '1元') OR pos IN
                                                                  ('腾讯视频号', '腾讯视频号信息流', '腾讯公众号',
                                                                   '腾讯朋友圈', '腾讯pcad', '腾讯公众号关注',
                                                                   '腾讯信息流通投', '腾讯优量汇')
                   THEN d_date >= '2024-07-05'
               ELSE d_date >= '2024-05-28' END
     GROUP BY cost_id
            , d_date)

   , users_1 AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT *
          , CASE
                WHEN a.pos = '本地推直播' THEN '直播一组-本地推直播'
                WHEN a.pos = '腾讯视频号直播付费流' THEN '直播二组-视频号直播'
                WHEN a.pos = '千川直播' THEN '直播三组-千川直播'
                WHEN a.pos = '抖加' THEN '直播一组-抖加'
                WHEN a.pos = '小店随心推' THEN '直播一组-小店随心推'
                WHEN a.pos = '脸书' THEN '海外投放组-脸书'
                WHEN a.pos = '大屏' THEN '非标-大屏'
                ELSE a.cost_id END             AS cost_id2
          , CASE
                WHEN a.pos IN ('千川直播', '腾讯视频号直播付费流', '本地推直播', '抖加', '小店随心推', '脸书', '大屏')
                    THEN CONCAT_WS(
                        '-',
                        CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                        SUBSTR(a.goods_name, 4, 2),
                        SUBSTR(a.goods_name, 6, 2))
                ELSE TO_DATE(a.created_at) END AS d_date
     --    ,to_date(a.created_at) end as d_date -- 如果匹配不上消耗用这个d_date
     FROM dw.dwd_xt_user a
     WHERE a.dt = '${datebuf}'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       AND a.goods_name NOT LIKE '%测试%')
   , user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users_1
     WHERE member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
     -- AND to_date(created_at) >= '2024-05-28'
     GROUP BY cost_id2
            , d_date)
   , cac AS
    (SELECT a.cost_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2 AND a.d_date = b.d_date)


/*-- 按版位计算头条直播付费流、腾讯信息流的部分
,cost2 AS
(
	select 	 pos
			,d_date
			,sum(cost) cost
			,sum(cost_real) cost_real
	from da.da_course_daily_cost_by_adid
	where dt = '${datebuf}'
	and ((pos = '头条直播付费流' and price = '1元') or pos in ('腾讯视频号','腾讯视频号信息流','腾讯公众号','腾讯朋友圈','腾讯pcad','腾讯公众号关注','腾讯信息流通投','腾讯优量汇'))
	and cat = '太极'
	AND d_date >= '2024-05-28'
	and d_date < '2024-07-05'
	group by pos
			,d_date
) 


, user_num2 AS
(
	SELECT  pos
	       ,d_date
	       ,COUNT(*) num
	FROM users_1
	WHERE member_status = 1
	AND trade_state IN ('SUCCESS', 'PREPARE')
	AND sales_id > 0
	AND to_date(created_at) >= '2024-05-28'
	and to_date(created_at) < '2024-07-05'
	and cat = '太极'
	and ((pos = '头条直播付费流' and price = '1元') or pos in ('腾讯视频号','腾讯视频号信息流','腾讯公众号','腾讯朋友圈','腾讯pcad','腾讯公众号关注','腾讯信息流通投','腾讯优量汇'))
	GROUP BY  pos
	         ,d_date
) 
, cac2 AS
(
	SELECT  a.pos
	       ,a.d_date
	       ,nvl(a.cost/b.num,0)      AS cac
	       ,nvl(a.cost_real/b.num,0) AS cac_real
	FROM cost2 a
	LEFT JOIN user_num2 b 
	ON a.pos = b.pos AND a.d_date = b.d_date
)*/


   , mid AS
    (SELECT a.goods_name
          , a.member_id
          , a.xe_id
          , a.platform_name
          , a.pos
          , a.price
          , a.mobile
          , a.link_type_v2
          , a.h5_id
          , a.cost_id2
          , a.sucai_id
          , SPLIT(REGEXP_REPLACE(TRIM(a.sales_name), '[0-9]', ''), '（')[0] AS sales_name
          , a.department
          , a.user_group
          , a.created_at
          , a.is_get_ticket
          , NVL(b.pay_time, '')                                               pay_time
          , NVL(b.pay_num, 0)                                                 pay_num
          , NVL(b.pay_sum, 0)                                                 pay_sum
          , CASE
            --20241211小糖私域CAC 45-->30
                WHEN TO_DATE(a.created_at) >= '2024-12-11' AND a.platform_name = '小糖私域' THEN 30
            --20241205小糖私域CAC 50-->45
                WHEN TO_DATE(a.created_at) >= '2024-12-05' AND a.platform_name = '小糖私域' THEN 45
                WHEN a.platform_name = '非标' AND a.pos = '大屏' THEN NULL --20241202剔除所有大屏
            --12.2日调整达人cac 50->45
                WHEN TO_DATE(a.created_at) >= '2024-12-02' AND a.platform_name = '非标' AND
                     a.pos = '达人KOC' THEN 45
            -- 11.24日调整花螺40,kol直播60,达人koc50,其它40
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                     a.pos NOT IN ('KOL直播', '花螺直播', '达人KOC') THEN 40
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = '花螺直播'
                    THEN 40
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = 'KOL直播' THEN 60
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                     a.pos = '达人KOC' THEN 50
            -- 11.18日调整花螺定价
                WHEN TO_DATE(a.created_at) >= '2024-11-18' AND a.platform_name = '非标' AND a.pos = '花螺直播'
                    THEN 60
            -- 11.12日调整KOL定价
                WHEN TO_DATE(a.created_at) >= '2024-11-12' AND a.platform_name = '非标' AND a.pos = 'KOL直播' THEN 80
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
                WHEN a.pos IN ('花螺直播', 'KOL直播') THEN IF(TO_DATE(a.created_at) >= '2024-10-16', 100, 120)
                WHEN a.pos = '糖豆信息流' THEN 50
                WHEN a.pos = '达人KOC' THEN 80
                WHEN a.platform_name = '小糖私域' THEN 50
                WHEN a.pos = '腾讯地推' THEN 50
                WHEN a.platform_name = '分销合作' THEN 50
                ELSE NVL(c.cac, 0) END                                     AS cac
          , CASE
            --20241211小糖私域CAC 45-->30
                WHEN TO_DATE(a.created_at) >= '2024-12-11' AND a.platform_name = '小糖私域' THEN 30
                WHEN a.platform_name = '非标' AND a.pos = '大屏' THEN NULL --20241202剔除所有大屏
            --12.2日调整达人cac 50->45
                WHEN TO_DATE(a.created_at) >= '2024-12-02' AND a.platform_name = '非标' AND
                     a.pos = '达人KOC' THEN 45
            -- 11.24日调整花螺40,kol直播60,达人koc50,其它40
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                     a.pos NOT IN ('KOL直播', '花螺直播', '达人KOC') THEN 40
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = '花螺直播'
                    THEN 40
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = 'KOL直播' THEN 60
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                     a.pos = '达人KOC' THEN 50
            -- 11.18日调整花螺定价
                WHEN TO_DATE(a.created_at) >= '2024-11-18' AND a.platform_name = '非标' AND a.pos = '花螺直播'
                    THEN 60
            -- 11.12日调整KOL定价
                WHEN TO_DATE(a.created_at) >= '2024-11-12' AND a.platform_name = '非标' AND a.pos = 'KOL直播' THEN 80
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
                WHEN a.pos IN ('花螺直播', 'KOL直播') THEN IF(TO_DATE(a.created_at) >= '2024-10-16', 100, 120)
                WHEN a.pos = '糖豆信息流' THEN 50
                WHEN a.pos = '达人KOC' THEN 80
                WHEN a.platform_name = '小糖私域' THEN 50
                WHEN a.pos = '腾讯地推' THEN 50
                WHEN a.platform_name = '分销合作' THEN 50
                ELSE NVL(c.cac_real, 0) END                                AS cac_real
          , 1                                                              AS user_num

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
                        , b.pay_num, 0) -- 9点57后30分钟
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
                        , b.pay_num, 0) -- 改为直播结束后30分钟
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
                                         3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5 / 6)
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
                    ELSE 0 END, 0)                                         AS pay_num_D4
          -- 20241021 增加D7/D14
          , IF(b.pay_time >
               TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                 SUBSTR(a.goods_name, 6, 2)))
                   AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                         TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                             SUBSTR(a.goods_name, 4, 2),
                                                             SUBSTR(a.goods_name, 6, 2))))) / 3600 - 6 * 24) < 24
            , b.pay_num, 0)                                                AS pay_num_D7
          , IF(b.pay_time >
               TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                 SUBSTR(a.goods_name, 6, 2)))
                   AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                         TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                             SUBSTR(a.goods_name, 4, 2),
                                                             SUBSTR(a.goods_name, 6, 2))))) / 3600 - 13 * 24) < 24
            , b.pay_num, 0)                                                AS pay_num_D14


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
                                         3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5 / 6)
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
                    ELSE 0 END, 0)                                         AS pay_sum_D4
          -- 20241021 增加D7/D14
          , IF(b.pay_time >
               TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                 SUBSTR(a.goods_name, 6, 2)))
                   AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                         TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                             SUBSTR(a.goods_name, 4, 2),
                                                             SUBSTR(a.goods_name, 6, 2))))) / 3600 - 6 * 24) < 24
            , b.pay_sum, 0)                                                AS pay_sum_D7
          , IF(b.pay_time >
               TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                 SUBSTR(a.goods_name, 6, 2)))
                   AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                         TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                             SUBSTR(a.goods_name, 4, 2),
                                                             SUBSTR(a.goods_name, 6, 2))))) / 3600 - 13 * 24) < 24
            , b.pay_sum, 0)                                                AS pay_sum_D14
          , CASE
                WHEN a.goods_name RLIKE '八段锦' THEN '八段锦'
                WHEN a.goods_name RLIKE '晨课' THEN '晨课'
                WHEN a.goods_name RLIKE '5天训练营' THEN '5天体验课'
                WHEN a.goods_name RLIKE '线上训练营' THEN '线上训练营'
                ELSE '老体验课' END                                        AS cat
          , SUBSTR(a.goods_name, 2, 7)                                     AS goods_name_period
          , IF(a.wx_rel_status IN (2, 3), 1, 0)                               wx_rel_status
          , IF(a.wx_rel_status IN (2, 3) AND UNIX_TIMESTAMP(a.wx_add_time) - UNIX_TIMESTAMP(a.created_at) <= 300, 1,
               0)                                                             wx_active
          , a.ifcollect
          , IF(a.ifcollect = 1 AND UNIX_TIMESTAMP(a.collect_time) - UNIX_TIMESTAMP(a.wx_add_time) <= 3600, 1,
               0)                                                             collect_active
          , NVL(d.ifcome0, 0)                                                 ifcome0
          , NVL(d.ifok0, 0)                                                   ifok0
          , NVL(d.ifcome1, 0)                                                 ifcome1
          , NVL(d.ifok1, 0)                                                   ifok1
          , NVL(d.ifcome2, 0)                                                 ifcome2
          , NVL(d.ifok2, 0)                                                   ifok2
          , NVL(d.ifcome3, 0)                                                 ifcome3
          , NVL(d.ifok3, 0)                                                   ifok3
          , NVL(d.ifcome4, 0)                                                 ifcome4
          , NVL(d.ifok4, 0)                                                   ifok4
          , NVL(d.ifcome5, 0)                                                 ifcome5
          , NVL(d.ifok5, 0)                                                   ifok5
          , IF(e.member_id IS NULL, '新用户', '老用户')                       old_user
          , IF(f.ex_unionid IS NOT NULL, 1, 0)                                wx_rel_status_fix
          , IF(f.ex_unionid IS NOT NULL AND UNIX_TIMESTAMP(f.created_at) - UNIX_TIMESTAMP(a.created_at) <= 300, 1,
               0)                                                             wx_active_fix
     FROM users_1 a
              LEFT JOIN buycourse b -- 付费数据
                        ON a.xe_id = b.user_id AND a.special_id = b.owner_class -- AND a.cat = b.cat
              LEFT JOIN cac c -- 消耗数据
                        ON c.cost_id = a.cost_id2 AND c.d_date = a.d_date
              LEFT JOIN (SELECT id
                              , goods_id
                              , ifcome0
                              , ifok0
                              , ifcome1
                              , ifok1
                              , ifcome2
                              , ifok2
                              , ifcome3
                              , ifok3
                              , ifcome4
                              , ifok4
                              , ifcome5
                              , ifok5
                         FROM da.da_course_user_class_records
                         WHERE dt = '${datebuf}'
                         GROUP BY id
                                , goods_id
                                , ifcome0
                                , ifok0
                                , ifcome1
                                , ifok1
                                , ifcome2
                                , ifok2
                                , ifcome3
                                , ifok3
                                , ifcome4
                                , ifok4
                                , ifcome5
                                , ifok5) d -- 上课数据
                        ON d.id = a.member_id
                            AND d.goods_id = a.special_id
              LEFT JOIN (SELECT member_id
                              , special_id
                         FROM (SELECT m.special_xe_id                                                     AS special_id
                                    , m.member_id
                                    , ROW_NUMBER() OVER (PARTITION BY m.member_id ORDER BY m.addtime ASC) AS rnum
                               FROM dw.tdlive_xiaoe_special_member_relation m -- 学员和专栏关系
                                        LEFT JOIN dw.tdlive_xiaoe_special xs
                                                  ON m.special_xe_id = xs.xe_id
                               WHERE xs.goods_name LIKE '%训练营%'
                                 AND xs.goods_name NOT LIKE '%老学员%'
                                 AND xs.goods_name LIKE '%太极%'
                                 AND xs.goods_name NOT LIKE '%测试%'
                                 AND m.member_sales_id NOT IN (0, 303)
                                 AND m.member_id IN (SELECT * FROM tmp1)) t
                         WHERE rnum > 1) e -- 判断是否重复
                        ON e.member_id = a.member_id
                            AND e.special_id = a.special_id
              LEFT JOIN (SELECT a.ex_unionid
                              -- ,b.id
                              , MIN(a.created_at) AS created_at -- 取用户微信的首次加微时间(旧逻辑)
                         FROM dw.tdlive_place_contact a
                                  LEFT JOIN dw.tdlive_place_sales b
                                            ON a.userid = b.corp_userid
                         WHERE a.ex_unionid IS NOT NULL
                           AND a.ex_unionid <> ''
                         GROUP BY a.ex_unionid
         -- ,b.id
     ) f
                        ON a.unionid = f.ex_unionid
     WHERE a.dt = '${datebuf}'
       AND a.member_status = 1
       AND a.trade_state IN ('SUCCESS', 'PREPARE')
       AND a.sales_id > 0
       AND SUBSTR(a.goods_name, 2, 6) >= '${start}'
       AND SUBSTR(a.goods_name, 2, 6) <= '${end}'
       AND a.goods_name RLIKE '太极'

        /*-- 0705之前头条直播付费流的消耗未接入，需要按版位统计

        and case when (a.pos = '头条直播付费流' and a.price = '1元') or a.pos in ('腾讯视频号','腾讯视频号信息流','腾讯公众号','腾讯朋友圈','腾讯pcad','腾讯公众号关注','腾讯信息流通投','腾讯优量汇') then to_date(a.created_at) >= '2024-07-05'
                else 1 = 1 end
        union all
        SELECT  a.goods_name
               ,a.member_id
               ,a.xe_id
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
                               , b.pay_num, 0) -- 9点57后30分钟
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
                               , b.pay_num, 0) -- 改为直播结束后30分钟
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
                                                3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5/6)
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
                 -- 20241021 增加D7/D14
                 , IF(b.pay_time >
                      TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                        SUBSTR(a.goods_name, 6, 2)))
                          AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                                TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                    SUBSTR(a.goods_name, 4, 2),
                                                                    SUBSTR(a.goods_name, 6, 2))))) / 3600 - 6 * 24) < 24
                              , b.pay_num, 0) 	                                                 AS pay_num_D7
                 , IF(b.pay_time >
                      TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                        SUBSTR(a.goods_name, 6, 2)))
                          AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                                TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                    SUBSTR(a.goods_name, 4, 2),
                                                                    SUBSTR(a.goods_name, 6, 2))))) / 3600 - 13 * 24) < 24
                              , b.pay_num, 0) 	                                                 AS pay_num_D14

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
                                                3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903',21, 20 + 5/6)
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
               -- 20241021 增加D7/D14
                 , IF(b.pay_time >
                      TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                        SUBSTR(a.goods_name, 6, 2)))
                          AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                                TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                    SUBSTR(a.goods_name, 4, 2),
                                                                    SUBSTR(a.goods_name, 6, 2))))) / 3600 - 6 * 24) < 24
                              , b.pay_sum, 0)                                                    AS pay_sum_D7
                 , IF(b.pay_time >
                      TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                        SUBSTR(a.goods_name, 6, 2)))
                          AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                                TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                    SUBSTR(a.goods_name, 4, 2),
                                                                    SUBSTR(a.goods_name, 6, 2))))) / 3600 - 13 * 24) < 24
                              , b.pay_sum, 0)                                                    AS pay_sum_D14

               ,case when a.goods_name rlike '八段锦' then '八段锦'
                        when a.goods_name rlike '晨课' then '晨课'
                     when a.goods_name rlike '5天训练营' then '5天体验课'
                     when a.goods_name rlike '线上训练营' then '线上训练营'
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
        FROM users_1 a
        LEFT JOIN buycourse b -- 付费数据
        ON a.xe_id = b.user_id AND a.special_id = b.owner_class -- AND a.cat = b.cat
        LEFT JOIN cac2 c -- 消耗数据
        ON c.pos = a.pos AND c.d_date = a.d_date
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
        and case when (a.pos = '头条直播付费流' and a.price = '1元') or a.pos in ('腾讯视频号','腾讯视频号信息流','腾讯公众号','腾讯朋友圈','腾讯pcad','腾讯公众号关注','腾讯信息流通投','腾讯优量汇') then to_date(a.created_at) < '2024-07-05'
                else 1 <> 1 end
        */
    )
SELECT cat
     , goods_name_period
     , platform_name
     , pos
     , SUM(cac)                                AS cost
     , SUM(cac_real)                           AS cost_real
     , NVL(SUM(cac_real) / SUM(user_num), 0)   AS cac_real
     , SUM(user_num)                           AS user_num
     , SUM(pay_num_D4)                         AS pay_num_D4
     , NVL(SUM(pay_num_D4) / SUM(user_num), 0) AS conv_D4 -- 东雷20240922 16点注：除法/，前后不要有空格
     , SUM(pay_sum_D4)                         AS pay_sum_D4
     , NVL(SUM(pay_sum_D4) / SUM(cac_real), 0) AS roi_D4
     , SUM(pay_num)                            AS pay_num
     , NVL(SUM(pay_num) / SUM(user_num), 0)    AS conv
     , SUM(pay_sum)                            AS pay_sum
     , NVL(SUM(pay_sum) / SUM(cac_real), 0)    AS roi
     , SUM(pay_num_D7)                         AS pay_num_D7
     , SUM(pay_sum_D7)                         AS pay_sum_D7
     , SUM(pay_num_D14)                        AS pay_num_D14
     , SUM(pay_sum_D14)                        AS pay_sum_D14
-- ,sum(wx_rel_status_fix) as wx_rel_status_fix-- / SUM(user_num) as wx_fix_rate
-- ,sum(wx_active_fix)     as wx_active_fix    -- / SUM(user_num) as wx_active_fix_rate
-- ,sum(ifcollect)         as ifcollect        -- / SUM(user_num) as collect_rate
-- ,sum(collect_active)    as collect_active   -- / SUM(user_num) as collect_active_rate
-- ,sum(ifcome0) as ifcome0-- /sum(user_num) ifcome0_rate
-- ,sum(ifok0)   as ifok0-- /sum(user_num) ifok0_rate
-- ,sum(ifcome1) as ifcome1-- /sum(user_num) ifcome1_rate
-- ,sum(ifok1)   as ifok1-- /sum(user_num) ifok1_rate
-- ,sum(ifcome2) as ifcome2-- /sum(user_num) ifcome2_rate
-- ,sum(ifok2)   as ifok2-- /sum(user_num) ifok2_rate
-- ,sum(ifcome3) as ifcome3-- /sum(user_num) ifcome3_rate
-- ,sum(ifok3)   as ifok3-- /sum(user_num) ifok3_rate
-- ,sum(ifcome4) as ifcome4-- /sum(user_num) ifcome4_rate
-- ,sum(ifok4)   as ifok4-- /sum(user_num) ifok4_rate
-- ,sum(ifcome5) as ifcome5-- /sum(user_num) ifcome5_rate
-- ,sum(ifok5)   as ifok5-- /sum(user_num) ifok5_rate
FROM mid
WHERE SUBSTR(goods_name_period, 1, 6) >= '${start}'
  AND SUBSTR(goods_name_period, 1, 6) NOT IN ('240624', '240710')
GROUP BY cat
       , goods_name_period
       , platform_name
       , pos
;


------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- 0916, 0928 延长期次等特殊情况


WITH buycourse AS
    (SELECT a.user_id
          , a.owner_class
          --    ,b.cat -- 不使用自定义的品类，只使用用户小鹅通id+专栏id
          , MIN(a.pay_time) pay_time -- 如果同一期支付多次 只取首次支付成功时间
          , SUM(b.pay_num)  pay_num
          , SUM(b.pay_sum)  pay_sum
     FROM dw.tdlive_xiaoe_order_dt a
              JOIN
          (SELECT xe_id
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
           WHERE goods_name NOT RLIKE '测试|定金|占座|老学员|回放'
             AND goods_name RLIKE '筑基'
             AND price_high > 19900) b
          ON a.resource_id = b.xe_id
     WHERE a.dt = '${datebuf}'
       AND TO_DATE(a.pay_time) <= '${datebuf}'
       -- AND to_date(a.pay_time) >= '2024-07-01'
       AND a.resource_type IN (8, 100008)
       AND a.order_state IN (1, 10, 11)
       AND a.price > 0
       AND a.xiaoe_order_type != '开放API导入订单'
       AND b.xe_id IS NOT NULL
     GROUP BY a.user_id
            , a.owner_class)

   , tmp1 AS (SELECT m.member_id
              FROM dw.tdlive_xiaoe_special_member_relation m
                       LEFT JOIN dw.tdlive_xiaoe_special xs
                                 ON m.special_xe_id = xs.xe_id
              WHERE xs.goods_name LIKE '%训练营%'
                AND xs.goods_name NOT LIKE '%老学员%'
                AND xs.goods_name LIKE '%太极%'
                AND xs.goods_name NOT LIKE '%测试%'
                AND m.member_sales_id NOT IN (0, 303)
              GROUP BY m.member_id
              HAVING COUNT(1) > 1)
   , cost AS
    (SELECT cost_id        AS cost_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '${datebuf}'
       AND CASE
               WHEN pos = '头条直播付费流' AND price = '1元' THEN d_date >= '2024-07-05'
               ELSE d_date >= '2024-05-28' END
     GROUP BY cost_id
            , d_date)
   , users_1 AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT *
          , CASE
                WHEN a.pos = '本地推直播' THEN '直播一组-本地推直播'
                WHEN a.pos = '腾讯视频号直播付费流' THEN '直播二组-视频号直播'
                WHEN a.pos = '千川直播' THEN '直播三组-千川直播'
                WHEN a.pos = '抖加' THEN '直播一组-抖加'
                WHEN a.pos = '小店随心推' THEN '直播一组-小店随心推'
                ELSE a.cost_id END             AS cost_id2
          , CASE
                WHEN a.pos IN ('千川直播', '腾讯视频号直播付费流', '本地推直播', '抖加', '小店随心推') THEN CONCAT_WS(
                        '-',
                        CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                        SUBSTR(a.goods_name, 4, 2),
                        SUBSTR(a.goods_name, 6, 2))
                ELSE TO_DATE(a.created_at) END AS d_date
     FROM dw.dwd_xt_user a
     WHERE a.dt = '${datebuf}'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       AND a.goods_name NOT LIKE '%测试%')
   , user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users_1
     WHERE member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
     -- AND to_date(created_at) >= '2024-05-28'
     GROUP BY cost_id2
            , d_date)
   , cac AS
    (SELECT a.cost_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2 AND a.d_date = b.d_date)

   , mid AS
    (SELECT a.goods_name
          , a.member_id
          , a.xe_id
          , a.platform_name
          , a.pos
          , a.price
          , a.mobile
          , a.link_type_v2
          , a.h5_id
          , a.cost_id2
          , a.sucai_id
          , SPLIT(REGEXP_REPLACE(TRIM(a.sales_name), '[0-9]', ''), '（')[0] AS sales_name
          , a.department
          , a.user_group
          , a.created_at
          , a.is_get_ticket
          , NVL(b.pay_time, '')                                               pay_time
          , NVL(b.pay_num, 0)                                                 pay_num
          , NVL(b.pay_sum, 0)                                                 pay_sum
          , CASE
                WHEN a.platform_name = '非标' AND a.pos NOT IN ('花螺直播', 'KOL直播', '糖豆信息流', '达人KOC') THEN 50
                WHEN a.pos IN ('花螺直播', 'KOL直播') THEN IF(TO_DATE(a.created_at) >= '2024-10-16', 100, 120)
                WHEN a.pos = '糖豆信息流' THEN 50
                WHEN a.pos = '达人KOC' THEN 80
                WHEN a.platform_name = '小糖私域' THEN 50
                WHEN a.pos = '腾讯地推' THEN 50
                WHEN a.platform_name = '分销合作' THEN 50
                ELSE NVL(c.cac, 0) END                                     AS cac
          , CASE
                WHEN a.platform_name = '非标' AND a.pos NOT IN ('花螺直播', 'KOL直播', '糖豆信息流', '达人KOC') THEN 50
                WHEN a.pos IN ('花螺直播', 'KOL直播') THEN IF(TO_DATE(a.created_at) >= '2024-10-16', 100, 120)
                WHEN a.pos = '糖豆信息流' THEN 50
                WHEN a.pos = '达人KOC' THEN 80
                WHEN a.platform_name = '小糖私域' THEN 50
                WHEN a.pos = '腾讯地推' THEN 50
                WHEN a.platform_name = '分销合作' THEN 50
                ELSE NVL(c.cac_real, 0) END                                AS cac_real
          , 1                                                              AS user_num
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
                                         4 * 24 * 3600) < 79020
                        , b.pay_num, 0) -- 9点57后30分钟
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
                                         4 * 24) < 21.5
                        , b.pay_num, 0) -- 改为直播结束后30分钟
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
                                         4 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5 / 6)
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
                                         4 * 24) < 8.5
                        , b.pay_num, 0) -- 0910起有晨课班,时间节点为早上8.30
                    ELSE 0 END, 0)                                         AS pay_num_D4
          -- 20241021 增加D7/D14
          , IF(b.pay_time >
               TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                 SUBSTR(a.goods_name, 6, 2)))
                   AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                         TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                             SUBSTR(a.goods_name, 4, 2),
                                                             SUBSTR(a.goods_name, 6, 2))))) / 3600 - 6 * 24) < 24
            , b.pay_num, 0)                                                AS pay_num_D7
          , IF(b.pay_time >
               TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                 SUBSTR(a.goods_name, 6, 2)))
                   AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                         TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                             SUBSTR(a.goods_name, 4, 2),
                                                             SUBSTR(a.goods_name, 6, 2))))) / 3600 - 13 * 24) < 24
            , b.pay_num, 0)                                                AS pay_num_D14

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
                                         4 * 24 * 3600) < 79020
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
                                         4 * 24) < 21.5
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
                                         4 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5 / 6)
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
                                         4 * 24) < 8.5
                        , b.pay_sum, 0) -- 0910起有晨课班,时间节点为早上8.30
                    ELSE 0 END, 0)                                         AS pay_sum_D4
          -- 20241021 增加D7/D14
          , IF(b.pay_time >
               TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                 SUBSTR(a.goods_name, 6, 2)))
                   AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                         TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                             SUBSTR(a.goods_name, 4, 2),
                                                             SUBSTR(a.goods_name, 6, 2))))) / 3600 - 6 * 24) < 24
            , b.pay_sum, 0)                                                AS pay_sum_D7
          , IF(b.pay_time >
               TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                 SUBSTR(a.goods_name, 6, 2)))
                   AND ((TO_UNIX_TIMESTAMP(b.pay_time) -
                         TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                             SUBSTR(a.goods_name, 4, 2),
                                                             SUBSTR(a.goods_name, 6, 2))))) / 3600 - 13 * 24) < 24
            , b.pay_sum, 0)                                                AS pay_sum_D14
          , CASE
                WHEN a.goods_name RLIKE '八段锦' THEN '八段锦'
                WHEN a.goods_name RLIKE '晨课' THEN '晨课'
                WHEN a.goods_name RLIKE '5天训练营' THEN '5天体验课'
                WHEN a.goods_name RLIKE '线上训练营' THEN '线上训练营'
                ELSE '老体验课' END                                        AS cat
          , SUBSTR(a.goods_name, 2, 7)                                     AS goods_name_period
          , IF(a.wx_rel_status IN (2, 3), 1, 0)                               wx_rel_status
          , IF(a.wx_rel_status IN (2, 3) AND UNIX_TIMESTAMP(a.wx_add_time) - UNIX_TIMESTAMP(a.created_at) <= 300, 1,
               0)                                                             wx_active
          , a.ifcollect
          , IF(a.ifcollect = 1 AND UNIX_TIMESTAMP(a.collect_time) - UNIX_TIMESTAMP(a.wx_add_time) <= 3600, 1,
               0)                                                             collect_active
          , NVL(d.ifcome0, 0)                                                 ifcome0
          , NVL(d.ifok0, 0)                                                   ifok0
          , NVL(d.ifcome1, 0)                                                 ifcome1
          , NVL(d.ifok1, 0)                                                   ifok1
          , NVL(d.ifcome2, 0)                                                 ifcome2
          , NVL(d.ifok2, 0)                                                   ifok2
          , NVL(d.ifcome3, 0)                                                 ifcome3
          , NVL(d.ifok3, 0)                                                   ifok3
          , NVL(d.ifcome4, 0)                                                 ifcome4
          , NVL(d.ifok4, 0)                                                   ifok4
          , NVL(d.ifcome5, 0)                                                 ifcome5
          , NVL(d.ifok5, 0)                                                   ifok5
          , IF(e.member_id IS NULL, '新用户', '老用户')                       old_user
          , IF(f.ex_unionid IS NOT NULL, 1, 0)                                wx_rel_status_fix
          , IF(f.ex_unionid IS NOT NULL AND UNIX_TIMESTAMP(f.created_at) - UNIX_TIMESTAMP(a.created_at) <= 300, 1,
               0)                                                             wx_active_fix
     FROM users_1 a
              LEFT JOIN buycourse b -- 付费数据
                        ON a.xe_id = b.user_id AND a.special_id = b.owner_class -- AND a.cat = b.cat
              LEFT JOIN cac c -- 消耗数据
                        ON c.cost_id = a.cost_id2 AND c.d_date = a.d_date
              LEFT JOIN (SELECT id
                              , goods_id
                              , ifcome0
                              , ifok0
                              , ifcome1
                              , ifok1
                              , ifcome2
                              , ifok2
                              , ifcome3
                              , ifok3
                              , ifcome4
                              , ifok4
                              , ifcome5
                              , ifok5
                         FROM da.da_course_user_class_records
                         WHERE dt = '${datebuf}'
                         GROUP BY id
                                , goods_id
                                , ifcome0
                                , ifok0
                                , ifcome1
                                , ifok1
                                , ifcome2
                                , ifok2
                                , ifcome3
                                , ifok3
                                , ifcome4
                                , ifok4
                                , ifcome5
                                , ifok5) d -- 上课数据
                        ON d.id = a.member_id
                            AND d.goods_id = a.special_id
              LEFT JOIN (SELECT member_id
                              , special_id
                         FROM (SELECT m.special_xe_id                                                     AS special_id
                                    , m.member_id
                                    , ROW_NUMBER() OVER (PARTITION BY m.member_id ORDER BY m.addtime ASC) AS rnum
                               FROM dw.tdlive_xiaoe_special_member_relation m -- 学员和专栏关系
                                        LEFT JOIN dw.tdlive_xiaoe_special xs
                                                  ON m.special_xe_id = xs.xe_id
                               WHERE xs.goods_name LIKE '%训练营%'
                                 AND xs.goods_name NOT LIKE '%老学员%'
                                 AND xs.goods_name LIKE '%太极%'
                                 AND xs.goods_name NOT LIKE '%测试%'
                                 AND m.member_sales_id NOT IN (0, 303)
                                 AND m.member_id IN (SELECT * FROM tmp1)) t
                         WHERE rnum > 1) e -- 判断是否重复
                        ON e.member_id = a.member_id
                            AND e.special_id = a.special_id
              LEFT JOIN (SELECT a.ex_unionid
                              -- ,b.id
                              , MIN(a.created_at) AS created_at -- 取用户微信的首次加微时间(旧逻辑)
                         FROM dw.tdlive_place_contact a
                                  LEFT JOIN dw.tdlive_place_sales b
                                            ON a.userid = b.corp_userid
                         WHERE a.ex_unionid IS NOT NULL
                           AND a.ex_unionid <> ''
                         GROUP BY a.ex_unionid
         -- ,b.id
     ) f
                        ON a.unionid = f.ex_unionid
     WHERE a.dt = '${datebuf}'
       AND a.member_status = 1
       AND a.trade_state IN ('SUCCESS', 'PREPARE')
       AND a.sales_id > 0
       AND SUBSTR(a.goods_name, 2, 6) >= '${start}'
       AND SUBSTR(a.goods_name, 2, 6) <= '${end}'
       AND a.goods_name RLIKE '太极'
       AND CASE
               WHEN a.pos = '头条直播付费流' AND a.price = '1元' THEN TO_DATE(a.created_at) >= '2024-07-05'
               ELSE 1 = 1 END)

SELECT cat
     , goods_name_period
     , platform_name
     , pos
     , SUM(cac)                                AS cost
     , SUM(cac_real)                           AS cost_real
     , NVL(SUM(cac_real) / SUM(user_num), 0)   AS cac_real
     , SUM(user_num)                           AS user_num
     , SUM(pay_num_D4)                         AS pay_num_D4
     , NVL(SUM(pay_num_D4) / SUM(user_num), 0) AS conv_D4
     , SUM(pay_sum_D4)                         AS pay_sum_D4
     , NVL(SUM(pay_sum_D4) / SUM(cac_real), 0) AS roi_D4
     , SUM(pay_num)                            AS pay_num
     , NVL(SUM(pay_num) / SUM(user_num), 0)    AS conv
     , SUM(pay_sum)                            AS pay_sum
     , NVL(SUM(pay_sum) / SUM(cac_real), 0)    AS roi
     , SUM(pay_num_D7)                         AS pay_num_D7
     , SUM(pay_sum_D7)                         AS pay_sum_D7
     , SUM(pay_num_D14)                        AS pay_num_D14
     , SUM(pay_sum_D14)                        AS pay_sum_D14
FROM mid
WHERE SUBSTR(goods_name_period, 1, 6) >= '${start}'
  AND SUBSTR(goods_name_period, 1, 6) NOT IN ('240624', '240710')
GROUP BY cat
       , goods_name_period
       , platform_name
       , pos
;

/*SELECT  cat
       ,goods_name_period
       ,sales_name
       ,department 
	   ,user_group	   
       ,SUM(cac)                               AS cost
       ,SUM(cac_real)                          AS cost_real
       ,nvl(SUM(cac_real)/SUM(user_num),0)     AS cac_real
       ,SUM(user_num)                          AS user_num
       ,SUM(pay_num_D4)                        AS pay_num_D4
       ,nvl(SUM(pay_num_D4)/SUM(user_num),0)   AS conv_D4
       ,SUM(pay_sum_D4)                        AS pay_sum_D4
       ,nvl(SUM(pay_sum_D4)/SUM(cac_real),0) AS roi_D4
       ,SUM(pay_num)                           AS pay_num
       ,nvl(SUM(pay_num)/SUM(user_num),0)      AS conv
       ,SUM(pay_sum)                           AS pay_sum
       ,nvl(SUM(pay_sum)/SUM(cac_real),0)    AS roi
	   ,SUM(pay_num_D7)                        AS pay_num_D7
	   ,SUM(pay_sum_D7)                        AS pay_sum_D7
	   ,SUM(pay_num_D14)                       AS pay_num_D14
	   ,SUM(pay_sum_D14)                       AS pay_sum_D14
FROM mid
WHERE substr(goods_name_period, 1, 6) >= '${start}' 
AND substr(goods_name_period, 1, 6) NOT IN ('240624', '240710')
GROUP BY cat
         ,goods_name_period
         ,sales_name
         ,department 
	     ,user_group
;*/