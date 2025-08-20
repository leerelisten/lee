CREATE TABLE IF NOT EXISTS internal.app.app_course_period_sale_deliver_adid_dashboard
(
    grouptype           int            NULL COMMENT '分组类型',
    period_date         date           NULL COMMENT '期次日期',
    is_abroad           int            NULL COMMENT '海外/国内',
    cat                 varchar(50)    NULL COMMENT '品类',
    d_date              date           NULL COMMENT '日期',
    goods_name          varchar(100)   NULL COMMENT '期次',
    ad_department       varchar(50)    NULL COMMENT '投放部门',
    platform_name       varchar(50)    NULL COMMENT '渠道',
    pos                 varchar(50)    NULL COMMENT '版位',
    department          varchar(50)    NULL COMMENT '部门',
    user_group          varchar(50)    NULL COMMENT '组',
    sales_name          varchar(50)    NULL COMMENT '销售',
    sales_sop_type      varchar(50)    NULL COMMENT 'AI销售SOP类型',
    cost_id             varchar(100)   NULL COMMENT '账户',
    ad_id               varchar(100)   NULL COMMENT '计划id',
    cost                float          NULL COMMENT '账面消耗(元)',
    cost_real           float          NULL COMMENT '实际消耗(元)',
    compensation_cost   float          NULL COMMENT '赔付金额(元)',
    user_num            int            NULL COMMENT '例子数(个)',
    wx_num              int            NULL COMMENT '加微例子数(个)',
    collect_num         int            NULL COMMENT '填问卷例子数(个)',
    wx_active_num       int            NULL COMMENT '主动加微例子数(个)',
    collect_active_num  int            NULL COMMENT '主动填问卷例子数(个)',
    payment_num         int            NULL COMMENT '支付成功例子数(个)',
    interest_num        int            NULL COMMENT '太极兴趣度例子数(个)',
    influence_num       int            NULL COMMENT '太极紧迫度例子数(个)',
    sex_num             int            NULL COMMENT '太极女性例子数(个)',
    age_num             int            NULL COMMENT '太极45岁以上例子数(个)',
    pay_num_D4          float          NULL COMMENT 'D4正价课订单数(单)',
    pay_sum_D4          float          NULL COMMENT 'D4正价课GMV(元)',
    pay_num_D4_24h      float          NULL COMMENT 'D4正价课订单数(单)(24H)',
    pay_sum_D4_24h      float          NULL COMMENT 'D4正价课GMV(24H)',
    pay_num_D5          float          NULL COMMENT 'D5正价课订单数(单)',
    pay_sum_D5          float          NULL COMMENT 'D5正价课GMV(元)',
    pay_num_D6          float          NULL COMMENT 'D6正价课订单数(单)',
    pay_sum_D6          float          NULL COMMENT 'D6正价课GMV(元)',
    roi_D4              float          NULL COMMENT 'D4ROI',
    roi_D5              float          NULL COMMENT 'D5ROI',
    roi_D6              float          NULL COMMENT 'D6ROI',
    pay_num_D7          float          NULL COMMENT 'D7正价课订单数(单)',
    pay_sum_D7          float          NULL COMMENT 'D7正价课GMV(元)',
    pay_num_D8          float          NULL COMMENT 'D8正价课订单数(单)',
    pay_sum_D8          float          NULL COMMENT 'D8正价课GMV(元)',
    pay_num_D14         float          NULL COMMENT 'D14正价课订单数(单)',
    pay_sum_D14         float          NULL COMMENT 'D14正价课GMV(元)',
    pay_user_num        int            NULL COMMENT '购买正价课例子数(个)',
    pay_num             float          NULL COMMENT '正价课订单数(单)',
    pay_sum             float          NULL COMMENT '正价课GMV(元)',
    roi_D7              float          NULL COMMENT 'D7ROI',
    roi_D8              float          NULL COMMENT 'D8ROI',
    roi_D14             float          NULL COMMENT 'D14ROI',
    roi                 float          NULL COMMENT 'ROI',
    conv_rate           float          NULL COMMENT '转化率(%)',
    cac                 float          NULL COMMENT 'CAC(元/个)',
    wx_rate             float          NULL COMMENT '加微率(%)',
    wx_active_rate      float          NULL COMMENT '主动加微率(%)',
    collect_rate        float          NULL COMMENT '问卷率(%)',
    collect_active_rate float          NULL COMMENT '主动问卷率(%)',
    ifcome0_rate        float          NULL COMMENT '导学课到课率(%)',
    ifok0_rate          float          NULL COMMENT '导学课完课率(%)',
    ifcome1_rate        float          NULL COMMENT 'D1到课率(%)',
    ifok1_rate          float          NULL COMMENT 'D1完课率(%)',
    ifcome2_rate        float          NULL COMMENT 'D2到课率(%)',
    ifok2_rate          float          NULL COMMENT 'D2完课率(%)',
    ifcome3_rate        float          NULL COMMENT 'D3到课率(%)',
    ifok3_rate          float          NULL COMMENT 'D3完课率(%)',
    ifcome4_rate        float          NULL COMMENT 'D4到课率(%)',
    ifok4_rate          float          NULL COMMENT 'D4完课率(%)',
    ifcome5_rate        float          NULL COMMENT 'D5到课率(%)',
    ifok5_rate          float          NULL COMMENT 'D5完课率(%)',
    ifcome0             int            NULL COMMENT '导学课到课例子数(个)',
    ifok0               int            NULL COMMENT '导学课完课例子数(个)',
    ifcome1             int            NULL COMMENT 'D1到课例子数(个)',
    ifok1               int            NULL COMMENT 'D1完课例子数(个)',
    ifcome2             int            NULL COMMENT 'D2到课例子数(个)',
    ifok2               int            NULL COMMENT 'D2完课例子数(个)',
    ifcome3             int            NULL COMMENT 'D3到课例子数(个)',
    ifok3               int            NULL COMMENT 'D3完课例子数(个)',
    ifcome4             int            NULL COMMENT 'D4到课例子数(个)',
    ifok4               int            NULL COMMENT 'D4完课例子数(个)',
    ifcome5             int            NULL COMMENT 'D5到课例子数(个)',
    ifok5               int            NULL COMMENT 'D5完课例子数(个)',
    m_olduv_rate        float          NULL COMMENT '重复例子占比(%)',
    m_olduv_rate30      float          NULL COMMENT '重复例子占比(30天)(%)'
) ENGINE = OLAP DUPLICATE KEY(grouptype, period_date, is_abroad, cat)
COMMENT '投放计划&销售期次看板'
DISTRIBUTED BY HASH(period_date) BUCKETS 10
PROPERTIES (
"replication_allocation" = "tag.location.default: 3",
"storage_format" = "V2",
"inverted_index_storage_format" = "V2",
"in_memory"= "false",
"compression"="zstd"
);

TRUNCATE TABLE internal.app.app_course_period_sale_deliver_adid_dashboard;

INSERT INTO internal.app.app_course_period_sale_deliver_adid_dashboard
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
     , department
     , user_group
     , sales_name
     , sales_sop_type
     , cost_id
     , ad_id
     , cost
     , cost_real
     , compensation_cost
     , user_num
     , wx_num
     , collect_num
     , wx_active_num
     , collect_active_num
     , payment_num
     , interest_num
     , influence_num
     , sex_num
     , age_num
     , pay_num_D4
     , pay_sum_D4
     , pay_num_D4_24h
     , pay_sum_D4_24h
     , pay_num_D5
     , pay_sum_D5
     , pay_num_D6
     , pay_sum_D6
     , roi_D4
     , roi_D5
     , roi_D6
     , pay_num_D7
     , pay_sum_D7
     , pay_num_D8
     , pay_sum_D8
     , pay_num_D14
     , pay_sum_D14
     , pay_user_num
     , pay_num
     , pay_sum
     , roi_D7
     , roi_D8
     , roi_D14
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
FROM wuhan_hive.app.c_app_course_period_sale_deliver_adid_dashboard
WHERE dt = '${datebuf}';


