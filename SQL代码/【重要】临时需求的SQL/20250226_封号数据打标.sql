--创建临时表存储文件整理数据
SELECT *
FROM dw.fenghao_data_demo0226;
CREATE TABLE dw.fenghao_data_demo0226
(
    goods_name STRING COMMENT '期次',
    sale_id    STRING COMMENT '销售名称'
)
    COMMENT '销售封号表'
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY ','
    STORED AS TEXTFILE;
-- hadoop dfs -put sales_data3.csv '/user/hive/warehouse/dw.db/fenghao_data_demo0226'
MSCK REPAIR TABLE dw.fenghao_data_demo0226;

SHOW CREATE TABLE dw.fenghao_data_demo0226;

SELECT *
FROM dw.fenghao_data_demo0226;

SET hive.execution.engine = tez;
DROP TABLE IF EXISTS sale_people_info;
CREATE TEMPORARY TABLE sale_people_info AS
SELECT a.goods_name
     , a.sale_name
     , a.sales_id
     , c.special_id
FROM (SELECT DISTINCT t1.goods_name
                    , t2.name sale_name
                    , t1.sale_id as sales_id
      FROM (SELECT *
            FROM dw.fenghao_data_demo0226
            WHERE goods_name NOT IN ('所属期次', '期次')) t1
               LEFT JOIN dw.tdlive_place_sales t2
                         ON t1.sale_id = t2.id
--          WHERE t2.id NOT IN (
-- --           有些账户名会对应多个id 找相关负责人确定封号id       剔除乐学互娱账户
--                              1938, 1249, 845, 2600, 1943, 110, 1944, 348, 2462, 2588, 1941, 1511, 2132, 2780, 2627,
--                              2381, 2820, 2641, 2655, 2656, 2773, 2721, 2726, 2727, 2724, 2345, 2681, 2457, 2671, 2729,
--                              2624, 2756, 2720
--              )
     ) a
         LEFT JOIN
     (
         --取期次信息
         SELECT goods_name
              , CONCAT(SUBSTR(goods_name, 2, 2), SUBSTR(goods_name, 4, 2),
                       SUBSTR(goods_name, 6, 2)) AS goods_period
              , special_id
         FROM dw.dws_sale_camping_user_day
         WHERE dt = '2025-02-25'
           AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                              SUBSTR(goods_name, 6, 2))) >= '2024-11-30'
           AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                              SUBSTR(goods_name, 6, 2))) <= '2025-02-25'
           AND goods_name RLIKE '5天训练营'
           AND goods_name RLIKE '太极养生功'
         GROUP BY goods_name, CONCAT(SUBSTR(goods_name, 2, 2), SUBSTR(goods_name, 4, 2),
                                     SUBSTR(goods_name, 6, 2))
                , special_id) c
     ON a.goods_name = c.goods_period
;


SELECT *
FROM sale_people_info;

--训练营订单和封号数据匹配
DROP TABLE IF EXISTS place_order_fenghao1;
CREATE TEMPORARY TABLE place_order_fenghao1 AS
SELECT a.special_id
     , a.member_id
     , a.sales_id
FROM (SELECT *
      FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY member_id,special_id,sales_id ORDER BY dt ASC) AS rn
            FROM dw.tdlive_place_order_dt
            WHERE dt >= '2024-11-28'
              AND TO_DATE(created_at) >= '2024-11-28') a
      WHERE rn = 1) a
         JOIN sale_people_info b
              ON a.special_id = b.special_id
                  AND a.sales_id = b.sales_id
GROUP BY a.special_id, a.member_id, a.sales_id
;
select special_id,sales_id from sale_people_info group by special_id,sales_id HAVING count(1)>1


--匹配不上的期次销售数据
CREATE TEMPORARY TABLE not_like_sale AS
SELECT a.*
FROM sale_people_info a
         LEFT JOIN
     (SELECT special_id
           , sales_id
      FROM place_order_fenghao1
      GROUP BY special_id, sales_id) b
     ON a.sales_id = b.sales_id
         AND a.special_id = b.special_id
WHERE b.special_id IS NULL
  AND b.sales_id IS NULL
;

select * from not_like_sale;

select * from place_order_fenghao1

