SET hive.execution.engine = tez;
WITH buycourse AS
    ( -- 用户+归属期次对应的订单数和金额，不考虑退费
        SELECT a.user_id
             , a.owner_class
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
                ELSE NVL(a.cost_id, '9999') END AS cost_id2
          , CASE
                WHEN a.pos IN ('千川直播', '腾讯视频号直播付费流', '本地推直播', '抖加', '小店随心推') THEN CONCAT_WS(
                        '-',
                        CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                        SUBSTR(a.goods_name, 4, 2),
                        SUBSTR(a.goods_name, 6, 2))
                ELSE TO_DATE(a.created_at) END  AS d_date
     --    ,to_date(a.created_at) as d_date -- 如果消耗为空用这个
     FROM dw.dwd_xt_user a
     WHERE a.dt = '${datebuf}'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       AND a.goods_name NOT LIKE '%测试%'
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码
    )
   , user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users_1
     WHERE member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
     GROUP BY cost_id2
            , d_date)
   , cac AS
    (SELECT a.cost_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2
                            AND a.d_date = b.d_date)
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
          , SPLIT(REGEXP_REPLACE(TRIM(a.sales_name), '[0-9]', ''), '（')[0] AS    sales_name
          , a.department
          , a.user_group
          , a.created_at
          , a.is_get_ticket
          , NVL(b.pay_time, '')                                                  pay_time
          , NVL(b.pay_num, 0)                                                    pay_num
          , NVL(b.pay_sum, 0)                                                    pay_sum
          , CASE
            -- 11.24日调整花螺40,kol直播60,达人koc40,其它 50
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                a.pos NOT IN ('KOL直播', '花螺直播', '达人KOC') THEN 50
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = '花螺直播'
                THEN 40
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = 'KOL直播' THEN 60
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                a.pos = '达人KOC' THEN 40
            -- 11.18日调整花螺定价
                WHEN TO_DATE(a.created_at) >= '2024-11-18' AND a.platform_name = '非标' AND a.pos = '花螺直播'
                    THEN 60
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
                WHEN a.pos IN ('花螺直播', 'KOL直播') THEN IF(TO_DATE(a.created_at) >= '2024-10-16', 100, 120)
                WHEN a.pos = '糖豆信息流' THEN 50
                WHEN a.pos = '达人KOC' THEN 80
                WHEN a.platform_name = '小糖私域' THEN 50
                WHEN a.pos = '腾讯地推' THEN 50
                WHEN a.platform_name = '分销合作' THEN 50
                ELSE NVL(c.cac, 0) END                                     AS    cac
          , CASE
            -- 11.24日调整花螺40,kol直播60,达人koc40,其它 50
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                a.pos NOT IN ('KOL直播', '花螺直播', '达人KOC') THEN 50
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = '花螺直播'
                THEN 40
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = 'KOL直播' THEN 60
                WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                a.pos = '达人KOC' THEN 40
            -- 11.18日调整花螺定价
                WHEN TO_DATE(a.created_at) >= '2024-11-18' AND a.platform_name = '非标' AND a.pos = '花螺直播'
                    THEN 60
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
                WHEN a.pos IN ('花螺直播', 'KOL直播') THEN IF(TO_DATE(a.created_at) >= '2024-10-16', 100, 120)
                WHEN a.pos = '糖豆信息流' THEN 50
                WHEN a.pos = '达人KOC' THEN 80
                WHEN a.platform_name = '小糖私域' THEN 50
                WHEN a.pos = '腾讯地推' THEN 50
                WHEN a.platform_name = '分销合作' THEN 50
                ELSE NVL(c.cac_real, 0) END                                AS    cac_real
          , 1                                                              AS    user_num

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
                    ELSE 0 END, 0)                                         AS    pay_num_D4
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
                    ELSE 0 END, 0)                                         AS    pay_sum_D4

          , CASE
                WHEN a.goods_name RLIKE '八段锦' THEN '八段锦'
                WHEN a.goods_name RLIKE '晨课' THEN '晨课'
                WHEN a.goods_name RLIKE '5天训练营' THEN '5天体验课'
                WHEN a.goods_name RLIKE '线上训练营' THEN '线上训练营'
                ELSE '老体验课' END                                        AS    cat
          , SUBSTR(a.goods_name, 2, 7)                                     AS    goods_name_period

          , IF(a.trade_state IN ('SUCCESS', 'PREPARE') AND a.sales_id > 0, 1, 0) exp_user_status
          , IF(a.wx_rel_status IN (2, 3, 4), 1, 0)                               wx_rel_status_new
          , IF(a.wx_rel_status IN (2, 3, 4) AND UNIX_TIMESTAMP(a.wx_add_time) - UNIX_TIMESTAMP(a.created_at) <= 300, 1,
               0)                                                                wx_active_new
          , a.member_status -- 东雷20241024 23点注：重要，后面处理要用


          , IF(a.wx_rel_status IN (2, 3), 1, 0)                                  wx_rel_status
          , IF(a.wx_rel_status IN (2, 3) AND UNIX_TIMESTAMP(a.wx_add_time) - UNIX_TIMESTAMP(a.created_at) <= 300, 1,
               0)                                                                wx_active
          , a.ifcollect
          , IF(a.ifcollect = 1 AND UNIX_TIMESTAMP(a.collect_time) - UNIX_TIMESTAMP(a.wx_add_time) <= 3600, 1,
               0)                                                                collect_active
          , NVL(d.ifcome0, 0)                                                    ifcome0
          , NVL(d.ifok0, 0)                                                      ifok0
          , NVL(d.ifcome1, 0)                                                    ifcome1
          , NVL(d.ifok1, 0)                                                      ifok1
          , NVL(d.ifcome2, 0)                                                    ifcome2
          , NVL(d.ifok2, 0)                                                      ifok2
          , NVL(d.ifcome3, 0)                                                    ifcome3
          , NVL(d.ifok3, 0)                                                      ifok3
          , NVL(d.ifcome4, 0)                                                    ifcome4
          , NVL(d.ifok4, 0)                                                      ifok4
          , NVL(d.ifcome5, 0)                                                    ifcome5
          , NVL(d.ifok5, 0)                                                      ifok5
          , IF(e.member_id IS NULL, '新用户', '老用户')                          old_user
          , IF(f.ex_unionid IS NOT NULL, 1, 0)                                   wx_rel_status_fix
          , IF(f.ex_unionid IS NOT NULL AND UNIX_TIMESTAMP(f.created_at) - UNIX_TIMESTAMP(a.created_at) <= 300, 1,
               0)                                                                wx_active_fix
          , NVL(g.interest, 0)                                                   interest
          , NVL(g.influence, 0)                                                  influence
          , NVL(g.sex, 0)                                                        sex
          , NVL(g.age, 0)                                                        age
          , a.d_date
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
                              , MIN(a.created_at) AS created_at -- 取用户微信的首次加微时间(旧逻辑)
                         FROM dw.tdlive_place_contact a
                                  LEFT JOIN dw.tdlive_place_sales b
                                            ON a.userid = b.corp_userid
                         WHERE a.ex_unionid IS NOT NULL
                           AND a.ex_unionid <> ''
                         GROUP BY a.ex_unionid) f
                        ON a.unionid = f.ex_unionid
              LEFT JOIN (SELECT member_id
                              , goods_name
                              , IF(
                 taiji_interest IN ('曾经线上或线下学习过太极，计划提高', '知道太极养生对健康的帮助，想学习太极'), 1,
                 0)                                                                                                       interest
                              , IF(taiji_influence IN ('有时影响生活，需要调理改善', '影响不大，或已经找到改善方式'), 1, 0) influence
                              , IF(sex = '女', 1, 0)                                                                      sex
                              , IF(age_level IN ('56-60岁', '66-70岁', '71岁及以上', '51-55岁', '61-65岁'), 1, 0)         age
                         FROM app.c_app_course_xt_user_profile
                         WHERE dt = '${datebuf}') g --问卷
                        ON a.member_id = g.member_id
                            AND a.goods_name = g.goods_name
     WHERE a.dt = '${datebuf}'
       -- AND a.member_status = 1
       AND a.trade_state IN ('SUCCESS', 'PREPARE')
       AND a.sales_id > 0
       AND SUBSTR(a.goods_name, 2, 6) >= '${start}'
       AND SUBSTR(a.goods_name, 2, 6) <= '${end}'
       AND a.goods_name RLIKE '太极')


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


