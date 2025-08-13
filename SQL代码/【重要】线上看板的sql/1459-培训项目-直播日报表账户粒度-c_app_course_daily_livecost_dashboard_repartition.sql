-- alter table app.c_app_course_daily_live_dashboard_repartition add columns(
-- roi_D4                 float COMMENT 'D4 ROI',
-- roi_D8                 float COMMENT 'D8 ROI'
--)


CREATE TABLE IF NOT EXISTS app.c_app_course_daily_livecost_dashboard_repartition
(
    d_date              string COMMENT '日期',
    grouptype           string COMMENT '分组',
    cat                 string COMMENT '品类',
    ad_department_h5    string COMMENT 'h5投放部门',
    ad_department_cost  string COMMENT '账户投放部门',
    platform_name       string COMMENT '渠道',
    pos                 string COMMENT '版位',
    h5_id               string COMMENT 'H5ID',
    h5_owner_name       string COMMENT 'h5归属人',
    price               string COMMENT '价格',
    link_type_v2        string COMMENT '链路类型(新)',
    mobile              string COMMENT '收集手机号',
    agent               string COMMENT '代理',
    cost_id             string COMMENT '账户id',
    cost                float COMMENT '账面消耗(元)',
    cost_real           float COMMENT '实际消耗(元)',
    compensation_cost   float COMMENT '赔付金额(元)',
    submit_num          int COMMENT '表单填写例子数(个)',
    payment_num         int COMMENT '支付成功例子数(个)',
    user_num            int COMMENT '例子数(个)',
    wx_num              int COMMENT '加微例子数(个)',
    collect_num         INT COMMENT '填问卷例子数(个)',
    pay_num_D4          float COMMENT 'D4正价课订单数(单)',
    pay_sum_D4          float COMMENT 'D4正价课GMV(元)',
    roi_D4              float COMMENT 'ROI_D4',
    pay_num_D8          float COMMENT 'D8正价课订单数(单)',
    pay_sum_D8          float COMMENT 'D8正价课GMV(元)',
    roi_D8              float COMMENT 'ROI_D8',
    cac                 float COMMENT '账面CAC(元/个)',
    cac_real            float COMMENT '实际CAC(元/个)',
    conv_rate           float COMMENT '转化率=正价课订单数/例子数(%)',
    wx_rate             float COMMENT '加微率=加微例子数/例子数(%)',
    wx_active_rate      float COMMENT '主动加微率=主动加微例子数/例子数(%)',
    collect_rate        float COMMENT '问卷率=填问卷例子数/例子数(%)',
    collect_active_rate float COMMENT '主动问卷率=主动填问卷例子数/例子数(%)',
    d0_come_rate        float COMMENT '导学课到课率',
    d0_ok_rate          float COMMENT '导学课完课率',
    d1_come_rate        float COMMENT 'D1到课率',
    d1_ok_rate          float COMMENT 'D1完课率',
    d2_come_rate        float COMMENT 'D2到课率',
    d2_ok_rate          float COMMENT 'D2完课率',
    d3_come_rate        float COMMENT 'D3到课率',
    d3_ok_rate          float COMMENT 'D3完课率',
    d4_come_rate        float COMMENT 'D4到课率',
    d4_ok_rate          float COMMENT 'D4完课率',
    d5_come_rate        float COMMENT 'D5到课率',
    d5_ok_rate          float COMMENT 'D5完课率',
    m_olduv_rate        float COMMENT '重复例子占比(%)',
    m_olduv_rate30      float COMMENT '重复例子占比(30天)(%)',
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
    olduser_num         int COMMENT '重复例子(历史至今)(个)',
    olduser_num30       int COMMENT '重复例子(30天)(个)',
    permission          string COMMENT '权限用户'
)
    COMMENT '培训主题数仓-账户粒度直播日报表-重新分区'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_daily_livecost_dashboard_repartition';

SET hive.exec.dynamic.partition = true;
SET hive.exec.dynamic.partition.mode = nonstrict;
SET hive.exec.max.dynamic.partitions=1000;
SET hive.exec.max.dynamic.partitions.pernode=1000;
SET hive.exec.max.created.files=1000000;



