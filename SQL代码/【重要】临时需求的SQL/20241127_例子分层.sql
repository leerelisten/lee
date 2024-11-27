--存在部分自然流数据有ad_Id，因为有些账号既投腾讯视频号直播付费流又投腾讯视频号直播免费流

SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;


-- 改用账户日CAC进行计算
DROP TABLE cost;
CREATE TEMPORARY TABLE cost AS
    (SELECT cat
          , platform       AS platform_name
          , pos
          , price
          , link_type_v2
          , mobile
          , cost_id
          , ad_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '2024-11-20'
     GROUP BY cat
            , platform
            , pos
            , price
            , link_type_v2
            , mobile
            , cost_id
            , ad_id
            , d_date);


DROP TABLE users;
CREATE TEMPORARY TABLE users AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT *
          , CASE
                WHEN a.pos = '本地推直播' THEN '直播一组-本地推直播'
                WHEN a.pos = '腾讯视频号直播付费流' THEN '直播二组-视频号直播'
                WHEN a.pos = '千川直播' THEN '直播三组-千川直播'
                WHEN a.pos = '抖加' THEN '直播一组-抖加'
                WHEN a.pos = '小店随心推' THEN '直播一组-小店随心推'
                ELSE a.ad_id END               AS                           ad_id2
          , CASE
                WHEN a.pos IN ('千川直播', '腾讯视频号直播付费流', '本地推直播', '抖加', '小店随心推') THEN CONCAT_WS(
                        '-',
                        CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                        SUBSTR(a.goods_name, 4, 2),
                        SUBSTR(a.goods_name, 6, 2))
                ELSE TO_DATE(a.created_at) END AS                           d_date
          , IF((platform_name = '腾讯' AND
                pos IN ('腾讯视频号直播免费流', '视频号召回', '腾讯地推', '腾讯视频号视频免费流')) OR
               (platform_name = '前端转介绍' AND pos = '前端转介绍'), 1, 0) is_natural
     FROM dw.dwd_xt_user a
     WHERE a.dt = '2024-11-20'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       AND a.goods_name NOT LIKE '%测试%'
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码
    );


DROP TABLE user_num;
CREATE TEMPORARY TABLE user_num AS
    (SELECT cost_id
          , ad_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '2024-11-20'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
     GROUP BY cost_id, ad_id2
            , d_date);


-- SELECT *
-- FROM cac
-- WHERE cac > 0;
--
-- SELECT *
-- FROM cost
-- WHERE d_date = '2023-06-01'
--   AND cost_id = '31616142'
--   AND ad_id = '10861291424';

DROP TABLE cac;
CREATE TEMPORARY TABLE cac AS
    (SELECT a.cat
          , a.platform_name
          , a.pos
          , a.price
          , a.link_type_v2
          , a.mobile
          , a.cost
          , NVL(a.cost_id, b.cost_id)           AS cost_id
          , NVL(a.ad_id, b.ad_id2)              AS ad_id
          , NVL(a.d_date, b.d_date)             AS d_date
          , NVL(a.cost / NVL(b.num, 1), 0)      AS cac
          , NVL(a.cost_real / NVL(b.num, 1), 0) AS cac_real
     FROM cost a
              FULL JOIN user_num b
                        ON a.ad_id = b.ad_id2
                            AND a.d_date = b.d_date);


