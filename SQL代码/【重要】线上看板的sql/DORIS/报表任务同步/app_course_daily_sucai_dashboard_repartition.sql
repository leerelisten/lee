-- 1422_抖音投放素材_期次/日看板

CREATE TABLE IF NOT EXISTS internal.app.app_course_daily_sucai_dashboard_repartition
(
    `d_date`                     date COMMENT '投放日期',
    `period_date`                date NULL COMMENT '期次日期',
    `grouptype`                  varchar(100) COMMENT '分组类型',
    `cat`                        varchar(50) COMMENT '品类',
    `goods_name`                 varchar(200) COMMENT '期次',
    `ad_department`              varchar(100) COMMENT '投放部门',
    `platform_name`              varchar(100) COMMENT '渠道',
    `pos`                        varchar(100) COMMENT '版位',
    `price`                      varchar(20) COMMENT '价格',
    `link_type_v2`               varchar(30) COMMENT '链路类型（新）',
    `mobile`                     varchar(30) COMMENT '收集手机号',
    `agent`                      varchar(200) COMMENT '代理',
    `cost_id`                    varchar(100) COMMENT '账户id',
    `ad_id`                      varchar(100) COMMENT '计划id',
    `sucai_id`                   varchar(100) COMMENT '素材id',
    `sucai_name`                 varchar(500) COMMENT '素材名称',
    `sucai_url`                  text COMMENT '素材链接',
    `cost`                       float COMMENT '账面消耗（元）',
    `cost_real`                  float COMMENT '实际消耗（元）',
    `submit_num`                 int COMMENT '表单填写例子数（个）',
    `payment_num`                int COMMENT '支付成功例子数（个）',
    `user_num`                   int COMMENT '例子数（个）',
    `wx_num`                     int COMMENT '加微例子数（个）',
    `collect_num`                int COMMENT '填问卷例子数（个）',
    `pay_num_d4`                 float COMMENT 'D4正价课订单数（单）',
    `pay_sum_d4`                 float COMMENT 'D4正价课GMV（元）',
    `roi_d4`                     float COMMENT 'D4ROI',
    `pay_user_num`               int COMMENT '购买正价课例子数（个）',
    `pay_num`                    float COMMENT '正价课订单数（单）',
    `pay_sum`                    float COMMENT '正价课GMV（元）',
    `roi`                        float COMMENT 'ROI:正价课GMV/实际支出',
    `conv_rate`                  float COMMENT '转化率:正价课订单数/例子数（%）',
    `cac`                        float COMMENT 'CAC:实际支出/例子数（元/个）',
    `wx_rate`                    float COMMENT '加微率:加微例子数/例子数（%）',
    `wx_active_rate`             float COMMENT '主动加微率:主动加微例子数/例子数（%）',
    `collect_rate`               float COMMENT '问卷率:填问卷例子数/例子数（%）',
    `collect_active_rate`        float COMMENT '主动问卷率:主动填问卷例子数/例子数（%）',
    `ifcome0_rate`               float COMMENT '导学课到课率（%）',
    `ifok0_rate`                 float COMMENT '导学课完课率（%）',
    `ifcome1_rate`               float COMMENT 'D1到课率（%）',
    `ifok1_rate`                 float COMMENT 'D1完课率（%）',
    `ifcome2_rate`               float COMMENT 'D2到课率（%）',
    `ifok2_rate`                 float COMMENT 'D2完课率（%）',
    `ifcome3_rate`               float COMMENT 'D3到课率（%）',
    `ifok3_rate`                 float COMMENT 'D3完课率（%）',
    `ifcome4_rate`               float COMMENT 'D4到课率（%）',
    `ifok4_rate`                 float COMMENT 'D4完课率（%）',
    `ifcome5_rate`               float COMMENT 'D5到课率（%）',
    `ifok5_rate`                 float COMMENT 'D5完课率（%）',
    `wx_active_num`              int COMMENT '主动加微例子数（个）',
    `collect_active_num`         int COMMENT '主动填问卷例子数（个）',
    `ifcome0`                    int COMMENT '导学课到课例子数（个）',
    `ifok0`                      int COMMENT '导学课完课例子数（个）',
    `ifcome1`                    int COMMENT 'D1到课例子数（个）',
    `ifok1`                      int COMMENT 'D1完课例子数（个）',
    `ifcome2`                    int COMMENT 'D2到课例子数（个）',
    `ifok2`                      int COMMENT 'D2完课例子数（个）',
    `ifcome3`                    int COMMENT 'D3到课例子数（个）',
    `ifok3`                      int COMMENT 'D3完课例子数（个）',
    `ifcome4`                    int COMMENT 'D4到课例子数（个）',
    `ifok4`                      int COMMENT 'D4完课例子数（个）',
    `ifcome5`                    int COMMENT 'D5到课例子数（个）',
    `ifok5`                      int COMMENT 'D5完课例子数（个）',
    `show_cnt`                   float COMMENT '曝光量（次）',
    `click_cnt`                  float COMMENT '点击量（次）',
    `cpc_platform`               float COMMENT '平均点击单价（元/次）',
    `ctr`                        float COMMENT '点击率（%）',
    `convert_cnt`                float COMMENT '转化数（个）',
    `conversion_rate`            float COMMENT '转化率（%）',
    `conversion_cost`            float COMMENT '转化成本（元/次）',
    `game_pay_count`             float COMMENT '付费次数（次）',
    `game_pay_cost`              float COMMENT '付费成本（元/次）',
    `customer_effective`         float COMMENT '有效获客（次）',
    `customer_effective_cost`    float COMMENT '有效获客成本（加微成本）（元/次）',
    `total_play`                 float COMMENT '播放数（次）',
    `valid_play`                 float COMMENT '有效播放数（次）',
    `valid_play_cost`            float COMMENT '有效播放成本（元/次）',
    `valid_play_rate`            float COMMENT '有效播放率（%）',
    `play_duration_3s`           float COMMENT '3秒播放数（次）',
    `play_duration_3s_rate`      float COMMENT '3秒播放率（%）',
    `play_25_feed_break`         float COMMENT '25%进度播放数（次）',
    `play_50_feed_break`         float COMMENT '50%进度播放数（次）',
    `play_75_feed_break`         float COMMENT '75%进度播放数（次）',
    `play_100_feed_break`        float COMMENT '99%进度播放数（次）',
    `average_play_time_per_play` float COMMENT '平均单次播放时长（s/次）',
    `completeplaycount`          float COMMENT '播放完成数（次）',
    `play_over_rate`             float COMMENT '完播率（%）'
)
    ENGINE = OLAP DUPLICATE KEY(d_date, period_date, grouptype)
