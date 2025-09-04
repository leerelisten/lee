CREATE TABLE IF NOT EXISTS app.app_course_taiji_app_waste_monitor_adid_dashboard

(
    grouptype                int           null COMMENT '分组类型',
    date_id                  date          null COMMENT '日期',
    date_month               varchar(100)  null COMMENT '月份',
    cat                      varchar(100)  null COMMENT '分类',
    ad_department            varchar(100)  null COMMENT '投放部门',
    platform_name            varchar(100)  null COMMENT '渠道',
    pos                      varchar(100)  null COMMENT '版位',
    agent                    varchar(1000) null COMMENT '代理',
    cost_id                  varchar(100)  null COMMENT '账户',
    ad_id                    varchar(100)  null COMMENT '计划',
    adid_cost_real           FLOAT         null COMMENT '正常计划消耗(元)',
    adid_cost_real_weighted  FLOAT         null COMMENT '加权_正常计划消耗(元)',
    adid_waste_cost          FLOAT         null COMMENT '空耗计划消耗(元)',
    adid_waste_cost_weighted FLOAT         null COMMENT '加权_空耗计划消耗(元)',
    adid_waste_rate          FLOAT         null COMMENT '计划空耗金额占比(%)', -- 加权的空耗/加权实际消耗
    ad_id_cnt                INT           null COMMENT '所有计划数(个)',
    waste_ad_id_cnt          INT           null COMMENT '空耗计划数(个)',
    waste_ad_id_rate         FLOAT         null COMMENT '空耗计划数占比(%)'
)ENGINE = OLAP DUPLICATE KEY(grouptype, date_id,date_month, cat)
    COMMENT '培训主题数仓-投放数据日报表-重新分区'
DISTRIBUTED BY HASH(date_id) BUCKETS 30
PROPERTIES (
"replication_allocation" = "tag.location.default: 3",
"storage_format" = "V2",
"inverted_index_storage_format" = "V2",
"in_memory"= "false",
"compression"="zstd"
);


select
    *
from app.app_course_taiji_app_waste_monitor_adid_dashboard;

TRUNCATE TABLE app.app_course_taiji_app_waste_monitor_adid_dashboard;

INSERT INTO app.app_course_taiji_app_waste_monitor_adid_dashboard
SELECT SUBSTRING_INDEX(grouptype, '_', 1) AS grouptype
     , date_id
     , date_month
     , cat
     , ad_department
     , platform_name
     , pos
     , agent
     , cost_id
     , ad_id
     , adid_cost_real
     , adid_cost_real_weighted
     , adid_waste_cost
     , adid_waste_cost_weighted
     , adid_waste_rate
     , ad_id_cnt
     , waste_ad_id_cnt
     , waste_ad_id_rate
FROM wuhan_hive.app.c_app_course_taiji_app_waste_monitor_adid_dashboard
where dt = '2025-09-04'
;


SELECT SUBSTRING_INDEX(grouptype, '_', 1) AS grouptype
     , date_id
     , date_month
     , cat
     , ad_department
     , platform_name
     , pos
     , agent
     , cost_id
     , ad_id
     , adid_cost_real
     , adid_cost_real_weighted
     , adid_waste_cost
     , adid_waste_cost_weighted
     , adid_waste_rate
     , ad_id_cnt
     , waste_ad_id_cnt
     , waste_ad_id_rate
FROM wuhan_hive.app.c_app_course_taiji_app_waste_monitor_adid_dashboard
where dt = '2025-09-04'
;