
-- 主表是消耗表 到天、账号、计划，其他都是他的属性，已主表的属性为主，例子段以同样的维度聚合。
SET mapred.job.name="c_app_course_taiji_app_daily_ad_#${datebuf}";
USE app;

CREATE TABLE IF NOT EXISTS app.c_app_course_taiji_app_daily_ad
(
      d_date              string COMMENT '日期'
    , cat                 string COMMENT '品类'
    , ad_department       string COMMENT '投放部门'
    , platform_name       string COMMENT '渠道'
    , pos                 string COMMENT '版位'
    , h5_id               string COMMENT 'h5_id'
    , cost_id             string COMMENT '账户id'
    , ad_id               string COMMENT '计划id'
    , cost                float COMMENT  '账面消耗(元)'
    , cost_real           float COMMENT  '实际消耗(元)'
    , cost_real_weighted   float COMMENT '加权实际消耗(元)'
    , compensation_cost    float COMMENT '赔付金额(元)'
    , submit_num          int COMMENT    '表单填写例子数(个)'
    , payment_num         int COMMENT    '支付成功例子数(个)'
    , user_num            int COMMENT    '例子数(个)'
    , wx_num              int COMMENT    '加微例子数(个)'
    , collect_num         int COMMENT    '填问卷例子数(个)'
    , pay_user_num        int COMMENT    '购买正价课例子数(个)'
    , pay_num             float COMMENT '正价课订单数(单)'
    , pay_sum             float COMMENT '正价课GMV(元)'
    , roi                 float COMMENT 'ROI=正价课GMV/实际支出'
    , roi_weighted        float COMMENT '加权ROI=正价课GMV/加权实际支出'
    , conv_rate           float COMMENT '转化率=正价课订单数/例子数(%)'
    , cac                 float COMMENT 'CAC=实际支出/例子数(元/个)'
    , cac_weighted        float COMMENT 'CAC=加权实际支出/例子数(元/个)'
    , wx_rate             float COMMENT '加微率=加微例子数/例子数(%)'
    , wx_active_rate      float COMMENT '主动加微率=主动加微例子数/例子数(%)'
    , collect_rate        float COMMENT '问卷率=填问卷例子数/例子数(%)'
    , collect_active_rate float COMMENT '主动问卷率=主动填问卷例子数/例子数(%)'
    , ifcome0_rate        float COMMENT '导学课到课率(%)'
    , ifok0_rate          float COMMENT '导学课完课率(%)'
    , ifcome1_rate        float COMMENT 'D1到课率(%)'
    , ifok1_rate          float COMMENT 'D1完课率(%)'
    , ifcome2_rate        float COMMENT 'D2到课率(%)'
    , ifok2_rate          float COMMENT 'D2完课率(%)'
    , ifcome3_rate        float COMMENT 'D3到课率(%)'
    , ifok3_rate          float COMMENT 'D3完课率(%)'
    , ifcome4_rate        float COMMENT 'D4到课率(%)'
    , ifok4_rate          float COMMENT 'D4完课率(%)'
    , ifcome5_rate        float COMMENT 'D5到课率(%)'
    , ifok5_rate          float COMMENT 'D5完课率(%)'
    , wx_active_num       int COMMENT '主动加微例子数(个)'
    , collect_active_num  int COMMENT '主动填问卷例子数(个)'
    , ifcome0             int COMMENT '导学课到课例子数(个)'
    , ifok0               int COMMENT '导学课完课例子数(个)'
    , ifcome1             int COMMENT 'D1到课例子数(个)'
    , ifok1               int COMMENT 'D1完课例子数(个)'
    , ifcome2             int COMMENT 'D2到课例子数(个)'
    , ifok2               int COMMENT 'D2完课例子数(个)'
    , ifcome3             int COMMENT 'D3到课例子数(个)'
    , ifok3               int COMMENT 'D3完课例子数(个)'
    , ifcome4             int COMMENT 'D4到课例子数(个)'
    , ifok4               int COMMENT 'D4完课例子数(个)'
    , ifcome5             int COMMENT 'D5到课例子数(个)'
    , ifok5               int COMMENT 'D5完课例子数(个)'
)
    COMMENT '培训主题数仓-投放数据日报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_taiji_app_daily_ad';

SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;


-- api抓取的消耗数据
DROP TABLE IF EXISTS cost_api;
CREATE TEMPORARY TABLE cost_api AS
    (SELECT d_date                                  -- 投放日期
          , max(cat)             AS cat             -- 品类
          , cost_id                                 -- 账户id
          , row_cost_id                             -- 原始账户id
          , ad_id                                   -- 计划id
          , MAX(advertiser_name) AS advertiser_name -- 账户名称
          , MAX(platform)        AS platform        -- 渠道
          , MAX(pos)             AS pos             -- 版位
          , MAX(cost)            AS cost            -- 账面消耗
          , MAX(cost_real)       AS cost_real       -- 实际消耗
          , MAX(ad_department)   AS ad_department   -- 投放部门
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '${datebuf}'       -- 20240821改为单pt记录所有数据
--     and dt >= '2024-07-06'
       AND d_date <= '${datebuf}'
       AND d_date >= '2025-03-18'  -- 点击只有到3月18号的 历史的解析不出来 暂时不需要
       AND cost_id RLIKE '太极APP' -- 只保留太极APP的消耗数据
     GROUP BY d_date
            , cost_id
            , row_cost_id
            , ad_id)
;

-- 按天的例子汇总 根据账户ID 和计划ID
drop TABLE IF EXISTS mid;
CREATE TEMPORARY TABLE mid AS
    ( -- 按日+adid维度聚合用户
        SELECT TO_DATE(created_at)                                                                AS d_date
             , active_cost_id                                                                     AS cost_id
             , ad_id                                                                              AS ad_id
             , concat_ws(',', COLLECT_SET(NVL(CAST( h5_id AS STRING),'未知')))                     AS h5_id
             , MAX(cat)                                                                           AS cat
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num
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
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num,
                      0))                                                                         AS pay_num            -- 正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                      0))                                                                         AS pay_sum            -- 正价课GMV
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
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
        FROM dws.dws_sale_taiji_app_camping_user_day
        WHERE dt = '${datebuf}'
          AND (platform_name != '小糖私域' OR pos != '私域群活码') -- 20241113 剔除私域群活码
          AND  d_date >= '2025-03-18' -- 点击只有到3月18号的 历史的解析不出来 暂时不解析
        GROUP BY TO_DATE(created_at)
               , active_cost_id
               , ad_id)
;

-------------------------------------分割线 ----------------------------------------------
-- 减配付的先预留，后续看怎么关联处理
drop TABLE IF EXISTS compensate_data;
CREATE TEMPORARY TABLE compensate_data as
SELECT a.advertiser_id
     , a.promotion_id
     , a.compensate_amount
     , a.start_date
     , a.end_date
     , b.d_date
     , nvl(b.user_num,0) as user_num
     , nvl(SUM(user_num) OVER ( PARTITION BY a.advertiser_id,a.promotion_id,a.start_date,a.end_date),0) AS num --区间内总例子数
FROM (
         --计划粒度赔付金额
         SELECT *
         FROM dwd.dwd_douyin_adid_compensate_amount
         WHERE dt = '${datebuf}'
     ) a
         LEFT JOIN mid b -- 例子
                   ON a.advertiser_id = b.cost_id
                       AND a.promotion_id = b.ad_id
                       AND a.start_date <= b.d_date AND a.end_date >= b.d_date
;



--分摊赔付金额 非空耗部分
drop TABLE IF EXISTS no_waster_process_data;
CREATE TEMPORARY TABLE no_waster_process_data as
SELECT
       advertiser_id
     , promotion_id
     , compensate_amount
     , start_date
     , end_date
     , d_date
     , user_num
     , num
     , (nvl(user_num/num,0) *compensate_amount) as peifu_amount      --按照加权分摊
from  compensate_data
where user_num > 0
;

