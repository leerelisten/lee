


CREATE TABLE IF NOT EXISTS app.app_course_daily_dyzbsucai_dashboard_repartition
(


    period_date                date          null COMMENT '期次日期',
    d_date                     date          null COMMENT '日期',
    grouptype                  varchar(100)  null COMMENT '分组类型',
    cat                        varchar(100)  null COMMENT '品类',
    goods_name                 varchar(500)  null COMMENT '期次',
    ad_department              varchar(200)  null COMMENT '投放部门',
    platform_name              varchar(100)  null COMMENT '渠道',
    pos                        varchar(100)  null COMMENT '版位',
    price                      varchar(100)  null COMMENT '价格',
    link_type_v2               varchar(100)  null COMMENT '链路类型(新)',
    mobile                     varchar(100)  null COMMENT '收集手机号',
    agent                      varchar(100)  null COMMENT '代理',
    cost_id                    varchar(200)  null COMMENT '账户id',
    ad_id                      varchar(100)  null COMMENT '计划id',
    sucai_id                   varchar(100)  null COMMENT '素材id',
    sucai_name                 varchar(200)  null COMMENT '素材名称',
    sucai_url                  varchar(1000) null COMMENT '素材链接',
    cost                       float         null COMMENT '账面消耗(元)',
    cost_real                  float         null COMMENT '实际消耗(元)',
    submit_num                 int           null COMMENT '表单填写例子数(个)',
    payment_num                int           null COMMENT '支付成功例子数(个)',
    user_num                   int           null COMMENT '例子数(个)',
    wx_num                     int           null COMMENT '加微例子数(个)',
    collect_num                int           null COMMENT '填问卷例子数(个)',
    pay_num_D4                 float         null COMMENT 'D4正价课订单数(单)',
    pay_sum_D4                 float         null COMMENT 'D4正价课GMV(元)',
    roi_D4                     float         null COMMENT 'D4ROI',
    pay_user_num               int           null COMMENT '购买正价课例子数(个)',
    pay_num                    float         null COMMENT '正价课订单数(单)',
    pay_sum                    float         null COMMENT '正价课GMV(元)',
    roi                        float         null COMMENT 'ROI=正价课GMV/实际支出',
    conv_rate                  float         null COMMENT '转化率=正价课订单数/例子数(%)',
    cac                        float         null COMMENT 'CAC=实际支出/例子数(元/个)',
    wx_rate                    float         null COMMENT '加微率=加微例子数/例子数(%)',
    wx_active_rate             float         null COMMENT '主动加微率=主动加微例子数/例子数(%)',
    collect_rate               float         null COMMENT '问卷率=填问卷例子数/例子数(%)',
    collect_active_rate        float         null COMMENT '主动问卷率=主动填问卷例子数/例子数(%)',
    ifcome0_rate               float         null COMMENT '导学课到课率(%)',
    ifok0_rate                 float         null COMMENT '导学课完课率(%)',
    ifcome1_rate               float         null COMMENT 'D1到课率(%)',
    ifok1_rate                 float         null COMMENT 'D1完课率(%)',
    ifcome2_rate               float         null COMMENT 'D2到课率(%)',
    ifok2_rate                 float         null COMMENT 'D2完课率(%)',
    ifcome3_rate               float         null COMMENT 'D3到课率(%)',
    ifok3_rate                 float         null COMMENT 'D3完课率(%)',
    ifcome4_rate               float         null COMMENT 'D4到课率(%)',
    ifok4_rate                 float         null COMMENT 'D4完课率(%)',
    ifcome5_rate               float         null COMMENT 'D5到课率(%)',
    ifok5_rate                 float         null COMMENT 'D5完课率(%)',
    wx_active_num              int           null COMMENT '主动加微例子数(个)',
    collect_active_num         int           null COMMENT '主动填问卷例子数(个)',
    ifcome0                    int           null COMMENT '导学课到课例子数(个)',
    ifok0                      int           null COMMENT '导学课完课例子数(个)',
    ifcome1                    int           null COMMENT 'D1到课例子数(个)',
    ifok1                      int           null COMMENT 'D1完课例子数(个)',
    ifcome2                    int           null COMMENT 'D2到课例子数(个)',
    ifok2                      int           null COMMENT 'D2完课例子数(个)',
    ifcome3                    int           null COMMENT 'D3到课例子数(个)',
    ifok3                      int           null COMMENT 'D3完课例子数(个)',
    ifcome4                    int           null COMMENT 'D4到课例子数(个)',
    ifok4                      int           null COMMENT 'D4完课例子数(个)',
    ifcome5                    int           null COMMENT 'D5到课例子数(个)',
    ifok5                      int           null COMMENT 'D5完课例子数(个)',
    show_cnt                   float         null COMMENT '曝光量(次)',
    click_cnt                  float         null COMMENT '点击量(次)',
    cpc_platform               float         null COMMENT '平均点击单价(元/次)',
    ctr                        float         null COMMENT '点击率(%)',
    convert_cnt                float         null COMMENT '转化数(个)',
    conversion_rate            float         null COMMENT '转化率(%)',
    conversion_cost            float         null COMMENT '转化成本(元/次)',
    game_pay_count             float         null COMMENT '付费次数(次)',
    game_pay_cost              float         null COMMENT '付费成本(元/次)',
    customer_effective         float         null COMMENT '有效获客(次)',
    customer_effective_cost    float         null COMMENT '有效获客成本(加微成本)(元/次)',
    total_play                 float         null COMMENT '播放数(次)',
    valid_play                 float         null COMMENT '有效播放数(次)',
    valid_play_cost            float         null COMMENT '有效播放成本(元/次)',
    valid_play_rate            float         null COMMENT '有效播放率(%)',
    play_duration_3s           float         null COMMENT '3秒播放数(次)',
    play_duration_3s_rate      float         null COMMENT '3秒播放率(%)',
    play_25_feed_break         float         null COMMENT '25%进度播放数(次)',
    play_50_feed_break         float         null COMMENT '50%进度播放数(次)',
    play_75_feed_break         float         null COMMENT '75%进度播放数(次)',
    play_100_feed_break        float         null COMMENT '99%进度播放数(次)',
    average_play_time_per_play float         null COMMENT '平均单次播放时长(s/次)',
    completePlayCount          float         null COMMENT '播放完成数(次)',
    play_over_rate             float         null COMMENT '完播率(%)',
    cpm_platform               float         null COMMENT '平均千次展现费用(元)',
    dy_like                    float         null COMMENT '点赞数(次)',
    dy_comment                 float         null COMMENT '评论量(次)',
    dy_share                   float         null COMMENT '分享量(次)'
) ENGINE = OLAP DUPLICATE KEY(period_date, d_date,grouptype, cat)
     COMMENT '培训主题数仓-抖音直播素材_期次_日看板-重新分区'
DISTRIBUTED BY HASH(d_date) BUCKETS 30
PROPERTIES (
"replication_allocation" = "tag.location.default: 3",
"storage_format" = "V2",
"inverted_index_storage_format" = "V2",
"in_memory"= "false",
"compression"="zstd"
)
;




TRUNCATE TABLE app.app_course_daily_dyzbsucai_dashboard_repartition;

INSERT INTO app.app_course_daily_dyzbsucai_dashboard_repartition
SELECT   DATE_FORMAT(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-', SUBSTR(goods_name, 6, 2)),
                   'yyyy-MM-dd')          AS period_date
     , d_date
     ,group_type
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
     , pay_num_D4
     , pay_sum_D4
     , roi_D4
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
     , completePlayCount
     , play_over_rate
     , cpm_platform
     , dy_like
     , dy_comment
     , dy_share
FROM wuhan_hive.app.c_app_course_daily_dyzbsucai_dashboard_repartition
;




