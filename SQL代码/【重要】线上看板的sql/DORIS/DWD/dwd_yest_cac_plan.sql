

CREATE TABLE if not exists dwd.dwd_yest_cac_plan
(
    d_date            string COMMENT '日期',
    cost_id           string COMMENT '账户ID',
    ad_id             string COMMENT '计划ID',
    cost_real         DECIMAL(10, 2) COMMENT '实际消耗(元)',
    user_num          INT COMMENT '例子数(个)',
    cac               DECIMAL(10, 2) COMMENT 'cac',
    cac_weighted       DECIMAL(10, 2) COMMENT 'cac_加权'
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
     , cost_id
     , ad_id
     , sum(cost_real) as                      cost_real
     , sum(user_num)  as                      user_num
     , nvl(sum(cost_real) / sum(user_num), 0) cac
from (select *
           , if(cost_real > 0 and user_num = 0, 1, 0) as if_waste  --是否空耗
           , if(cost_real = 0 and user_num = 0, 1, 0) as if_paichu --是否需要排除
           , if(cost_real = 0 and user_num > 0, 1, 0) as if_ziran  --是否自然流
      from (select d_date
                 , cost_id
                 , ad_id
                 , sum(cost_real) as cost_real
                 , sum(user_num)  as user_num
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
SELECT d_date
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
       --  AND d_date >= '2025-07-01'
        AND d_date = '${datebuf}'
      group by d_date
      ) T
GROUP BY d_date
;


drop table cost_api;
create temporary table cost_api AS
select
       d_date
     , row_cost_id
     , ad_id
     , sum(cost_real) as cost_real
     , sum(cost)      AS cost
FROM (SELECT d_date                                  -- 投放日期
           , row_cost_id                             -- 原始账户id
           , ad_id                                   -- 计划id
           , MAX(cost)            AS cost            -- 账面消耗
           , MAX(cost_real)       AS cost_real       -- 实际消耗
      FROM da.da_course_daily_cost_by_adid
      WHERE dt = '${datebuf}'                  -- 20240821改为单pt记录所有数据
       --  AND d_date >= '2025-07-01' -- 点击只有到3月18号的 历史的解析不出来 暂时不需要
        AND d_date = '${datebuf}'
        AND cost_id RLIKE '太极APP'               -- 只保留太极APP的消耗数据
      GROUP BY d_date
             , cost_id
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
     , a.ad_id
     , a.cost_real
     , NVL(b.cnt,0)                               AS user_num
     , nvl(a.cost_real / b.cnt, 0)                AS cac
     , nvl(a.cost_real / b.cnt, 0) * c.parse_rate AS cac_weighted
FROM cost_api a
         left join user_cnt b
                   on a.ad_id = b.ad_id
                       and a.row_cost_id = b.cost_id2
                       and a.d_date = b.d_date
         left join temp.day_parse_rate c
                   on c.d_date = a.d_date
;


set hive.exec.dynamic.partition.mode=nonstrict;
insert overwrite table  dwd.dwd_yest_cac_plan partition (dt)
select
      d_date
    , cost_id
    , ad_id
    , cost_real
    , user_num
    , cac
    , cac         AS cac_weighted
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
       , d_date AS dt
FROM result_base
;

