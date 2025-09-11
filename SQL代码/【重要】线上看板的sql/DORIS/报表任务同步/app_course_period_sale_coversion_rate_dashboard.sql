CREATE TABLE IF NOT EXISTS app.app_course_period_sale_coversion_rate_dashboard
(
    grouptype              int COMMENT '分组类型',
    period_date            date        NULL COMMENT '期次日期',
    is_abroad              int         NULL COMMENT '海外/国内',
    cat                    varchar(18) NULL COMMENT '品类',
    d_date                 date COMMENT '日期',
    goods_name             varchar(100) COMMENT '期次',
    ad_department          varchar(50) COMMENT '投放部门',
    platform_name          varchar(50) COMMENT '渠道',
    pos                    varchar(80) COMMENT '版位',
    group_sales_department varchar(50) COMMENT '集团账号部门',
    group_sales_user_group varchar(50) COMMENT '集团账号组',
    group_sales_account    varchar(50) COMMENT '集团账号',
    department             varchar(50) COMMENT '部门',
    user_group             varchar(50) COMMENT '组',
    sales_name             varchar(100) COMMENT '销售',
    sales_account          varchar(100) COMMENT '销售账号',
    sales_sop_type         varchar(80) COMMENT 'AI销售SOP类型',
    user_num               int COMMENT '例子数(个)',
    wx_num                 int COMMENT '加微例子数(个)',
    collect_num            int COMMENT '填问卷例子数(个)',
    pay_num_D4             float COMMENT 'D4正价课订单数(单)',
    pay_num_D4_24h         float COMMENT 'D4正价课订单数(单)(24H)',
    pay_num_D5             float COMMENT 'D5正价课订单数(单)',
    pay_num_D6             float COMMENT 'D6正价课订单数(单)',
    pay_num_D7             float COMMENT 'D7正价课订单数(单)',
    pay_num_D8             float COMMENT 'D8正价课订单数(单)',
    pay_num_D14            float COMMENT 'D14正价课订单数(个)',
    pay_user_num           int COMMENT '购买正价课例子数(个)',
    pay_num                float COMMENT '正价课订单数(单)',
    pay_user_num_1980      int COMMENT '1980正价课例子数(个)',
    pay_user_num_999       int COMMENT '999正价课例子数(个)',
    conv_rate_D4           float COMMENT 'D4转化率(%)',
    conv_rate_D7           float COMMENT 'D7转化率(%)',
    conv_rate_D14          float COMMENT 'D14转化率(%)',
    conv_rate              float COMMENT '转化率(%)',
    wx_rate                float COMMENT '加微率(%)',
    wx_active_rate         float COMMENT '主动加微率(%)',
    collect_rate           float COMMENT '问卷率(%)',
    collect_active_rate    float COMMENT '主动问卷率(%)',
    ifcome0_rate           float COMMENT '导学课到课率(%)',
    ifok0_rate             float COMMENT '导学课完课率(%)',
    ifcome1_rate           float COMMENT 'D1到课率(%)',
    ifok1_rate             float COMMENT 'D1完课率(%)',
    ifcome2_rate           float COMMENT 'D2到课率(%)',
    ifok2_rate             float COMMENT 'D2完课率(%)',
    ifcome3_rate           float COMMENT 'D3到课率(%)',
    ifok3_rate             float COMMENT 'D3完课率(%)',
    ifcome4_rate           float COMMENT 'D4到课率(%)',
    ifok4_rate             float COMMENT 'D4完课率(%)',
    ifcome5_rate           float COMMENT 'D5到课率(%)',
    ifok5_rate             float COMMENT 'D5完课率(%)',
    wx_active_num          int COMMENT '主动加微例子数(个)',
    collect_active_num     int COMMENT '主动填问卷例子数(个)',
    ifcome0                int COMMENT '导学课到课例子数(个)',
    ifok0                  int COMMENT '导学课完课例子数(个)',
    ifcome1                int COMMENT 'D1到课例子数(个)',
    ifok1                  int COMMENT 'D1完课例子数(个)',
    ifcome2                int COMMENT 'D2到课例子数(个)',
    ifok2                  int COMMENT 'D2完课例子数(个)',
    ifcome3                int COMMENT 'D3到课例子数(个)',
    ifok3                  int COMMENT 'D3完课例子数(个)',
    ifcome4                int COMMENT 'D4到课例子数(个)',
    ifok4                  int COMMENT 'D4完课例子数(个)',
    ifcome5                int COMMENT 'D5到课例子数(个)',
    ifok5                  int COMMENT 'D5完课例子数(个)',
    m_olduv_rate           float COMMENT '重复例子占比(%)',
    m_olduv_rate30         float COMMENT '重复例子占比(30天)(%)'
)
    ENGINE = OLAP DUPLICATE KEY(grouptype, period_date, is_abroad, cat)
    COMMENT '培训项目-销售拆渠道转化率看板'