COMMENT '投放素材期次/日看板'
DISTRIBUTED BY HASH (period_date) BUCKETS 10
PROPERTIES (
"replication_allocation" = "tag.location.default: 3",
"storage_format" = "V2",
"inverted_index_storage_format" = "V2",
"in_memory"= "false",
"compression"="zstd"
);

TRUNCATE TABLE internal.app.app_course_daily_sucai_dashboard_repartition;

INSERT INTO internal.app.app_course_daily_sucai_dashboard_repartition
SELECT d_date
     , DATE_FORMAT(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-', SUBSTR(goods_name, 6, 2)),
                   'yyyy-MM-dd') AS period_date
     , group_type                AS grouptype
     , cat
     , goods_name
     , ad_department
     , platform_name
     , pos
     , price
     , link_type_v2
     , mobile
     , agent
     , cost_id
     , ad_id
     , sucai_id
     , sucai_name
     , sucai_url
     , cost
     , cost_real
     , submit_num
     , payment_num
     , user_num
     , wx_num
     , collect_num
     , pay_num_d4
     , pay_sum_d4
     , roi_d4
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
     , show_cnt
     , click_cnt
     , cpc_platform
     , ctr
     , convert_cnt
     , conversion_rate
     , conversion_cost
     , game_pay_count
     , game_pay_cost
     , customer_effective
     , customer_effective_cost
     , total_play
     , valid_play
     , valid_play_cost
     , valid_play_rate
     , play_duration_3s
     , play_duration_3s_rate
     , play_25_feed_break
     , play_50_feed_break
     , play_75_feed_break
     , play_100_feed_break
     , average_play_time_per_play
     , completeplaycount
     , play_over_rate
FROM wuhan_hive.app.c_app_course_daily_sucai_dashboard_repartition