-- 改用账户日CAC进行计算
CREATE TEMPORARY TABLE cost AS
    (SELECT cost_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '2025-01-06'
     GROUP BY cost_id
            , d_date);


DROP TABLE users;
CREATE TEMPORARY TABLE users AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT a.member_id
          , a.cat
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
          , a.pay_num_d8
          , a.pay_sum_d8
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
     FROM dw.dws_sale_camping_user_day a
     WHERE a.dt = '2025-01-06'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       AND a.goods_name NOT LIKE '%测试%'
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码
    );

DROP TABLE user_num;
CREATE TEMPORARY TABLE user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '2025-01-06'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
       -- and to_date(created_at) >= '2024-07-01'
     GROUP BY cost_id2
            , d_date);

DROP TABLE cac;
CREATE TEMPORARY TABLE cac AS
    (SELECT a.cost_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2
                            AND a.d_date = b.d_date);


DROP TABLE user_info;
CREATE TEMPORARY TABLE user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id
             , a.cat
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
             , a.pay_num_d8
             , a.pay_sum_d8
             , a.pay_num_D14
             , a.pay_sum_D14
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date);


-- -- 1417关联画像
-- SHOW CREATE TABLE temp.result_20241220;
--
-- SELECT *
-- FROM app.c_app_course_xt_user_profile
-- WHERE dt = '2025-01-06';
DROP TABLE temp.result_20241220;
CREATE TABLE temp.result_20241220 AS
SELECT a.*
     , b.cac
     , b.cac_real
     , b.pay_num_D4
     , b.pay_sum_D4
     , b.pay_num_D7
     , b.pay_sum_D7
     , b.pay_num_D8
     , b.pay_sum_D8
     , b.pay_num_D14
     , b.pay_sum_D14
FROM (SELECT *
      FROM app.c_app_course_xt_user_profile
      WHERE dt = '2025-01-06'
        AND goods_name NOT LIKE '%测试%'
        AND goods_name <> ''
        AND SUBSTR(goods_name, 2, 6) BETWEEN '241223' AND '241231'
     ) a
         LEFT JOIN
     (
         SELECT
             *
         from (
                  SELECT *
                       , ROW_NUMBER() OVER (PARTITION BY goods_name,member_id ORDER BY created_at) AS rn
                  FROM user_info
                  WHERE member_status = 1
                    AND trade_state IN ('SUCCESS', 'PREPARE')
                    AND sales_id > 0
              )t
         where rn =1
     ) b
     ON a.member_id = b.member_id
         AND a.goods_name = b.goods_name;


-- 画像汇总
DROP TABLE temp.c_app_course_xt_user_profile_dashboard_tmp_20241221;
CREATE TABLE temp.c_app_course_xt_user_profile_dashboard_tmp_20241221 AS
--1.性别
SELECT '2025-01-06'                              AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                          AS grouptype
     , '性别'                                    AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , sex                                       AS portrait
     , COUNT(member_id)                          AS user_nem
     , SUM(cac)                                  AS cost
     , SUM(cac_real)                             AS cost_real
     , SUM(pay_num)                              AS pay_num     -- 正价课订单数
     , SUM(pay_sum)                              AS pay_sum     -- 正价课GMV
     , SUM(pay_num_D4)                           AS pay_num_D4  -- 正价课订单数
     , SUM(pay_sum_D4)                           AS pay_sum_D4  -- 正价课GMV
     , SUM(pay_num_D7)                           AS pay_num_D7  -- D7正价课订单数
     , SUM(pay_sum_D7)                           AS pay_sum_D7  -- D7正价课GMV
     , SUM(pay_num_D8)                           AS pay_num_D8  -- D7正价课订单数
     , SUM(pay_sum_D8)                           AS pay_sum_D8  -- D7正价课GMV
     , SUM(pay_num_D14)                          AS pay_num_D14 -- D14正价课订单数
     , SUM(pay_sum_D14)                          AS pay_sum_D14 -- D14正价课GMV
     , NVL(SUM(pay_sum) / SUM(cac_real), 0)         roi
     , NVL(SUM(pay_sum_D4) / SUM(cac_real), 0)      d4_roi
     , NVL(SUM(pay_sum_D7) / SUM(cac_real), 0)      d7_roi
     , NVL(SUM(pay_sum_D8) / SUM(cac_real), 0)      d8_roi
     , NVL(SUM(pay_sum_D14) / SUM(cac_real), 0)     d14_roi
     , SUM(pay_num) / COUNT(member_id) * 100     AS conv_rate
     , SUM(pay_num_D4) / COUNT(member_id) * 100  AS d4_conv_rate
     , SUM(pay_num_D7) / COUNT(member_id) * 100  AS d7_conv_rate
     , SUM(pay_num_D8) / COUNT(member_id) * 100  AS d8_conv_rate
     , SUM(pay_num_D14) / COUNT(member_id) * 100 AS d14_conv_rate