--user_num = 0 但是能关联上d_date ,按照天数均分赔付金额
DROP TABLE IF EXISTS waste_process_data;
CREATE TEMPORARY TABLE waste_process_data AS
SELECT DISTINCT advertiser_id
              , promotion_id
              , compensate_amount
              , start_date
              , end_date
              , d_date
              , user_num
              , num
              , NVL(compensate_amount / num1, 0) AS peifu_amount
FROM (
         SELECT advertiser_id
              , promotion_id
              , compensate_amount
              , start_date
              , end_date
              , d_date
              , user_num
              , num
              , COUNT(*) OVER ( PARTITION BY advertiser_id,promotion_id,start_date,end_date) AS num1
         FROM (
                  SELECT advertiser_id
                       , promotion_id
                       , compensate_amount
                       , start_date
                       , end_date
                       , b.date_id AS d_date
                       , user_num
                       , num
                  FROM (
                           SELECT *
                           FROM compensate_data
                           WHERE user_num = 0
                             AND num = 0 --如果总例子数大于0 说明这个赔付分到这个区间内的其他日期上了
                       ) a
                           LEFT JOIN
                       (
                           --关联日期为表填充数据
                           SELECT *
                           FROM dim.dim_natural_date
                       ) b
                       ON b.date_id >= a.start_date
                           AND b.date_id <= a.end_date
              ) aa
     ) a
;


--赔付金额汇总
DROP TABLE  IF EXISTS waste_all_data;
CREATE TEMPORARY TABLE waste_all_data as
SELECT
      d_date
     ,advertiser_id
     ,promotion_id
     ,sum(peifu_amount) as peifu_amount
from (
--空耗
         SELECT d_date
              , advertiser_id
              , promotion_id
              , cast(peifu_amount as float) as peifu_amount
         FROM waste_process_data
--非空耗
         UNION ALL
         SELECT  cast(d_date as string) as d_date
              , advertiser_id
              , promotion_id
              , cast(peifu_amount as float) as peifu_amount
         FROM no_waster_process_data
     )aa
GROUP BY
    d_date
       ,advertiser_id
       ,promotion_id
;

-------------------------------------分割线 ----------------------------------------------
--消耗关联计算好的日赔付
DROP TABLE IF EXISTS cost_api2;
CREATE TEMPORARY TABLE cost_api2 as
SELECT
       a.d_date                 -- 投放日期
     , a.cat                    -- 品类
     , a.platform               -- 渠道
     , a.pos                    -- 版位
     , a.cost_id                -- 账户id
     , a.row_cost_id            -- 原始账户id
     , a.advertiser_name        -- 账户名称
     , a.ad_id                  -- 计划id
     , a.cost                   -- 账面消耗
     , a.cost_real              -- 实际消耗
     , nvl(b.peifu_amount,0) as peifu_amount
     , a.ad_department
from  cost_api a
          left join  waste_all_data b
                     on a.d_date = b.d_date
                         and a.cost_id = b.advertiser_id
                         and a.ad_id = b.promotion_id
;