DISTRIBUTED BY HASH(period_date) BUCKETS 10
PROPERTIES (
"replication_allocation" = "tag.location.default: 3",
"storage_format" = "V2",
"inverted_index_storage_format" = "V2",
"in_memory"= "false",
"compression"="zstd"
);

TRUNCATE TABLE app.app_course_period_sale_coversion_rate_dashboard;

INSERT INTO app.app_course_period_sale_coversion_rate_dashboard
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
     , group_sales_department
     , group_sales_user_group
     , group_sales_account
     , department
     , user_group
     , sales_name
     , sales_account
     , sales_sop_type
     , user_num
     , wx_num
     , collect_num
     , pay_num_D4
     , pay_num_D4_24h
     , pay_num_D5
     , pay_num_D6
     , pay_num_D7
     , pay_num_D8
     , pay_num_D14
     , pay_user_num
     , pay_num
     , pay_user_num_1980
     , pay_user_num_999
     , conv_rate_D4
     , conv_rate_D7
     , conv_rate_D14
     , conv_rate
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
     , m_olduv_rate
     , m_olduv_rate30
FROM wuhan_hive.app.c_app_course_period_sale_coversion_rate_dashboard
WHERE dt = '${datebuf}';


WHEN GROUPING__ID = 2047 THEN '1_海内外x期次x品类'
                WHEN GROUPING__ID = 511 THEN '2_海内外x期次x品类x投放部门x渠道'
                WHEN GROUPING__ID = 255 THEN '3_海内外x期次x品类x投放部门x渠道x版位'
                WHEN GROUPING__ID = 2031 THEN '4_海内外x期次x品类x部门'
                WHEN GROUPING__ID = 2023 THEN '5_海内外x期次x品类x部门x组'
                WHEN GROUPING__ID = 2018 THEN '6_海内外x期次x品类x部门x组x销售xSOP'
                WHEN GROUPING__ID = 239 THEN '7_海内外x期次x品类x投放部门x渠道x版位X部门'
                WHEN GROUPING__ID = 231 THEN '8_海内外x期次x品类x投放部门x渠道x版位X部门X组'
                WHEN GROUPING__ID = 226 THEN '9_海内外x期次x品类x投放部门x渠道x版位X部门X组X销售xSOP'
                WHEN GROUPING__ID = 31 THEN '10_海内外x期次x品类x投放部门x渠道x版位x集团部门x集团组x集团账号'
                WHEN GROUPING__ID = 196 THEN '11_海内外x期次x品类x投放部门x渠道x版位x部门x组x集团账号x销售账号xSOP'