FROM temp.result_20241220
WHERE goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , sex
    GROUPING SETS (
       (cat, goods_name, platform_name, pos, sex)
    )
UNION ALL
--2.年龄层
SELECT '2025-01-06'                              AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                          AS grouptype
     , '年龄层'                                  AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , age_level                                 AS portrait
     , COUNT(member_id)                          AS user_nem
     , SUM(cac)                                  AS cost
     , SUM(cac_real)                             AS cost_real
     , SUM(pay_num)                              AS pay_num     -- 正价课订单数
     , SUM(pay_sum)                              AS pay_sum     -- 正价课GMV
     , SUM(pay_num_D4)                           AS pay_num_D4  -- 正价课订单数
     , SUM(pay_sum_D4)                           AS pay_sum_D4  -- 正价课GMV
     , SUM(pay_num_D7)                           AS pay_num_D7  -- D7正价课订单数
     , SUM(pay_sum_D7)                           AS pay_sum_D7  -- D7正价课GMV
     , SUM(pay_num_D8)                           AS pay_num_D8  -- D7正价课订单数
     , SUM(pay_sum_D8)                           AS pay_sum_D8  -- D7正价课GMV
     , SUM(pay_num_D14)                          AS pay_num_D14 -- D14正价课订单数
     , SUM(pay_sum_D14)                          AS pay_sum_D14 -- D14正价课GMV
     , NVL(SUM(pay_sum) / SUM(cac_real), 0)         roi
     , NVL(SUM(pay_sum_D4) / SUM(cac_real), 0)      d4_roi
     , NVL(SUM(pay_sum_D7) / SUM(cac_real), 0)      d7_roi
     , NVL(SUM(pay_sum_D8) / SUM(cac_real), 0)      d8_roi
     , NVL(SUM(pay_sum_D14) / SUM(cac_real), 0)     d14_roi
     , SUM(pay_num) / COUNT(member_id) * 100     AS conv_rate
     , SUM(pay_num_D4) / COUNT(member_id) * 100  AS d4_conv_rate
     , SUM(pay_num_D7) / COUNT(member_id) * 100  AS d7_conv_rate
     , SUM(pay_num_D8) / COUNT(member_id) * 100  AS d8_conv_rate
     , SUM(pay_num_D14) / COUNT(member_id) * 100 AS d14_conv_rate
FROM temp.result_20241220
WHERE goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , age_level
    GROUPING SETS (

       (cat, goods_name, platform_name, pos, age_level)

    )
UNION ALL
--3.城市等级
SELECT '2025-01-06'                              AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                          AS grouptype
     , '城市等级'                                AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , city_level                                AS portrait
     , COUNT(member_id)                          AS user_nem
     , SUM(cac)                                  AS cost
     , SUM(cac_real)                             AS cost_real
     , SUM(pay_num)                              AS pay_num     -- 正价课订单数
     , SUM(pay_sum)                              AS pay_sum     -- 正价课GMV
     , SUM(pay_num_D4)                           AS pay_num_D4  -- 正价课订单数
     , SUM(pay_sum_D4)                           AS pay_sum_D4  -- 正价课GMV
     , SUM(pay_num_D7)                           AS pay_num_D7  -- D7正价课订单数
     , SUM(pay_sum_D7)                           AS pay_sum_D7  -- D7正价课GMV
     , SUM(pay_num_D8)                           AS pay_num_D8  -- D7正价课订单数
     , SUM(pay_sum_D8)                           AS pay_sum_D8  -- D7正价课GMV
     , SUM(pay_num_D14)                          AS pay_num_D14 -- D14正价课订单数
     , SUM(pay_sum_D14)                          AS pay_sum_D14 -- D14正价课GMV
     , NVL(SUM(pay_sum) / SUM(cac_real), 0)         roi
     , NVL(SUM(pay_sum_D4) / SUM(cac_real), 0)      d4_roi
     , NVL(SUM(pay_sum_D7) / SUM(cac_real), 0)      d7_roi
     , NVL(SUM(pay_sum_D8) / SUM(cac_real), 0)      d8_roi
     , NVL(SUM(pay_sum_D14) / SUM(cac_real), 0)     d14_roi
     , SUM(pay_num) / COUNT(member_id) * 100     AS conv_rate
     , SUM(pay_num_D4) / COUNT(member_id) * 100  AS d4_conv_rate
     , SUM(pay_num_D7) / COUNT(member_id) * 100  AS d7_conv_rate
     , SUM(pay_num_D8) / COUNT(member_id) * 100  AS d8_conv_rate
     , SUM(pay_num_D14) / COUNT(member_id) * 100 AS d14_conv_rate
