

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


--日期维表

DROP TABLE IF EXISTS date_dim;
CREATE TEMPORARY TABLE date_dim AS

SELECT CONCAT(SUBSTR(REGEXP_REPLACE(goods_period, '-', ''), 3, 8), '期') AS period
     , DATE_ADD(goods_period, -2)                                       AS start_date
     , DATE_ADD(goods_period, -1)                                       AS end_date

FROM (
         SELECT DISTINCT CONCAT_WS(
                                 '-',
                                 CONCAT('20', SUBSTR(goods_name, 2, 2)),
                                 SUBSTR(goods_name, 4, 2),
                                 SUBSTR(goods_name, 6, 2)) AS goods_period
         FROM dws.dws_sale_camping_user_day
         WHERE dt = DATE_SUB(CURRENT_DATE, 1)
           AND d_date >= '2025-06-03'
           AND goods_name RLIKE '太极养生功•5天训练营'
     ) a
;






insert overwrite table app.app_waste_monitor_period_adid partition (dt = '${datebuf}')

select
                b.period
              , a.cat
              , a.ad_department
              , a.platform_name
              , a.pos
              , a.agent
              , a.cost_id
              , a.ad_id
              , sum(a.adid_waste_cost) as adid_waste_cost
from (
-- 线索
         select
                '线索' as flag
              , date_id
              , cat
              , ad_department
              , platform_name
              , pos
              , agent
              , cost_id
              , ad_id
              , sum(adid_waste_cost) as adid_waste_cost
         from app.c_app_course_waste_monitor_adid_dashboard
         where dt = '${datebuf}'
           and grouptype = '11_日期x品类x投放部门x渠道x版位x代理x是否深转x账号x计划'
           and adid_waste_cost > 0
           and cost_id not rlike  '太极APP'
          and date_id >= '2025-06-03'
         group by date_id
                , cat
                , ad_department
                , platform_name
                , pos
                , agent
                , cost_id
                , ad_id
         union all

-- 太极APP
         select
                '下载' as flag
              , date_id
              , cat
              , ad_department
              , platform_name
              , pos
              , agent
              , cost_id
              , ad_id
              , sum(adid_waste_cost) as adid_waste_cost
         from app.c_app_course_taiji_app_waste_monitor_adid_dashboard
         where dt = '${datebuf}'
           and grouptype = '12_品类X日期X投放部门X渠道X版位X代理X账户X计划'
           and adid_waste_cost > 0
           and date_id >= '2025-06-03'
         group by date_id
                , cat
                , ad_department
                , platform_name
                , pos
                , agent
                , cost_id
                , ad_id
         )a
LEFT JOIN date_dim b
                         ON a.date_id >= b.start_date
                             AND a.date_id <= b.end_date
group by b.period, a.cat, a.ad_department, a.platform_name, a.pos, a.agent, a.cost_id, a.ad_id
;

