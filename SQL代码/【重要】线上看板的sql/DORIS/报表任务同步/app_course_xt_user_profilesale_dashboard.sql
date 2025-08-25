
CREATE TABLE IF NOT EXISTS app.app_course_xt_user_profilesale_dashboard
(
    grouptype            int            NULL COMMENT '分组类型',
    period_date          date           NULL COMMENT '期次日期',
    is_abroad            int            NULL COMMENT '海外/国内',
    cat                  varchar(200)   NULL COMMENT '品类',
    d_date        date          NULL COMMENT '时间',
    grouptype2    varchar(100)  NULL COMMENT '画像类型',
    goods_name    varchar(100)  NULL COMMENT '期次',
    ad_department varchar(100)  NULL COMMENT '投放部门',
    platform_name varchar(100)  NULL COMMENT '渠道',
    pos           varchar(100)  NULL COMMENT '版位',
    department    varchar(100)  NULL COMMENT '部门',
    user_group    varchar(100)  NULL COMMENT '组',
    sales_account varchar(100)  NULL COMMENT '销售账号',
    portrait      varchar(100)  NULL COMMENT '属性',
    user_nem      int           NULL COMMENT '例子数（个)）',
    pay_num       float         NULL COMMENT '订单数（单）',
    pay_sum       float         NULL COMMENT 'GMV（元）',
    conv_rate     float         NULL COMMENT '转化率（%）'


) ENGINE = OLAP DUPLICATE KEY(grouptype, period_date, is_abroad, cat)
    COMMENT '培训项目-画像报表_新(期次分区)'
DISTRIBUTED BY HASH(period_date) BUCKETS 10
PROPERTIES (
"replication_allocation" = "tag.location.default: 3",
"storage_format" = "V2",
"inverted_index_storage_format" = "V2",
"in_memory"= "false",
"compression"="zstd"
);


TRUNCATE TABLE app.app_course_xt_user_profilesale_dashboard;

INSERT INTO app.app_course_xt_user_profilesale_dashboard
select
   cast (SUBSTRING_INDEX(grouptype, '_', 1) as int) AS grouptype
     , DATE_FORMAT(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-', SUBSTR(goods_name, 6, 2)),
                   'yyyy-MM-dd')          AS period_date
     , IF(is_abroad = '海外', 1, 0)       AS is_abroad
 ,cat
, d_date
, grouptype2
, goods_name
, ad_department
, platform_name
, pos
, department
, user_group
, sales_account
, portrait
, user_nem
, pay_num
, pay_sum
, conv_rate
from wuhan_hive.app.c_app_course_xt_user_profilesale_dashboard
where dt ='${datebuf}'
;