--明细数据打标
DROP TABLE temp.linshi_data1225_result;
CREATE TABLE temp.linshi_data1225_result AS
WITH cost AS
    (SELECT cost_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '2025-02-25'
     GROUP BY cost_id
            , d_date)
   , users AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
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
          , a.special_id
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
     FROM dw.dws_sale_camping_user_day a
     WHERE a.dt = '2025-02-25'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       AND a.goods_name NOT LIKE '%测试%'
       --11.13日新增剔除小糖私域-私域群活码链路
       AND (platform_name != '小糖私域' OR pos != '私域群活码'))
   , user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '2025-02-25'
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
             , a.platform_name
             , a.h5_id
             , a.p_source
             , a.pos
             , a.mobile
             , a.price
             , CASE WHEN a.link_type_v2 = '新一键' THEN '新一键授权' ELSE a.link_type_v2 END    AS link_type_v2
             , a.created_at
             , a.wx_rel_status
             , a.goods_name
             , a.special_id
             , a.xe_id
             , a.ifcollect
             , a.trade_state
             , a.member_status
             , a.sales_id
             , a.department
             , a.user_group
             , SPLIT(REGEXP_REPLACE(TRIM(a.sales_name), '[0-9]号|[0-9]', ''), '（')[0]           AS sales_name
             , a.cost_id2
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
             , g.interest
             , g.influence
             , g.sex
             , g.age
             , COALESCE(a.cac, d.cac, 0)                                                        AS cac
             , COALESCE(a.cac_real, d.cac_real, 0)                                              AS cac_real
             , a.pay_num_D4
             , a.pay_sum_D4
             -- 24.09.25汪娇需求新增截止到D4，24点的数据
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
             , CASE WHEN f.member_id IS NOT NULL AND f.special_id IS NOT NULL THEN 1 ELSE 0 END AS falg
             , g.work
             , g.provice_city
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date
                 LEFT JOIN (
            --20241126 康斌新增画像数据 添加去重
            SELECT member_id
                 , goods_name
                 , IF(
                    taiji_interest IN ('曾经线上或线下学习过太极，计划提高', '知道太极养生对健康的帮助，想学习太极'), 1,
                    0)                                                                                       interest  --太极兴趣度例子数
                 , IF(taiji_influence IN ('有时影响生活，需要调理改善', '影响不大，或已经找到改善方式'), 1, 0) influence --太极紧迫度例子数
                 , IF(sex = '女', 1, 0)                                                                      sex       --女性例子数
                 , IF(age_level IN ('56-60岁', '66-70岁', '71岁及以上', '51-55岁', '61-65岁'), 1,
                      0)                                                                                     age       --50岁以上例子数
                 , work
                 , CASE
                       WHEN INSTR(address, '州') IN (2, 5) THEN REGEXP_EXTRACT(address, '([^市]+)(?:[市])?', 0)
                       ELSE REGEXP_EXTRACT(address, '([^市州]+)(?:[市州])?', 0) END AS                       provice_city
            FROM app.c_app_course_xt_user_profile
            WHERE dt = '2025-02-25'
              AND goods_name RLIKE '太极'--限制太极
            GROUP BY member_id
                   , goods_name
                   , IF(
                    taiji_interest IN ('曾经线上或线下学习过太极，计划提高', '知道太极养生对健康的帮助，想学习太极'), 1,
                    0)
                   , IF(taiji_influence IN ('有时影响生活，需要调理改善', '影响不大，或已经找到改善方式'), 1, 0)
                   , IF(sex = '女', 1, 0)
                   , IF(age_level IN ('56-60岁', '66-70岁', '71岁及以上', '51-55岁', '61-65岁'), 1, 0)
                   , work
                   , CASE
                         WHEN INSTR(address, '州') IN (2, 5) THEN REGEXP_EXTRACT(address, '([^市]+)(?:[市])?', 0)
                         ELSE REGEXP_EXTRACT(address, '([^市州]+)(?:[市州])?', 0) END) g
                           ON a.member_id = g.member_id
                               AND a.goods_name = g.goods_name
                 LEFT JOIN
             (SELECT special_id, member_id FROM place_order_fenghao1 GROUP BY special_id, member_id) f
             ON a.member_id = f.member_id
                 AND a.special_id = f.special_id)

SELECT *
FROM user_info
WHERE member_status = 1
  AND trade_state IN ('SUCCESS', 'PREPARE')
  AND sales_id > 0
  AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                     SUBSTR(goods_name, 6, 2))) BETWEEN '2024-12-01' AND '2025-02-25'
;


select count(1) from
(select member_id,special_id from place_order_fenghao1 group by member_id,special_id HAVING count(1)>1) a;

