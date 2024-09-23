CREATE TABLE IF NOT EXISTS app.c_app_course_daily_ad_dashboard_repartition
(
    d_date              string COMMENT '日期',
    grouptype           string COMMENT '分组类型',
    cat                 string COMMENT '品类',
    platform_name       string COMMENT '渠道',
    pos                 string COMMENT '版位',
    price               string COMMENT '价格',
    link_type_v2        string COMMENT '链路类型(新)',
    mobile              string COMMENT '收集手机号',
    agent               string COMMENT '代理',
    cost_id             string COMMENT '账户id',
    ad_id               string COMMENT '计划id',
    cost                float COMMENT '账面消耗(元)',
    cost_real           float COMMENT '实际消耗(元)',
    submit_num          int COMMENT '表单填写例子数(个)',
    payment_num         int COMMENT '支付成功例子数(个)',
    user_num            int COMMENT '例子数(个)',
    wx_num              int COMMENT '加微例子数(个)',
    collect_num         int COMMENT '填问卷例子数(个)',
    pay_user_num        int COMMENT '购买正价课例子数(个)',
    pay_num             float COMMENT '正价课订单数(个)',
    pay_sum             float COMMENT '正价课GMV(元)',
    roi                 float COMMENT 'ROI',
    conv_rate           float COMMENT '转化率(%)',
    cac                 float COMMENT 'CAC(元/个)',
    wx_rate             float COMMENT '加微率(%)',
    wx_active_rate      float COMMENT '主动加微率(%)',
    collect_rate        float COMMENT '问卷率(%)',
    collect_active_rate float COMMENT '主动问卷率(%)',
    ifcome0_rate        float COMMENT '导学课到课率(%)',
    ifok0_rate          float COMMENT '导学课完课率(%)',
    ifcome1_rate        float COMMENT 'D1到课率(%)',
    ifok1_rate          float COMMENT 'D1完课率(%)',
    ifcome2_rate        float COMMENT 'D2到课率(%)',
    ifok2_rate          float COMMENT 'D2完课率(%)',
    ifcome3_rate        float COMMENT 'D3到课率(%)',
    ifok3_rate          float COMMENT 'D3完课率(%)',
    ifcome4_rate        float COMMENT 'D4到课率(%)',
    ifok4_rate          float COMMENT 'D4完课率(%)',
    ifcome5_rate        float COMMENT 'D5到课率(%)',
    ifok5_rate          float COMMENT 'D5完课率(%)',
    wx_active_num       int COMMENT '主动加微例子数(个)',
    collect_active_num  int COMMENT '主动填问卷例子数(个)',
    ifcome0             int COMMENT '导学课到课例子数(个)',
    ifok0               int COMMENT '导学课完课例子数(个)',
    ifcome1             int COMMENT 'D1到课例子数(个)',
    ifok1               int COMMENT 'D1完课例子数(个)',
    ifcome2             int COMMENT 'D2到课例子数(个)',
    ifok2               int COMMENT 'D2完课例子数(个)',
    ifcome3             int COMMENT 'D3到课例子数(个)',
    ifok3               int COMMENT 'D3完课例子数(个)',
    ifcome4             int COMMENT 'D4到课例子数(个)',
    ifok4               int COMMENT 'D4完课例子数(个)',
    ifcome5             int COMMENT 'D5到课例子数(个)',
    ifok5               int COMMENT 'D5完课例子数(个)',
    permission          string COMMENT '权限用户'
)
    COMMENT '培训主题数仓-投放数据日报表-重新分区'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_daily_ad_dashboard_repartition';

SET hive.exec.dynamic.partition = true;
SET hive.exec.dynamic.partition.mode = nonstrict;
SET hive.exec.max.dynamic.partitions=1000;
SET hive.exec.max.dynamic.partitions.pernode=1000;
SET hive.exec.max.created.files=1000000;


