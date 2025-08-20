
CREATE TABLE IF NOT EXISTS app.app_course_daily_ad_dashboard_repartition
(
    grouptype           int          null  COMMENT '分组类型',
    is_abroad           int          null  COMMENT '海内外',
    d_date              date         null  COMMENT '日期',
    cat                 varchar(30)  null  COMMENT '品类',
    ad_department       varchar(30)  null  COMMENT '投放部门',
    platform_name       varchar(50)  null  COMMENT '渠道',
    pos                 varchar(50)  null  COMMENT '版位',
    price               varchar(20)  null  COMMENT '价格',
    link_type_v2        varchar(100) null  COMMENT '链路类型(新)',
    mobile              varchar(100) null  COMMENT '收集手机号',
    agent               varchar(100) null  COMMENT '代理',
    cost_id             varchar(100) null  COMMENT '账户id',
    ad_id               varchar(100) null  COMMENT '计划id',
    cost                float        null  COMMENT '账面消耗(元)',
    cost_real           float        null  COMMENT '实际消耗(元)',
    compensation_cost    float       null  COMMENT '赔付金额(元)',
    submit_num          int          null  COMMENT '表单填写例子数(个)',
    payment_num         int          null  COMMENT '支付成功例子数(个)',
    user_num            int          null  COMMENT '例子数(个)',
    wx_num              int          null  COMMENT '加微例子数(个)',
    collect_num         int          null  COMMENT '填问卷例子数(个)',
    pay_user_num        int          null  COMMENT '购买正价课例子数(个)',
    pay_num             float        null  COMMENT '正价课订单数(单)',
    pay_sum             float        null  COMMENT '正价课GMV(元)',
    roi                 float        null  COMMENT 'ROI',
    conv_rate           float        null  COMMENT '转化率(%)',
    cac                 float        null  COMMENT 'CAC(元/个)',
    wx_rate             float        null  COMMENT '加微率(%)',
    wx_active_rate      float        null  COMMENT '主动加微率(%)',
    collect_rate        float        null  COMMENT '问卷率(%)',
    collect_active_rate float        null  COMMENT '主动问卷率(%)',
    ifcome0_rate        float        null  COMMENT '导学课到课率(%)',
    ifok0_rate          float        null  COMMENT '导学课完课率(%)',
    ifcome1_rate        float        null  COMMENT 'D1到课率(%)',
    ifok1_rate          float        null  COMMENT 'D1完课率(%)',
    ifcome2_rate        float        null  COMMENT 'D2到课率(%)',
    ifok2_rate          float        null  COMMENT 'D2完课率(%)',
    ifcome3_rate        float        null  COMMENT 'D3到课率(%)',
    ifok3_rate          float        null  COMMENT 'D3完课率(%)',
    ifcome4_rate        float        null  COMMENT 'D4到课率(%)',
    ifok4_rate          float        null  COMMENT 'D4完课率(%)',
    ifcome5_rate        float        null  COMMENT 'D5到课率(%)',
    ifok5_rate          float        null  COMMENT 'D5完课率(%)',
    wx_active_num       int          null  COMMENT '主动加微例子数(个)',
    collect_active_num  int          null  COMMENT '主动填问卷例子数(个)',
    ifcome0             int          null  COMMENT '导学课到课例子数(个)',
    ifok0               int          null  COMMENT '导学课完课例子数(个)',
    ifcome1             int          null  COMMENT 'D1到课例子数(个)',
    ifok1               int          null  COMMENT 'D1完课例子数(个)',
    ifcome2             int          null  COMMENT 'D2到课例子数(个)',
    ifok2               int          null  COMMENT 'D2完课例子数(个)',
    ifcome3             int          null  COMMENT 'D3到课例子数(个)',
    ifok3               int          null  COMMENT 'D3完课例子数(个)',
    ifcome4             int          null  COMMENT 'D4到课例子数(个)',
    ifok4               int          null  COMMENT 'D4完课例子数(个)',
    ifcome5             int          null  COMMENT 'D5到课例子数(个)',
    ifok5               int          null  COMMENT 'D5完课例子数(个)',
    r_value_d4          decimal(10, 6) null comment 'D4R值',
    r_value_d8          decimal(10, 6) null comment 'D8R值',
    r_value             decimal(10, 6) null comment 'R值'
) ENGINE = OLAP DUPLICATE KEY(grouptype,  is_abroad,d_date, cat)
    COMMENT '培训主题数仓-投放数据日报表-重新分区'
DISTRIBUTED BY HASH(d_date) BUCKETS 30
PROPERTIES (
"replication_allocation" = "tag.location.default: 3",
"storage_format" = "V2",
"inverted_index_storage_format" = "V2",
"in_memory"= "false",
"compression"="zstd"
);




TRUNCATE TABLE app.app_course_daily_ad_dashboard_repartition;

INSERT INTO app.app_course_daily_ad_dashboard_repartition
SELECT SUBSTRING_INDEX(grouptype, '_', 1) AS grouptype
     , IF(is_abroad = '海外', 1, 0)       AS is_abroad
     , d_date
     , cat
     , ad_department
     , platform_name
     , pos
     , price
     , link_type_v2
     , mobile
     , agent
     , cost_id
     , ad_id
     , cost
     , cost_real
     , compensation_cost
     , submit_num
     , payment_num
     , user_num
     , wx_num
     , collect_num
     , pay_user_num
     , pay_num
     , pay_sum
     , roi
     , conv_rate
     , cac
     , wx_rate
     , wx_active_rate
     , collect_rate
     , collect_active_rate
     , ifcome0_rate
     , ifok0_rate
     , ifcome1_rate
     , ifok1_rate
     , ifcome2_rate
     , ifok2_rate
     , ifcome3_rate
     , ifok3_rate
     , ifcome4_rate
     , ifok4_rate
     , ifcome5_rate
     , ifok5_rate
     , wx_active_num
     , collect_active_num
     , ifcome0
     , ifok0
     , ifcome1
     , ifok1
     , ifcome2
     , ifok2
     , ifcome3
     , ifok3
     , ifcome4
     , ifok4
     , ifcome5
     , ifok5
     , r_value_d4
     , r_value_d8
     , r_value
FROM wuhan_hive.app.c_app_course_daily_ad_dashboard_repartition

;