--  同步1453

CREATE TABLE IF NOT EXISTS app.c_app_course_taiji_app_daily_ad
(


      d_date   date NULL COMMENT '日期',
    cost_cat varchar(200) NULL COMMENT '投放_品类',
    cost_ad_department varchar(19) NULL COMMENT '投放_投放部门',
    cost_platform_name varchar(21) NULL COMMENT '投放_渠道',
    cost_pos varchar(45) NULL COMMENT '投放_版位',
    h5_id VARCHAR(100) NULL COMMENT 'h5id',
    h5_owner_name varchar(9) NULL COMMENT 'h5归属人',
    h5_cat varchar(200) NULL COMMENT 'h5_品类',
    h5_ad_department varchar(19) NULL COMMENT 'h5_投放部门',
    h5_platform_name varchar(21) NULL COMMENT 'h5_渠道',
    h5_pos varchar(45) NULL COMMENT 'h5_版位',
    cost_id varchar(100) NULL COMMENT '账户',
    ad_id varchar(100) NULL COMMENT '计划'

   , cost                 FLOAT   null comment '账面消耗(元)'
    , cost_real            FLOAT   null comment '实际消耗(元)'
    , cost_real_weighted   FLOAT   null comment '加权实际消耗(元)'
    , compensation_cost    FLOAT   null comment '赔付金额(元)'
    , submit_num           INT     null comment '表单填写例子数(个)'
    , payment_num          INT     null comment '支付成功例子数(个)'
    , user_num             INT     null comment '例子数(个)'
    , wx_num               INT     null comment '加微例子数(个)'
    , collect_num          INT     null comment '填问卷例子数(个)'
    , pay_user_num         INT     null comment '购买正价课例子数(个)'
    , pay_num              FLOAT   null comment '正价课订单数(单)'
    , pay_sum              FLOAT   null comment '正价课GMV(元)'
    , roi                  FLOAT   null comment 'ROI=正价课GMV/实际支出'
    , roi_weighted         FLOAT   null comment '加权ROI=正价课GMV/加权实际支出'
    , conv_rate            FLOAT   null comment '转化率=正价课订单数/例子数(%)'
    , cac                  FLOAT   null comment 'CAC=实际支出/例子数(元/个)'
    , cac_weighted         FLOAT   null comment 'CAC=加权实际支出/例子数(元/个)'
    , wx_rate              FLOAT   null comment '加微率=加微例子数/例子数(%)'
    , wx_active_rate       FLOAT   null comment '主动加微率=主动加微例子数/例子数(%)'
    , collect_rate         FLOAT   null comment '问卷率=填问卷例子数/例子数(%)'
    , collect_active_rate  FLOAT   null comment '主动问卷率=主动填问卷例子数/例子数(%)'
    , ifcome0_rate         FLOAT   null comment '导学课到课率(%)'
    , ifok0_rate           FLOAT   null comment '导学课完课率(%)'
    , ifcome1_rate         FLOAT   null comment 'D1到课率(%)'
    , ifok1_rate           FLOAT   null comment 'D1完课率(%)'
    , ifcome2_rate         FLOAT   null comment 'D2到课率(%)'
    , ifok2_rate           FLOAT   null comment 'D2完课率(%)'
    , ifcome3_rate         FLOAT   null comment 'D3到课率(%)'
    , ifok3_rate           FLOAT   null comment 'D3完课率(%)'
    , ifcome4_rate         FLOAT   null comment 'D4到课率(%)'
    , ifok4_rate           FLOAT   null comment 'D4完课率(%)'
    , ifcome5_rate         FLOAT   null comment 'D5到课率(%)'
    , ifok5_rate           FLOAT   null comment 'D5完课率(%)'
    , wx_active_num        INT     null comment '主动加微例子数(个)'
    , collect_active_num   INT     null comment '主动填问卷例子数(个)'
    , ifcome0              INT     null comment '导学课到课例子数(个)'
    , ifok0                INT     null comment '导学课完课例子数(个)'
    , ifcome1              INT     null comment 'D1到课例子数(个)'
    , ifok1                INT     null comment 'D1完课例子数(个)'
    , ifcome2              INT     null comment 'D2到课例子数(个)'
    , ifok2                INT     null comment 'D2完课例子数(个)'
    , ifcome3              INT     null comment 'D3到课例子数(个)'
    , ifok3                INT     null comment 'D3完课例子数(个)'
    , ifcome4              INT     null comment 'D4到课例子数(个)'
    , ifok4                INT     null comment 'D4完课例子数(个)'
    , ifcome5              INT     null comment 'D5到课例子数(个)'
    , ifok5                INT     null comment 'D5完课例子数(个)'

) ENGINE = OLAP DUPLICATE KEY(d_date)  COMMENT '培训主题数仓-投放数据日报表' DISTRIBUTED BY HASH(d_date) BUCKETS 10 PROPERTIES (
    "replication_allocation" = "tag.location.default: 3",
    "storage_format" = "V2",
    "inverted_index_storage_format" = "V2",
    "in_memory" = "false",
    "compression" = "zstd"
);

delete from app.c_app_course_taiji_app_daily_ad where d_date >='${dateduf}';

INSERT INTO
    app.c_app_course_taiji_app_daily_ad
SELECT
    cast(d_date as date) as d_date
    , cost_cat
    , cost_ad_department
    , cost_platform_name
    , cost_pos
    , h5_id
    , h5_owner_name
    , h5_cat
    , h5_ad_department
    , h5_platform_name
    , h5_pos
    , cost_id
    , ad_id
    , cost
    , cost_real
    , cost_real_weighted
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
    , roi_weighted
    , conv_rate
    , cac
    , cac_weighted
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

FROM
    wuhan_hive.app.c_app_course_taiji_app_daily_ad
WHERE
-- dt <='2025-08-19'
    dt = '${datebuf}'
    ;