SELECT CASE `grouptype`
           WHEN 1 THEN '1_海内外x期次x品类'
           WHEN 2 THEN '2_海内外x期次x品类x投放部门x渠道'
           WHEN 3 THEN '3_海内外x期次x品类x投放部门x渠道x版位'
           WHEN 4 THEN '4_海内外x期次x品类x部门'
           WHEN 5 THEN '5_海内外x期次x品类x部门x组'
           WHEN 6 THEN '6_海内外x期次x品类x部门x组x销售xSOP'
           WHEN 7 THEN '7_海内外x期次x品类x投放部门x渠道x版位X部门'
           WHEN 8 THEN '8_海内外x期次x品类x投放部门x渠道x版位X部门X组'
           WHEN 9 THEN '9_海内外x期次x品类x投放部门x渠道x版位X部门X组X销售xSOP'
           WHEN 10 THEN '10_海内外x期次x品类x投放部门x渠道x版位x集团部门x集团组x集团账号'
           WHEN 11 THEN '11_海内外x期次x品类x投放部门x渠道x版位x部门x组x集团账号x销售账号xSOP'
    END                                    AS "分组类型"
     , `period_date`                       AS "期次日期"
     , IF(`is_abroad` = 1, '海外', '国内') AS "海外/国内"
     , `cat`                               AS "品类"
     , `goods_name`                        AS "期次"
     , `ad_department`                     AS "投放部门"
     , `platform_name`                     AS "渠道"
     , `pos`                               AS "版位"
     , `group_sales_department`            AS "集团账号部门"
     , `group_sales_user_group`            AS "集团账号组"
     , `group_sales_account`               AS "集团账号"
     , `department`                        AS "部门"
     , `user_group`                        AS "组"
     , `sales_name`                        AS "销售"
     , `sales_account`                     AS "销售账号"
     , `sales_sop_type`                    AS "AI销售SOP类型"
     , `user_num`                          AS "例子数(个)"
     , `wx_num`                            AS "加微例子数(个)"
     , `collect_num`                       AS "填问卷例子数(个)"
     , `pay_num_D4`                        AS "D4正价课订单数(单)"
     , `pay_num_D4_24h`                    AS "D4正价课订单数(单)(24H)"
     , `pay_num_D5`                        AS "D5正价课订单数(单)"
     , `pay_num_D6`                        AS "D6正价课订单数(单)"
     , `pay_num_D7`                        AS "D7正价课订单数(单)"
     , `pay_num_D8`                        AS "D8正价课订单数(单)"
     , `pay_num_D14`                       AS "D14正价课订单数(个)"
     , `pay_user_num`                      AS "购买正价课例子数(个)"
     , `pay_num`                           AS "正价课订单数(单)"
     , `pay_user_num_1980`                 AS "1980正价课例子数(个)"
     , `pay_user_num_999`                  AS "999正价课例子数(个)"
     , `conv_rate_D4`                      AS "D4转化率(%)"
     , `conv_rate_D7`                      AS "D7转化率(%)"
     , `conv_rate_D14`                     AS "D14转化率(%)"
     , `conv_rate`                         AS "转化率(%)"
     , `wx_rate`                           AS "加微率(%)"
     , `wx_active_rate`                    AS "主动加微率(%)"
     , `collect_rate`                      AS "问卷率(%)"
     , `collect_active_rate`               AS "主动问卷率(%)"
     , `ifcome0_rate`                      AS "导学课到课率(%)"
     , `ifok0_rate`                        AS "导学课完课率(%)"
     , `ifcome1_rate`                      AS "D1到课率(%)"
     , `ifok1_rate`                        AS "D1完课率(%)"
     , `ifcome2_rate`                      AS "D2到课率(%)"
     , `ifok2_rate`                        AS "D2完课率(%)"
     , `ifcome3_rate`                      AS "D3到课率(%)"
     , `ifok3_rate`                        AS "D3完课率(%)"
     , `ifcome4_rate`                      AS "D4到课率(%)"
     , `ifok4_rate`                        AS "D4完课率(%)"
     , `ifcome5_rate`                      AS "D5到课率(%)"
     , `ifok5_rate`                        AS "D5完课率(%)"
     , `wx_active_num`                     AS "主动加微例子数(个)"
     , `collect_active_num`                AS "主动填问卷例子数(个)"
     , `ifcome0`                           AS "导学课到课例子数(个)"
     , `ifok0`                             AS "导学课完课例子数(个)"
     , `ifcome1`                           AS "D1到课例子数(个)"
     , `ifok1`                             AS "D1完课例子数(个)"
     , `ifcome2`                           AS "D2到课例子数(个)"
     , `ifok2`                             AS "D2完课例子数(个)"
     , `ifcome3`                           AS "D3到课例子数(个)"
     , `ifok3`                             AS "D3完课例子数(个)"
     , `ifcome4`                           AS "D4到课例子数(个)"
     , `ifok4`                             AS "D4完课例子数(个)"
     , `ifcome5`                           AS "D5到课例子数(个)"
     , `ifok5`                             AS "D5完课例子数(个)"
     , `m_olduv_rate`                      AS "重复例子占比(%)"
     , `m_olduv_rate30`                    AS "重复例子占比(30天)(%)"
FROM internal.app.app_course_period_sale_coversion_rate_dashboard