select * from place_order_fenghao1 where member_id='2617331' and special_id='p_67a4ab25e4b0694ca057287d';




show create table temp.linshi_data1225_result
--创建临时表存储文件整理数据
SELECT *
FROM dw.fenghao_data_demo0226;
CREATE TABLE dw.fenghao_data_demo0226
(
    goods_name STRING COMMENT '期次',
    sale_id    STRING COMMENT '销售名称'
)
    COMMENT '销售封号表'
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY ','
    STORED AS TEXTFILE;
-- hadoop dfs -put sales_data3.csv '/user/hive/warehouse/dw.db/fenghao_data_demo0226'
MSCK REPAIR TABLE dw.fenghao_data_demo0226;

SHOW CREATE TABLE dw.fenghao_data_demo0226;

SELECT *
FROM dw.fenghao_data_demo0226;

SET hive.execution.engine = tez;
DROP TABLE IF EXISTS sale_people_info;
CREATE TEMPORARY TABLE sale_people_info AS
SELECT a.goods_name
     , a.sale_name
     , a.sales_id
     , c.special_id
FROM (SELECT DISTINCT t1.goods_name
                    , t2.name sale_name
                    , t1.sale_id as sales_id
      FROM (SELECT *
            FROM dw.fenghao_data_demo0226
            WHERE goods_name NOT IN ('所属期次', '期次')) t1
               LEFT JOIN dw.tdlive_place_sales t2
                         ON t1.sale_id = t2.id
--          WHERE t2.id NOT IN (
-- --           有些账户名会对应多个id 找相关负责人确定封号id       剔除乐学互娱账户
--                              1938, 1249, 845, 2600, 1943, 110, 1944, 348, 2462, 2588, 1941, 1511, 2132, 2780, 2627,
--                              2381, 2820, 2641, 2655, 2656, 2773, 2721, 2726, 2727, 2724, 2345, 2681, 2457, 2671, 2729,
--                              2624, 2756, 2720
--              )
     ) a
         LEFT JOIN
     (
         --取期次信息
         SELECT goods_name
              , CONCAT(SUBSTR(goods_name, 2, 2), SUBSTR(goods_name, 4, 2),
                       SUBSTR(goods_name, 6, 2)) AS goods_period
              , special_id
         FROM dw.dws_sale_camping_user_day
         WHERE dt = '2025-02-25'
           AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                              SUBSTR(goods_name, 6, 2))) >= '2024-11-30'
           AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                              SUBSTR(goods_name, 6, 2))) <= '2025-02-25'
           AND goods_name RLIKE '5天训练营'
           AND goods_name RLIKE '太极养生功'
         GROUP BY goods_name, CONCAT(SUBSTR(goods_name, 2, 2), SUBSTR(goods_name, 4, 2),
                                     SUBSTR(goods_name, 6, 2))
                , special_id) c
     ON a.goods_name = c.goods_period
;


SELECT *
FROM sale_people_info;

--训练营订单和封号数据匹配
DROP TABLE IF EXISTS place_order_fenghao1;
CREATE TEMPORARY TABLE place_order_fenghao1 AS
SELECT a.special_id
     , a.member_id
     , a.sales_id
FROM (SELECT *
      FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY member_id,special_id,sales_id ORDER BY dt ASC) AS rn
            FROM dw.tdlive_place_order_dt
            WHERE dt >= '2024-11-28'
              AND TO_DATE(created_at) >= '2024-11-28') a
      WHERE rn = 1) a
         JOIN sale_people_info b
              ON a.special_id = b.special_id
                  AND a.sales_id = b.sales_id
GROUP BY a.special_id, a.member_id, a.sales_id
;
select special_id,sales_id from sale_people_info group by special_id,sales_id HAVING count(1)>1


--匹配不上的期次销售数据
CREATE TEMPORARY TABLE not_like_sale AS
SELECT a.*
FROM sale_people_info a
         LEFT JOIN
     (SELECT special_id
           , sales_id
      FROM place_order_fenghao1
      GROUP BY special_id, sales_id) b
     ON a.sales_id = b.sales_id
         AND a.special_id = b.special_id
WHERE b.special_id IS NULL
  AND b.sales_id IS NULL
;

select * from not_like_sale;

select * from place_order_fenghao1

