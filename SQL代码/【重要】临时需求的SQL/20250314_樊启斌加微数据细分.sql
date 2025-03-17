
CREATE TEMPORARY TABLE user_info_1417 as
-- 改用账户日CAC进行计算
WITH cost AS
    (SELECT cost_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '2025-03-13'
     GROUP BY cost_id
            , d_date)
   , users AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT a.member_id
          , a.cat
          , a.ad_department
          , a.platform
          , a.platform_name
          , a.department
          , a.user_group
          , a.h5_id
          , a.p_source
          , a.pos
          , a.price
          , a.mobile
          , a.link_type_v1
          , a.link_type_v2
          , a.cost_id
          , a.cost_id2
          , a.ad_id
          , a.sucai_id
          , a.created_at
          , a.wx_rel_status
          , a.goods_name
          , a.xe_id
          , a.ifcollect
          , a.trade_state
          , a.member_status
          , a.sales_id
          , a.sales_name
          , a.ifbuy
          , a.first_pay_time
          , a.pay_num
          , a.pay_sum
          , a.pay_num_D4
          , a.pay_sum_D4
          , a.pay_num_D4_24h
          , a.pay_sum_D4_24h
          , a.pay_num_D5
          , a.pay_sum_D5
          , a.pay_num_D6
          , a.pay_sum_D6
          , a.pay_num_D7
          , a.pay_sum_D7
          , a.pay_num_D14
          , a.pay_sum_D14
          , a.ifcome0
          , a.ifok0
          , a.ifcome1
          , a.ifok1
          , a.ifcome2
          , a.ifok2
          , a.ifcome3
          , a.ifok3
          , a.ifcome4
          , a.ifok4
          , a.ifcome5
          , a.ifok5
          , a.wx_active
          , a.collect_active
          , a.cac
          , a.cac_real
          , a.d_date
          , a.dt
          , a.is_get_ticket
          , a.is_abroad
     FROM dw.dws_sale_camping_user_day a
     WHERE a.dt = '2025-03-13'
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
     FROM users
     WHERE dt = '2025-03-13'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
       -- and to_date(created_at) >= '2024-07-01'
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
   , user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id
             , a.cat
             , a.ad_department
             , a.platform_name
             , a.h5_id
             , a.p_source
             , a.pos
             , a.mobile
             , a.price
             , CASE WHEN a.link_type_v2 = '新一键' THEN '新一键授权' ELSE a.link_type_v2 END AS link_type_v2
             , a.created_at
             , a.wx_rel_status
             , a.goods_name
             , a.xe_id
             , a.ifcollect
             , a.trade_state
             , a.member_status
             , a.sales_id
             , a.cost_id2                                                                    AS cost_id -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
             , a.ifbuy
             , a.pay_num
             , a.pay_sum
             , a.ifcome0
             , a.ifok0
             , a.ifcome1
             , a.ifok1
             , a.ifcome2
             , a.ifok2
             , a.ifcome3
             , a.ifok3
             , a.ifcome4
             , a.ifok4
             , a.ifcome5
             , a.ifok5
             , a.wx_active
             , a.collect_active
             -- 人为定义非标等渠道的消耗
             , COALESCE(a.cac, d.cac, 0)                                                     AS cac
             , COALESCE(a.cac_real, d.cac_real, 0)                                           AS cac_real
             , a.pay_num_D4
             , a.pay_sum_D4
             , a.pay_num_D7
             , a.pay_sum_D7
             , a.pay_num_D14
             , a.pay_sum_D14
             , a.is_get_ticket
             , a.is_abroad
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date)
   , mid AS
    ( -- 按期次+投放属性聚合用户
        SELECT TO_DATE(created_at)                                                                AS d_date
             , is_abroad
             , goods_name
             , cat
             , ad_department
             , platform_name
             , price
             , link_type_v2
             , mobile
             , pos
             , h5_id
             , CONCAT('id_', cost_id)                                                             AS cost_id
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))                                                                    AS user_num           -- 例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2), member_id,
                        NULL))                                                                    AS wx_num_2
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (3), member_id,
                        NULL))                                                                    AS wx_num_3
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (4), member_id,
                        NULL))                                                                    AS wx_num_4

             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4), member_id,
                        NULL))                                                                    AS wx_num_all             -- 加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4) AND wx_active = 1, member_id,
                        NULL))                                                                    AS wx_active_num      -- 主动加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1,
                        member_id,
                        NULL))                                                                    AS collect_num        -- 填问卷uv
             , COUNT(IF(
                        member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1 AND
                        collect_active = 1, member_id,
                        NULL))                                                                            AS collect_active_num -- 主动问卷uv
             , COUNT(IF(
                        member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND is_get_ticket = '2是',
                        member_id,
                        NULL))                                                                            AS get_ticket_num     -- 领券uv

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifbuy,
                      0))                                                                         AS pay_user_num       -- 购买正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND pay_num = 0.5,
                      ifbuy,
                      0))                                                                         AS pay999_user_num    -- 购买999正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND pay_num = 1,
                      ifbuy,
                      0))                                                                         AS pay1980_user_num   -- 购买1980正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num,
                      0))                                                                         AS pay_num            -- 正价课订单数
             , SUM(IF(
                        member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND is_get_ticket = '2是',
                        pay_num,
                        0))                                                                               AS get_ticket_pay_num -- 领券订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                      0))                                                                         AS pay_sum            -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D4,
                      0))                                                                         AS pay_num_D4         -- 正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D4,
                      0))                                                                         AS pay_sum_D4         -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D7,
                      0))                                                                         AS pay_num_D7         -- D7正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D7,
                      0))                                                                         AS pay_sum_D7         -- D7正价课GMV

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D14,
                      0))                                                                         AS pay_num_D14        -- D14正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D14,
                      0))                                                                         AS pay_sum_D14        -- D14正价课GMV

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome0,
                      0))                                                                         AS ifcome0            -- 导学课到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok0,
                      0))                                                                         AS ifok0              -- 导学课完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome1,
                      0))                                                                         AS ifcome1            -- D1到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok1,
                      0))                                                                         AS ifok1              -- D1完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome2,
                      0))                                                                         AS ifcome2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok2,
                      0))                                                                         AS ifok2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome3,
                      0))                                                                         AS ifcome3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok3,
                      0))                                                                         AS ifok3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome4,
                      0))                                                                         AS ifcome4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok4,
                      0))                                                                         AS ifok4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome5,
                      0))                                                                         AS ifcome5
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok5,
                      0))                                                                         AS ifok5
        FROM user_info
        GROUP BY TO_DATE(created_at)
               , is_abroad
               , goods_name
               , cat
               , ad_department
               , platform_name
               , price
               , link_type_v2
               , mobile
               , pos
               , h5_id
               , CONCAT('id_', cost_id))
   , c_app_course_period_ad_dashboard AS
    (SELECT '2025-03-13'                                                AS d_date
          , is_abroad
          , goods_name
          , CASE GROUPING__ID
                WHEN 255 THEN '1_海内外x期次x品类'
                WHEN 63 THEN '2_海内外x期次x品类x投放部门x渠道'
                WHEN 31 THEN '3_海内外x期次x品类x投放部门x渠道x版位'
                WHEN 15 THEN '4_海内外x期次x品类x投放部门x渠道x版位xh5_id'
                WHEN 247 THEN '5_海内外x期次x品类x价格'
                WHEN 23 THEN '6_海内外x期次x品类x投放部门x渠道x版位x价格'
                WHEN 19 THEN '7_海内外x期次x品类x投放部门x渠道x版位x价格x新链路'
                WHEN 17 THEN '8_海内外x期次x品类x投放部门x渠道x版位x价格x新链路x手机号'
                WHEN 16 THEN '9_海内外x期次x品类x投放部门x渠道x版位x价格x新链路x手机号x账户'
            END                                                         AS grouptype
          , NVL(cat, 'ALL-汇总')                                        AS cat --20241125新增品类
          , NVL(ad_department, 'ALL-汇总')                              AS ad_department
          , NVL(platform_name, 'ALL-汇总')                              AS platform_name
          , NVL(pos, 'ALL-汇总')                                        AS pos
          , NVL(h5_id, 'ALL-汇总')                                      AS h5_id
          , NVL(price, 'ALL-汇总')                                      AS price
          , NVL(link_type_v2, 'ALL-汇总')                               AS link_type_v2
          , NVL(mobile, 'ALL-汇总')                                     AS mobile
          , NVL(cost_id, 'ALL-汇总')                                    AS cost_id
          , SUM(cost)                                                   AS cost
          , SUM(cost_real)                                              AS cost_real
          , SUM(submit_num)                                             AS submit_num
          , SUM(payment_num)                                            AS payment_num
          , SUM(user_num)                                               AS user_num
          , SUM(wx_num_2)                                             AS wx_num_2
          , SUM(wx_num_3)                                             AS wx_num_3
          , SUM(wx_num_4)                                             AS wx_num_4
          , SUM(wx_num_all)                                             AS wx_num_all
          , SUM(collect_num)                                            AS collect_num
          , SUM(get_ticket_num)                                         AS get_ticket_num
          , SUM(pay_num_D4)                                             AS pay_num_D4
          , SUM(pay_sum_D4)                                             AS pay_sum_D4
          , NVL(SUM(pay_sum_D4) / SUM(cost_real), 0)                    AS roi_D4
          , SUM(pay_num_D7)                                             AS pay_num_D7
          , SUM(pay_sum_D7)                                             AS pay_sum_D7
          , SUM(pay_num_D14)                                            AS pay_num_D14
          , SUM(pay_sum_D14)                                            AS pay_sum_D14
          , SUM(pay_user_num)                                           AS pay_user_num
          , SUM(pay999_user_num)                                        AS pay999_user_num
          , SUM(pay1980_user_num)                                       AS pay1980_user_num
          , SUM(pay_num)                                                AS pay_num
          , SUM(pay_sum)                                                AS pay_sum
          , NVL(SUM(pay_sum_D7) / SUM(cost_real), 0)                    AS roi_D7
          , NVL(SUM(pay_sum_D14) / SUM(cost_real), 0)                   AS roi_D14
          , NVL(SUM(pay_sum) / SUM(cost_real), 0)                       AS roi
          , NVL(SUM(pay_num) / SUM(user_num) * 100, 0)                  AS conv_rate
          , NVL(SUM(cost_real) / SUM(user_num), 0)                      AS cac
          , NVL(SUM(wx_num_2) / SUM(payment_num) * 100, 0)            AS wx_rate_2
          , NVL(SUM(wx_num_3) / SUM(payment_num) * 100, 0)            AS wx_rate_3
          , NVL(SUM(wx_num_4) / SUM(payment_num) * 100, 0)            AS wx_rate_4
          , NVL(SUM(wx_num_all) / SUM(payment_num) * 100, 0)            AS wx_rate
          , NVL(SUM(wx_active_num) / SUM(payment_num) * 100, 0)         AS wx_active_rate
          , NVL(SUM(collect_num) / SUM(user_num) * 100, 0)              AS collect_rate
          , NVL(SUM(collect_active_num) / SUM(user_num) * 100, 0)       AS collect_active_rate
          , NVL(SUM(get_ticket_num) / SUM(user_num) * 100, 0)           AS get_ticket_rate
          , NVL(SUM(get_ticket_pay_num) / SUM(get_ticket_num) * 100, 0) AS get_ticket_conv_rate
          , NVL(SUM(ifcome0) / SUM(user_num) * 100, 0)                  AS ifcome0_rate
          , NVL(SUM(ifok0) / SUM(user_num) * 100, 0)                    AS ifok0_rate
          , NVL(SUM(ifcome1) / SUM(user_num) * 100, 0)                  AS ifcome1_rate
          , NVL(SUM(ifok1) / SUM(user_num) * 100, 0)                    AS ifok1_rate
          , NVL(SUM(ifcome2) / SUM(user_num) * 100, 0)                  AS ifcome2_rate
          , NVL(SUM(ifok2) / SUM(user_num) * 100, 0)                    AS ifok2_rate
          , NVL(SUM(ifcome3) / SUM(user_num) * 100, 0)                  AS ifcome3_rate
          , NVL(SUM(ifok3) / SUM(user_num) * 100, 0)                    AS ifok3_rate
          , NVL(SUM(ifcome4) / SUM(user_num) * 100, 0)                  AS ifcome4_rate
          , NVL(SUM(ifok4) / SUM(user_num) * 100, 0)                    AS ifok4_rate
          , NVL(SUM(ifcome5) / SUM(user_num) * 100, 0)                  AS ifcome5_rate
          , NVL(SUM(ifok5) / SUM(user_num) * 100, 0)                    AS ifok5_rate
          , SUM(wx_active_num)                                          AS wx_active_num
          , SUM(collect_active_num)                                     AS collect_active_num
          , SUM(ifcome0)                                                AS ifcome0
          , SUM(ifok0)                                                  AS ifok0
          , SUM(ifcome1)                                                AS ifcome1
          , SUM(ifok1)                                                  AS ifok1
          , SUM(ifcome2)                                                AS ifcome2
          , SUM(ifok2)                                                  AS ifok2
          , SUM(ifcome3)                                                AS ifcome3
          , SUM(ifok3)                                                  AS ifok3
          , SUM(ifcome4)                                                AS ifcome4
          , SUM(ifok4)                                                  AS ifok4
          , SUM(ifcome5)                                                AS ifcome5
          , SUM(ifok5)                                                  AS ifok5
     FROM mid
     GROUP BY is_abroad
            , goods_name
            , cat
            , ad_department
            , platform_name
            , pos
            , h5_id
            , price
            , link_type_v2
            , mobile
            , cost_id
         GROUPING SETS (
            (is_abroad, goods_name, cat)                                                           -- 00011111111
            , (is_abroad, goods_name, cat, ad_department, platform_name)                           -- 00000111111
            , (is_abroad, goods_name, cat, ad_department, platform_name, pos)                      -- 00000011111
            , (is_abroad, goods_name, cat, ad_department, platform_name, pos, h5_id)               -- 00000001111
            , (is_abroad, goods_name, cat, price)                                                  -- 00011110111
            , (is_abroad, goods_name, cat, ad_department, platform_name, pos, price)               -- 00000010111
            , (is_abroad, goods_name, cat, ad_department, platform_name, pos, price, link_type_v2) -- 00000010011
            , (is_abroad, goods_name, cat, ad_department, platform_name, pos, price, link_type_v2
            , mobile)                                                                              -- 00000010001
            , (is_abroad, goods_name, cat, ad_department, platform_name, pos, price, link_type_v2, mobile
            , cost_id)                                                                             -- 00000010000
         ))