FROM temp.result_20241220
WHERE goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , city_level
    GROUPING SETS (

       (cat, goods_name, platform_name, pos, city_level)

    )
UNION ALL
-- 4.职业
SELECT '2025-01-06'                              AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                          AS grouptype
     , '职业'                                    AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , work
     , COUNT(member_id)                          AS user_nem
     , SUM(cac)                                  AS cost
     , SUM(cac_real)                             AS cost_real
     , SUM(pay_num)                              AS pay_num     -- 正价课订单数
     , SUM(pay_sum)                              AS pay_sum     -- 正价课GMV
     , SUM(pay_num_D4)                           AS pay_num_D4  -- 正价课订单数
     , SUM(pay_sum_D4)                           AS pay_sum_D4  -- 正价课GMV
     , SUM(pay_num_D7)                           AS pay_num_D7  -- D7正价课订单数
     , SUM(pay_sum_D7)                           AS pay_sum_D7  -- D7正价课GMV
     , SUM(pay_num_D8)                           AS pay_num_D8  -- D7正价课订单数
     , SUM(pay_sum_D8)                           AS pay_sum_D8  -- D7正价课GMV
     , SUM(pay_num_D14)                          AS pay_num_D14 -- D14正价课订单数
     , SUM(pay_sum_D14)                          AS pay_sum_D14 -- D14正价课GMV
     , NVL(SUM(pay_sum) / SUM(cac_real), 0)         roi
     , NVL(SUM(pay_sum_D4) / SUM(cac_real), 0)      d4_roi
     , NVL(SUM(pay_sum_D7) / SUM(cac_real), 0)      d7_roi
     , NVL(SUM(pay_sum_D8) / SUM(cac_real), 0)      d8_roi
     , NVL(SUM(pay_sum_D14) / SUM(cac_real), 0)     d14_roi
     , SUM(pay_num) / COUNT(member_id) * 100     AS conv_rate
     , SUM(pay_num_D4) / COUNT(member_id) * 100  AS d4_conv_rate
     , SUM(pay_num_D7) / COUNT(member_id) * 100  AS d7_conv_rate
     , SUM(pay_num_D8) / COUNT(member_id) * 100  AS d8_conv_rate
     , SUM(pay_num_D14) / COUNT(member_id) * 100 AS d14_conv_rate
FROM temp.result_20241220
WHERE goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , work
    GROUPING SETS (

       (cat, goods_name, platform_name, pos, work)

    )
UNION ALL
-- 5.太极报名历史
SELECT '2025-01-06'                              AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                          AS grouptype
     , '报名历史'                                AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , taiji_exp                                 AS portrait
     , COUNT(member_id)                          AS user_nem
     , SUM(cac)                                  AS cost
     , SUM(cac_real)                             AS cost_real
     , SUM(pay_num)                              AS pay_num     -- 正价课订单数
     , SUM(pay_sum)                              AS pay_sum     -- 正价课GMV
     , SUM(pay_num_D4)                           AS pay_num_D4  -- 正价课订单数
     , SUM(pay_sum_D4)                           AS pay_sum_D4  -- 正价课GMV
     , SUM(pay_num_D7)                           AS pay_num_D7  -- D7正价课订单数
     , SUM(pay_sum_D7)                           AS pay_sum_D7  -- D7正价课GMV
     , SUM(pay_num_D8)                           AS pay_num_D8  -- D7正价课订单数
     , SUM(pay_sum_D8)                           AS pay_sum_D8  -- D7正价课GMV
     , SUM(pay_num_D14)                          AS pay_num_D14 -- D14正价课订单数
     , SUM(pay_sum_D14)                          AS pay_sum_D14 -- D14正价课GMV
     , NVL(SUM(pay_sum) / SUM(cac_real), 0)         roi
     , NVL(SUM(pay_sum_D4) / SUM(cac_real), 0)      d4_roi
     , NVL(SUM(pay_sum_D7) / SUM(cac_real), 0)      d7_roi
     , NVL(SUM(pay_sum_D8) / SUM(cac_real), 0)      d8_roi
     , NVL(SUM(pay_sum_D14) / SUM(cac_real), 0)     d14_roi
     , SUM(pay_num) / COUNT(member_id) * 100     AS conv_rate
     , SUM(pay_num_D4) / COUNT(member_id) * 100  AS d4_conv_rate
     , SUM(pay_num_D7) / COUNT(member_id) * 100  AS d7_conv_rate
     , SUM(pay_num_D8) / COUNT(member_id) * 100  AS d8_conv_rate
     , SUM(pay_num_D14) / COUNT(member_id) * 100 AS d14_conv_rate
