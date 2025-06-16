
CREATE TABLE IF NOT EXISTS app.c_app_course_xiaotangsiyu_waste_monitor_dashboard
(
    d_date             string COMMENT '分区日期',
    date_month         STRING COMMENT '月份',
    date_id            string COMMENT '日期',
    grouptype          STRING COMMENT '分组类型',
    ad_department      STRING COMMENT '投放部门',
    agent              STRING COMMENT '代理',
    if_sz              STRING COMMENT '是否深转',
    costid_cost_real   float COMMENT '正常账户消耗(元)',
    costid_waste_cost  float COMMENT '空耗账户消耗(元)',
    costid_waste_rate  DECIMAL(19, 2) COMMENT '账户空耗金额占比(%)',
    cost_id_cnt        INT COMMENT '所有账户数(个)',
    waste_cost_id_cnt  INT COMMENT '空耗账户数(个)',
    waste_cost_id_rate DECIMAL(19, 2) COMMENT '空耗账户数占比(%)',
    adid_cost_real     float COMMENT '正常计划消耗(元)',
    adid_waste_cost    float COMMENT '空耗计划消耗(元)',
    adid_waste_rate    DECIMAL(19, 2) COMMENT '计划空耗金额占比(%)',
    ad_id_cnt          INT COMMENT '所有计划数(个)',
    waste_ad_id_cnt    INT COMMENT '空耗计划数(个)',
    waste_ad_id_rate   DECIMAL(19, 2) COMMENT '空耗计划数占比(%)'
)
    PARTITIONED BY (dt STRING COMMENT '分区')
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_xiaotangsiyu_waste_monitor_dashboard';


--代理信息
drop TABLE IF EXISTS cost_agent;
CREATE TEMPORARY TABLE cost_agent as
SELECT
    concat('id_',cost_id)            as cost_id                                                  -- 账户id
     , operation_agent                                                          -- 开户代理
     , ad_method                                                           -- 自投/代投
     , full_version_name                                                   -- 完整名称
FROM (SELECT *
           , ROW_NUMBER() OVER (PARTITION BY cost_id ORDER BY updated_at DESC) AS rnum
      FROM dim.dim_place_costname) tmp
WHERE rnum = 1
  and cost_id <> ''
;

--深转账户信息

DROP TABLE IF EXISTS sz_cost_info;
CREATE TEMPORARY TABLE sz_cost_info AS
SELECT account_id
     , DATE_ADD(CONCAT(SUBSTR(CONCAT('20', start_date), 1, 4), '-', SUBSTR(CONCAT('20', start_date), 5, 2), '-',
                       SUBSTR(CONCAT('20', start_date), 7, 2)), -3) AS start_date
     , ad_department
FROM (
         SELECT account_id
              , start_date
              , '信息流四部' AS ad_department
         FROM ods.ods_ad_account_convert_info
         WHERE dt = DATE_SUB(CURRENT_DATE, 1)
           AND conversion_goal = '深转'
         GROUP BY account_id
                , start_date
         UNION ALL
         SELECT CONCAT('id_', account_id) AS account_id,
                MAX(period_start_date)    AS start_date,
                '直播一部'                    AS ad_department
         FROM ods.ods_douyin_live_cost_id
         WHERE dt = DATE_SUB(CURRENT_DATE, 1)
           AND is_dp_transfer = '是'
           AND period_start_date <> ''
         GROUP BY CONCAT('id_', account_id)
     ) a
;