SELECT cat
     , goods_name_period
     , platform_name
     , pos
     , price
     --   ,h5_id
     , cost_id2
     , SUM(CASE WHEN member_status = 1 THEN cac ELSE 0 END)               AS cost
     , SUM(CASE WHEN member_status = 1 THEN cac_real ELSE 0 END)          AS cost_real
     , NVL(SUM(CASE WHEN member_status = 1 THEN cac_real ELSE 0 END) /
           SUM(CASE WHEN member_status = 1 THEN user_num ELSE 0 END), 0)  AS cac_real
     , SUM(CASE WHEN member_status = 1 THEN user_num ELSE 0 END)          AS user_num
     , SUM(CASE WHEN member_status = 1 THEN pay_num_D4 ELSE 0 END)        AS pay_num_D4
     , NVL(SUM(CASE WHEN member_status = 1 THEN pay_num_D4 ELSE 0 END) /
           SUM(CASE WHEN member_status = 1 THEN user_num ELSE 0 END), 0)  AS conv_D4
     , SUM(CASE WHEN member_status = 1 THEN pay_sum_D4 ELSE 0 END)        AS pay_sum_D4
     , NVL(SUM(CASE WHEN member_status = 1 THEN pay_sum_D4 ELSE 0 END) /
           SUM(CASE WHEN member_status = 1 THEN cac_real ELSE 0 END), 0)  AS roi_D4
     , SUM(CASE WHEN member_status = 1 THEN pay_num ELSE 0 END)           AS pay_num
     , NVL(SUM(CASE WHEN member_status = 1 THEN pay_num ELSE 0 END) /
           SUM(CASE WHEN member_status = 1 THEN user_num ELSE 0 END), 0)  AS conv
     , SUM(CASE WHEN member_status = 1 THEN pay_sum ELSE 0 END)           AS pay_sum
     , NVL(SUM(CASE WHEN member_status = 1 THEN pay_sum ELSE 0 END) /
           SUM(CASE WHEN member_status = 1 THEN cac_real ELSE 0 END), 0)  AS roi
     , SUM(CASE WHEN member_status = 1 THEN wx_rel_status ELSE 0 END)     AS wx_num            -- 老加微
     , SUM(CASE WHEN member_status = 1 THEN wx_active ELSE 0 END)         AS wx_active         -- 老主动加微
     , SUM(CASE WHEN member_status = 1 THEN ifcollect ELSE 0 END)         AS ifcollect
     , SUM(CASE WHEN member_status = 1 THEN collect_active ELSE 0 END)    AS collect_active
     , SUM(CASE WHEN member_status = 1 THEN interest ELSE 0 END)          AS interest
     , SUM(CASE WHEN member_status = 1 THEN influence ELSE 0 END)         AS influence
     , SUM(CASE WHEN member_status = 1 THEN sex ELSE 0 END)               AS sex
     , SUM(CASE WHEN member_status = 1 THEN age ELSE 0 END)               AS age


     , SUM(CASE WHEN member_status = 1 THEN wx_rel_status_new ELSE 0 END) AS wx_rel_status_new -- 新加微
     , SUM(CASE WHEN member_status = 1 THEN wx_active_new ELSE 0 END)     AS wx_active_new     -- 新主动加微

     , SUM(exp_user_status)                                               AS exp_user_num      -- 支付成功
FROM mid
WHERE SUBSTR(goods_name_period, 1, 6) >= '${start}'
  AND SUBSTR(goods_name_period, 1, 6) NOT IN ('240624', '240710')
  AND pos IN ('头条直播付费流', '头条信息流', '头条信息流(广州)')
  AND price = '1元'
GROUP BY cat
       , goods_name_period
       , platform_name
       , pos
       , price
       --   ,h5_id
       , cost_id2
;


