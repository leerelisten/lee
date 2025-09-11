CREATE TABLE IF NOT EXISTS dws.dws_sucai_daily_cac_dt
(
    `d_date`        string COMMENT '统计日期',
    `ad_department` string COMMENT '投放部门',
    `cost_id`       string COMMENT '账户ID',
    `ad_id`         string COMMENT '计划ID',
    `sucai_id`      string COMMENT '素材ID',
    `cost`          double COMMENT '消耗',
    `cost_real`     double COMMENT '实际消耗',
    `submit_num`    bigint COMMENT '提交表单例子数',
    `payment_num`   bigint COMMENT '训练营付款例子数',
    `user_num`      bigint COMMENT '例子数',
    `cac`           double COMMENT '计划平均CAC'
)
    COMMENT '素材纬度日空耗数据'
    PARTITIONED BY (dt string COMMENT '日期分区')
    STORED AS ORC;
show CREATE TABLE dws.dws_sucai_daily_cac_dt;
--  api抓取的消耗数据
DROP TABLE IF EXISTS tmp_cost;
CREATE TEMPORARY TABLE tmp_cost AS
SELECT d_date
     , cat
     , platform
     , price
     , mobile
     , link_type_v2
     , pos
     , advertiser_name
     , agent
     , cost_id
     , IF(ad_department = '信息流三部' OR cost_id RLIKE '千川直播', cost_id, ad_id) AS ad_id
     , sucai_id
     , cost
     , cost_real
     , ad_department
FROM da.da_course_daily_cost_by_sucaiid
WHERE dt = '2025-09-04'
  -- 排除 太极APP 、舞蹈APP等
  AND platform NOT RLIKE 'APP'
  AND d_date <= '2025-09-04'
  AND (pos <> '千川直播（虚拟）' OR d_date >= '2025-07-14')
  AND (ad_department <> '信息流三部' OR cost_id NOT RLIKE '^[0-9]+$')
  AND (pos <> '千川直播' OR d_date >= '2025-07-14')
  AND (pos <> 'TikTok（北美）' OR d_date >= '2025-06-12')
  AND (pos <> '海外投放组-TikTok（北美）' OR d_date > '2025-09-04')
  AND (cost_id <> '直播一组-千川直播（虚拟）' OR d_date > '2025-09-04')
  AND (cost_id <> '直播二组-千川直播' '' OR d_date > '2025-09-04')
;


DROP TABLE IF EXISTS tmp_cost_agg;
CREATE TEMPORARY TABLE tmp_cost_agg AS
SELECT d_date
     , ad_department
     , cost_id
     , ad_id
     , sucai_id
     , SUM(cost)      AS cost
     , SUM(cost_real) AS cost_real
FROM tmp_cost
GROUP BY d_date, ad_department, cost_id, ad_id, sucai_id
;


DROP TABLE IF EXISTS mid;
CREATE TEMPORARY TABLE mid AS
    --  按日+adid维度聚合用户
SELECT d_date
     , CASE
           WHEN cost_id2 IN ('直播二组-千川直播', '直播二组-视频号直播八段锦', '直播二组-视频号直播',
                             '直播二组-视频号直播测试', '直播二组-千川直播八段锦') THEN '直播二部'
           WHEN cost_id2 IN ('直播一组-千川直播（虚拟）', '直播一组-千川直播（虚拟）八段锦', '直播一组-视频号直播八段锦')
               THEN '直播一部'
           WHEN cost_id2 IN ('海外投放组-TikTok（北美）') THEN '海外投放部'
           WHEN cost_id2 IN ('信息流一部-新浪粉丝通') THEN '信息流一部'
           ELSE ad_department END                                                          AS ad_department
     , cost_id2                                                                            AS cost_id
     , IF((ad_department IN ('信息流三部') OR cost_id2 RLIKE '千川直播') OR
          (ad_department = '直播二部' AND cost_id2 NOT RLIKE '^[0-9]+$'), cost_id2, ad_id) AS ad_id
     , sucai_id
     , COUNT(member_id)                                                                    AS submit_num
     , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL))  AS payment_num
     , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                NULL))                                                                     AS user_num --  例子数
     , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                wx_rel_status IN (2, 3, 4), member_id,
                NULL))                                                                     AS wx_num   --  加微uv
     , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
              0))                                                                          AS cost
     , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
              0))                                                                          AS cost_real