INSERT OVERWRITE TABLE app.c_app_course_daily_ad_dashboard_repartition PARTITION (dt)
SELECT d_date
     , grouptype
     , cat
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
     , CONCAT(
        'zhangy@tangdou.com,fuyuyan@tangdou.com,wangjiao@tangdou.com,huangr@tangdou.com,zhangd@tangdou.com,xieliang@tangdou.com,zhout@tangdou.com,yinky@tangdou.com,wangdonglei@tangdou.com ,zhengm@tangdou.com,tangwenqi@tangdou.com,liyifei@tangdou.com,wangying1@tangdou.com,lihuaqi@tangdou.com,zhangxl@tangdou.com,qinlj@tangdou.com,',
        CASE
            WHEN platform_name = '抖音' AND pos = '头条直播付费流'
                THEN 'yangyang@tangdou.com,chenfeng@tangdou.com,wangyutian@tangdou.com,huqinglan@tangdou.com,xiaoao@tangdou.com,zhangwenwen@tangdou.com,wuchong@tangdou.com,guoxuxin@tangdou.com,wangxuebing@tangdou.com,huangyanjun@tangdou.com,mayuanfei@tangdou.com,chenghr@tangdou.com,caizhenglin@tangdou.com'
            WHEN platform_name = '抖音' AND pos = '头条直播免费流'
                THEN 'yangyang@tangdou.com,chenfeng@tangdou.com,wangyutian@tangdou.com,huqinglan@tangdou.com,xiaoao@tangdou.com,zhangwenwen@tangdou.com,mayuanfei@tangdou.com,chenghr@tangdou.com,caizhenglin@tangdou.com'
            WHEN platform_name = '抖音' AND pos = '头条信息流'
                THEN 'wangzy@tangdou.com,tongjingxi@tangdou.com,wangyutian@tangdou.com,huqinglan@tangdou.com,xiaoao@tangdou.com,zhangyonggui@tangdou.com,gannanxiao@tangdou.com,wangqi@tangdou.com,lihaixu@tangdou.com,caizhenglin@tangdou.com'
            WHEN platform_name = '抖音' AND pos = '千川直播' THEN 'mawenfei@tangdou.com,huqinglan@tangdou.com'
            WHEN platform_name = '腾讯' AND pos = '腾讯视频号付费流'
                THEN 'zhanghuijing@tangdou.com,caizhenglin@tangdou.co,huqinglan@tangdou.com'
            WHEN platform_name = '腾讯' AND pos = '腾讯视频号免费流'
                THEN 'zhanghuijing@tangdou.com,caizhenglin@tangdou.com,huqinglan@tangdou.com'
            WHEN platform_name IN ('腾讯', '腾讯pcad') AND
                 pos IN ('腾讯公众号', '腾讯朋友圈', '腾讯视频号信息流', '腾讯pcad', '腾讯视频号')
                THEN 'wangzy@tangdou.com,tongjingxi@tangdou.com,zhangyonggui@tangdou.com,huqinglan@tangdou.com,miaoqishen@tangdou.com,gaocan@tangdou.com,xiaoao@tangdou.com,wangyutian@tangdou.com,caizhenglin@tangdou.com'
            WHEN platform_name = '腾讯公众号关注' AND pos IS NOT NULL
                THEN 'wangzy@tangdou.com,tongjingxi@tangdou.com,zhangyonggui@tangdou.com,huqinglan@tangdou.com,miaoqishen@tangdou.com,gaocan@tangdou.com,xiaoao@tangdou.com,caizhenglin@tangdou.com'
            WHEN platform_name = '百度' AND pos IN ('百度搜索', '百度信息流')
                THEN 'wangzy@tangdou.com,tongjingxi@tangdou.com,zhangyonggui@tangdou.com,huqinglan@tangdou.com,xiaoao@tangdou.com,yuanjunjun@tangdou.com,wangyutian@tangdou.com,caizhenglin@tangdou.com'
            WHEN platform_name = '快手' AND pos IS NOT NULL
                THEN 'wangzy@tangdou.com,tongjingxi@tangdou.com,zhangyonggui@tangdou.com,huqinglan@tangdou.com,caizhenglin@tangdou.com'
            WHEN platform_name IN ('非标', 'SDK聚合') THEN 'panyijie@tangdou.com'
            ELSE ''
            END
       )      AS permission
     , d_date AS dt
FROM app.c_app_course_daily_ad_dashboard
WHERE dt = '${datebuf}'
  AND d_date >= '2024-05-01'