DROP TABLE user_info;
CREATE TEMPORARY TABLE user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT NVL(a.member_id, '空耗无例子')                   AS member_id
             , NVL(a.cat, d.cat)                                AS cat
             , NVL(a.platform_name, d.platform_name)            AS platform_name
             , a.h5_id
             , a.p_source
             , NVL(a.pos, d.pos)                                AS pos
             , NVL(a.mobile, d.mobile)                          AS mobile
             , NVL(a.price, d.price)                            AS price
             , CASE
                   WHEN a.link_type_v2 = '新一键' THEN '新一键授权'
                   ELSE NVL(a.link_type_v2, d.link_type_v2) END AS link_type_v2
             , NVL(a.created_at, d.d_date)                      AS created_at
             , a.wx_rel_status
             , a.goods_name
             , a.xe_id
             , a.ifcollect
             , a.trade_state
             , a.member_status
             , a.sales_id
             , NVL(a.cost_id, d.cost_id)                        AS cost_id
             , NVL(a.ad_id2, d.ad_id)                           AS ad_id
             , a.is_natural
             , IF(b.user_id IS NOT NULL, 1, 0)                     ifbuy
             , NVL(b.pay_num, 0)                                   pay_num
             , NVL(b.pay_sum, 0)                                   pay_sum
             , IF(wx_rel_status IN (2, 3, 4) AND UNIX_TIMESTAMP(a.wx_add_time) - UNIX_TIMESTAMP(a.created_at) <= 300, 1,
                  0)                                               wx_active
             , IF(ifcollect = 1 AND UNIX_TIMESTAMP(a.collect_time) - UNIX_TIMESTAMP(a.wx_add_time) <= 3600, 1,
                  0)                                               collect_active
             -- 人为定义非标等渠道的消耗
             , CASE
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
                   WHEN a.platform_name = '非标' AND a.pos NOT IN ('花螺直播', 'KOL直播', '糖豆信息流', '达人KOC')
                       THEN 50
                   WHEN a.pos IN ('花螺直播', 'KOL直播') THEN IF(TO_DATE(a.created_at) >= '2024-10-16', 100, 120)
                   WHEN a.pos = '糖豆信息流' THEN 50
                   WHEN a.pos = '达人KOC' THEN 80
                   WHEN a.platform_name = '小糖私域' THEN 50
                   ELSE NVL(d.cac, 0) END                       AS cac
             , CASE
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
                   WHEN a.platform_name = '非标' AND a.pos NOT IN ('花螺直播', 'KOL直播', '糖豆信息流', '达人KOC')
                       THEN 50
                   WHEN a.pos IN ('花螺直播', 'KOL直播') THEN IF(TO_DATE(a.created_at) >= '2024-10-16', 100, 120)
                   WHEN a.pos = '糖豆信息流' THEN 50
                   WHEN a.pos = '达人KOC' THEN 80
                   WHEN a.platform_name = '小糖私域' THEN 50
                   ELSE NVL(d.cac_real, 0) END                  AS cac_real
        FROM users a
                 LEFT JOIN (SELECT * FROM dw.dws_sale_buy_course_day WHERE dt = '2024-11-20') b -- 最终转化数据
                           ON a.xe_id = b.user_id
                               AND a.special_id = b.owner_class
                 FULL JOIN cac d -- 消耗数据
                           ON d.ad_id = a.ad_id2
                               AND d.d_date = a.d_date);
--
-- SELECT *
-- FROM user_info
-- WHERE created_at like '2024-10%' and cac > 0
--   AND member_id = '空耗无例子';


-- 有例子、无消耗，a有，d没有
-- 有消耗、无例子，a没有，d有

CREATE TABLE app.c_app_course_period_ad_dashboard_20241121 AS
    ( -- 按期次+投放属性聚合用户
        SELECT TO_DATE(created_at)                                                                AS d_date
             , goods_name
             , cat
             , platform_name
             , price
             , link_type_v2
             , mobile
             , pos
             , cost_id
             , ad_id
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num
             -- 统计自然流例子
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, is_natural,
                      NULL))                                                                      AS natural_user_num   -- 例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))                                                                    AS user_num           -- 例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4), member_id,
                        NULL))                                                                    AS wx_num             -- 加微uv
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
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                      0))                                                                         AS pay_sum            -- 正价课GMV
        FROM user_info
        WHERE is_natural != 1
          AND goods_name LIKE '%2410%'
        GROUP BY TO_DATE(created_at)
               , goods_name
               , cat
               , platform_name
               , price
               , link_type_v2
               , mobile
               , pos
               , cost_id
               , ad_id);