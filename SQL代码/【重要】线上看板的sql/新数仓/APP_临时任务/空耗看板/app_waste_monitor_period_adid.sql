

CREATE TABLE IF NOT EXISTS app.app_waste_monitor_period_adid
(


    period             string COMMENT '期次',
    cat                string COMMENT '分类',
    ad_department      STRING COMMENT '投放部门',
    platform_name      STRING COMMENT '渠道',
    pos                STRING COMMENT '版位',
    agent              STRING COMMENT '代理',
    cost_id            STRING COMMENT '账户',
    ad_id              STRING COMMENT '计划',
    adid_waste_cost    float COMMENT '空耗计划消耗(元)'
)comment '投放期次计划空耗监控看板'
    PARTITIONED BY (dt STRING COMMENT '分区')
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/app_waste_monitor_period_adid';




drop TABLE IF EXISTS api_data_all;
CREATE TEMPORARY TABLE api_data_all as
SELECT
    d_date
    , ad_department
    ,cost_id
    ,ad_id
    ,sum(cost) as cost
    ,sum(cost_real) as cost_real
from   da.da_course_daily_cost_by_adid
     WHERE dt = '${datebuf}' -- 20240821改为单pt记录所有数据
--     and dt >= '2024-07-06'
       AND d_date <= '${datebuf}'
group by d_date, ad_department,cost_id,ad_id
;




DROP TABLE IF EXISTS mid;
CREATE TEMPORARY TABLE mid AS
    (
        -- 按日+adid维度聚合用户
        SELECT  d_date
             ,ad_department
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
               ,ad_department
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
          , a.ad_department                                AS ad_department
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
                            AND split(a.ad_department,'-')[0] = split(b.ad_department,'-')[0]

    )
;


drop table if exists result_xiansuo;
create temporary table result_xiansuo as
SELECT
    d_date
    ,ad_department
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
              , ad_department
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
                ,ad_department
                , cost_id
                ,ad_id
     )a
;

--直播一部深转账户信息

DROP TABLE IF EXISTS sz_cost_info;
CREATE TEMPORARY TABLE sz_cost_info AS
SELECT account_id
     , DATE_ADD(CONCAT(SUBSTR(CONCAT('20', start_date), 1, 4), '-', SUBSTR(CONCAT('20', start_date), 5, 2), '-',
                       SUBSTR(CONCAT('20', start_date), 7, 2)), -3) AS start_date
     , ad_department
