SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;


-- 改用账户日CAC进行计算
DROP TABLE cost;
CREATE TEMPORARY TABLE cost AS
    (SELECT platform       AS platform_name
          , pos
          , agent
          , cost_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '2024-11-20'
       AND cat = '太极'
     GROUP BY platform
            , pos
            , agent
            , cost_id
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
                WHEN a.pos = '脸书' THEN '海外投放组-脸书'
                WHEN a.pos = '大屏' THEN '非标-大屏'
                WHEN a.pos = '千川直播（虚拟）' THEN '直播一组-千川直播（虚拟）'
                ELSE a.cost_id END             AS                           cost_id2
          , CASE
                WHEN a.pos IN ('千川直播', '腾讯视频号直播付费流', '本地推直播', '抖加', '小店随心推', '脸书', '大屏',
                               '千川直播（虚拟）') THEN CONCAT_WS(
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
       AND cat = '太极'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       AND a.goods_name NOT LIKE '%测试%'
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码
    );


DROP TABLE user_num;
CREATE TEMPORARY TABLE user_num AS
    (SELECT platform_name
          , pos
          , cost_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '2024-11-20'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
     GROUP BY platform_name
            , pos
            , cost_id2
            , d_date);

DROP TABLE cac;
CREATE TEMPORARY TABLE cac AS
    (SELECT a.platform_name
          , a.pos
          , agent
          , a.cost_id
          , a.d_date
          , NVL(a.cost / NVL(b.num, 1), 0)      AS cac
          , NVL(a.cost_real / NVL(b.num, 1), 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.platform_name = b.platform_name
                            AND a.pos = b.pos
                            AND a.cost_id = b.cost_id2
                            AND a.d_date = b.d_date);


DROP TABLE user_info;
CREATE TEMPORARY TABLE user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id                                   AS member_id
             , d.platform_name                               AS platform_name
             , d.pos                                         AS pos
             , agent
             , a.created_at
             , a.wx_rel_status
             , NVL(SUBSTR(a.goods_name, 2, 6), gd.good_name) AS goods_name
             , a.xe_id
             , a.ifcollect
             , a.trade_state
             , a.member_status
             , a.sales_id
             , d.cost_id                                     AS cost_id
             , a.is_natural
             , IF(b.user_id IS NOT NULL, 1, 0)                  ifbuy
             , NVL(b.pay_num, 0)                                pay_num
             , NVL(b.pay_sum, 0)                                pay_sum
             , IF(a.wx_rel_status IN (2, 3, 4) AND UNIX_TIMESTAMP(a.wx_add_time) - UNIX_TIMESTAMP(a.created_at) <= 300,
                  1,
                  0)                                            wx_active
             , IF(ifcollect = 1 AND UNIX_TIMESTAMP(a.collect_time) - UNIX_TIMESTAMP(a.wx_add_time) <= 3600, 1,
                  0)                                            collect_active
             -- 人为定义非标等渠道的消耗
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
                   WHEN a.platform_name = '非标' AND a.pos NOT IN ('花螺直播', 'KOL直播', '糖豆信息流', '达人KOC')
                       THEN 50
                   WHEN a.pos IN ('花螺直播', 'KOL直播') THEN IF(TO_DATE(a.created_at) >= '2024-10-16', 100, 120)
                   WHEN a.pos = '糖豆信息流' THEN 50
                   WHEN a.pos = '达人KOC' THEN 80
                   WHEN a.platform_name = '小糖私域' THEN 50
                   ELSE NVL(d.cac, 0) END                    AS cac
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
                   WHEN a.platform_name = '非标' AND a.pos NOT IN ('花螺直播', 'KOL直播', '糖豆信息流', '达人KOC')
                       THEN 50
                   WHEN a.pos IN ('花螺直播', 'KOL直播') THEN IF(TO_DATE(a.created_at) >= '2024-10-16', 100, 120)
                   WHEN a.pos = '糖豆信息流' THEN 50
                   WHEN a.pos = '达人KOC' THEN 80
                   WHEN a.platform_name = '小糖私域' THEN 50
                   ELSE NVL(d.cac_real, 0) END               AS cac_real
        FROM cac d
                 LEFT JOIN users a -- 消耗数据
                           ON d.platform_name = a.platform_name
                               AND d.pos = a.pos
                               AND d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date
                 LEFT JOIN (SELECT * FROM dw.dws_sale_buy_course_day WHERE dt = '2024-11-20') b -- 最终转化数据
                           ON a.xe_id = b.user_id
                               AND a.special_id = b.owner_class
                 LEFT JOIN
             (SELECT SUBSTR(goods_name, 2, 6) AS good_name
                   , DATE_FORMAT(
                         FROM_UNIXTIME(UNIX_TIMESTAMP(SUBSTR(goods_name, 2, 6), 'yyMMdd')),
                         'yyyy-MM-dd'
                     )                           good_name_period
              FROM dw.tdlive_xiaoe_special
              WHERE goods_name LIKE '%2410%'
                AND goods_name LIKE '%训练营%'
                AND goods_name LIKE '%太极%'
              GROUP BY SUBSTR(goods_name, 2, 6)) gd
             ON DATEDIFF(gd.good_name_period, d.d_date) > 0 AND DATEDIFF(gd.good_name_period, d.d_date) <= 2);



DROP TABLE temp.1417_by_costid;
CREATE TEMPORARY TABLE temp.1417_by_costid AS
    ( -- 按期次 投放属性聚合用户
        SELECT goods_name
             , platform_name
             , pos
             , agent
             , cost_id
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      IF(member_id IS NOT NULL, 0, cac)))                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      IF(member_id IS NOT NULL, 0, cac_real)))                                    AS cost_real
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num
             -- 统计自然流例子
             --              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, is_natural,
             --                       NULL))                                                                      AS natural_user_num   -- 例子数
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
        WHERE goods_name LIKE '%2410%'
           OR TO_DATE(created_at) BETWEEN '2024-09-30' AND '2024-10-29'
        GROUP BY goods_name
               , platform_name
               , pos
               , agent
               , cost_id);


