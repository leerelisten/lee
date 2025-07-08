-- alter table app.c_app_course_daily_live_dashboard_repartition add columns(
-- roi_D4                 float COMMENT 'D4 ROI',
-- roi_D8                 float COMMENT 'D8 ROI'
--)


CREATE TABLE IF NOT EXISTS app.c_app_course_daily_live_dashboard_repartition
(
    d_date              string COMMENT '日期',
    grouptype           string COMMENT '分组',
    cat                 string COMMENT '品类',
    ad_department       string COMMENT '投放部门',
    platform_name       string COMMENT '渠道',
    pos                 string COMMENT '版位',
    h5_id               string COMMENT 'H5ID',
    h5_owner_name       string COMMENT 'h5归属人',
    price               string COMMENT '价格',
    link_type_v2        string COMMENT '链路类型(新)',
    mobile              string COMMENT '收集手机号',
    agent               string COMMENT '代理',
    cost_id             string COMMENT '账户id',
    ad_id               string COMMENT '计划id',
    sucai_id            string COMMENT '素材id',
    sucai_name          string COMMENT '素材名称',
    cost                float COMMENT '账面消耗(元)',
    cost_real           float COMMENT '实际消耗(元)',
    compensation_cost   float COMMENT '赔付金额(元)',
    submit_num          int COMMENT '表单填写例子数(个)',
    payment_num         int COMMENT '支付成功例子数(个)',
    user_num            int COMMENT '例子数(个)',
    wx_num              int COMMENT '加微例子数(个)',
    pay_num             float COMMENT '正价课订单数(单)',
    pay_sum             float COMMENT '正价课GMV(元)',
    roi                 float COMMENT 'ROI=正价课GMV/实际支出',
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
    roi_d4              float COMMENT 'D4 ROI',
    roi_d8              float COMMENT 'D8 ROI',
    permission          string COMMENT '权限用户'
)
    COMMENT '培训主题数仓-直播日报表-重新分区'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_daily_live_dashboard_repartition';

SET hive.exec.dynamic.partition = true;
SET hive.exec.dynamic.partition.mode = nonstrict;
SET hive.exec.max.dynamic.partitions=1000;
SET hive.exec.max.dynamic.partitions.pernode=1000;
SET hive.exec.max.created.files=1000000;



INSERT OVERWRITE TABLE app.c_app_course_daily_live_dashboard_repartition PARTITION (dt)
SELECT a.d_date
     , a.grouptype
     , a.cat
     , a.ad_department
     , a.platform_name
     , a.pos
     , a.h5_id
     , a.h5_owner_name
     , a.price
     , a.link_type_v2
     , a.mobile
     , a.agent
     , a.cost_id
     , a.ad_id
     , a.sucai_id
     , a.sucai_name
     , a.cost
     , a.cost_real
     , a.compensation_cost
     , a.submit_num
     , a.payment_num
     , a.user_num
     , a.wx_num
     , a.pay_num
     , a.pay_sum
     , a.roi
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
     , a.roi_D4
     , a.roi_D8
      , CONCAT_WS(',', COLLECT_SET(pm.emails)) AS permission
     , a.d_date                               AS dt
FROM app.c_app_course_daily_live_dashboard a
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
                      AND report_id = '1421') pm
                   ON (pm.ad_department = '全部' OR a.ad_department = pm.ad_department)
                       AND (pm.cat = '全部' OR a.cat = pm.cat)
                       AND (pm.platform_name = '全部' OR a.platform_name = pm.platform_name)
                       AND (pm.pos = '全部' OR a.pos = pm.pos)
WHERE a.dt = '${datebuf}'
  AND a.d_date >= '2024-05-01'
GROUP BY a.d_date
       , a.grouptype
       , a.cat
       , a.ad_department
       , a.platform_name
       , a.pos
       , a.h5_id
       , a.h5_owner_name
       , a.price
       , a.link_type_v2
       , a.mobile
       , a.agent
       , a.cost_id
       , a.ad_id
       , a.sucai_id
       , a.sucai_name
       , a.cost
       , a.cost_real
       , a.compensation_cost
       , a.submit_num
       , a.payment_num
       , a.user_num
       , a.wx_num
       , a.pay_num
       , a.pay_sum
       , a.roi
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
       , a.roi_D4
       , a.roi_D8
       , a.d_date

