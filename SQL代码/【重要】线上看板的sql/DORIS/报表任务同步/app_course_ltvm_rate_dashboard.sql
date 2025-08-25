CREATE TABLE IF NOT EXISTS internal.app.app_course_ltvm_rate_dashboard
(
    `grouptype`      int COMMENT '分组类型',
    `period_date`    date COMMENT '期次日期',
    `is_abroad`      int COMMENT '是否海外',
    `cat`            varchar(50) COMMENT '品类',
    `ad_department`  varchar(50) COMMENT '投放部门',
    `pos_1`          varchar(100) COMMENT '版位_1',
    `goods_name`     varchar(200) COMMENT '训练营期次',
    `ltvm_rate`      float COMMENT 'LTV放大率（倍）',
    `lv1_pay_num`    float COMMENT '一转订单数（单）',
    `lv1_refund_num` float COMMENT '一转退单数（单）',
    `lv2_pay_num`    float COMMENT '二转订单数（单）',
    `lv3_pay_num`    float COMMENT '三转订单数（单）',
    `lv4_pay_num`    float COMMENT '四转订单数（单）',
    `lv5_pay_num`    float COMMENT '五转订单数（单）',
    `lv1_pay_sum`    float COMMENT '一转GMV（元）',
    `lv2_pay_sum`    float COMMENT '二转GMV（元）',
    `lv3_pay_sum`    float COMMENT '三转GMV（元）',
    `lv4_pay_sum`    float COMMENT '四转GMV（元）',
    `lv5_pay_sum`    float COMMENT '五转GMV（元）'
) ENGINE = OLAP DUPLICATE KEY (`grouptype`, `period_date`, `is_abroad`, `cat`)
    COMMENT '培训项目-LTV放大率看板'
DISTRIBUTED BY HASH(`period_date`) BUCKETS 10
PROPERTIES (
"replication_allocation" = "tag.location.default: 3",
"min_load_replica_num" = "-1",
"is_being_synced" = "false",
"storage_medium" = "hdd",
"storage_format" = "V2",
"inverted_index_storage_format" = "V2",
"compression" = "ZSTD",
"light_schema_change" = "true",
"disable_auto_compaction" = "false",
"enable_single_replica_compaction" = "false"
);

TRUNCATE TABLE internal.app.app_course_ltvm_rate_dashboard;

INSERT INTO internal.app.app_course_ltvm_rate_dashboard
SELECT SUBSTRING_INDEX(grouptype, '_', 1) AS grouptype
     , DATE_FORMAT(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-', SUBSTR(goods_name, 6, 2)),
                   'yyyy-MM-dd')          AS period_date
     , IF(is_abroad = '海外', 1, 0)       AS is_abroad
     , cat
     , ad_department
     , pos_1
     , goods_name
     , ltvm_rate
     , lv1_pay_num
     , lv1_refund_num
     , lv2_pay_num
     , lv3_pay_num
     , lv4_pay_num
     , lv5_pay_num
     , lv1_pay_sum
     , lv2_pay_sum
     , lv3_pay_sum
     , lv4_pay_sum
     , lv5_pay_sum
FROM wuhan_hive.app.c_app_course_ltvm_rate_dashboard
WHERE dt = '${datebuf}';