--基表
DROP TABLE base_data;
CREATE TEMPORARY TABLE base_data AS
SELECT goods_name
     , platform_name
     , pos
     , agent
     , cost_id
     , IF(cost > 0 AND user_num = 0, 1, 0) AS is_waste --判断是否空耗
     , cost
     , cost_real
     , submit_num
     , payment_num
     , user_num                                        -- 例子数
     , wx_num                                          -- 加微uv
     , wx_active_num                                   -- 主动加微uv
     , collect_num                                     -- 填问卷uv
     , collect_active_num                              -- 主动问卷uv
     , pay_user_num                                    -- 购买正价课uv
     , pay999_user_num                                 -- 购买999正价课uv
     , pay1980_user_num                                -- 购买1980正价课uv
     , pay_num                                         -- 正价课订单数
     , pay_sum                                         -- 正价课GMV
FROM temp.1417_by_costid --基表
;

-- 第一种情况按账户消耗比例分摊
DROP TABLE divide_equally_waster;
CREATE TEMPORARY TABLE divide_equally_waster AS
    --按权重去分配空耗（能匹配上的数据）
SELECT t1.goods_name
     , t1.platform_name
     , t1.pos
     , t1.cost_id
     , (((NVL(t1.cost_waste, 0) / t3.cost_waste) * NVL(t4.cost_waste, 0)) + t1.cost_waste) AS cost
     , (((NVL(t1.cost_real, 0) / t3.cost_real) * NVL(t4.cost_real, 0)) + t1.cost_real)     AS cost_real
FROM (
         --非空耗账户消耗计算
         SELECT goods_name
              , platform_name           --渠道
              , pos                     --版位
              , cost_id
              , cost      AS cost_waste ---计算每个账户下空耗部分的 消耗
              , cost_real AS cost_real  ---计算每个账户下空耗部分的 真实消耗
         FROM base_data
         WHERE is_waste = 0 -- 等于0 时为非空耗部分
     ) t1
         LEFT JOIN
     (
         --非空耗版位消耗计算
         SELECT goods_name
              , platform_name                --渠道
              , pos                          --版位
              , SUM(cost)      AS cost_waste ---计算每个版位下空耗部分的 消耗
              , SUM(cost_real) AS cost_real  ---计算每个版位下空耗部分的 真实消耗
         FROM base_data
         WHERE is_waste = 0 -- 等于0 时为非空耗部分
         GROUP BY goods_name
                , platform_name --渠道
                , pos --版位
     ) t3
     ON t1.goods_name = t3.goods_name
         AND t1.platform_name = t3.platform_name
         AND t1.pos = t3.pos
         LEFT JOIN
     (
         --空耗数据
         SELECT goods_name
              , platform_name                --渠道
              , pos                          --版位
              , SUM(cost)      AS cost_waste ---计算每个版位下空耗部分的 消耗
              , SUM(cost_real) AS cost_real  ---计算每个版位下空耗部分的 真实消耗
         FROM base_data
         WHERE is_waste = 1 -- 等于1 时为空耗部分
         GROUP BY goods_name
                , platform_name --渠道
                , pos --版位
     ) t4
     ON t1.goods_name = t4.goods_name
         AND t1.platform_name = t4.platform_name
         AND t1.pos = t4.pos
;

-- 单独取出渠道版位都为空耗的数据
DROP TABLE no_pos_waste;
CREATE TEMPORARY TABLE no_pos_waste AS
SELECT t1.goods_name
     , t1.platform_name
