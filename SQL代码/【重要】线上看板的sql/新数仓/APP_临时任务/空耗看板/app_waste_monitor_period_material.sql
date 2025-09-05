

CREATE TABLE IF NOT EXISTS app.app_waste_monitor_period_material
(


    period             string COMMENT '期次',
    cat                string COMMENT '分类',
    ad_department      STRING COMMENT '投放部门',
    platform_name      STRING COMMENT '渠道',
    pos                STRING COMMENT '版位',
    agent              STRING COMMENT '代理',
    cost_id            STRING COMMENT '账户',
    ad_id              STRING COMMENT '计划',
    sucai_id           STRING COMMENT '素材ID',
    adid_waste_cost    float COMMENT '空耗素材消耗(元)'
)comment '投放期次素材空耗监控看板'
    PARTITIONED BY (dt STRING COMMENT '分区')
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/app_waste_monitor_period_material';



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
DROP TABLE IF EXISTS waste_row_data;
CREATE TEMPORARY TABLE waste_row_data AS
SELECT flag
     , b.period
     , ad_department
     , cost_id
     , ad_id
     , sucai_id
     , SUM(cost_real) AS cost_real
     , SUM(user_num)  AS user_num
FROM (
-- 线索
         SELECT '线索'         AS flag
              , d_date
              , ad_department
              , cost_id
              , ad_id
              , sucai_id
              , SUM(cost_real) AS cost_real
              , SUM(user_num)  AS user_num
         FROM dws.dws_sucai_daily_cac_dt
         WHERE dt = '${datebuf}'
           AND cost_id NOT RLIKE '太极APP|舞蹈APP|视频号直播|千川直播'
           AND d_date >= '2025-06-03'
         GROUP BY d_date
                , ad_department
                , cost_id
                , ad_id
                , sucai_id
         UNION ALL

-- 太极APP
         SELECT '太极APP'          AS flag
              , d_date
              , cost_ad_department AS ad_department
              , cost_id
              , ad_id
              , sucai_id
              , SUM(cost_real)     AS cost_real
              , SUM(user_num)      AS user_num
         FROM app.c_app_course_taiji_app_daily_material
         WHERE cost_pos RLIKE  '抖音信息流下载|腾讯信息流下载' -- 暂时只拿投放账户为 抖下、腾讯信息流下载的
           AND cost_platform_name ='太极APP'
           AND cost_cat = '太极'
           AND d_date >= '2025-06-03'
         GROUP BY d_date, cost_ad_department, cost_id, ad_id, sucai_id
         ) a
         LEFT JOIN date_dim b
                   ON a.d_date >= b.start_date
                       AND a.d_date <= b.end_date
GROUP BY flag
       , b.period
       , ad_department
       , cost_id
       , ad_id
       , sucai_id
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
       ,sucai_id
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
           , t1.sucai_id
           , t1.cost_real       as adid_waste_cost
      from (select flag
                 , period
                 , ad_department
                 , cost_id
                 , ad_id
                 , sucai_id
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

insert overwrite table app.app_waste_monitor_period_material partition (dt = '${datebuf}')

select
 period
 ,cat
 ,ad_department
 ,platform_name
 ,pos
 ,agent
 ,cost_id
 ,ad_id
 ,sucai_id
 ,adid_waste_cost
from (select t1.period
           , t1.cat
           , t1.ad_department
           , t1.platform_name
           , t1.pos
           , t1.agent
           , t1.cost_id
           , t1.ad_id
           , t1.sucai_id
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
