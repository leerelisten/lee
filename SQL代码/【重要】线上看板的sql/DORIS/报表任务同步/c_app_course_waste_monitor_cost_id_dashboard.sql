
-- 同步1457 培训项目-投放账户空耗监控看板

CREATE TABLE IF NOT EXISTS internal.app.c_app_course_waste_monitor_cost_id_dashboard(
  grouptype int null COMMENT '分组类型',
  date_month DATE NULL COMMENT '月份',   
  date_id varchar(10) COMMENT '日期',   
  cat varchar(100) COMMENT '分类', 
  ad_department varchar(50) COMMENT '投放部门', 
  platform_name varchar(50) COMMENT '渠道', 
  pos varchar(50) COMMENT '版位', 
  agent varchar(50) COMMENT '代理', 
  if_sz varchar(10) COMMENT '是否深转', 
  cost_id varchar(100) COMMENT '账户', 
  costid_cost_real float COMMENT '正常账户消耗（元）', 
  costid_waste_cost float COMMENT '空耗账户消耗（元）', 
  costid_waste_rate decimal(19,2) COMMENT '账户空耗金额占比（%）', 
  cost_id_cnt int COMMENT '所有账户数（个）', 
  waste_cost_id_cnt int COMMENT '空耗账户数（个）', 
  waste_cost_id_rate decimal(19,2) COMMENT '空耗账户数占比（%）' ,
  d_date DATE NULL COMMENT '分区日期'

) ENGINE = OLAP DUPLICATE KEY(grouptype, date_month, date_id)  COMMENT '培训项目-投放账户空耗监控看板' DISTRIBUTED BY HASH(date_month ) BUCKETS 10 PROPERTIES (
    "replication_allocation" = "tag.location.default: 3",
    "storage_format" = "V2",
    "inverted_index_storage_format" = "V2",
    "in_memory" = "false",
    "compression" = "zstd"
);



TRUNCATE TABLE app.c_app_course_waste_monitor_cost_id_dashboard;

INSERT INTO
    app.c_app_course_waste_monitor_cost_id_dashboard
SELECT

   SUBSTRING_INDEX(grouptype, '_', 1) AS grouptype
   ,DATE_FORMAT(
        CONCAT( date_month
            ,'-01'       
        ),
        'yyyy-MM-dd'
    ) AS date_month     
    ,date_id
    ,cat
    ,ad_department
    ,platform_name
    ,pos
    ,agent
    ,if_sz
    ,cost_id
    ,costid_cost_real
    ,costid_waste_cost
    ,costid_waste_rate
    ,cost_id_cnt
    ,waste_cost_id_cnt
    ,waste_cost_id_rate
    ,d_date

FROM
    wuhan_hive.app.c_app_course_waste_monitor_cost_id_dashboard
WHERE
    dt = '${datebuf}'
-- dt = '2025-09-07'
    ;