DROP TABLE IF EXISTS cost_id_info;
CREATE TEMPORARY TABLE cost_id_info AS
--账户粒度
SELECT NVL(date_month, '汇总')                                                                   AS date_month
     , NVL(d_date, '汇总')                                                                       AS d_date
     , CASE GROUPING__ID
           WHEN 15 THEN '1_月份'
           WHEN 11 THEN '2_月份x投放部门'
           WHEN 9 THEN '3_月份x投放部门x代理'
           WHEN 10 THEN '4_月份x投放部门x是否深转'
           WHEN 8 THEN '5_月份x投放部门x代理x是否深转'
           WHEN 23 THEN '6_日期'
           WHEN 19 THEN '7_日期x投放部门'
           WHEN 17 THEN '8_日期x投放部门x代理'
           WHEN 18 THEN '9_日期x投放部门x是否深转'
           WHEN 16 THEN '10_日期x投放部门x代理x是否深转'
    END                                                                                        AS grouptype
     , NVL(ad_department, '汇总')                                                                AS ad_department
     , NVL(operation_agent, '汇总')                                                              AS operation_agent
     , NVL(if_sz, '汇总')                                                                        AS if_sz
     , SUM(cost_real)                                                                          AS cost_real
     , SUM(IF(is_waste = 1, cost_real, 0))                                                     AS waste_cost
     , NVL(SUM(IF(is_waste = 1, cost_real, 0)) / SUM(cost_real) * 100, 0)                      AS waste_rate --空消耗占比
     , COUNT(DISTINCT cost_id)                                                                 AS cost_id_cnt
     , COUNT(DISTINCT IF(is_waste = 1, cost_id, NULL))                                         AS waste_cost_id_cnt
     , NVL(COUNT(DISTINCT IF(is_waste = 1, cost_id, NULL)) / COUNT(DISTINCT cost_id) * 100, 0) AS waste_cost_id_rate
FROM (
         SELECT t1.d_date
              , SUBSTR(t1.d_date, 1, 7)                                                                       AS date_month
              , t1.cost_id
              , t3.operation_agent
              , t1.cost_real
              , t1.ad_department
              , IF(t1.ad_department IN ('直播一部', '信息流四部'), IF(t1.d_date >= t2.start_date, '深转', '非深转'), 'all') AS if_sz
              , IF(t1.cost_real > 0 AND t1.user_num = 0, 1, 0)                                                AS is_waste --判断是否空耗

         FROM (
                  SELECT d_date
                       , cost_id
                       , IF(ad_department = 'ALL-汇总', '其他', ad_department) AS ad_department
                       , SUM(cost_real)                                    AS cost_real
                       , SUM(user_num)                                     AS user_num
                  from app.c_app_course_daily_dashboard_waste_costid_monitor
                  where dt = '${datebuf}'
                    and  ad_department <> ''
                    and d_date > '2024-05-01' --之前的数据不看

                  GROUP BY d_date
                         , cost_id
                         , IF(ad_department = 'ALL-汇总', '其他', ad_department)
              ) t1
                  LEFT JOIN sz_cost_info t2 ON t1.cost_id = t2.account_id
             AND t1.ad_department = t2.ad_department
                  LEFT JOIN cost_agent t3 ON t1.cost_id = t3.cost_id
     ) a

GROUP BY date_month
       , d_date
       , ad_department
       , operation_agent
       , if_sz
    GROUPING SETS (
       (date_month)                                          -- 01111  15
       , (date_month, ad_department)                         -- 01011  11
       , (date_month, ad_department, operation_agent)        -- 01001  9
       , (date_month, ad_department, if_sz)                  -- 01010  10
       , (date_month, ad_department, operation_agent, if_sz) -- 01000  8
       , (d_date)                                            -- 10111  23
       , (d_date, ad_department)                             -- 10011  19
       , (d_date, ad_department, operation_agent)            -- 10001  17
       , (d_date, ad_department, if_sz)                      -- 10010  18
       , (d_date, ad_department, operation_agent, if_sz)     -- 10000  16


    )
;



DROP TABLE IF EXISTS ad_id_info;
CREATE TEMPORARY TABLE ad_id_info AS
--账户粒度
SELECT NVL(date_month, '汇总')                                                                   AS date_month
     , NVL(d_date, '汇总')                                                                       AS d_date
     , CASE GROUPING__ID
           WHEN 15 THEN '1_月份'
           WHEN 11 THEN '2_月份x投放部门'
           WHEN 9 THEN '3_月份x投放部门x代理'
           WHEN 10 THEN '4_月份x投放部门x是否深转'
           WHEN 8 THEN '5_月份x投放部门x代理x是否深转'
           WHEN 23 THEN '6_日期'
           WHEN 19 THEN '7_日期x投放部门'
           WHEN 17 THEN '8_日期x投放部门x代理'
           WHEN 18 THEN '9_日期x投放部门x是否深转'
           WHEN 16 THEN '10_日期x投放部门x代理x是否深转'
    END                                                                                        AS grouptype
     , NVL(ad_department, '汇总')                                                                AS ad_department
     , NVL(operation_agent, '汇总')                                                              AS operation_agent
     , NVL(if_sz, '汇总')                                                                        AS if_sz
     , SUM(cost_real)                                                                          AS cost_real
     , SUM(IF(is_waste = 1, cost_real, 0))                                                     AS waste_cost
     , NVL(SUM(IF(is_waste = 1, cost_real, 0)) / SUM(cost_real) * 100, 0)                      AS waste_rate --空消耗占比
     , COUNT(DISTINCT ad_id)                                                                 AS ad_id_cnt
     , COUNT(DISTINCT IF(is_waste = 1, ad_id, NULL))                                         AS waste_ad_id_cnt
     , NVL(COUNT(DISTINCT IF(is_waste = 1, ad_id, NULL)) / COUNT(DISTINCT ad_id) * 100, 0) AS waste_ad_id_rate