FROM dws.dws_sale_camping_user_day
WHERE dt = '2025-09-04'
  -- 排除 太极APP 、舞蹈APP等
  AND platform NOT RLIKE 'APP'
  AND (platform_name != '小糖私域' OR pos != '私域群活码') --  20241113 剔除私域群活码
GROUP BY d_date
       , CASE
             WHEN cost_id2 IN ('直播二组-千川直播', '直播二组-视频号直播八段锦', '直播二组-视频号直播',
                               '直播二组-视频号直播测试', '直播二组-千川直播八段锦') THEN '直播二部'
             WHEN cost_id2 IN ('直播一组-千川直播（虚拟）', '直播一组-千川直播（虚拟）八段锦', '直播一组-视频号直播八段锦')
                 THEN '直播一部'
             WHEN cost_id2 IN ('海外投放组-TikTok（北美）') THEN '海外投放部'
             WHEN cost_id2 IN ('信息流一部-新浪粉丝通') THEN '信息流一部'
             ELSE ad_department END
       , cost_id2
       , IF((ad_department IN ('信息流三部') OR cost_id2 RLIKE '千川直播') OR
            (ad_department = '直播二部' AND cost_id2 NOT RLIKE '^[0-9]+$'), cost_id2, ad_id)
       , sucai_id
;


-- 关联消耗和聚合的用户数
DROP TABLE IF EXISTS r1;
CREATE TEMPORARY TABLE r1 AS
SELECT COALESCE(a.d_date, b.d_date)                             AS d_date
     , COALESCE(a.ad_department, b.ad_department)               AS ad_department
     , CONCAT('id_', COALESCE(a.cost_id, b.cost_id, 'other'))   AS cost_id
     , CONCAT('id_', COALESCE(a.ad_id, b.ad_id, 'other'))       AS ad_id
     , CONCAT('id_', COALESCE(a.sucai_id, b.sucai_id, 'other')) AS sucai_id
     , NVL(a.cost, 0)                                           AS cost
     , NVL(a.cost_real, 0)                                      AS cost_real
     , NVL(submit_num, 0)                                       AS submit_num
     , NVL(payment_num, 0)                                      AS payment_num
     , NVL(user_num, 0)                                         AS user_num
     , NVL(wx_num, 0)                                           AS wx_num

FROM tmp_cost_agg a
         LEFT JOIN
     mid b
     ON a.d_date = b.d_date
         AND a.cost_id = b.cost_id
         AND SPLIT(a.ad_department, '-')[0] = SPLIT(b.ad_department, '-')[0]
         AND a.ad_id = b.ad_id
         AND a.sucai_id = b.sucai_id
;


INSERT OVERWRITE TABLE dws.dws_sucai_daily_cac_dt PARTITION (dt = '2025-09-04')
SELECT d_date
     , ad_department                          AS ad_department
     , cost_id                                AS cost_id
     , ad_id
     , sucai_id
     , SUM(cost)                              AS cost
     , SUM(cost_real)                         AS cost_real
     , SUM(submit_num)                        AS submit_num
     , SUM(payment_num)                       AS payment_num
     , SUM(user_num)                          AS user_num
     , NVL(SUM(cost_real) / SUM(user_num), 0) AS cac
FROM r1
WHERE (d_date <> '2025-06-05' OR cost_id NOT IN (
                                                 'id_1849400432468249', 'id_571458302515434', 'id_512193798241323',
                                                 'id_609408502077497'
    ))
  AND (d_date <> '2025-06-06' OR cost_id NOT IN (
                                                 'id_1802631620280071', 'id_1061856179149991', 'id_512193798241323',
                                                 'id_1869154886957006', 'id_571458302515434', 'id_609408502077497'))
GROUP BY d_date
       , ad_department
       , cost_id
       , ad_id
       , sucai_id
;