FROM (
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

--日期维表
DROP TABLE IF EXISTS date_dim;
CREATE TEMPORARY TABLE date_dim AS

SELECT CONCAT(SUBSTR(REGEXP_REPLACE(goods_period, '-', ''), 3, 8), '期') AS period
     , DATE_ADD(goods_period, -2)                                        AS start_date
     , DATE_ADD(goods_period, -1)                                        AS end_date

FROM (SELECT DISTINCT CONCAT_WS(
                              '-',
                              CONCAT('20', SUBSTR(goods_name, 2, 2)),
                              SUBSTR(goods_name, 4, 2),
                              SUBSTR(goods_name, 6, 2)) AS goods_period
      FROM dws.dws_sale_camping_user_day
      WHERE dt = DATE_SUB(CURRENT_DATE, 1)
        AND d_date >= '2025-06-03'
        AND goods_name RLIKE '太极养生功•5天训练营$') a
;


--关联日期维表获取期次例子、消耗
drop table if exists waste_row_data;
create temporary table waste_row_data as
select flag
     , b.period
     , ad_department
     , cost_id
     , ad_id
     , sum(cost_real) as cost_real
     , sum(user_num)  as user_num
from (
-- 线索
         select '线索'         as flag
              , d_date
              , ad_department
              , cost_id
              , ad_id
              , SUM(cost_real) AS cost_real
              , SUM(user_num)  AS user_num
         from result_xiansuo
           where  cost_id not rlike '太极APP|舞蹈APP|视频号直播|千川直播'
           and d_date >= '2025-06-03'
         group by d_date
                , ad_department
                , cost_id
                , ad_id
         union all

-- 太极APP
         SELECT '太极APP'          as flag
              , d_date
              , cost_ad_department AS ad_department
              , cost_id
              , ad_id
              , SUM(cost_real)     AS cost_real
              , SUM(user_num)      AS user_num
         FROM app.c_app_course_taiji_app_daily_ad
         WHERE cost_id not in ('id_非标-太极APP（抖音）', 'id_非标-太极APP（快手）')
           and d_date >= '2025-06-03'
         group by d_date, cost_ad_department, cost_id, ad_id) a
         LEFT JOIN date_dim b
                   ON a.d_date >= b.start_date
                       AND a.d_date <= b.end_date
group by flag, b.period, ad_department, cost_id, ad_id
;


drop table if exists result;
create temporary table result as
select
       period
       ,cat
       ,ad_department
       ,platform_name
       ,pos
       ,agent
       ,link_type_v2
       ,cost_id
       ,ad_id
       ,adid_waste_cost
from (select t1.period
           , t2.d_cat           as cat
           , t1.ad_department
           , t2.d_platform      as platform_name
           , t2.d_pos           as pos
           , t2.operation_agent as agent
           , t2.link_type_v2
           , t1.cost_id
           , t1.ad_id
           , t1.cost_real       as adid_waste_cost
      from (select flag
                 , period
                 , ad_department
                 , cost_id
                 , ad_id
                 , cost_real
                 , user_num
                 , if(cost_real > 0 and user_num = 0, 1, 0) as is_waste
            from waste_row_data
            where ad_department <> '' --投放部门为空的数据需剔除
           ) t1
               LEFT JOIN (select *
                          FROM (SELECT ad_department                                                             -- 25.03.11 新增投放部门
                                     , cost_id                                                                   -- 账户id
                                     , d_cat                                                                     -- 品类
                                     , d_platform                                                                -- 渠道
                                     , price                                                                     -- 价格
                                     , collect_phone_type                                                        -- 手机手机号类型
                                     , CONCAT(NVL(price, ''), NVL(collect_phone_type, ''))       AS link_type_v1 -- 链路类型(旧)
                                     , d_linktype                                                AS link_type_v2
                                     , d_pos                                                                     -- 版位
                                     , open_agent                                                                -- 开户代理
                                     , operation_agent                                                           -- 运营代理
                                     , material_agent                                                            -- 素材代理
                                     , ad_method                                                                 -- 自投/代投
                                     , full_version_name                                                         -- 完整名称
                                     , row_number() over (partition by cost_id order by id desc) AS rn
                                FROM ods.ods_dim_place_costname_dt
                                WHERE cost_id <> ''
                                  AND dt = '${datebuf}') tmp
                          WHERE rn = 1) t2
                         ON split(t1.cost_id, '&')[0] = concat('id_', t2.cost_id)
      where t1.is_waste = 1
      )a
where link_type_v2 <> '企微活码'
;

insert overwrite table app.app_waste_monitor_period_adid partition (dt = '${datebuf}')

select
 period
 ,cat
 ,ad_department
 ,platform_name
 ,pos
 ,agent
 ,cost_id
 ,ad_id
 ,adid_waste_cost
from (select t1.period
           , t1.cat
           , t1.ad_department
           , t1.platform_name
           , t1.pos
           , t1.agent
           , t1.cost_id
           , t1.ad_id
           , t1.adid_waste_cost
      from result t1
               LEFT JOIN sz_cost_info t3 --排除掉深转账户
                         on t1.cost_id = t3.account_id
      where t3.account_id is null
      )a
where ad_department not in (
    '直播二部'
,'直播一部-1组'
,'直播一部-2组'
,'直播一部-3组'
,'直播一部-5组'
    )
;

