CREATE TABLE IF NOT EXISTS internal.app.app_course_period_adid_dashboard
(
    grouptype            int            NULL COMMENT '分组类型',
    period_date          date           NULL COMMENT '期次日期',
    is_abroad            int            NULL COMMENT '海外/国内',
    cat                  varchar(50)    NULL COMMENT '品类',
    d_date               date           NULL COMMENT '日期',
    goods_name           varchar(100)   NULL COMMENT '期次',
    ad_department        varchar(50)    NULL COMMENT '投放部门',
    platform_name        varchar(50)    NULL COMMENT '渠道',
    pos                  varchar(50)    NULL COMMENT '版位',
    h5_id                varchar(50)    NULL COMMENT 'h5id',
    h5_owner_name        varchar(50)    NULL COMMENT 'h5归属人',
    price                varchar(50)    NULL COMMENT '价格',
    link_type_v2         varchar(50)    NULL COMMENT '链路类型(新)',
    mobile               varchar(50)    NULL COMMENT '收集手机号',
    cost_id              varchar(100)    NULL COMMENT '账户',
    ad_id                varchar(100)    NULL COMMENT '计划',
    cost                 float          NULL COMMENT '账面消耗(元)',
    cost_real            float          NULL COMMENT '实际消耗(元)',
    compensation_cost    float          NULL COMMENT '赔付金额(元)',
    submit_num           int            NULL COMMENT '表单填写例子数(个)',
    payment_num          int            NULL COMMENT '支付成功例子数(个)',
    user_num             int            NULL COMMENT '例子数(个)',
    wx_num               int            NULL COMMENT '加微例子数(个)',
    collect_num          int            NULL COMMENT '填问卷例子数(个)',
    get_ticket_num       int            NULL COMMENT '领劵例子数(个)',
    pay_num_D4           float          NULL COMMENT 'D4正价课订单数(单)',
    pay_sum_D4           float          NULL COMMENT 'D4正价课GMV(元)',
    roi_D4               float          NULL COMMENT 'D4ROI',
    pay_num_D5           float          NULL COMMENT 'D5正价课订单数(单)',
    pay_sum_D5           float          NULL COMMENT 'D5正价课GMV(元)',
    pay_num_D7           float          NULL COMMENT 'D7正价课订单数(单)',
    pay_sum_D7           float          NULL COMMENT 'D7正价课GMV(元)',
    pay_num_D8           float          NULL COMMENT 'D8正价课订单数(单)',
    pay_sum_D8           float          NULL COMMENT 'D8正价课GMV(元)',
    pay_num_D9           float          NULL COMMENT 'D9正价课订单数(单)',
    pay_sum_D9           float          NULL COMMENT 'D9正价课GMV(元)',
    pay_num_D14          float          NULL COMMENT 'D14正价课订单数(单)',
    pay_sum_D14          float          NULL COMMENT 'D14正价课GMV(元)',
    pay_user_num         int            NULL COMMENT '购买正价课例子数(个)',
    pay999_user_num      int            NULL COMMENT '购买999正价课例子数(个)',
    pay1980_user_num     int            NULL COMMENT '购买1980正价课例子数(个)',
    pay_num              float          NULL COMMENT '正价课订单数(单)',
    pay_sum              float          NULL COMMENT '正价课GMV(元)',
    roi_D5               float          NULL COMMENT 'D5ROI',
    roi_D7               float          NULL COMMENT 'D7ROI',
    roi_D8               float          NULL COMMENT 'D8ROI',
    roi_D9               float          NULL COMMENT 'D9ROI',
    roi_D14              float          NULL COMMENT 'D14ROI',
    roi                  float          NULL COMMENT 'ROI',
    conv_rate            float          NULL COMMENT '转化率(%)',
    cac                  float          NULL COMMENT 'CAC(元/个)',
    wx_rate              float          NULL COMMENT '加微率(%)',
    wx_active_rate       float          NULL COMMENT '主动加微率(%)',
    collect_rate         float          NULL COMMENT '问卷率(%)',
    collect_active_rate  float          NULL COMMENT '主动问卷率(%)',
    get_ticket_rate      float          NULL COMMENT '领劵率(%)',
    get_ticket_conv_rate float          NULL COMMENT '领劵转化率(%)',
    ifcome0_rate         float          NULL COMMENT '导学课到课率(%)',
    ifok0_rate           float          NULL COMMENT '导学课完课率(%)',
    ifcome1_rate         float          NULL COMMENT 'D1到课率(%)',
    ifok1_rate           float          NULL COMMENT 'D1完课率(%)',
    ifcome2_rate         float          NULL COMMENT 'D2到课率(%)',
    ifok2_rate           float          NULL COMMENT 'D2完课率(%)',
    ifcome3_rate         float          NULL COMMENT 'D3到课率(%)',
    ifok3_rate           float          NULL COMMENT 'D3完课率(%)',
    ifcome4_rate         float          NULL COMMENT 'D4到课率(%)',
    ifok4_rate           float          NULL COMMENT 'D4完课率(%)',
    ifcome5_rate         float          NULL COMMENT 'D5到课率(%)',
    ifok5_rate           float          NULL COMMENT 'D5完课率(%)',
    wx_active_num        int            NULL COMMENT '主动加微例子数(个)',
    collect_active_num   int            NULL COMMENT '主动填问卷例子数(个)',
    ifcome0              int            NULL COMMENT '导学课到课例子数(个)',
    ifok0                int            NULL COMMENT '导学课完课例子数(个)',
    ifcome1              int            NULL COMMENT 'D1到课例子数(个)',
    ifok1                int            NULL COMMENT 'D1完课例子数(个)',
    ifcome2              int            NULL COMMENT 'D2到课例子数(个)',
    ifok2                int            NULL COMMENT 'D2完课例子数(个)',
    ifcome3              int            NULL COMMENT 'D3到课例子数(个)',
    ifok3                int            NULL COMMENT 'D3完课例子数(个)',
    ifcome4              int            NULL COMMENT 'D4到课例子数(个)',
    ifok4                int            NULL COMMENT 'D4完课例子数(个)',
    ifcome5              int            NULL COMMENT 'D5到课例子数(个)',
    ifok5                int            NULL COMMENT 'D5完课例子数(个)',
    m_olduv_rate         float          NULL COMMENT '重复例子占比(%)',
    m_olduv_rate30       float          NULL COMMENT '重复例子占比(30天)(%)',
    pay_num_d3           int            NULL COMMENT 'D3正价课订单数(单)',
    pay_sum_d3           int            NULL COMMENT 'D3正价课GMV(元)',
    roi_d3               decimal(10, 6) NULL COMMENT 'D3ROI',
    pay_num_d6           int            NULL COMMENT 'D6正价课订单数(单)',
    pay_sum_d6           int            NULL COMMENT 'D6正价课GMV(元)',
    roi_d6               decimal(10, 6) NULL COMMENT 'D6ROI',
    pay_num_d10          int            NULL COMMENT 'D10正价课订单数(单)',
    pay_sum_d10          int            NULL COMMENT 'D10正价课GMV(元)',
    roi_d10              decimal(10, 6) NULL COMMENT 'D10ROI',
    process_type         varchar(50)    NULL COMMENT 'AI/人工'
) ENGINE = OLAP DUPLICATE KEY(grouptype, period_date, is_abroad, cat)
COMMENT '培训主题数仓-投放计划期次报表'
DISTRIBUTED BY HASH(period_date) BUCKETS 10
PROPERTIES (
"replication_allocation" = "tag.location.default: 3",
"storage_format" = "V2",
"inverted_index_storage_format" = "V2",
"in_memory"= "false",
"compression"="zstd"
);