--      ,t1.pos
     , SUM(t1.cost)      AS cost      ---计算每个版位下空耗部分的 消耗
     , SUM(t1.cost_real) AS cost_real ---计算每个版位下空耗部分的 真实消耗
FROM (SELECT *
      FROM base_data
      WHERE is_waste = 1 -- 等于1 时为空耗部分（有消耗没例子）
     ) t1
         LEFT JOIN
     (SELECT *
      FROM base_data
      WHERE is_waste = 0 -- 等于0 时为非空耗部分
     ) t2
     ON t1.goods_name = t2.goods_name
         AND t1.platform_name = t2.platform_name
         AND t1.pos = t2.pos
WHERE t2.goods_name IS NULL
  AND t2.platform_name IS NULL
  AND t2.pos IS NULL
GROUP BY t1.goods_name
       , t1.platform_name
;


--    第二种情况，当某个版位下账户都为空耗时 按版位消耗比例均摊
DROP TABLE divide_equally_waster_v2;
CREATE TEMPORARY TABLE divide_equally_waster_v2 AS
SELECT t1.goods_name
     , t1.platform_name
     , t1.pos
     , ((t2.xishu_cost * NVL(t4.cost, 0)) + t1.cost)                AS cost
     , ((t2.xishu_cost_real * NVL(t4.cost_real, 0)) + t1.cost_real) AS cost_real
FROM (
         --基表 聚合到版位结果
         SELECT goods_name
              , platform_name
              , pos
              , SUM(cost)      AS cost
              , SUM(cost_real) AS cost_real
         FROM divide_equally_waster
         GROUP BY goods_name
                , platform_name
                , pos) t1
         LEFT JOIN
     (
         --计算版位加权系数
         SELECT t2.goods_name
              , t2.platform_name
              , t2.pos
              , (NVL(t2.cost, 0) / t3.cost)           AS xishu_cost
              , (NVL(t2.cost_real, 0) / t3.cost_real) AS xishu_cost_real

         FROM (
                  --计算每个版位的消耗
                  SELECT goods_name
                       , platform_name
                       , pos
                       , SUM(cost)      AS cost
                       , SUM(cost_real) AS cost_real
                  FROM divide_equally_waster
                  GROUP BY goods_name
                         , platform_name
                         , pos) t2
                  LEFT JOIN
              (
                  --计算每个渠道下的消耗
                  SELECT goods_name
                       , platform_name
                       , SUM(COST)      AS COST
                       , SUM(cost_real) AS cost_real
                  FROM divide_equally_waster
                  GROUP BY goods_name
                         , platform_name) t3
              ON t2.goods_name = t3.goods_name
                  AND t2.platform_name = t3.platform_name) t2
     ON t1.goods_name = t2.goods_name
         AND t1.platform_name = t2.platform_name
         AND t1.pos = t2.pos
         LEFT JOIN no_pos_waste t4
                   ON t1.platform_name = t4.platform_name
                       AND t1.goods_name = t4.goods_name
;

WITH row_data AS (SELECT goods_name
                       , platform_name
                       , pos
                       , is_waste
                       , SUM(cost)               AS cost
                       , SUM(cost_real)          AS cost_real
                       , SUM(submit_num)         AS submit_num
                       , SUM(payment_num)        AS payment_num
                       , SUM(user_num)           AS user_num
                       , SUM(wx_num)             AS wx_num
                       , SUM(wx_active_num)      AS wx_active_num
                       , SUM(collect_num)        AS collect_num
                       , SUM(collect_active_num) AS collect_active_num
                       , SUM(pay_user_num)       AS pay_user_num
                       , SUM(pay999_user_num)    AS pay999_user_num
                       , SUM(pay1980_user_num)   AS pay1980_user_num
                       , SUM(pay_num)            AS pay_num
                       , SUM(pay_sum)            AS pay_sum
                  FROM base_data
                  WHERE is_waste = 0
                  GROUP BY goods_name
                         , platform_name
                         , pos
                         , is_waste)
SELECT t1.goods_name
     , t1.platform_name
     , t1.pos
     , is_waste
     , NVL(t2.cost, t1.cost)           AS cost
     , NVL(t2.cost_real, t1.cost_real) AS cost_real
     , submit_num
     , payment_num
     , user_num
     , wx_num
     , wx_active_num
     , collect_num
     , collect_active_num
     , pay_user_num
     , pay999_user_num
     , pay1980_user_num
     , pay_num
     , pay_sum
FROM row_data t1
         LEFT JOIN divide_equally_waster_v2 t2
                   ON t1.goods_name = t2.goods_name
                       AND t1.platform_name = t2.platform_name
                       AND t1.pos = t2.pos