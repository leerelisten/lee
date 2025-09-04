CREATE TABLE IF NOT EXISTS dwd.dwd_daily_taiji_app_cac_plan_material
(
    d_date             string COMMENT '日期',
    cost_id            string COMMENT '账户ID',
    ad_id              string COMMENT '计划ID',
    sucai_id           STRING COMMENT '素材ID',
    cost_real          DECIMAL(10, 2) COMMENT '实际消耗(元)',
    user_num           INT COMMENT '例子数(个)',
    cac                DECIMAL(10, 2) COMMENT 'cac',
    cac_weighted       DECIMAL(10, 2) COMMENT '加权cac',
    goods_name         STRING COMMENT '期次名称',
    cat                STRING COMMENT '品类',
    today_user_num     INT COMMENT '今日计划例子数',
    cac_price_weighted DECIMAL(10, 2) COMMENT '账户链路价格_加权cac'
 
) COMMENT '太极APP_日计划素材CAC'
    PARTITIONED BY (
        dt string COMMENT '日期分区'
        )
;
MSCK repair table dw.dws_taji_app_xt_user;
DROP TABLE day_parse_rate;


CREATE TEMPORARY TABLE day_parse_rate AS
SELECT sum(parse_nums) / sum(total_num) AS parse_rate
FROM (SELECT d_date
           , COUNT(*)                          AS total_num
           , SUM(if(cost_id2 = '99999', 0, 1)) AS parse_nums -- 前置已处理为 99999
      FROM dws.dws_sale_taiji_app_camping_user_day
      WHERE member_status = 1
        AND dt = date_sub('${datebuf}',1)
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
        -- and to_date(created_at) >= '2024-07-01'
        AND d_date >= date_sub('${datebuf}', 7)
        AND d_date <= date_sub('${datebuf}', 1)
      group by d_date) T;

DROP TABLE IF EXISTS user_info_v1;
CREATE TEMPORARY TABLE user_info_v1 As
SELECT
    a.*,nvl(cost_zip.price,a.price) AS cost_price
FROM dw.dws_taji_app_xt_user a
LEFT JOIN dim.dim_place_costname_zip cost_zip
                           ON cost_zip.cost_id = a.cost_id2
                               AND '${datebuf}' BETWEEN cost_zip.start_date AND cost_zip.end_date
where dt = '${datebuf}'
AND member_status = 1
 AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0;


DROP TABLE day_price_parse_rate;
CREATE TEMPORARY TABLE
    day_price_parse_rate AS
SELECT
       cost_price,
       total_num,
       parse_nums,
       parse_nums / total_num AS parse_rate
FROM (SELECT  cost_price
           , COUNT(*)                              total_num
           , SUM(`if`(cost_id2 is NULL or sucai_id2 is NULL , 0, 1)) AS parse_nums -- 前置已处理为 99999
      FROM user_info_v1
      WHERE member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
      -- and to_date(created_at) >= '2024-07-01'
      GROUP BY cost_price) T;

DROP TABLE cost_api;
CREATE TEMPORARY TABLE cost_api AS
SELECT cost_id
     , ad_id
     , sucai_id
     , MAX(cost_price) AS cost_price
     , SUM(cost_real)  AS cost_real
     , SUM(cost)       AS cost
FROM (SELECT d_date                                  -- 投放日期
           , MAX(cat)             AS cat             -- 品类
           , cost_id                                 -- 账户id
           , ad_id                                   -- 计划id
           , sucai_id                                -- 素材id
           , MAX(price)           AS cost_price      -- 账号链路价格
           , MAX(advertiser_name) AS advertiser_name -- 账户名称
           , MAX(platform)        AS platform        -- 渠道
           , MAX(pos)             AS pos             -- 版位
           , MAX(cost)            AS cost            -- 账面消耗
           , MAX(cost_real)       AS cost_real       -- 实际消耗
           , MAX(ad_department)   AS ad_department   -- 投放部门
      FROM da.da_course_daily_cost_by_sucaiid
      WHERE dt = DATE_SUB('${datebuf}', 1)      -- 20240821改为单pt记录所有数据
--     and dt >= '2024-07-06'
        AND d_date <= DATE_SUB('${datebuf}', 1)
        AND d_date >= DATE_SUB('${datebuf}', 7) -- 点击只有到3月18号的 历史的解析不出来 暂时不需要
      -- AND cost_id RLIKE '太极APP'               -- 只保留太极APP的消耗数据
      GROUP BY d_date
             , cost_id
             , ad_id
             , sucai_id) T
GROUP BY cost_id
       , ad_id
       , sucai_id
;


drop table user_cnt;
create temporary table user_cnt AS
select cost_id2
     , ad_id
     , sucai_id
     , count(1) AS cnt
FROM dws.dws_sale_taiji_app_camping_user_day
where dt = date_sub('${datebuf}',1)
  and member_status = 1
  and trade_state IN ('SUCCESS', 'PREPARE')
  and sales_id > 0
  and ad_id is not null
  and ad_id <> ''
  and cost_id2 <> '99999'
  and cost_id2 is not null
  and sucai_id is not null
  and d_date >= date_sub('${datebuf}', 7)
  and d_date <= date_sub('${datebuf}', 1)
GROUP BY cost_id2
       , ad_id
       , sucai_id
;
drop table result_base;
create temporary table result_base AS
select a.cost_id
     , a.ad_id
     , a.sucai_id
     , a.cost_real
     , b.cnt                                      as user_num
     , nvl(a.cost_real / b.cnt, 0)                AS cac
     , nvl(a.cost_real / b.cnt, 0) * c.parse_rate AS cac_weighted
     , nvl(a.cost_real / b.cnt, 0) * d.parse_rate AS cac_price_weighted
FROM cost_api a
         left join user_cnt b
                   on a.ad_id = b.ad_id
                       and a.cost_id = b.cost_id2
                       and a.sucai_id = b.sucai_id
         left join day_parse_rate c
                   on 1 = 1
         left join day_price_parse_rate d
                   on d.cost_price = a.cost_price
;

-- 就是发散 对于不同品类 当天的计划CAC都是相同的
drop table today_user_num ;
create temporary table today_user_num AS
select
      goods_name
     ,cat
     ,ad_id2 as ad_id
     ,sucai_id2 as sucai_id
     ,count(1) as cnt
from dw.dws_taji_app_xt_user
where dt ='${datebuf}'
and trade_state in ('PREPARE','SUCCESS')
and member_status = 1
and process_type = 'AI'
and sales_id > 0
and ad_id2 is not null
and sucai_id2 is not null
group by goods_name
        ,cat
        ,ad_id2
        ,sucai_id2
;


INSERT OVERWRITE table dwd.dwd_daily_taiji_app_cac_plan_material partition (dt = '${datebuf}')
select
        `current_date`() AS d_date
       , concat('id_',cost_id)       AS cost_id
       , concat('id_',result_base.ad_id) AS ad_id
       , concat('id_',result_base.sucai_id) AS sucai_id
       , cost_real
       , user_num
       , cac
       , NVL(cac_weighted,0)       AS cac_weighted
       , today_user_num.goods_name
       , today_user_num.cat
       , NVL(today_user_num.cnt,0) AS today_user_num
       , NVL(cac_price_weighted,0) AS cac_price_weighted
FROM result_base
left join today_user_num
on result_base.ad_id = today_user_num.ad_id
and  result_base.sucai_id = today_user_num.sucai_id
where cac > 0
;




