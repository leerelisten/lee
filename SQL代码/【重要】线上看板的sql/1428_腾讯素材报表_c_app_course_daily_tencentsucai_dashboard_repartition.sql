CREATE TABLE IF NOT EXISTS app.c_app_course_daily_tencentsucai_dashboard_repartition
(
    d_date                      string COMMENT '日期',
    cat                         string COMMENT '品类',
    ad_department               string COMMENT '投放部门',
    platform_name               string COMMENT '渠道',
    pos                         string COMMENT '版位',
    price                       string COMMENT '价格',
    link_type_v2                string COMMENT '链路类型(新)',
    mobile                      string COMMENT '收集手机号',
    agent                       string COMMENT '代理',
    cost_id                     string COMMENT '账户id',
    ad_id                       string COMMENT '计划id',
    sucai_id                    string COMMENT '素材id',
    sucai_name                  string COMMENT '素材名称',
    sucai_type                  string COMMENT '素材类型',
    cost                        float COMMENT '账面消耗(元)',
    cost_real                   float COMMENT '实际消耗(元)',
    submit_num                  int COMMENT '表单填写例子数(个)',
    payment_num                 int COMMENT '支付成功例子数(个)',
    user_num                    int COMMENT '例子数(个)',
    wx_num                      int COMMENT '加微例子数(个)',
    collect_num                 int COMMENT '填问卷例子数(个)',
    pay_num_D4                  float COMMENT 'D4正价课订单数(单)',
    pay_sum_D4                  float COMMENT 'D4正价课GMV(元)',
    roi_D4                      float COMMENT 'D4ROI',
    pay_user_num                int COMMENT '购买正价课例子数(个)',
    pay_num                     float COMMENT '正价课订单数(单)',
    pay_sum                     float COMMENT '正价课GMV(元)',
    roi                         float COMMENT 'ROI=正价课GMV/实际支出',
    conv_rate                   float COMMENT '转化率=正价课订单数/例子数(%)',
    cac                         float COMMENT 'CAC=实际支出/例子数(元/个)',
    wx_rate                     float COMMENT '加微率=加微例子数/例子数(%)',
    wx_active_rate              float COMMENT '主动加微率=主动加微例子数/例子数(%)',
    collect_rate                float COMMENT '问卷率=填问卷例子数/例子数(%)',
    collect_active_rate         float COMMENT '主动问卷率=主动填问卷例子数/例子数(%)',
    ifcome0_rate                float COMMENT '导学课到课率(%)',
    ifok0_rate                  float COMMENT '导学课完课率(%)',
    ifcome1_rate                float COMMENT 'D1到课率(%)',
    ifok1_rate                  float COMMENT 'D1完课率(%)',
    ifcome2_rate                float COMMENT 'D2到课率(%)',
    ifok2_rate                  float COMMENT 'D2完课率(%)',
    ifcome3_rate                float COMMENT 'D3到课率(%)',
    ifok3_rate                  float COMMENT 'D3完课率(%)',
    ifcome4_rate                float COMMENT 'D4到课率(%)',
    ifok4_rate                  float COMMENT 'D4完课率(%)',
    ifcome5_rate                float COMMENT 'D5到课率(%)',
    ifok5_rate                  float COMMENT 'D5完课率(%)',
    wx_active_num               int COMMENT '主动加微例子数(个)',
    collect_active_num          int COMMENT '主动填问卷例子数(个)',
    ifcome0                     int COMMENT '导学课到课例子数(个)',
    ifok0                       int COMMENT '导学课完课例子数(个)',
    ifcome1                     int COMMENT 'D1到课例子数(个)',
    ifok1                       int COMMENT 'D1完课例子数(个)',
    ifcome2                     int COMMENT 'D2到课例子数(个)',
    ifok2                       int COMMENT 'D2完课例子数(个)',
    ifcome3                     int COMMENT 'D3到课例子数(个)',
    ifok3                       int COMMENT 'D3完课例子数(个)',
    ifcome4                     int COMMENT 'D4到课例子数(个)',
    ifok4                       int COMMENT 'D4完课例子数(个)',
    ifcome5                     int COMMENT 'D5到课例子数(个)',
    ifok5                       int COMMENT 'D5完课例子数(个)',
    view_count                  float COMMENT '曝光次数(次)',
    valid_click_count           float COMMENT '点击次数(次)',
    conversions_count           float COMMENT '目标转化量(次)',
    conversions_rate            float COMMENT '目标转化率(%)',
    conversions_cost            float COMMENT '目标转化成本(元/次)',
    video_outer_play_count      float COMMENT '有效播放数(次)',
    video_outer_play_rate       float COMMENT '有效播放率(%)',
    video_outer_play_cost       float COMMENT '有效播放成本(元/次)',
    video_outer_play_time_count float COMMENT '平均有效播放时长(S/次)',
    video_outer_play10_count    float COMMENT '10%进度播放次数(次)',
    video_outer_play25_count    float COMMENT '25%进度播放次数(次)',
    video_outer_play50_count    float COMMENT '50%进度播放次数(次)',
    video_outer_play75_count    float COMMENT '75%进度播放次数(次)',
    video_outer_play90_count    float COMMENT '90%进度播放次数(次)',
    video_outer_play95_count    float COMMENT '95%进度播放次数(次)',
    video_outer_play100_count   float COMMENT '100%进度播放次数(次)',
    video_outer_play3s_count    float COMMENT '3s播放完成次数(次)',
    video_outer_play5s_count    float COMMENT '5s播放完成次数(次)',
    video_outer_play7s_count    float COMMENT '7s播放完成次数(次)'
)
    COMMENT '培训主题数仓-腾讯素材报表-重新分区'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_daily_tencentsucai_dashboard_repartition';

SET hive.exec.dynamic.partition = true;
SET hive.exec.dynamic.partition.mode = nonstrict;
SET hive.exec.max.dynamic.partitions=1000;
SET hive.exec.max.dynamic.partitions.pernode=1000;
SET hive.exec.max.created.files=1000000;


INSERT OVERWRITE TABLE app.c_app_course_daily_tencentsucai_dashboard_repartition PARTITION (dt)
SELECT d_date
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
     , sucai_id
     , sucai_name
     , sucai_type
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
     , view_count
     , valid_click_count
     , conversions_count
     , conversions_rate
     , conversions_cost
     , video_outer_play_count
     , video_outer_play_rate
     , video_outer_play_cost
     , video_outer_play_time_count
     , video_outer_play10_count
     , video_outer_play25_count
     , video_outer_play50_count
     , video_outer_play75_count
     , video_outer_play90_count
     , video_outer_play95_count
     , video_outer_play100_count
     , video_outer_play3s_count
     , video_outer_play5s_count
     , video_outer_play7s_count
     , d_date AS dt
FROM app.c_app_course_daily_tencentsucai_dashboard
WHERE dt = '${datebuf}'
  AND d_date >= '2024-09-27'
  AND platform_name IN ('腾讯')
  AND pos IN ('腾讯公众号', '腾讯朋友圈', '腾讯视频号信息流');