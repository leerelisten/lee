
CREATE TABLE IF NOT EXISTS app.app_course_daily_live_dashboard_repartition

(
    grouptype           int           null  COMMENT '分组类型',
    d_date               date         null  COMMENT '日期',
    cat                 varchar(100)  null  COMMENT '品类',
    ad_department       varchar(100)  null  COMMENT '投放部门',
    platform_name       varchar(100)  null  COMMENT '渠道',
    pos                 varchar(100)  null  COMMENT '版位',
    h5_id               varchar(100)  null  COMMENT 'H5ID',
    h5_owner_name       varchar(200)  null  COMMENT 'h5归属人',
    price               varchar(100)  null  COMMENT '价格',
    link_type_v2        varchar(200)  null  COMMENT '链路类型(新)',
    mobile              varchar(100)  null  COMMENT '收集手机号',
    agent               varchar(100)  null  COMMENT '代理',
    cost_id             varchar(200)  null  COMMENT '账户id',
    ad_id               varchar(100)  null  COMMENT '计划id',
    sucai_id            varchar(300)  null  COMMENT '素材id',
    sucai_name          varchar(1000) null  COMMENT '素材名称',
    cost                float         null  COMMENT '账面消耗(元)',
    cost_real           float         null  COMMENT '实际消耗(元)',
    compensation_cost   float         null  COMMENT '赔付金额(元)',
    submit_num          int           null  COMMENT '表单填写例子数(个)',
    payment_num         int           null  COMMENT '支付成功例子数(个)',
    user_num            int           null  COMMENT '例子数(个)',
    wx_num              int           null  COMMENT '加微例子数(个)',
    pay_num             float         null  COMMENT '正价课订单数(单)',
    pay_sum             float         null  COMMENT '正价课GMV(元)',
    roi                 float         null  COMMENT 'ROI=正价课GMV/实际支出',
    cac                 float         null  COMMENT '账面CAC(元/个)',
    cac_real            float         null  COMMENT '实际CAC(元/个)',
    conv_rate           float         null  COMMENT '转化率=正价课订单数/例子数(%)',
    wx_rate             float         null  COMMENT '加微率=加微例子数/例子数(%)',
    wx_active_rate      float         null  COMMENT '主动加微率=主动加微例子数/例子数(%)',
    collect_rate        float         null  COMMENT '问卷率=填问卷例子数/例子数(%)',
    collect_active_rate float         null  COMMENT '主动问卷率=主动填问卷例子数/例子数(%)',
    d0_come_rate        float         null  COMMENT '导学课到课率',
    d0_ok_rate          float         null  COMMENT '导学课完课率',
    d1_come_rate        float         null  COMMENT 'D1到课率',
    d1_ok_rate          float         null  COMMENT 'D1完课率',
    d2_come_rate        float         null  COMMENT 'D2到课率',
    d2_ok_rate          float         null  COMMENT 'D2完课率',
    d3_come_rate        float         null  COMMENT 'D3到课率',
    d3_ok_rate          float         null  COMMENT 'D3完课率',
    d4_come_rate        float         null  COMMENT 'D4到课率',
    d4_ok_rate          float         null  COMMENT 'D4完课率',
    d5_come_rate        float         null  COMMENT 'D5到课率',
    d5_ok_rate          float         null  COMMENT 'D5完课率',
    m_olduv_rate        float         null  COMMENT '重复例子占比(%)',
    m_olduv_rate30      float         null  COMMENT '重复例子占比(30天)(%)',
    roi_d4              float         null  COMMENT 'D4 ROI',
    roi_d8              float         null  COMMENT 'D8 ROI'
)ENGINE = OLAP DUPLICATE KEY(grouptype, d_date, cat)
    COMMENT '培训主题数仓-直播日报表-重新分区'
DISTRIBUTED BY HASH(d_date) BUCKETS 30
PROPERTIES (
"replication_allocation" = "tag.location.default: 3",
"storage_format" = "V2",
"inverted_index_storage_format" = "V2",
"in_memory"= "false",
"compression"="zstd"
);





TRUNCATE TABLE app.app_course_daily_live_dashboard_repartition;

INSERT INTO app.app_course_daily_live_dashboard_repartition
SELECT SUBSTRING_INDEX(grouptype, '_', 1) AS grouptype
     , d_date
     , cat
     , ad_department
     , platform_name
     , pos
     , h5_id
     , h5_owner_name
     , price
     , link_type_v2
     , mobile
     , agent
     , cost_id
     , ad_id
     , sucai_id
     , sucai_name
     , cost
     , cost_real
     , compensation_cost
     , submit_num
     , payment_num
     , user_num
     , wx_num
     , pay_num
     , pay_sum
     , roi
     , cac
     , cac_real
     , conv_rate
     , wx_rate
     , wx_active_rate
     , collect_rate
     , collect_active_rate
     , d0_come_rate
     , d0_ok_rate
     , d1_come_rate
     , d1_ok_rate
     , d2_come_rate
     , d2_ok_rate
     , d3_come_rate
     , d3_ok_rate
     , d4_come_rate
     , d4_ok_rate
     , d5_come_rate
     , d5_ok_rate
     , m_olduv_rate
     , m_olduv_rate30
     , roi_d4
     , roi_d8
FROM wuhan_hive.app.c_app_course_daily_live_dashboard_repartition
;

