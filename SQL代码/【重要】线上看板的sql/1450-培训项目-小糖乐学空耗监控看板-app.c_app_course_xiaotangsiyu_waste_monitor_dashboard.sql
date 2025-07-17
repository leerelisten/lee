
CREATE TABLE IF NOT EXISTS app.c_app_course_xiaotangsiyu_waste_monitor_dashboard
(
    d_date             string COMMENT '分区日期',
    date_month         STRING COMMENT '月份',
    date_id            string COMMENT '日期',
    grouptype          STRING COMMENT '分组类型',
    cat                string COMMENT '分类',
    ad_department      STRING COMMENT '投放部门',
    platform_name      STRING COMMENT '渠道',
    pos                STRING COMMENT '版位',
    agent              STRING COMMENT '代理',
    if_sz              STRING COMMENT '是否深转',
    cost_id            STRING COMMENT '账户',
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
    waste_ad_id_rate   DECIMAL(19, 2) COMMENT '空耗计划数占比(%)',
    permission         STRING COMMENT '权限用户'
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
     , d_cat
     , d_platform
     , d_pos
     , start_date
     , end_date
FROM dim.dim_place_costname_zip
WHERE cost_id <> ''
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



--单独计算11_日期x品类x投放部门x代理x是否深转x账号维度
DROP TABLE IF EXISTS cost_id_only;
CREATE TEMPORARY TABLE cost_id_only AS
SELECT  NVL(cat, '汇总') as cat
     , '汇总'                                                               AS date_month
     , d_date
     , '11_日期x品类x投放部门x渠道x版位x代理x是否深转x账号'                       AS grouptype
     , NVL(ad_department, '汇总')                                          AS ad_department
     , NVL(platform_name, '汇总')                                          AS platform_name
     , NVL(pos, '汇总')                                                    AS pos
     , NVL(operation_agent, '汇总')                                        AS operation_agent
     , NVL(if_sz, '汇总')                                                  AS if_sz
     , cost_id                                                            AS cost_id
     , SUM(cost_real)                                                     AS cost_real
     , SUM(IF(is_waste = 1, cost_real, 0))                                AS waste_cost
     , NVL(SUM(IF(is_waste = 1, cost_real, 0)) / SUM(cost_real) * 100, 0) AS waste_rate --空消耗占比
     , SUM(1)                                                             AS cost_id_cnt
     , SUM(IF(is_waste = 1, 1, 0))                                        AS waste_cost_id_cnt
     , NVL(SUM(IF(is_waste = 1, 1, 0)) / SUM(1) * 100, 0)                 AS waste_cost_id_rate
FROM (
         SELECT t1.d_date
              , IF(t3.cost_id IS NOT NULL, t3.d_cat,
                   IF(t1.cost_id IN ('id_直播二组-视频号直播八段锦', 'id_直播二组-千川直播八段锦', 'id_直播一组-千川直播（虚拟）八段锦'), '道门八段锦',
                      '太极'))                                                                                  AS cat
              , SUBSTR(t1.d_date, 1, 7)                                                                       AS date_month
              , t1.cost_id
              , t3.operation_agent
              , t3.d_platform as platform_name
              , t3.d_pos      as pos
              , t1.cost_real
              , t1.ad_department
              , IF(split(t1.ad_department,'-')[0] IN ('直播一部', '信息流四部'), IF(t1.d_date >= t2.start_date, '深转', '非深转'), 'all') AS if_sz
              , IF(t1.cost_real > 0 AND t1.user_num = 0, 1, 0)                                                AS is_waste --判断是否空耗

         FROM (
                  SELECT d_date
                       , cost_id
                       , IF(ad_department = 'ALL-汇总', '其他', ad_department) AS ad_department
                       , SUM(cost_real)                                    AS cost_real
                       , SUM(user_num)                                     AS user_num
                  FROM app.c_app_course_daily_dashboard_waste_costid_monitor
                  WHERE dt = '${datebuf}'
                    AND ad_department <> ''

                  GROUP BY d_date
                         , cost_id
                         , IF(ad_department = 'ALL-汇总', '其他', ad_department)
              ) t1
                  LEFT JOIN sz_cost_info t2 ON t1.cost_id = t2.account_id
             AND split(t1.ad_department,'-')[0] = t2.ad_department
                  LEFT JOIN cost_agent t3 ON t1.cost_id = t3.cost_id and t1.d_date between t3.start_date and t3.end_date
     ) a

GROUP BY NVL(cat, '汇总')
       , d_date
       , NVL(ad_department, '汇总')
       ,NVL(platform_name, '汇总')
       ,NVL(pos, '汇总')
       , NVL(operation_agent, '汇总')
       , NVL(if_sz, '汇总')
       , cost_id
;


DROP TABLE IF EXISTS cost_id_info;
CREATE TEMPORARY TABLE cost_id_info AS
--账户粒度
SELECT NVL(cat, '汇总')                                                                          AS cat
     , NVL(date_month, '汇总')                                                                   AS date_month
     , NVL(d_date, '汇总')                                                                       AS d_date
     , CASE GROUPING__ID
           WHEN 63 THEN '1_月份x品类'
           WHEN 35 THEN '2_月份x品类x投放部门x渠道x版位'
           WHEN 33 THEN  '3_月份x品类x投放部门x渠道x版位x代理'
           WHEN 34 THEN '4_月份x品类x投放部门x渠道x版位x是否深转'
           WHEN 32 THEN  '5_月份x品类x投放部门x渠道x版位x代理x是否深转'
           WHEN 95 THEN '6_日期x品类'
           WHEN 67 THEN '7_日期x品类x投放部门x渠道x版位'
           WHEN 65 THEN '8_日期x品类x投放部门x渠道x版位x代理'
           WHEN 66 THEN '9_日期x品类x投放部门x渠道x版位x是否深转'
           WHEN 64 THEN '10_日期x品类x投放部门x渠道x版位x代理x是否深转'
    END                                                                                        AS grouptype
     , NVL(ad_department, '汇总')                                                               AS ad_department
     , NVL(platform_name, '汇总')                                                             AS platform_name
     , NVL(pos, '汇总')                                                                       AS pos
     , NVL(operation_agent, '汇总')                                                             AS operation_agent
     , NVL(if_sz, '汇总')                                                                       AS if_sz
     , SUM(cost_real)                                                                          AS cost_real
     , SUM(IF(is_waste = 1, cost_real, 0))                                                     AS waste_cost
     , NVL(SUM(IF(is_waste = 1, cost_real, 0)) / SUM(cost_real) * 100, 0)                      AS waste_rate --空消耗占比
     , COUNT(DISTINCT cost_id)                                                                 AS cost_id_cnt
     , COUNT(DISTINCT IF(is_waste = 1, cost_id, NULL))                                         AS waste_cost_id_cnt
     , NVL(COUNT(DISTINCT IF(is_waste = 1, cost_id, NULL)) / COUNT(DISTINCT cost_id) * 100, 0) AS waste_cost_id_rate
FROM (
         SELECT t1.d_date
              , IF(t3.cost_id IS NOT NULL, t3.d_cat,
                   IF(t1.cost_id IN ('id_直播二组-视频号直播八段锦', 'id_直播二组-千川直播八段锦', 'id_直播一组-千川直播（虚拟）八段锦'), '道门八段锦',
                      '太极'))                                                                                  AS cat
              , SUBSTR(t1.d_date, 1, 7)                                                                       AS date_month
              , t1.cost_id
              , t3.operation_agent
              , t3.d_platform as platform_name
              , t3.d_pos      as pos
              , t1.cost_real
              , t1.ad_department
              , IF(split(t1.ad_department,'-')[0] IN ('直播一部', '信息流四部'), IF(t1.d_date >= t2.start_date, '深转', '非深转'), 'all') AS if_sz
              , IF(t1.cost_real > 0 AND t1.user_num = 0, 1, 0)                                                AS is_waste --判断是否空耗

         FROM (
                  SELECT d_date
                       , cost_id
                       , IF(ad_department = 'ALL-汇总', '其他', ad_department) AS ad_department
                       , SUM(cost_real)                                    AS cost_real
                       , SUM(user_num)                                     AS user_num
                  FROM app.c_app_course_daily_dashboard_waste_costid_monitor
                  WHERE dt = '${datebuf}'
                    AND ad_department <> ''

                  GROUP BY d_date
                         , cost_id
                         , IF(ad_department = 'ALL-汇总', '其他', ad_department)
              ) t1
                  LEFT JOIN sz_cost_info t2 ON t1.cost_id = t2.account_id
             AND split(t1.ad_department,'-')[0] = t2.ad_department
                  LEFT JOIN cost_agent t3 ON t1.cost_id = t3.cost_id and t1.d_date between t3.start_date and t3.end_date
     ) a

GROUP BY cat
       , date_month
       , d_date
       , ad_department
       , platform_name
       , pos
       , operation_agent
       , if_sz
    GROUPING SETS (
       (cat, date_month)                                                          -- 00111111 63
       , (cat, date_month, ad_department,platform_name,pos)                         -- 00100011 35
       , (cat, date_month, ad_department,platform_name,pos, operation_agent)        -- 00100001 33
       , (cat, date_month, ad_department,platform_name,pos, if_sz)                  -- 00100010 34
       , (cat, date_month, ad_department, platform_name,pos,operation_agent, if_sz) -- 00100000 32
       , (cat, d_date)                                                              -- 01011111 95
       , (cat, d_date, ad_department,platform_name,pos)                             -- 01000011 67
       , (cat, d_date, ad_department,platform_name,pos, operation_agent)            -- 01000001 65
       , (cat, d_date, ad_department,platform_name,pos, if_sz)                      -- 01000010 66
       , (cat, d_date, ad_department,platform_name,pos, operation_agent, if_sz)     -- 01000000 64

    )
;



--汇总账户粒度数据
drop TABLE IF EXISTS cost_id_all ;
CREATE TEMPORARY TABLE cost_id_all as
SELECT
    cat
     ,date_month
     ,d_date
     ,grouptype
     ,ad_department
     ,platform_name
     ,pos
     ,operation_agent
     ,if_sz
     ,'汇总'  as cost_id
     ,cost_real
     ,waste_cost
     ,waste_rate --空消耗占比
     ,cost_id_cnt
     ,waste_cost_id_cnt
     ,waste_cost_id_rate
from cost_id_info
union all
SELECT
    cat
     ,date_month
     ,d_date
     ,grouptype
     ,ad_department
     ,platform_name
     ,pos
     ,operation_agent
     ,if_sz
     ,cost_id
     ,cost_real
     ,waste_cost
     ,waste_rate --空消耗占比
     ,cost_id_cnt
     ,waste_cost_id_cnt
     ,waste_cost_id_rate
from cost_id_only

;


DROP TABLE IF EXISTS ad_id_info;
CREATE TEMPORARY TABLE ad_id_info AS
--账户粒度
SELECT
    NVL(cat, '汇总')                                                                          AS cat
     ,NVL(date_month, '汇总')                                                                   AS date_month
     , NVL(d_date, '汇总')                                                                       AS d_date
     , CASE GROUPING__ID
           WHEN 127 THEN '1_月份x品类'
           WHEN 71 THEN '2_月份x品类x投放部门x渠道x版位'
           WHEN 67 THEN '3_月份x品类x投放部门x渠道x版位x代理'
           WHEN 69 THEN '4_月份x品类x投放部门x渠道x版位x是否深转'
           WHEN 65 THEN '5_月份x品类x投放部门x渠道x版位x代理x是否深转'
           WHEN 191 THEN '6_日期x品类'
           WHEN 135 THEN '7_日期x品类x投放部门x渠道x版位'
           WHEN 131 THEN '8_日期x品类x投放部门x渠道x版位x代理'
           WHEN 133 THEN '9_日期x品类x投放部门x渠道x版位x是否深转'
           WHEN 129 THEN '10_日期x品类x投放部门x渠道x版位x代理x是否深转'
           WHEN 128 THEN '11_日期x品类x投放部门x渠道x版位x代理x是否深转x账号'

    END                                                                                         AS grouptype
     , NVL(ad_department, '汇总')                                                                AS ad_department
     , NVL(platform_name, '汇总')                                                                AS platform_name
     , NVL(pos, '汇总')                                                                          AS pos
     , NVL(operation_agent, '汇总')                                                              AS operation_agent
     , NVL(if_sz, '汇总')                                                                        AS if_sz
     , NVL(cost_id, '汇总')                                                                        AS cost_id
     , SUM(cost_real)                                                                           AS cost_real
     , SUM(IF(is_waste = 1, cost_real, 0))                                                      AS waste_cost
     , NVL(SUM(IF(is_waste = 1, cost_real, 0)) / SUM(cost_real) * 100, 0)                      AS waste_rate --空消耗占比
     , COUNT(DISTINCT ad_id)                                                                 AS ad_id_cnt
     , COUNT(DISTINCT IF(is_waste = 1, ad_id, NULL))                                         AS waste_ad_id_cnt
     , NVL(COUNT(DISTINCT IF(is_waste = 1, ad_id, NULL)) / COUNT(DISTINCT ad_id) * 100, 0) AS waste_ad_id_rate
FROM (
         SELECT t1.d_date
              , if(t3.cost_id is not null,t3.d_cat,if(t1.cost_id IN ( 'id_直播二组-视频号直播八段锦', 'id_直播二组-千川直播八段锦','id_直播一组-千川直播（虚拟）八段锦'),'道门八段锦','太极')) as cat
              , SUBSTR(t1.d_date, 1, 7)                                                                       AS date_month
              , t1.cost_id
              , t1.ad_id
              , t3.operation_agent
              , t3.d_platform as platform_name
              , t3.d_pos      as pos
              , t1.cost_real
              , t1.ad_department
              , IF(split(t1.ad_department,'-')[0] IN ('直播一部', '信息流四部'), IF(t1.d_date >= t2.start_date, '深转', '非深转'), 'all') AS if_sz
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
                    AND ad_department <> ''

                  GROUP BY d_date
                         , cost_id
                         , ad_id
                         , IF(ad_department = 'ALL-汇总', '其他', ad_department)
              ) t1
                  LEFT JOIN sz_cost_info t2 ON t1.cost_id = t2.account_id
             AND split(t1.ad_department,'-')[0] = t2.ad_department
                  LEFT JOIN cost_agent t3 ON t1.cost_id = t3.cost_id and t1.d_date between t3.start_date and t3.end_date
     ) a

