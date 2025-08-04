-- 培训项目-太极APP投放计划空耗监控看板
SET mapred.job.name="1458-培训项目-太极APP投放计划空耗监控看板#${datebuf}";
CREATE TABLE IF NOT EXISTS app.c_app_course_taiji_app_waste_monitor_adid_dashboard
(
    d_date                   string         COMMENT '分区日期',
    date_month               STRING         COMMENT '月份',
    date_id                  string         COMMENT '日期',
    grouptype                STRING         COMMENT '分组类型',
    cat                      string         COMMENT '分类',
    ad_department            STRING         COMMENT '投放部门',
    platform_name            STRING         COMMENT '渠道',
    pos                      STRING         COMMENT '版位',
    agent                    STRING         COMMENT '代理',
    cost_id                  STRING         COMMENT '账户',
    ad_id                    STRING         COMMENT '计划',
    adid_cost_real           FLOAT          COMMENT '正常计划消耗(元)',
    adid_cost_real_weighted  FLOAT          COMMENT '加权_正常计划消耗(元)',
    adid_waste_cost          FLOAT          COMMENT '空耗计划消耗(元)',
    adid_waste_cost_weighted FLOAT          COMMENT '加权_空耗计划消耗(元)',
    adid_waste_rate          DECIMAL(19, 2) COMMENT '计划空耗金额占比(%)', -- 加权的空耗/加权实际消耗
    ad_id_cnt                INT            COMMENT '所有计划数(个)',
    waste_ad_id_cnt          INT            COMMENT '空耗计划数(个)',
    waste_ad_id_rate         DECIMAL(19, 2) COMMENT '空耗计划数占比(%)',
    permission               STRING         COMMENT '权限用户'
) COMMENT '培训项目-太极APP投放计划空耗监控看板'
    PARTITIONED BY (dt STRING COMMENT '分区')
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_taiji_app_waste_monitor_adid_dashboard';



--代理信息 使用一个最新的账户信息来关联
DROP TABLE IF EXISTS cost_agent;
CREATE TEMPORARY TABLE cost_agent AS
SELECT cost_id
     , operation_agent
     , ad_method
     , full_version_name
     , d_cat
     , d_platform
     , d_pos
     , rn
FROM (SELECT CONCAT('id_', cost_id)                                     AS cost_id -- 账户id
           , operation_agent                                                       -- 开户代理
           , ad_method                                                             -- 自投/代投
           , full_version_name                                                     -- 完整名称
           , d_cat
           , d_platform
           , d_pos
           , ROW_NUMBER() OVER (PARTITION BY cost_id ORDER BY id DESC ) AS rn
      FROM ods.ods_dim_place_costname_dt
      WHERE cost_id <> ''
      AND dt ='${datebuf}') T
WHERE rn = 1
;


-- 太极APP账户 到日、账户、计划的消耗、例子数、用于后面出空耗的地标
DROP TABLE IF EXISTS temp.taiji_app_day_ad_cost;
CREATE TABLE IF NOT EXISTS temp.taiji_app_day_ad_cost AS
SELECT    d_date
        , cost_id
        , ad_id
        , cost_ad_department AS ad_department
        , SUM(cost)                                           AS cost
        , SUM(cost_real)                                      AS cost_real
        , SUM(cost_real_weighted)                             AS cost_real_weighted
        , SUM(user_num)                                       AS user_num
        , IF(SUM(cost_real) > 0 AND SUM(user_num)  = 0, 1, 0) AS is_wasted -- 判断是否为空耗计划                                              AS is_waste
 FROM app.c_app_course_taiji_app_daily_ad
 WHERE dt = '${datebuf}'
    AND cost > 0
    AND cost_id not in ( 'id_非标-太极APP（抖音）','id_非标-太极APP（快手）')
 GROUP BY d_date
        , cost_id
        , ad_id
        , cost_ad_department
;

DROP TABLE IF EXISTS cost_api;
CREATE TEMPORARY TABLE cost_api AS
select
      a.d_date
    , substr(a.d_date,1,7) AS d_month
    , a.cost_id
    , a.ad_id
    , b.d_cat
    , b.operation_agent
    , a.ad_department
    , a.cost
    , a.cost_real
    , a.cost_real_weighted
    , a.is_wasted
    , a.user_num
    , b.d_platform
    , b.d_pos
FROM temp.taiji_app_day_ad_cost a
LEFT JOIN cost_agent b
ON a.cost_id = b.cost_id
;