TRUNCATE TABLE internal.app.app_course_period_adid_dashboard;
-- select * from internal.app.app_course_period_adid_dashboard;
INSERT INTO internal.app.app_course_period_adid_dashboard
SELECT SUBSTRING_INDEX(grouptype, '_', 1) AS grouptype
     , DATE_FORMAT(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-', SUBSTR(goods_name, 6, 2)),
                   'yyyy-MM-dd')          AS period_date
     , IF(is_abroad = '海外', 1, 0)       AS is_abroad
     , cat
     , d_date
     , goods_name
     , ad_department
     , platform_name
     , pos
     , h5_id
     , h5_owner_name
     , price
     , link_type_v2
     , mobile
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
     , get_ticket_num
     , pay_num_D4
     , pay_sum_D4
     , roi_D4
     , pay_num_D5
     , pay_sum_D5
     , pay_num_D7
     , pay_sum_D7
     , pay_num_D8
     , pay_sum_D8
     , pay_num_D9
     , pay_sum_D9
     , pay_num_D14
     , pay_sum_D14
     , pay_user_num
     , pay999_user_num
     , pay1980_user_num
     , pay_num
     , pay_sum
     , roi_D5
     , roi_D7
     , roi_D8
     , roi_D9
     , roi_D14
     , roi
     , conv_rate
     , cac
     , wx_rate
     , wx_active_rate
     , collect_rate
     , collect_active_rate
     , get_ticket_rate
     , get_ticket_conv_rate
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
     , m_olduv_rate
     , m_olduv_rate30
     , pay_num_d3
     , pay_sum_d3
     , roi_d3
     , pay_num_d6
     , pay_sum_d6
     , roi_d6
     , pay_num_d10
     , pay_sum_d10
     , roi_d10
     , process_type
FROM wuhan_hive.app.c_app_course_period_adid_dashboard
WHERE dt = '${datebuf}';


