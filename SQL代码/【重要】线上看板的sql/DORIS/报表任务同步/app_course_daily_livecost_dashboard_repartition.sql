CREATE TABLE IF NOT EXISTS internal.app.app_course_daily_livecost_dashboard_repartition
(
    d_date              date         NULL COMMENT '日期',
    grouptype           int          NULL COMMENT '分组',
    cat                 varchar(50)  NULL COMMENT '品类',
    ad_department_h5    varchar(100)  NULL COMMENT 'h5投放部门',
    ad_department_cost  varchar(100)  NULL COMMENT '账户投放部门',
    platform_name       varchar(50)  NULL COMMENT '渠道',
    pos                 varchar(50)  NULL COMMENT '版位',
    h5_id               varchar(50)  NULL COMMENT 'H5ID',
    h5_owner_name       varchar(50)  NULL COMMENT 'h5归属人',
    price               varchar(100)  NULL COMMENT '价格',
    link_type_v2        varchar(100)  NULL COMMENT '链路类型(新)',
    mobile              varchar(100)  NULL COMMENT '收集手机号',
    agent               varchar(100) NULL COMMENT '代理',
    cost_id             varchar(100) NULL COMMENT '账户id',
    cost                float        NULL COMMENT '账面消耗(元)',
    cost_real           float        NULL COMMENT '实际消耗(元)',
    compensation_cost   float        NULL COMMENT '赔付金额(元)',
    submit_num          int          NULL COMMENT '表单填写例子数(个)',
    payment_num         int          NULL COMMENT '支付成功例子数(个)',
    user_num            int          NULL COMMENT '例子数(个)',
    wx_num              int          NULL COMMENT '加微例子数(个)',
    collect_num         int          NULL COMMENT '填问卷例子数(个)',
    pay_num_D4          float        NULL COMMENT 'D4正价课订单数(单)',
    pay_sum_D4          float        NULL COMMENT 'D4正价课GMV(元)',
    roi_D4              float        NULL COMMENT 'ROI_D4',
    pay_num_D8          float        NULL COMMENT 'D8正价课订单数(单)',
    pay_sum_D8          float        NULL COMMENT 'D8正价课GMV(元)',
    roi_D8              float        NULL COMMENT 'ROI_D8',
    cac                 float        NULL COMMENT '账面CAC(元/个)',
    cac_real            float        NULL COMMENT '实际CAC(元/个)',
    conv_rate           float        NULL COMMENT '转化率=正价课订单数/例子数(%)',
    wx_rate             float        NULL COMMENT '加微率=加微例子数/例子数(%)',
    wx_active_rate      float        NULL COMMENT '主动加微率=主动加微例子数/例子数(%)',
    collect_rate        float        NULL COMMENT '问卷率=填问卷例子数/例子数(%)',
    collect_active_rate float        NULL COMMENT '主动问卷率=主动填问卷例子数/例子数(%)',
    d0_come_rate        float        NULL COMMENT '导学课到课率',
    d0_ok_rate          float        NULL COMMENT '导学课完课率',
    d1_come_rate        float        NULL COMMENT 'D1到课率',
    d1_ok_rate          float        NULL COMMENT 'D1完课率',
    d2_come_rate        float        NULL COMMENT 'D2到课率',
    d2_ok_rate          float        NULL COMMENT 'D2完课率',
    d3_come_rate        float        NULL COMMENT 'D3到课率',
    d3_ok_rate          float        NULL COMMENT 'D3完课率',
    d4_come_rate        float        NULL COMMENT 'D4到课率',
    d4_ok_rate          float        NULL COMMENT 'D4完课率',
    d5_come_rate        float        NULL COMMENT 'D5到课率',
    d5_ok_rate          float        NULL COMMENT 'D5完课率',
    m_olduv_rate        float        NULL COMMENT '重复例子占比(%)',
    m_olduv_rate30      float        NULL COMMENT '重复例子占比(30天)(%)',
    wx_active_num       int          NULL COMMENT '主动加微例子数(个)',
    collect_active_num  int          NULL COMMENT '主动填问卷例子数(个)',
    ifcome0             int          NULL COMMENT '导学课到课例子数(个)',
    ifok0               int          NULL COMMENT '导学课完课例子数(个)',
    ifcome1             int          NULL COMMENT 'D1到课例子数(个)',
    ifok1               int          NULL COMMENT 'D1完课例子数(个)',
    ifcome2             int          NULL COMMENT 'D2到课例子数(个)',
    ifok2               int          NULL COMMENT 'D2完课例子数(个)',
    ifcome3             int          NULL COMMENT 'D3到课例子数(个)',
    ifok3               int          NULL COMMENT 'D3完课例子数(个)',
    ifcome4             int          NULL COMMENT 'D4到课例子数(个)',
    ifok4               int          NULL COMMENT 'D4完课例子数(个)',
    ifcome5             int          NULL COMMENT 'D5到课例子数(个)',
    ifok5               int          NULL COMMENT 'D5完课例子数(个)',
    olduser_num         int          NULL COMMENT '重复例子(历史至今)(个)',
    olduser_num30       int          NULL COMMENT '重复例子(30天)(个)'
) ENGINE = OLAP DUPLICATE KEY(d_date,grouptype,cat)
COMMENT '培训主题数仓-账户粒度直播日报表-重新分区'
DISTRIBUTED BY HASH(d_date) BUCKETS 10
PROPERTIES (
"replication_allocation" = "tag.location.default: 3",
"storage_format" = "V2",
"inverted_index_storage_format" = "V2",
"in_memory"= "false",
"compression"="zstd"
);

TRUNCATE TABLE internal.app.app_course_daily_livecost_dashboard_repartition;

INSERT INTO internal.app.app_course_daily_livecost_dashboard_repartition
SELECT cast(d_date as date) d_date
      ,SUBSTRING_INDEX(grouptype, '_', 1) AS grouptype
      ,cat
      ,ad_department_h5
      ,ad_department_cost
      ,platform_name
      ,pos
      ,h5_id
      ,h5_owner_name
      ,price
      ,link_type_v2
      ,mobile
      ,agent
      ,cost_id
      ,cost
      ,cost_real
      ,compensation_cost
      ,submit_num
      ,payment_num
      ,user_num
      ,wx_num
      ,collect_num
      ,pay_num_D4
      ,pay_sum_D4
      ,roi_D4
      ,pay_num_D8
      ,pay_sum_D8
      ,roi_D8
      ,cac
      ,cac_real
      ,conv_rate
      ,wx_rate
      ,wx_active_rate
      ,collect_rate
      ,collect_active_rate
      ,d0_come_rate
      ,d0_ok_rate
      ,d1_come_rate
      ,d1_ok_rate
      ,d2_come_rate
      ,d2_ok_rate
      ,d3_come_rate
      ,d3_ok_rate
      ,d4_come_rate
      ,d4_ok_rate
      ,d5_come_rate
      ,d5_ok_rate
      ,m_olduv_rate
      ,m_olduv_rate30
      ,wx_active_num
      ,collect_active_num
      ,ifcome0
      ,ifok0
      ,ifcome1
      ,ifok1
      ,ifcome2
      ,ifok2
      ,ifcome3
      ,ifok3
      ,ifcome4
      ,ifok4
      ,ifcome5
      ,ifok5
      ,olduser_num
      ,olduser_num30
FROM wuhan_hive.app.c_app_course_daily_livecost_dashboard_repartition;