--关联消耗和聚合的用户数
DROP TABLE IF EXISTS relation_data;
CREATE TEMPORARY TABLE relation_data AS
    (SELECT COALESCE(a.d_date, b.d_date)                                                                    AS d_date
          , COALESCE(a.cat,b.cat,'其他')                                                                     AS cat
          , NVL(a.ad_department,'其他')                                                                      AS ad_department
          , NVL(a.platform     ,'其他')                                                                      AS platform_name
          , NVL(a.pos          ,'其他')                                                                      AS pos
          , NVL(b.h5_id        ,'其他')                                                                      AS h5_id
          , CONCAT('id_', COALESCE(a.row_cost_id, b.cost_id, 'other'))                                      AS cost_id
          , COALESCE(a.advertiser_name, '其他')                                                              AS cost_name
          , CONCAT('id_', COALESCE(a.ad_id, b.ad_id, 'other'))                                              AS ad_id
          , NVL(a.cost, 0)                                                                                  AS cost
          , NVL(a.cost_real, 0)                                                                             AS cost_real
          , nvl(a.peifu_amount,0)                                                                           AS peifu_amount
          , NVL(submit_num, 0)                                                                              AS submit_num
          , NVL(payment_num, 0)                                                                             AS payment_num
          , NVL(user_num, 0)                                                                                AS user_num
          , NVL(wx_num, 0)                                                                                  AS wx_num
          , NVL(wx_active_num, 0)                                                                           AS wx_active_num
          , NVL(collect_num, 0)                                                                             AS collect_num
          , NVL(collect_active_num, 0)                                                                      AS collect_active_num
          , NVL(pay_user_num, 0)                                                                            AS pay_user_num
          , NVL(pay_num, 0)                                                                                 AS pay_num
          , NVL(pay_sum, 0)                                                                                 AS pay_sum
          , NVL(ifcome0, 0)                                                                                 AS ifcome0
          , NVL(ifok0, 0)                                                                                   AS ifok0
          , NVL(ifcome1, 0)                                                                                 AS ifcome1
          , NVL(ifok1, 0)                                                                                   AS ifok1
          , NVL(ifcome2, 0)                                                                                 AS ifcome2
          , NVL(ifok2, 0)                                                                                   AS ifok2
          , NVL(ifcome3, 0)                                                                                 AS ifcome3
          , NVL(ifok3, 0)                                                                                   AS ifok3
          , NVL(ifcome4, 0)                                                                                 AS ifcome4
          , NVL(ifok4, 0)                                                                                   AS ifok4
          , NVL(ifcome5, 0)                                                                                 AS ifcome5
          , NVL(ifok5, 0)                                                                                   AS ifok5
     FROM cost_api2 a
              LEFT JOIN mid b
                        ON a.d_date = b.d_date
                            AND a.row_cost_id = b.cost_id
                            AND a.ad_id = b.ad_id)
;

-- 计算到天的一个 关联率 用来给消耗加权 当天解出来账户的例子数/当天的总例子数 作为加权系数
-- 如当前 100个例子 解出来 50个，那么加权消耗 = 消耗 * 50/100
DROP TABLE day_parse_rate;
CREATE TEMPORARY TABLE day_parse_rate AS
SELECT  d_date
      , total_num
      , parse_nums
      , parse_nums / total_num AS parse_rate
FROM (SELECT d_date
           , COUNT(*)                             AS total_num
           , SUM(if(cost_id2 ='99999', 0, 1))     AS parse_nums -- 前置已处理为 99999
      FROM dws.dws_sale_taiji_app_camping_user_day
      WHERE member_status = 1
        AND dt = '${datebuf}'
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
      -- and to_date(created_at) >= '2024-07-01'
      GROUP BY d_date) T;

DROP TABLE IF EXISTS r1;
CREATE TEMPORARY TABLE r1 AS
SELECT  relation_data.d_date
       , cat
       , ad_department
       , platform_name
       , pos
       , h5_id
       , cost_id
       , cost_name
       , ad_id
       , cost
       , cost_real
       ,(cost_real * NVL (day_parse_rate.parse_rate,0))   AS cost_real_weighted
       , peifu_amount
       , submit_num
       , payment_num
       , user_num
       , wx_num
       , wx_active_num
       , collect_num
       , collect_active_num
       , pay_user_num
       , pay_num
       , pay_sum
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
FROM relation_data
left join day_parse_rate
    on relation_data.d_date = day_parse_rate.d_date;


