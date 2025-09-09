
-- 同步1457 培训项目-投放账户空耗监控看板
 
CREATE TABLE if not exists app.c_app_course_xiaotangsiyu_taiji_dashboard(
    
    week             varchar(50) COMMENT '时间区间',
    cat              varchar(50) COMMENT '品类',
    h5_id            varchar(50)  null COMMENT 'h5_id', 
    h5_owner_name    varchar(50)  null COMMENT 'h5归属人',
    title            varchar(100) null COMMENT '渠道来源',
    pos              varchar(50)  null COMMENT '版位',
    course           varchar(100) null COMMENT '课程',
    user_num        int   null COMMENT '人效=营收/有效例子数(元/人)',
    pay_num         float COMMENT '订单数(单)',
    pay_sum         float COMMENT '营收(元)',
    conv_rate       float COMMENT '转化率=订单数/有效例子数(%)',
    user_efficiency float COMMENT '人效=营收/有效例子数(元/人)',
    d_date           varchar(50) COMMENT '分区日期'

) ENGINE = OLAP DUPLICATE KEY(week, cat,h5_id)  COMMENT '培训项目-投放账户空耗监控看板' DISTRIBUTED BY HASH(week ) BUCKETS 10 PROPERTIES (
    "replication_allocation" = "tag.location.default: 3",
    "storage_format" = "V2",
    "inverted_index_storage_format" = "V2",
    "in_memory" = "false",
    "compression" = "zstd"
);



TRUNCATE TABLE app.c_app_course_xiaotangsiyu_taiji_dashboard;

INSERT INTO
    app.c_app_course_xiaotangsiyu_taiji_dashboard
SELECT

   week             
    ,cat             
    ,h5_id           
    ,h5_owner_name   
    ,title           
    ,pos             
    ,course          
    ,user_num       
    ,pay_num         
    ,pay_sum         
    ,conv_rate       
    ,user_efficiency 
    ,d_date
FROM
    wuhan_hive.app.c_app_course_xiaotangsiyu_taiji_dashboard
WHERE
    dt = '${datebuf}'
-- dt = '2025-09-07'
    ;