--明细数据打标
DROP TABLE temp.linshi_data1225_result;
CREATE TABLE temp.linshi_data1225_result AS
WITH cost AS
    (SELECT cost_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '2025-02-25'
     GROUP BY cost_id
            , d_date)
   , users AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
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
          , a.special_id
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
     FROM dw.dws_sale_camping_user_day a
     WHERE a.dt = '2025-02-25'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       AND a.goods_name NOT LIKE '%测试%'
       --11.13日新增剔除小糖私域-私域群活码链路
       AND (platform_name != '小糖私域' OR pos != '私域群活码'))
   , user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '2025-02-25'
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
             , a.platform_name
             , a.h5_id
             , a.p_source
             , a.pos
             , a.mobile
             , a.price
             , CASE WHEN a.link_type_v2 = '新一键' THEN '新一键授权' ELSE a.link_type_v2 END    AS link_type_v2
             , a.created_at
             , a.wx_rel_status
             , a.goods_name
             , a.special_id
             , a.xe_id
             , a.ifcollect
             , a.trade_state
             , a.member_status
             , a.sales_id
             , a.department
             , a.user_group
             , SPLIT(REGEXP_REPLACE(TRIM(a.sales_name), '[0-9]号|[0-9]', ''), '（')[0]           AS sales_name
             , a.cost_id2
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
             , g.interest
             , g.influence
             , g.sex
             , g.age
             , COALESCE(a.cac, d.cac, 0)                                                        AS cac
             , COALESCE(a.cac_real, d.cac_real, 0)                                              AS cac_real
             , a.pay_num_D4
             , a.pay_sum_D4
             -- 24.09.25汪娇需求新增截止到D4，24点的数据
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
             , CASE WHEN f.member_id IS NOT NULL AND f.special_id IS NOT NULL THEN 1 ELSE 0 END AS falg
             , g.work
             , g.provice_city
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date
                 LEFT JOIN (
            --20241126 康斌新增画像数据 添加去重
            SELECT member_id
                 , goods_name
                 , IF(
                    taiji_interest IN ('曾经线上或线下学习过太极，计划提高', '知道太极养生对健康的帮助，想学习太极'), 1,
                    0)                                                                                       interest  --太极兴趣度例子数
                 , IF(taiji_influence IN ('有时影响生活，需要调理改善', '影响不大，或已经找到改善方式'), 1, 0) influence --太极紧迫度例子数
                 , IF(sex = '女', 1, 0)                                                                      sex       --女性例子数
                 , IF(age_level IN ('56-60岁', '66-70岁', '71岁及以上', '51-55岁', '61-65岁'), 1,
                      0)                                                                                     age       --50岁以上例子数
                 , work
                 , CASE
                       WHEN INSTR(address, '州') IN (2, 5) THEN REGEXP_EXTRACT(address, '([^市]+)(?:[市])?', 0)
                       ELSE REGEXP_EXTRACT(address, '([^市州]+)(?:[市州])?', 0) END AS                       provice_city
            FROM app.c_app_course_xt_user_profile
            WHERE dt = '2025-02-25'
              AND goods_name RLIKE '太极'--限制太极
            GROUP BY member_id
                   , goods_name
                   , IF(
                    taiji_interest IN ('曾经线上或线下学习过太极，计划提高', '知道太极养生对健康的帮助，想学习太极'), 1,
                    0)
                   , IF(taiji_influence IN ('有时影响生活，需要调理改善', '影响不大，或已经找到改善方式'), 1, 0)
                   , IF(sex = '女', 1, 0)
                   , IF(age_level IN ('56-60岁', '66-70岁', '71岁及以上', '51-55岁', '61-65岁'), 1, 0)
                   , work
                   , CASE
                         WHEN INSTR(address, '州') IN (2, 5) THEN REGEXP_EXTRACT(address, '([^市]+)(?:[市])?', 0)
                         ELSE REGEXP_EXTRACT(address, '([^市州]+)(?:[市州])?', 0) END) g
                           ON a.member_id = g.member_id
                               AND a.goods_name = g.goods_name
                 LEFT JOIN
             (SELECT special_id, member_id FROM place_order_fenghao1 GROUP BY special_id, member_id) f
             ON a.member_id = f.member_id
                 AND a.special_id = f.special_id)

SELECT *
FROM user_info
WHERE member_status = 1
  AND trade_state IN ('SUCCESS', 'PREPARE')
  AND sales_id > 0
  AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                     SUBSTR(goods_name, 6, 2))) BETWEEN '2024-12-01' AND '2025-02-25'
;