FROM temp.result_20241220
WHERE goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , taiji_exp
    GROUPING SETS (

       (cat, goods_name, platform_name, pos, taiji_exp)
    )
UNION ALL
-- 6.太极基础
SELECT '2025-01-06'                              AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                          AS grouptype
     , '学习基础'                                AS grouptype2  --20241125 tangwenqi 修复瑜伽画像数据，由太极基础改为学习基础
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , taiji_basic                               AS portrait
     , COUNT(member_id)                          AS user_nem
     , SUM(cac)                                  AS cost
     , SUM(cac_real)                             AS cost_real
     , SUM(pay_num)                              AS pay_num     -- 正价课订单数
     , SUM(pay_sum)                              AS pay_sum     -- 正价课GMV
     , SUM(pay_num_D4)                           AS pay_num_D4  -- 正价课订单数
     , SUM(pay_sum_D4)                           AS pay_sum_D4  -- 正价课GMV
     , SUM(pay_num_D7)                           AS pay_num_D7  -- D7正价课订单数
     , SUM(pay_sum_D7)                           AS pay_sum_D7  -- D7正价课GMV
     , SUM(pay_num_D8)                           AS pay_num_D8  -- D7正价课订单数
     , SUM(pay_sum_D8)                           AS pay_sum_D8  -- D7正价课GMV
     , SUM(pay_num_D14)                          AS pay_num_D14 -- D14正价课订单数
     , SUM(pay_sum_D14)                          AS pay_sum_D14 -- D14正价课GMV
     , NVL(SUM(pay_sum) / SUM(cac_real), 0)         roi
     , NVL(SUM(pay_sum_D4) / SUM(cac_real), 0)      d4_roi
     , NVL(SUM(pay_sum_D7) / SUM(cac_real), 0)      d7_roi
     , NVL(SUM(pay_sum_D8) / SUM(cac_real), 0)      d8_roi
     , NVL(SUM(pay_sum_D14) / SUM(cac_real), 0)     d14_roi
     , SUM(pay_num) / COUNT(member_id) * 100     AS conv_rate
     , SUM(pay_num_D4) / COUNT(member_id) * 100  AS d4_conv_rate
     , SUM(pay_num_D7) / COUNT(member_id) * 100  AS d7_conv_rate
     , SUM(pay_num_D8) / COUNT(member_id) * 100  AS d8_conv_rate
     , SUM(pay_num_D14) / COUNT(member_id) * 100 AS d14_conv_rate
FROM temp.result_20241220
WHERE goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , taiji_basic
    GROUPING SETS (

       (cat, goods_name, platform_name, pos, taiji_basic)

    )