GROUP BY cat
       , date_month
       , d_date
       , ad_department
       , platform_name
       , pos
       , operation_agent
       , if_sz
       , cost_id
    GROUPING SETS (
       (cat, date_month)                                                                  --001111111 127
       , (cat, date_month, ad_department,platform_name,pos)                                 --001000111 71
       , (cat, date_month, ad_department,platform_name,pos, operation_agent)                --001000011 67
       , (cat, date_month, ad_department,platform_name,pos, if_sz)                          --001000101 69
       , (cat, date_month, ad_department, platform_name,pos,operation_agent, if_sz)         --001000001 65
       , (cat, d_date)                                                                      --010111111 191
       , (cat, d_date, ad_department,platform_name,pos)                                     --010000111 135
       , (cat, d_date, ad_department,platform_name,pos, operation_agent)                    --010000011 131
       , (cat, d_date, ad_department,platform_name,pos, if_sz)                              --010000101 133
       , (cat, d_date, ad_department,platform_name,pos, operation_agent, if_sz)             --010000001 129
       , (cat, d_date, ad_department,platform_name,pos, operation_agent, if_sz,cost_id)     --010000000 128
    )
;






drop TABLE IF EXISTS result_v1;
CREATE TEMPORARY TABLE result_v1 as
SELECT
    '${datebuf}' as d_date
     , a.date_month
     , a.d_date as date_id
     , a.grouptype
     , a.cat
     , a.ad_department
     , a.platform_name
     , a.pos
     , a.operation_agent as agent
     , a.if_sz
     , a.cost_id
     , a.cost_real  AS costid_cost_real
     , a.waste_cost AS costid_waste_cost
     , a.waste_rate AS costid_waste_rate
     , a.cost_id_cnt
     , a.waste_cost_id_cnt
     , a.waste_cost_id_rate
     , b.cost_real  AS adid_cost_real
     , b.waste_cost AS adid_waste_cost
     , b.waste_rate AS adid_waste_rate
     , b.ad_id_cnt
     , b.waste_ad_id_cnt
     , b.waste_ad_id_rate
