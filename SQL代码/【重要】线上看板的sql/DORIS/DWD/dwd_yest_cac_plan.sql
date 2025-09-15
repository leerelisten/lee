CREATE TABLE IF NOT EXISTS dwd.dwd_yest_cac_plan
(
    d_date STRING COMMENT '日期',
    cost_id STRING COMMENT '账户ID',
    ad_id STRING COMMENT '计划ID',
    cost_real     DECIMAL(10, 2) COMMENT '实际消耗(元)',
    user_num      INT COMMENT '例子数(个)',
    cac           DECIMAL(10, 2) COMMENT 'cac',
    cac_weighted  DECIMAL(10, 2) COMMENT 'cac_加权',
    ad_department INT COMMENT '账号_投放部门ID',
    cat STRING COMMENT '账号_品类',
    cac_price_weighted STRING COMMENT 'cac_账户链路价格加权',
    price STRING COMMENT '账户链路价格'
) COMMENT '日计划CAC' partitioned BY (
    dt STRING COMMENT '日期分区'
    )
 ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '|'
    STORED AS TEXTFILE
    LOCATION '/dwd/dwd/dwd_yest_cac_plan';
;


drop TABLE IF EXISTS api_data_all;
CREATE TEMPORARY TABLE api_data_all as
SELECT
    d_date
    ,cost_id
    ,ad_id 
    ,sum(cost) as cost
    ,sum(cost_real) as cost_real
from   da.da_course_daily_cost_by_adid
     WHERE dt = '${datebuf}' -- 20240821改为单pt记录所有数据
--     and dt >= '2024-07-06'
       AND d_date <= '${datebuf}'
group by d_date, cost_id,ad_id 
;




DROP TABLE IF EXISTS mid;
CREATE TEMPORARY TABLE mid AS
    (
        -- 按日+adid维度聚合用户
        SELECT  d_date
             , cost_id2                                                                           AS cost_id
             , ad_id
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))                                                                    AS user_num -- 例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4), member_id,
                        NULL))                                                                    AS wx_num   -- 加微uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
        FROM dws.dws_sale_camping_user_day
        WHERE dt = '${datebuf}'
          AND (platform_name != '小糖私域' OR pos != '私域群活码') -- 20241113 剔除私域群活码
        GROUP BY d_date
               , cost_id2
               , ad_id
    )
;
--关联消耗和聚合的用户数
DROP TABLE IF EXISTS r1;
CREATE TEMPORARY TABLE r1 AS
    (SELECT COALESCE(a.d_date, b.d_date)                           AS d_date
          , CONCAT('id_', COALESCE(a.cost_id, b.cost_id, 'other')) AS cost_id
          , CONCAT('id_', COALESCE(a.ad_id, b.ad_id, 'other')) AS ad_id
          , NVL(a.cost, 0)                                         AS cost
          , NVL(a.cost_real, 0)                                    AS cost_real
          , NVL(submit_num, 0)                                     AS submit_num
          , NVL(payment_num, 0)                                    AS payment_num
          , NVL(user_num, 0)                                       AS user_num
          , NVL(wx_num, 0)                                         AS wx_num

     FROM api_data_all a
              left JOIN mid b
                        ON a.d_date = b.d_date
                            AND a.cost_id = b.cost_id
                            and a.ad_id = b.ad_id
    )
;


drop table if exists result_xiansuo;
create temporary table result_xiansuo as
SELECT
    d_date
    ,cost_id
    ,ad_id
    ,cost
    ,cost_real
    ,submit_num
    ,payment_num
    ,user_num
    ,cac

from (
         SELECT d_date
              , cost_id                                AS cost_id
              , ad_id                                AS ad_id
              , SUM(cost)                              AS cost
              , SUM(cost_real)                         AS cost_real
              , SUM(submit_num)                        AS submit_num
              , SUM(payment_num)                       AS payment_num
              , SUM(user_num)                          AS user_num
              , NVL(SUM(cost_real) / SUM(user_num), 0) AS cac

         FROM r1
         GROUP BY d_date
                , cost_id
                ,ad_id
     )a
;