UNION ALL
-- 7.太极核心问题
SELECT '2025-01-06'                              AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                          AS grouptype
     , '核心问题'                                AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , taiji_hope                                AS portrait
     , COUNT(member_id)                          AS user_nem
     , SUM(cac)                                  AS cost
     , SUM(cac_real)                             AS cost_real
     , SUM(pay_num)                              AS pay_num     -- 正价课订单数
     , SUM(pay_sum)                              AS pay_sum     -- 正价课GMV
     , SUM(pay_num_D4)                           AS pay_num_D4  -- 正价课订单数
     , SUM(pay_sum_D4)                           AS pay_sum_D4  -- 正价课GMV
     , SUM(pay_num_D7)                           AS pay_num_D7  -- D7正价课订单数
     , SUM(pay_sum_D7)                           AS pay_sum_D7  -- D7正价课GMV
     , SUM(pay_num_D8)                           AS pay_num_D8  -- D7正价课订单数
     , SUM(pay_sum_D8)                           AS pay_sum_D8  -- D7正价课GMV
     , SUM(pay_num_D14)                          AS pay_num_D14 -- D14正价课订单数
     , SUM(pay_sum_D14)                          AS pay_sum_D14 -- D14正价课GMV
     , NVL(SUM(pay_sum) / SUM(cac_real), 0)         roi
     , NVL(SUM(pay_sum_D4) / SUM(cac_real), 0)      d4_roi
     , NVL(SUM(pay_sum_D7) / SUM(cac_real), 0)      d7_roi
     , NVL(SUM(pay_sum_D8) / SUM(cac_real), 0)      d8_roi
     , NVL(SUM(pay_sum_D14) / SUM(cac_real), 0)     d14_roi
     , SUM(pay_num) / COUNT(member_id) * 100     AS conv_rate
     , SUM(pay_num_D4) / COUNT(member_id) * 100  AS d4_conv_rate
     , SUM(pay_num_D7) / COUNT(member_id) * 100  AS d7_conv_rate
     , SUM(pay_num_D8) / COUNT(member_id) * 100  AS d8_conv_rate
     , SUM(pay_num_D14) / COUNT(member_id) * 100 AS d14_conv_rate
FROM temp.result_20241220
WHERE goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , taiji_hope
    GROUPING SETS (

       (cat, goods_name, platform_name, pos, taiji_hope)

    )
UNION ALL
-- 8.太极学习原因
SELECT '2025-01-06'                              AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                          AS grouptype
     , '学习原因'                                AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , taiji_cause                               AS portrait
     , COUNT(member_id)                          AS user_nem
     , SUM(cac)                                  AS cost
     , SUM(cac_real)                             AS cost_real
     , SUM(pay_num)                              AS pay_num     -- 正价课订单数
     , SUM(pay_sum)                              AS pay_sum     -- 正价课GMV
     , SUM(pay_num_D4)                           AS pay_num_D4  -- 正价课订单数
     , SUM(pay_sum_D4)                           AS pay_sum_D4  -- 正价课GMV
     , SUM(pay_num_D7)                           AS pay_num_D7  -- D7正价课订单数
     , SUM(pay_sum_D7)                           AS pay_sum_D7  -- D7正价课GMV
     , SUM(pay_num_D8)                           AS pay_num_D8  -- D7正价课订单数
     , SUM(pay_sum_D8)                           AS pay_sum_D8  -- D7正价课GMV
     , SUM(pay_num_D14)                          AS pay_num_D14 -- D14正价课订单数
     , SUM(pay_sum_D14)                          AS pay_sum_D14 -- D14正价课GMV
     , NVL(SUM(pay_sum) / SUM(cac_real), 0)         roi
     , NVL(SUM(pay_sum_D4) / SUM(cac_real), 0)      d4_roi
     , NVL(SUM(pay_sum_D7) / SUM(cac_real), 0)      d7_roi
     , NVL(SUM(pay_sum_D8) / SUM(cac_real), 0)      d8_roi
     , NVL(SUM(pay_sum_D14) / SUM(cac_real), 0)     d14_roi
     , SUM(pay_num) / COUNT(member_id) * 100     AS conv_rate
     , SUM(pay_num_D4) / COUNT(member_id) * 100  AS d4_conv_rate
     , SUM(pay_num_D7) / COUNT(member_id) * 100  AS d7_conv_rate
     , SUM(pay_num_D8) / COUNT(member_id) * 100  AS d8_conv_rate
     , SUM(pay_num_D14) / COUNT(member_id) * 100 AS d14_conv_rate
FROM temp.result_20241220
WHERE goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , taiji_cause
    GROUPING SETS (

       (cat, goods_name, platform_name, pos, taiji_cause)

    )