FROM cost_id_all a
         LEFT JOIN ad_id_info b
                   ON a.date_month = b.date_month
                       AND a.d_date = b.d_date
                       AND a.grouptype = b.grouptype
                       AND a.if_sz = b.if_sz
                       AND a.ad_department = b.ad_department
                       and a.operation_agent = b.operation_agent
                       and a.cat = b.cat
                       and a.cost_id = b.cost_id
                       and a.platform_name = b.platform_name
                       and a.pos = b.pos

;


INSERT OVERWRITE TABLE app.c_app_course_xiaotangsiyu_waste_monitor_dashboard PARTITION (dt ='${datebuf}')
SELECT
     a.d_date
    ,a.date_month
    ,a.date_id
    ,a.grouptype
    ,a.cat
    ,a.ad_department
    ,a.platform_name
    ,a.pos
    ,a.agent
    ,a.if_sz
    ,a.cost_id
    ,a.costid_cost_real
    ,a.costid_waste_cost
    ,a.costid_waste_rate
    ,a.cost_id_cnt
    ,a.waste_cost_id_cnt
    ,a.waste_cost_id_rate
    ,a.adid_cost_real
    ,a.adid_waste_cost
    ,a.adid_waste_rate
    ,a.ad_id_cnt
    ,a.waste_ad_id_cnt
    ,a.waste_ad_id_rate
    , CONCAT_WS(',', COLLECT_SET(pm.emails)) AS permission
from result_v1 a
         LEFT JOIN
     (SELECT is_abroad
           , cat
           , platform_name
           , pos
           , ad_department
           , sale_department
           , sop_type
           , emails
      FROM dws.dws_report_permission_day
      WHERE dt = '${datebuf}'
        AND report_id = '1450') pm
     ON  (pm.cat = '全部' OR a.cat = pm.cat)
         AND (pm.ad_department = '全部' OR a.ad_department = pm.ad_department)
GROUP BY
    a.d_date
       ,a.date_month
       ,a.date_id
       ,a.grouptype
       ,a.cat
       ,a.ad_department
       ,a.platform_name
       ,a.pos
       ,a.agent
       ,a.if_sz
       ,a.cost_id
       ,a.costid_cost_real
       ,a.costid_waste_cost
       ,a.costid_waste_rate
       ,a.cost_id_cnt
       ,a.waste_cost_id_cnt
       ,a.waste_cost_id_rate
       ,a.adid_cost_real
       ,a.adid_waste_cost
       ,a.adid_waste_rate
       ,a.ad_id_cnt
       ,a.waste_ad_id_cnt
       ,a.waste_ad_id_rate