INSERT OVERWRITE TABLE app.c_app_course_daily_livecost_dashboard_repartition PARTITION (dt)
SELECT a.d_date
     , a.grouptype
     , a.cat
     , a.ad_department_h5
     , a.ad_department_cost
     , a.platform_name
     , a.pos
     , a.h5_id
     , a.h5_owner_name
     , a.price
     , a.link_type_v2
     , a.mobile
     , a.agent
     , a.cost_id
     , a.cost
     , a.cost_real
     , a.compensation_cost
     , a.submit_num
     , a.payment_num
     , a.user_num
     , a.wx_num
     , a.collect_num
     , a.pay_num_D4
     , a.pay_sum_D4
     ,a.roi_D4
     ,a.pay_num_D8
     ,a.pay_sum_D8
     ,a.roi_D8
     , a.cac
     , a.cac_real
     , a.conv_rate
     , a.wx_rate
     , a.wx_active_rate
     , a.collect_rate
     , a.collect_active_rate
     , a.d0_come_rate
     , a.d0_ok_rate
     , a.d1_come_rate
     , a.d1_ok_rate
     , a.d2_come_rate
     , a.d2_ok_rate
     , a.d3_come_rate
     , a.d3_ok_rate
     , a.d4_come_rate
     , a.d4_ok_rate
     , a.d5_come_rate
     , a.d5_ok_rate
     , a.m_olduv_rate
     , a.m_olduv_rate30
     , a.wx_active_num
     , a.collect_active_num
     , a.ifcome0
     , a.ifok0
     , a.ifcome1
     , a.ifok1
     , a.ifcome2
     , a.ifok2
     , a.ifcome3
     , a.ifok3
     , a.ifcome4
     , a.ifok4
     , a.ifcome5
     , a.ifok5
     , a.olduser_num
     , a.olduser_num30
     , CONCAT_WS(',', COLLECT_SET(pm.emails)) AS permission
     , a.d_date                               AS dt
FROM app.c_app_course_daily_livecost_dashboard a
         LEFT JOIN (SELECT is_abroad
                         , cat
                         , platform_name
                         , pos
                         , ad_department
                         , sale_department
                         , sop_type
                         , emails
                    FROM dws.dws_report_permission_day
                    WHERE dt = '${datebuf}'
                      AND report_id = '1459') pm
                   ON (pm.ad_department = '全部' OR a.ad_department_h5 = pm.ad_department or a.ad_department_cost = pm.ad_department)
                       AND (pm.cat = '全部' OR a.cat = pm.cat)
                       AND (pm.platform_name = '全部' OR a.platform_name = pm.platform_name)
                       AND (pm.pos = '全部' OR a.pos = pm.pos)
WHERE a.dt = '${datebuf}'
  AND a.d_date >= '2024-05-01'
GROUP BY a.d_date
       , a.grouptype
       , a.cat
       , a.ad_department_h5
       , a.ad_department_cost
       , a.platform_name
       , a.pos
       , a.h5_id
       , a.h5_owner_name
       , a.price
       , a.link_type_v2
       , a.mobile
       , a.agent
       , a.cost_id
       , a.cost
       , a.cost_real
       , a.compensation_cost
       , a.submit_num
       , a.payment_num
       , a.user_num
       , a.wx_num
       , a.collect_num
       , a.pay_num_D4
       , a.pay_sum_D4
       , a.roi_D4
       , a.pay_num_D8
       , a.pay_sum_D8
       , a.roi_D8
       , a.cac
       , a.cac_real
       , a.conv_rate
       , a.wx_rate
       , a.wx_active_rate
       , a.collect_rate
       , a.collect_active_rate
       , a.d0_come_rate
       , a.d0_ok_rate
       , a.d1_come_rate
       , a.d1_ok_rate
       , a.d2_come_rate
       , a.d2_ok_rate
       , a.d3_come_rate
       , a.d3_ok_rate
       , a.d4_come_rate
       , a.d4_ok_rate
       , a.d5_come_rate
       , a.d5_ok_rate
       , a.m_olduv_rate
       , a.m_olduv_rate30
       , a.wx_active_num
       , a.collect_active_num
       , a.ifcome0
       , a.ifok0
       , a.ifcome1
       , a.ifok1
       , a.ifcome2
       , a.ifok2
       , a.ifcome3
       , a.ifok3
       , a.ifcome4
       , a.ifok4
       , a.ifcome5
       , a.ifok5
       , a.olduser_num
       , a.olduser_num30
       , a.d_date