UNION ALL
-- 9.太极的兴趣度
SELECT '2025-01-06'                              AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                          AS grouptype
     , '兴趣度'                                  AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , taiji_interest                            AS portrait
     , COUNT(member_id)                          AS user_nem
     , SUM(cac)                                  AS cost
     , SUM(cac_real)                             AS cost_real
     , SUM(pay_num)                              AS pay_num     -- 正价课订单数
     , SUM(pay_sum)                              AS pay_sum     -- 正价课GMV
     , SUM(pay_num_D4)                           AS pay_num_D4  -- 正价课订单数
     , SUM(pay_sum_D4)                           AS pay_sum_D4  -- 正价课GMV
     , SUM(pay_num_D7)                           AS pay_num_D7  -- D7正价课订单数
     , SUM(pay_sum_D7)                           AS pay_sum_D7  -- D7正价课GMV
     , SUM(pay_num_D8)                           AS pay_num_D8  -- D7正价课订单数
     , SUM(pay_sum_D8)                           AS pay_sum_D8  -- D7正价课GMV
     , SUM(pay_num_D14)                          AS pay_num_D14 -- D14正价课订单数
     , SUM(pay_sum_D14)                          AS pay_sum_D14 -- D14正价课GMV
     , NVL(SUM(pay_sum) / SUM(cac_real), 0)         roi
     , NVL(SUM(pay_sum_D4) / SUM(cac_real), 0)      d4_roi
     , NVL(SUM(pay_sum_D7) / SUM(cac_real), 0)      d7_roi
     , NVL(SUM(pay_sum_D8) / SUM(cac_real), 0)      d8_roi
     , NVL(SUM(pay_sum_D14) / SUM(cac_real), 0)     d14_roi
     , SUM(pay_num) / COUNT(member_id) * 100     AS conv_rate
     , SUM(pay_num_D4) / COUNT(member_id) * 100  AS d4_conv_rate
     , SUM(pay_num_D7) / COUNT(member_id) * 100  AS d7_conv_rate
     , SUM(pay_num_D8) / COUNT(member_id) * 100  AS d8_conv_rate
     , SUM(pay_num_D14) / COUNT(member_id) * 100 AS d14_conv_rate
FROM temp.result_20241220
WHERE goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , taiji_interest
    GROUPING SETS (

       (cat, goods_name, platform_name, pos, taiji_interest)

    )
UNION ALL
-- 10.太极健康问题的紧迫度
SELECT '2025-01-06'                              AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                          AS grouptype
     , '紧迫度'                                  AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , taiji_influence                           AS portrait
     , COUNT(member_id)                          AS user_nem
     , SUM(cac)                                  AS cost
     , SUM(cac_real)                             AS cost_real
     , SUM(pay_num)                              AS pay_num     -- 正价课订单数
     , SUM(pay_sum)                              AS pay_sum     -- 正价课GMV
     , SUM(pay_num_D4)                           AS pay_num_D4  -- 正价课订单数
     , SUM(pay_sum_D4)                           AS pay_sum_D4  -- 正价课GMV
     , SUM(pay_num_D7)                           AS pay_num_D7  -- D7正价课订单数
     , SUM(pay_sum_D7)                           AS pay_sum_D7  -- D7正价课GMV
     , SUM(pay_num_D8)                           AS pay_num_D8  -- D7正价课订单数
     , SUM(pay_sum_D8)                           AS pay_sum_D8  -- D7正价课GMV
     , SUM(pay_num_D14)                          AS pay_num_D14 -- D14正价课订单数
     , SUM(pay_sum_D14)                          AS pay_sum_D14 -- D14正价课GMV
     , NVL(SUM(pay_sum) / SUM(cac_real), 0)         roi
     , NVL(SUM(pay_sum_D4) / SUM(cac_real), 0)      d4_roi
     , NVL(SUM(pay_sum_D7) / SUM(cac_real), 0)      d7_roi
     , NVL(SUM(pay_sum_D8) / SUM(cac_real), 0)      d8_roi
     , NVL(SUM(pay_sum_D14) / SUM(cac_real), 0)     d14_roi
     , SUM(pay_num) / COUNT(member_id) * 100     AS conv_rate
     , SUM(pay_num_D4) / COUNT(member_id) * 100  AS d4_conv_rate
     , SUM(pay_num_D7) / COUNT(member_id) * 100  AS d7_conv_rate
     , SUM(pay_num_D8) / COUNT(member_id) * 100  AS d8_conv_rate
     , SUM(pay_num_D14) / COUNT(member_id) * 100 AS d14_conv_rate
FROM temp.result_20241220
WHERE goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , taiji_influence
    GROUPING SETS (

       (cat, goods_name, platform_name, pos, taiji_influence)

    )
;