DROP TABLE IF EXISTS flag_data;
CREATE TEMPORARY TABLE flag_data AS
SELECT d_date
     , cost_id
     , ad_id
     , SUM(cost_real)                         AS cost_real
     , SUM(user_num)                          AS user_num
     , NVL(SUM(cost_real) / SUM(user_num), 0) AS cac
FROM (SELECT *
           , IF(cost_real > 0 AND user_num = 0, 1, 0) AS if_waste  -- 是否空耗
           , IF(cost_real = 0 AND user_num = 0, 1, 0) AS if_paichu -- 是否需要排除
           , IF(cost_real = 0 AND user_num > 0, 1, 0) AS if_ziran  -- 是否自然流
      FROM (SELECT d_date
                 , cost_id
                 , ad_id
                 , SUM(cost_real)     AS cost_real
                 , SUM(user_num)      AS user_num
            FROM result_xiansuo
              --  and d_date >= '2025-07-01'
              where  cost_id NOT RLIKE '太极APP|视频号直播|千川直播'
            GROUP BY d_date, cost_id, ad_id) a
      WHERE cost_id <> 'id_SUCCESS') aa
WHERE d_date = '${datebuf}'
GROUP BY cost_id, ad_id, d_date
;


DROP TABLE IF EXISTS temp.day_parse_rate;
CREATE TABLE IF NOT EXISTS temp.day_parse_rate AS
SELECT d_date
     , SUM(parse_nums) / SUM(total_num) AS parse_rate
FROM (SELECT d_date
           , COUNT(*)                          AS total_num
           , SUM(IF(cost_id2 = '99999', 0, 1)) AS parse_nums --  前置已处理为 99999
      FROM dws.dws_sale_taiji_app_camping_user_day
      WHERE member_status = 1
        AND dt = '${datebuf}'
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
        --  and to_date(created_at) >= '2024-07-01'
        --  AND d_date >= '2025-07-01'
        AND d_date = '${datebuf}'
      GROUP BY d_date) T
GROUP BY d_date
;



DROP TABLE IF EXISTS user_info_v1;
CREATE TEMPORARY TABLE user_info_v1 AS
SELECT a.d_date
     , a.cost_id
     , a.cost_id2
     , a.price

     , NVL(cost_zip.price, a.price) AS cost_price
FROM dws.dws_sale_taiji_app_camping_user_day a
-- 
         LEFT JOIN dim.dim_place_costname_zip cost_zip
                   ON cost_zip.cost_id = a.cost_id2
                       AND a.d_date BETWEEN cost_zip.start_date AND cost_zip.end_date
WHERE a.dt = '${datebuf}'
  AND a.member_status = 1
  AND a.trade_state IN ('SUCCESS', 'PREPARE')
  AND sales_id > 0;



DROP TABLE day_price_parse_rate;
CREATE TEMPORARY TABLE
    day_price_parse_rate AS
SELECT d_date
     , cost_price
     , total_num
     , parse_nums
     , parse_nums / total_num AS parse_rate
FROM (SELECT d_date
           , cost_price
           , COUNT(*)                               total_num
           , SUM(`if`(cost_id2 = '99999', 0, 1)) AS parse_nums --  前置已处理为 99999
      FROM user_info_v1
      --  and to_date(created_at) >= '2024-07-01'
      GROUP BY d_date
             , cost_price) T;


DROP TABLE cost_api;
CREATE TEMPORARY TABLE cost_api AS
SELECT d_date
     , row_cost_id
     , ad_id
     , SUM(cost_real)     AS cost_real
     , SUM(cost)          AS cost
     , MAX(ad_department) AS ad_department --  投放部门
     , MAX(price)         AS price         --  账号链路价格
FROM (SELECT d_date                              --  投放日期
           , row_cost_id                         --  原始账户id
           , ad_id                               --  计划id
           , MAX(cost)          AS cost          --  账面消耗
           , MAX(cost_real)     AS cost_real     --  实际消耗
           , MAX(ad_department) AS ad_department --  投放部门
           , MAX(price)         AS price         --  账号链路价格
      FROM da.da_course_daily_cost_by_adid
      WHERE dt = '${datebuf}'       --  20240821改为单pt记录所有数据
        --  AND d_date >= '2025-07-01' --  点击只有到3月18号的 历史的解析不出来 暂时不需要
        AND d_date = '${datebuf}'
        AND cost_id RLIKE '太极APP' --   注销存在没有强转的账号
      GROUP BY d_date
             , row_cost_id
             , ad_id) T
