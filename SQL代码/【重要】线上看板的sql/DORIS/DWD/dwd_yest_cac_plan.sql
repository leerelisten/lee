
CREATE TABLE if not exists dwd.dwd_yest_cac_plan
(
    d_date              string           COMMENT '日期',
    cost_id             string           COMMENT '账户ID',
    ad_id               string           COMMENT '计划ID',
    cost_real           DECIMAL(10, 2)   COMMENT '实际消耗(元)',
    user_num            INT              COMMENT '例子数(个)',
    cac                 DECIMAL(10, 2)   COMMENT 'cac',
    cac_weighted        DECIMAL(10, 2)   COMMENT 'cac_加权',
    ad_department       INT              COMMENT '账号_投放部门ID',
    cat                 string           COMMENT '账号_品类',
    cac_price_weighted  string           COMMENT 'cac_账户链路价格加权',
    price               STRING           COMMENT '账户链路价格'
) COMMENT '日计划CAC'
partitioned by (
    dt string comment '日期分区'
    )
 ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '|'
    STORED AS TEXTFILE
    LOCATION '/dwd/dwd/dwd_yest_cac_plan';
;


drop table if exists flag_data;
create temporary table flag_data as
select
       d_date
     , max(ad_department)   AS ad_department
     , cost_id
     , ad_id
     , sum(cost_real)                              AS cost_real
     , sum(user_num)                               AS user_num
     , nvl(sum(cost_real) / sum(user_num), 0)      AS cac
from (select *
           , if(cost_real > 0 and user_num = 0, 1, 0) as if_waste  --是否空耗
           , if(cost_real = 0 and user_num = 0, 1, 0) as if_paichu --是否需要排除
           , if(cost_real = 0 and user_num > 0, 1, 0) as if_ziran  --是否自然流
      from (select d_date
                 , cost_id
                 , ad_id
                 , max(ad_department) AS  ad_department
                 , sum(cost_real)     AS  cost_real
                 , sum(user_num)      AS  user_num
            from app.c_app_course_daily_dashboard_waste_adid_monitor
            where dt = '${datebuf}'
              -- and d_date >= '2025-07-01'
              and cost_id not rlike '太极APP|视频号直播|千川直播'
            group by d_date, cost_id, ad_id) a
      where cost_id <> 'id_SUCCESS') aa
 where  d_date = '${datebuf}'
group by cost_id, ad_id,d_date
;


DROP TABLE IF EXISTS temp.day_parse_rate;
CREATE  TABLE IF NOT EXISTS temp.day_parse_rate AS
SELECT  d_date
      , sum(parse_nums) / sum(total_num) AS parse_rate
FROM (
     SELECT d_date
           , COUNT(*)                          AS total_num
           , SUM(if(cost_id2 = '99999', 0, 1)) AS parse_nums -- 前置已处理为 99999
      FROM dws.dws_sale_taiji_app_camping_user_day
      WHERE member_status = 1
        AND dt = '${datebuf}'
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
        -- and to_date(created_at) >= '2024-07-01'
        -- AND d_date >= '2025-07-01'
         AND d_date = '${datebuf}'
      group by d_date
      ) T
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
SELECT d_date,
       cost_price,
       total_num,
       parse_nums,
       parse_nums / total_num AS parse_rate
FROM (SELECT d_date
           , cost_price
           , COUNT(*)                              total_num
           , SUM(`if`(cost_id2 ='99999', 0, 1)) AS parse_nums -- 前置已处理为 99999
      FROM user_info_v1
      -- and to_date(created_at) >= '2024-07-01'
      GROUP BY d_date
           ,cost_price) T;


drop table cost_api;
create temporary table cost_api AS
select
       d_date
     , row_cost_id
     , ad_id
     , sum(cost_real)       AS cost_real
     , sum(cost)            AS cost
     , MAX(ad_department)   AS ad_department   -- 投放部门
     , MAX(price)           AS price           -- 账号链路价格