DROP TABLE IF EXISTS result_base;
CREATE TEMPORARY TABLE result_base AS
SELECT CASE GROUPING__ID
           WHEN 127 THEN '1_品类X月份'
           WHEN 95 THEN  '2_品类X月份X投放部门'
           WHEN 71 THEN  '3_品类X月份X投放部门X渠道X版位'
           WHEN 67 THEN  '4_品类X月份X投放部门X渠道X版位X代理'
           WHEN 65 THEN  '5_品类X月份X投放部门X渠道X版位X代理X账户'
           WHEN 64 THEN  '6_品类X月份X投放部门X渠道X版位X代理X账户X计划'
           WHEN 63 THEN  '7_品类X日期'
           WHEN 31 THEN  '8_品类X日期X投放部门'
           WHEN 7 THEN   '9_品类X日期X投放部门X渠道X版位'
           WHEN 3 THEN   '10_品类X日期X投放部门X渠道X版位X代理'
           WHEN 1 THEN   '11_品类X日期X投放部门X渠道X版位X代理X账户'
           WHEN 0 THEN   '12_品类X日期X投放部门X渠道X版位X代理X账户X计划'
           ELSE '其他'
    END                                                                                                          AS grouptype
     , d_cat                                                                                                     AS cat
     , d_month                                                                                                   AS date_month
     , '${datebuf}'                                                                                              AS d_date
     , NVL(d_date,          '汇总')                                                                               AS date_id
     , NVL(ad_department   ,'汇总')                                                                               AS ad_department
     , NVL(d_platform      ,'汇总')                                                                               AS platform_name
     , NVL(d_pos           ,'汇总')                                                                               AS pos
     , NVL(operation_agent ,'汇总')                                                                               AS agent
     , NVL(cost_id         ,'汇总')                                                                               AS cost_id
     , NVL(ad_id           ,'汇总')                                                                               AS ad_id
     , NVL(SUM(cost_real),0)                                                                                     AS adid_cost_real            -- 计划的实际消耗
     , NVL(SUM(cost_real_weighted),0)                                                                            AS cost_real_weighted        -- 加权的计划的实际消耗
     , SUM(IF(cost > 0 AND user_num = 0, cost_real, 0))                                                          AS cost_real_waste           -- 空耗的实际消耗
     , SUM(IF(cost > 0 AND user_num = 0, cost_real_weighted, 0))                                                 AS cost_real_waste_weighted  -- 加权的空耗实际消耗
     , NVL(SUM(IF(cost > 0 AND user_num = 0, cost_real_weighted, 0))/ SUM(cost_real_weighted) * 100,0)           AS cost_wasted_rate          -- 加权的空耗/加权的实际消耗
     , NVL(SUM(user_num), 0)                                                                                     AS user_num
     , NVL(COUNT(*),0)                                                                                           AS total_plan_num
     , NVL(SUM(IF(cost > 0 AND user_num = 0, 1, 0)),0)                                                           AS waste_plan_num
     , NVL(SUM(IF(cost > 0 AND user_num = 0, 1, 0))/ COUNT(*),0)  * 100                                          AS waste_plan_rate
FROM cost_api
GROUP BY d_cat, d_month, d_date, ad_department, d_platform, d_pos, operation_agent, cost_id, ad_id
    GROUPING SETS (
          (d_cat, d_month)                                                                              -- 001111111   127
        , (d_cat, d_month, ad_department)                                                               -- 001011111   95
        , (d_cat, d_month, ad_department, d_platform, d_pos)                                            -- 001000111   71
        , (d_cat, d_month, ad_department, d_platform, d_pos, operation_agent)                           -- 001000011   67
        , (d_cat, d_month, ad_department, d_platform, d_pos, operation_agent, cost_id)                  -- 001000001   65
        , (d_cat, d_month, ad_department, d_platform, d_pos, operation_agent, cost_id, ad_id)           -- 001000000   64
        , (d_cat , d_month, d_date)                                                                     -- 000111111   63
        , (d_cat, d_month, d_date, ad_department )                                                      -- 000011111   31
        , (d_cat, d_month, d_date, ad_department, d_platform, d_pos)                                    -- 000000111   7
        , (d_cat, d_month, d_date, ad_department, d_platform, d_pos, operation_agent)                   -- 000000011   3
        , (d_cat, d_month, d_date, ad_department, d_platform, d_pos, operation_agent, cost_id)          -- 000000001   1
        , (d_cat, d_month, d_date, ad_department, d_platform, d_pos, operation_agent, cost_id, ad_id)   -- 000000000   0
    );


INSERT OVERWRITE TABLE app.c_app_course_taiji_app_waste_monitor_adid_dashboard PARTITION (dt = '${datebuf}')
SELECT a.d_date
     , a.date_month
     , a.date_id
     , a.grouptype
     , a.cat
     , a.ad_department
     , a.platform_name
     , a.pos
     , a.agent
     , a.cost_id
     , a.ad_id
     , a.adid_cost_real
     , a.cost_real_weighted                   AS adid_cost_real_weighted
     , a.cost_real_waste                      AS adid_waste_cost
     , a.cost_real_waste_weighted             AS adid_waste_cost_weighted
     , a.cost_wasted_rate                     AS adid_waste_rate
     , a.total_plan_num                       AS ad_id_cnt
     , a.waste_plan_num                       AS waste_ad_id_cnt
     , a.waste_plan_rate                      AS waste_ad_id_rate
     , CONCAT_WS(',', COLLECT_SET(pm.emails)) AS permission
FROM result_base a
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
            AND report_id = '1458') pm
         ON (pm.cat = '全部' OR a.cat = pm.cat)
             AND (pm.ad_department = '全部' OR a.ad_department = pm.ad_department)
             AND (pm.platform_name = '全部' OR a.platform_name = pm.platform_name)
             AND (pm.pos = '全部' OR a.pos = pm.pos)
GROUP BY a.d_date
       , a.date_month
       , a.date_id
       , a.grouptype
       , a.cat
       , a.ad_department
       , a.platform_name
       , a.pos
       , a.agent
       , a.cost_id
       , a.ad_id
       , a.adid_cost_real
       , a.cost_real_weighted
       , a.cost_real_waste
       , a.cost_real_waste_weighted
       , a.cost_wasted_rate
       , a.total_plan_num
       , a.waste_plan_num
       , a.waste_plan_rate