GROUP BY d_date
       , row_cost_id
       , ad_id;

DROP TABLE user_cnt;
CREATE TEMPORARY TABLE user_cnt AS
SELECT d_date
     , cost_id2
     , ad_id
     , COUNT(1) AS cnt
FROM dws.dws_sale_taiji_app_camping_user_day
WHERE dt = '${datebuf}'
  AND member_status = 1
  AND trade_state IN ('SUCCESS', 'PREPARE')
  AND sales_id > 0
  AND ad_id IS NOT NULL
  AND ad_id <> ''
  AND cost_id2 <> '99999'
  AND cost_id2 IS NOT NULL
  --  and d_date >= '2025-07-01'
  AND d_date = '${datebuf}'
GROUP BY cost_id2
       , ad_id
       , d_date
;
DROP TABLE result_base;
CREATE TEMPORARY TABLE result_base AS
SELECT a.d_date
     , a.row_cost_id
     , a.ad_department
     , a.ad_id
     , a.cost_real
     , NVL(b.cnt, 0)                                      AS user_num
     , NVL(a.cost_real / b.cnt, 0)                        AS cac
     , NVL(NVL(a.cost_real / b.cnt, 0) * c.parse_rate, 0) AS cac_weighted
     , NVL(NVL(a.cost_real / b.cnt, 0) * d.parse_rate, 0) AS cac_price_weighted
FROM cost_api a
         LEFT JOIN user_cnt b
                   ON a.ad_id = b.ad_id
                       AND a.row_cost_id = b.cost_id2
                       AND a.d_date = b.d_date
         LEFT JOIN temp.day_parse_rate c
                   ON c.d_date = a.d_date
         LEFT JOIN day_price_parse_rate d
                   ON d.d_date = a.d_date
                       AND d.cost_price = a.price
;


SET hive.exec.dynamic.partition.mode = nonstrict;
INSERT overwrite TABLE dwd.dwd_yest_cac_plan PARTITION (dt)
SELECT t1.d_date
     , t1.cost_id
     , t1.ad_id
     , t1.cost_real
     , t1.user_num
     , t1.cac
     , t1.cac_weighted
     , t2.ad_department AS ad_department
     , t2.d_cat         AS cat
     , t1.cac_price_weighted
     , t2.price         AS price
     , t1.dt
FROM (SELECT d_date
           , cost_id
           , ad_id
           , cost_real
           , user_num
           , cac
           , cac    AS cac_weighted
           , cac    AS cac_price_weighted
           , null ad_department
           , d_date AS dt
      FROM flag_data
      UNION ALL
      SELECT d_date
           , CONCAT('id_', row_cost_id)       AS cost_id
           , CONCAT('id_', result_base.ad_id) AS ad_id
           , cost_real
           , user_num
           , cac
           , cac_weighted
           , cac_price_weighted
           , ad_department
           , d_date                           AS dt
      FROM result_base) t1
         LEFT JOIN
     (SELECT *
      FROM (SELECT ad_department                                                             --  25.03.11 新增投放部门
                 , cost_id                                                                   --  账户id
                 , d_cat                                                                     --  品类
                 , d_platform                                                                --  渠道
                 , price                                                                     --  价格
                 , collect_phone_type                                                        --  手机手机号类型
                 , CONCAT(NVL(price, ''), NVL(collect_phone_type, ''))       AS link_type_v1 --  链路类型(旧)
                 , d_linktype                                                AS link_type_v2
                 , d_pos                                                                     --  版位
                 , open_agent                                                                --  开户代理
                 , operation_agent                                                           --  运营代理
                 , material_agent                                                            --  素材代理
                 , ad_method                                                                 --  自投/代投
                 , full_version_name                                                         --  完整名称
                 , ROW_NUMBER() OVER (PARTITION BY cost_id ORDER BY id DESC) AS rn
            FROM ods.ods_dim_place_costname_dt
            WHERE cost_id <> ''
              AND dt = '${datebuf}') tmp
      WHERE rn = 1) t2
     ON split(t1.cost_id, '&')[0] = CONCAT('id_', t2.cost_id)
ORDER BY t1.d_date
;

