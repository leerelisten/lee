
-- 同步 1456 到新BI
CREATE TABLE if not exists app.c_app_course_waste_monitor_adid_dashboard(
     grouptype int null COMMENT '分组类型',
     date_month DATE NULL COMMENT '月份',   
     date_id varchar(10) NULL COMMENT '日期',   
     cat varchar(100) NULL COMMENT '分类', 
     ad_department varchar(50) NULL COMMENT '投放部门', 
     platform_name varchar(50) NULL COMMENT '渠道', 
     pos varchar(50) NULL COMMENT '版位', 
     agent varchar(50) NULL COMMENT '代理', 
     if_sz varchar(10) NULL COMMENT '是否深转', 
     cost_id varchar(100) NULL COMMENT '账户', 
     ad_id   varchar(100) NULL  COMMENT '计划',
     adid_cost_real     float NULL  COMMENT '正常计划消耗(元)',
     adid_waste_cost    float NULL  COMMENT '空耗计划消耗(元)',
     adid_waste_rate    DECIMAL(19, 2) NULL  COMMENT '计划空耗金额占比(%)',
     ad_id_cnt          INT NULL  COMMENT '所有计划数(个)',
     waste_ad_id_cnt    INT NULL  COMMENT '空耗计划数(个)',
     waste_ad_id_rate   DECIMAL(19, 2) NULL  COMMENT '空耗计划数占比(%)',
     d_date DATE NULL COMMENT '分区日期'

) ENGINE = OLAP DUPLICATE KEY(grouptype, date_month, date_id)  COMMENT '培训项目-投放计划空耗监控看板' DISTRIBUTED BY HASH(date_month ) BUCKETS 10 PROPERTIES (
    "replication_allocation" = "tag.location.default: 3",
    "storage_format" = "V2",
    "inverted_index_storage_format" = "V2",
    "in_memory" = "false",
    "compression" = "zstd"
);


TRUNCATE TABLE app.c_app_course_waste_monitor_adid_dashboard;

INSERT INTO
    app.c_app_course_waste_monitor_adid_dashboard
SELECT
    SUBSTRING_INDEX(grouptype, '_', 1) AS grouptype
   ,DATE_FORMAT(
        CONCAT( date_month
            ,'-01'       
        ),
        'yyyy-MM-dd'
    ) AS date_month     
    ,a.date_id
    ,a.cat
    ,a.ad_department
    ,a.platform_name
    ,a.pos
    ,a.agent
    ,a.if_sz
    ,a.cost_id
    ,a.ad_id
    ,a.adid_cost_real   
    ,a.adid_waste_cost  
    ,a.adid_waste_rate  
    ,a.ad_id_cnt        
    ,a.waste_ad_id_cnt  
    ,a.waste_ad_id_rate
    ,a.d_date
from wuhan_hive.app.c_app_course_waste_monitor_adid_dashboard a
-- where dt = '${datebuf}'
where dt = '2025-09-08'
;