SELECT a.d_date
     , a.is_abroad
     , a.goods_name
     , a.grouptype
     , a.cat
     , a.ad_department
     , a.platform_name
     , a.pos
     , a.h5_id
     , a.price
     , a.link_type_v2
     , a.mobile
     , a.cost_id
     , a.cost
     , a.cost_real
     , a.submit_num
     , a.payment_num
     , a.user_num
     ,  a.wx_num_2
     ,  a.wx_num_3
     ,  a.wx_num_4
     , a.wx_num_all
     , a.collect_num
     , a.get_ticket_num
     , a.pay_num_d4
     , a.pay_sum_d4
     , a.roi_d4
     , a.pay_num_D7
     , a.pay_sum_D7
     , a.pay_num_D14
     , a.pay_sum_D14
     , a.pay_user_num
     , a.pay999_user_num
     , a.pay1980_user_num
     , a.pay_num
     , a.pay_sum
     , a.roi_D7
     , a.roi_D14
     , a.roi
     , a.conv_rate
     , a.cac
     ,a.wx_rate_2
     ,a.wx_rate_3
     ,a.wx_rate_4
     , a.wx_rate
     , a.wx_active_rate
     , a.collect_rate
     , a.collect_active_rate
     , a.get_ticket_rate
     , a.get_ticket_conv_rate
     , a.ifcome0_rate
     , a.ifok0_rate
     , a.ifcome1_rate
     , a.ifok1_rate
     , a.ifcome2_rate
     , a.ifok2_rate
     , a.ifcome3_rate
     , a.ifok3_rate
     , a.ifcome4_rate
     , a.ifok4_rate
     , a.ifcome5_rate
     , a.ifok5_rate
     , a.wx_active_num
     , a.collect_active_num
     , a.ifcome0
     , a.ifok0
     , a.ifcome1
     , a.ifok1
     , a.ifcome2
     , a.ifok2
     , a.ifcome3
     , a.ifok3
     , a.ifcome4
     , a.ifok4
     , a.ifcome5
     , a.ifok5
FROM c_app_course_period_ad_dashboard a
;


SELECT
    *

from user_info_1417
where grouptype = '3_海内外x期次x品类x投放部门x渠道x版位'
  and  TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                      SUBSTR(goods_name, 6, 2))) >= '2025-03-01'
  and goods_name like '%•5天训练营%'
;