INSERT OVERWRITE TABLE app.c_app_course_taiji_app_daily_ad PARTITION (dt = '${datebuf}')
-- DROP TABLE IF EXISTS temp.taiji_app_daily_ad_dashboard_20250702;
-- CREATE TABLE temp.taiji_app_daily_ad_dashboard_20250702
-- AS
SELECT d_date
     , MAX(nvl(cat, '其他'))          AS cat
     , MAX(nvl(ad_department, '其他'))                        AS ad_department
     , MAX(nvl(platform_name, '其他'))                        AS platform_name
     , MAX(nvl(pos, '其他')          )                        AS pos
     , MAX(nvl(h5_id, '其他')        )                        AS h5_id
     , NVL(cost_id, '其他')                                   AS cost_id
     , NVL(ad_id, '其他')                                     AS ad_id
     , SUM(cost)                                             AS cost
     , SUM(cost_real)                                        AS cost_real
     , SUM(cost_real_weighted)                               AS cost_real_weighted
     , sum(peifu_amount)                                     AS compensation_cost
     , SUM(submit_num)                                       AS submit_num
     , SUM(payment_num)                                      AS payment_num
     , SUM(user_num)                                         AS user_num
     , SUM(wx_num)                                           AS wx_num
     , SUM(collect_num)                                      AS collect_num
     , SUM(pay_user_num)                                     AS pay_user_num
     , SUM(pay_num)                                          AS pay_num
     , SUM(pay_sum)                                          AS pay_sum
     , NVL(SUM(pay_sum) / SUM(cost_real), 0)                 AS roi
     , NVL(SUM(pay_sum) / SUM(cost_real_weighted), 0)        AS roi_weighted
     , NVL(SUM(pay_num) / SUM(user_num) * 100, 0)            AS conv_rate
     , NVL(SUM(cost_real) / SUM(user_num), 0)                AS cac
     , NVL(SUM(cost_real_weighted) / SUM(user_num), 0)       AS cac_weighted
     , NVL(SUM(wx_num) / SUM(payment_num) * 100, 0)          AS wx_rate
     , NVL(SUM(wx_active_num) / SUM(payment_num) * 100, 0)   AS wx_active_rate
     , NVL(SUM(collect_num) / SUM(user_num) * 100, 0)        AS collect_rate
     , NVL(SUM(collect_active_num) / SUM(user_num) * 100, 0) AS collect_active_rate
     , NVL(SUM(ifcome0) / SUM(user_num) * 100, 0)            AS ifcome0_rate
     , NVL(SUM(ifok0) / SUM(user_num) * 100, 0)              AS ifok0_rate
     , NVL(SUM(ifcome1) / SUM(user_num) * 100, 0)            AS ifcome1_rate
     , NVL(SUM(ifok1) / SUM(user_num) * 100, 0)              AS ifok1_rate
     , NVL(SUM(ifcome2) / SUM(user_num) * 100, 0)            AS ifcome2_rate
     , NVL(SUM(ifok2) / SUM(user_num) * 100, 0)              AS ifok2_rate
     , NVL(SUM(ifcome3) / SUM(user_num) * 100, 0)            AS ifcome3_rate
     , NVL(SUM(ifok3) / SUM(user_num) * 100, 0)              AS ifok3_rate
     , NVL(SUM(ifcome4) / SUM(user_num) * 100, 0)            AS ifcome4_rate
     , NVL(SUM(ifok4) / SUM(user_num) * 100, 0)              AS ifok4_rate
     , NVL(SUM(ifcome5) / SUM(user_num) * 100, 0)            AS ifcome5_rate
     , NVL(SUM(ifok5) / SUM(user_num) * 100, 0)              AS ifok5_rate
     , SUM(wx_active_num)                                    AS wx_active_num
     , SUM(collect_active_num)                               AS collect_active_num
     , SUM(ifcome0)                                          AS ifcome0
     , SUM(ifok0)                                            AS ifok0
     , SUM(ifcome1)                                          AS ifcome1
     , SUM(ifok1)                                            AS ifok1
     , SUM(ifcome2)                                          AS ifcome2
     , SUM(ifok2)                                            AS ifok2
     , SUM(ifcome3)                                          AS ifcome3
     , SUM(ifok3)                                            AS ifok3
     , SUM(ifcome4)                                          AS ifcome4
     , SUM(ifok4)                                            AS ifok4
     , SUM(ifcome5)                                          AS ifcome5
     , SUM(ifok5)                                            AS ifok5
FROM r1
GROUP BY d_date
       , cost_id
       , ad_id

;