FROM (SELECT d_date                                  -- 投放日期
           , row_cost_id                             -- 原始账户id
           , ad_id                                   -- 计划id
           , MAX(cost)            AS cost            -- 账面消耗
           , MAX(cost_real)       AS cost_real       -- 实际消耗
           , MAX(ad_department)   AS ad_department   -- 投放部门
           , MAX(price)           AS price           -- 账号链路价格
      FROM da.da_course_daily_cost_by_adid
      WHERE dt = '${datebuf}'                  -- 20240821改为单pt记录所有数据
       -- AND d_date >= '2025-07-01' -- 点击只有到3月18号的 历史的解析不出来 暂时不需要
         AND d_date = '${datebuf}'
        AND cost_id RLIKE '太极APP'        --  注销存在没有强转的账号
      GROUP BY d_date
             , row_cost_id
             , ad_id) T
GROUP by   d_date
         , row_cost_id
         , ad_id;

drop table user_cnt;
create temporary table user_cnt AS
select
       d_date
     , cost_id2
     , ad_id
     , count(1) AS cnt
FROM dws.dws_sale_taiji_app_camping_user_day
where dt = '${datebuf}'
  and member_status = 1
  and trade_state IN ('SUCCESS', 'PREPARE')
  and sales_id > 0
  and ad_id is not null
  and ad_id <> ''
  and cost_id2 <> '99999'
  and cost_id2 is not null
  -- and d_date >= '2025-07-01'
  and d_date = '${datebuf}'
GROUP BY cost_id2
       , ad_id
      , d_date
;
drop table result_base;
create temporary table result_base AS
select a.d_date
     , a.row_cost_id
     , a.ad_department
     , a.ad_id
     , a.cost_real
     , NVL(b.cnt,0)                                      AS user_num
     , nvl(a.cost_real / b.cnt, 0)                       AS cac
     , NVL(nvl(a.cost_real / b.cnt, 0) * c.parse_rate,0) AS cac_weighted
     , NVL(nvl(a.cost_real / b.cnt, 0) * d.parse_rate,0) AS cac_price_weighted
FROM cost_api a
         left join user_cnt b
                   on a.ad_id = b.ad_id
                       and a.row_cost_id = b.cost_id2
                       and a.d_date = b.d_date
         left join temp.day_parse_rate c
                   on c.d_date = a.d_date
         left join day_price_parse_rate d
                   on d.d_date = a.d_date
                   and  d.cost_price = a.price
;


set hive.exec.dynamic.partition.mode=nonstrict;
insert overwrite table  dwd.dwd_yest_cac_plan partition (dt)
SELECT   t1.d_date
       , t1.cost_id
       , t1.ad_id
       , t1.cost_real
       , t1.user_num
       , t1.cac
       , t1.cac_weighted
       , t2.ad_department AS ad_department
       , t2.d_cat as cat
       , t1.cac_price_weighted
       , t2.price as price
       , t1.dt
FROM (
select
      d_date
    , cost_id
    , ad_id
    , cost_real
    , user_num
    , cac
    , cac         AS cac_weighted
    , cac         AS cac_price_weighted
    , ad_department
    , d_date      AS dt
from flag_data
union all
select   d_date
       , concat('id_',row_cost_id)       AS cost_id
       , concat('id_',result_base.ad_id) AS ad_id
       , cost_real
       , user_num
       , cac
       , cac_weighted
       , cac_price_weighted
       , ad_department
       , d_date AS dt
FROM result_base ) t1
    LEFT JOIN (select *
               FROM (SELECT ad_department                                                       -- 25.03.11 新增投放部门
                          , cost_id                                                             -- 账户id
                          , d_cat                                                               -- 品类
                          , d_platform                                                          -- 渠道
                          , price                                                               -- 价格
                          , collect_phone_type                                                  -- 手机手机号类型
                          , CONCAT(NVL(price, ''), NVL(collect_phone_type, '')) AS link_type_v1 -- 链路类型(旧)
                          , d_linktype                                          AS link_type_v2
                          , d_pos                                                               -- 版位
                          , open_agent                                                          -- 开户代理
                          , operation_agent                                                     -- 运营代理
                          , material_agent                                                      -- 素材代理
                          , ad_method                                                           -- 自投/代投
                          , full_version_name                                                   -- 完整名称
                          ,row_number() over (partition by cost_id order by id desc) AS rn
                     FROM ods.ods_dim_place_costname_dt
                     WHERE cost_id <> ''
                       AND dt = '${datebuf}') tmp
               WHERE rn = 1) t2
               ON split(t1.cost_id,'&')[0] = concat('id_',t2.cost_id)
order by t1.d_date
;