FROM (
         SELECT t1.d_date
              , SUBSTR(t1.d_date, 1, 7)                                                                       AS date_month
              , t1.cost_id
              , t1.ad_id
              , t3.operation_agent
              , t1.cost_real
              , t1.ad_department
              , IF(t1.ad_department IN ('直播一部', '信息流四部'), IF(t1.d_date >= t2.start_date, '深转', '非深转'), 'all') AS if_sz
              , IF(t1.cost_real > 0 AND t1.user_num = 0, 1, 0)                                                AS is_waste --判断是否空耗

         FROM (
                  SELECT d_date
                       , cost_id
                       , ad_id
                       , IF(ad_department = 'ALL-汇总', '其他', ad_department) AS ad_department
                       , SUM(cost_real)                                    AS cost_real
                       , SUM(user_num)                                     AS user_num
                  FROM app.c_app_course_daily_dashboard_waste_adid_monitor
                  WHERE dt = '${datebuf}'
                    and ad_department <> ''
                    and d_date > '2024-05-01' --之前的数据不看
                  GROUP BY d_date
                         , cost_id
                         , ad_id
                         , IF(ad_department = 'ALL-汇总', '其他', ad_department)
              ) t1
                  LEFT JOIN sz_cost_info t2 ON t1.cost_id = t2.account_id
             AND t1.ad_department = t2.ad_department
                  LEFT JOIN cost_agent t3 ON t1.cost_id = t3.cost_id
     ) a

GROUP BY date_month
       , d_date
       , ad_department
       , operation_agent
       , if_sz
    GROUPING SETS (
       (date_month)                                          -- 01111  15
       , (date_month, ad_department)                         -- 01011  11
       , (date_month, ad_department, operation_agent)        -- 01001  9
       , (date_month, ad_department, if_sz)                  -- 01010  10
       , (date_month, ad_department, operation_agent, if_sz) -- 01000  8
       , (d_date)                                            -- 10111  23
       , (d_date, ad_department)                             -- 10011  19
       , (d_date, ad_department, operation_agent)            -- 10001  17
       , (d_date, ad_department, if_sz)                      -- 10010  18
       , (d_date, ad_department, operation_agent, if_sz)     -- 10000  16


    )
;



INSERT OVERWRITE TABLE app.c_app_course_xiaotangsiyu_waste_monitor_dashboard PARTITION (dt ='${datebuf}')
SELECT
      '${datebuf}' as d_date
     , a.date_month
     , a.d_date as date_id
     , a.grouptype
     , a.ad_department
     , a.operation_agent as agent
     , a.if_sz
     , a.cost_real  AS costid_cost_real
     , a.waste_cost AS costid_waste_cost
     , a.waste_rate AS costid_waste_reate
     , a.cost_id_cnt
     , a.waste_cost_id_cnt
     , a.waste_cost_id_rate
     , b.cost_real  AS adid_cost_real
     , b.waste_cost AS adid_waste_cost
     , b.waste_rate AS adid_waste_rate
     , b.ad_id_cnt
     , b.waste_ad_id_cnt
     , b.waste_ad_id_rate
FROM cost_id_info a
         LEFT JOIN ad_id_info b
                   ON a.date_month = b.date_month
                       AND a.d_date = b.d_date
                       AND a.grouptype = b.grouptype
                       AND a.if_sz = b.if_sz
                       AND a.ad_department = b.ad_department
                       and a.operation_agent = b.operation_agent
