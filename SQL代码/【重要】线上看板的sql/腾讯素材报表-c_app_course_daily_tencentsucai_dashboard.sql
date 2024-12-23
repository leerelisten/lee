SET mapred.job.name="c_app_course_daily_tencentsucai_dashboard#${datebuf}";
USE app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_daily_tencentsucai_dashboard
(
    d_date              string COMMENT '日期',
    cat                 string COMMENT '品类',
    platform_name       string COMMENT '渠道',
    pos                 string COMMENT '版位',
    price               string COMMENT '价格',
    link_type_v2        string COMMENT '链路类型(新)',
    mobile              string COMMENT '收集手机号',
    agent               string COMMENT '代理',
    cost_id             string COMMENT '账户id',
    ad_id               string COMMENT '计划id',
    sucai_id            string COMMENT '素材id',
    sucai_name          string COMMENT '素材名称',
    sucai_type          string COMMENT '素材类型',
    cost                float COMMENT '账面消耗(元)',
    cost_real           float COMMENT '实际消耗(元)',
    submit_num          int COMMENT '表单填写例子数(个)',
    payment_num         int COMMENT '支付成功例子数(个)',
    user_num            int COMMENT '例子数(个)',
    wx_num              int COMMENT '加微例子数(个)',
    collect_num         int COMMENT '填问卷例子数(个)',
    pay_user_num        int COMMENT '购买正价课例子数(个)',
    pay_num             float COMMENT '正价课订单数(单)',
    pay_sum             float COMMENT '正价课GMV(元)',
    roi                 float COMMENT 'ROI=正价课GMV/实际支出',
    conv_rate           float COMMENT '转化率=正价课订单数/例子数(%)',
    cac                 float COMMENT 'CAC=实际支出/例子数(元/个)',
    wx_rate             float COMMENT '加微率=加微例子数/例子数(%)',
    wx_active_rate      float COMMENT '主动加微率=主动加微例子数/例子数(%)',
    collect_rate        float COMMENT '问卷率=填问卷例子数/例子数(%)',
    collect_active_rate float COMMENT '主动问卷率=主动填问卷例子数/例子数(%)',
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
    view_count          float COMMENT '曝光次数(次)',
    valid_click_count   float COMMENT '点击次数(次)',
    conversions_count   float COMMENT '目标转化量(次)',
    conversions_rate    float COMMENT '目标转化率(%)',
    conversions_cost    float COMMENT '目标转化成本(元/次)',
    video_outer_play_count     float COMMENT '有效播放数(次)',
    video_outer_play_rate      float COMMENT '有效播放率(%)',
    video_outer_play_cost      float COMMENT '有效播放成本(元/次)',
    video_outer_play_time_count   float COMMENT '平均有效播放时长(S/次)',
    video_outer_play10_count      float COMMENT '10%进度播放次数(次)',
    video_outer_play25_count      float COMMENT '25%进度播放次数(次)',
    video_outer_play50_count      float COMMENT '50%进度播放次数(次)',
    video_outer_play75_count      float COMMENT '75%进度播放次数(次)',
    video_outer_play90_count      float COMMENT '90%进度播放次数(次)',
    video_outer_play95_count      float COMMENT '95%进度播放次数(次)',
    video_outer_play100_count     float COMMENT '100%进度播放次数(次)',
    video_outer_play3s_count      float COMMENT '3s播放完成次数(次)',
    video_outer_play5s_count      float COMMENT '5s播放完成次数(次)',
    video_outer_play7s_count      float COMMENT '7s播放完成次数(次)'
)
    COMMENT '培训主题数仓-腾讯素材日报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_daily_tencentsucai_dashboard';

SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;

WITH cost_api AS
    (
        SELECT d_date
             , cat
             , platform
             , price
             , mobile
             , link_type_v2
             , pos
             , cost_id
             , advertiser_name
             , agent
             , ad_id
             , sucai_id
             , sucai_name
             , cost
             , cost_real
             , sucai_type
             , get_json_object(json_data,'$.view_count') as view_count--曝光次数
             , get_json_object(json_data,'$.valid_click_count') as valid_click_count --点击次数
             , get_json_object(json_data,'$.conversions_count') as conversions_count --目标转化量
             , get_json_object(json_data,'$.conversions_rate') as conversions_rate --目标转化率
             , get_json_object(json_data,'$.conversions_cost') as conversions_cost--目标转化成本
             , get_json_object(json_data,'$.video_outer_play_count') as video_outer_play_count--有效播放数
             , get_json_object(json_data,'$.video_outer_play_rate') as video_outer_play_rate--有效播放率
             , get_json_object(json_data,'$.video_outer_play_cost') as video_outer_play_cost--有效播放成本
             , get_json_object(json_data,'$.video_outer_play_time_count') as video_outer_play_time_count--平均有效播放时长
             , get_json_object(json_data,'$.video_outer_play10_count') as video_outer_play10_count--10%进度播放次数
             , get_json_object(json_data,'$.video_outer_play25_count') as video_outer_play25_count--25%进度播放次数
             , get_json_object(json_data,'$.video_outer_play50_count') as video_outer_play50_count--50%进度播放次数
             , get_json_object(json_data,'$.video_outer_play75_count') as video_outer_play75_count--75%进度播放次数
             , get_json_object(json_data,'$.video_outer_play90_count') as video_outer_play90_count--90%进度播放次数
             , get_json_object(json_data,'$.video_outer_play95_count') as video_outer_play95_count--95%进度播放次数
             , get_json_object(json_data,'$.video_outer_play100_count') as video_outer_play100_count--100%进度播放次数
             , get_json_object(json_data,'$.video_outer_play3s_count') as video_outer_play3s_count--3s播放完成次数
             , get_json_object(json_data,'$.video_outer_play5s_count') as video_outer_play5s_count--5s播放完成次数
             , get_json_object(json_data,'$.video_outer_play7s_count') as video_outer_play7s_count--7s播放完成次数
        FROM da.da_course_daily_cost_by_sucaiid
        WHERE dt = '${datebuf}'
          AND d_date <= '${datebuf}'
    )
   , buycourse AS
    ( -- 用户+归属期次对应的订单数和金额，不考虑退费
        SELECT a.user_id
             , a.owner_class
             -- ,b.cat -- 20240821去掉人为定义的品类
             , SUM(pay_num) pay_num
             , SUM(pay_sum) pay_sum
        FROM dw.tdlive_xiaoe_order_dt a
                 JOIN
             (
                 select
                     xe_id
                      ,unit_pay_num as pay_num
                      ,unit_pay_sum as pay_sum
                 from dw.dws_xiaoe_periods_goods_day
             ) b
             ON a.resource_id = b.xe_id
        WHERE a.dt = '${datebuf}'
          AND TO_DATE(a.pay_time) <= '${datebuf}'
          AND a.resource_type IN (8, 100008)
          AND a.order_state IN (1, 10, 11)
          AND a.price > 0
          AND a.xiaoe_order_type != '开放API导入订单'
          AND b.xe_id IS NOT NULL
        GROUP BY a.user_id
               , a.owner_class
        --  ,b.cat
    )
   , user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id
             , a.cat
             , a.platform
             , a.platform_name
             , a.h5_id
             , a.p_source
             , a.pos
             , a.price
             , a.mobile
             , a.link_type_v1
             , CASE WHEN a.link_type_v2 = '新一键' THEN '新一键授权' ELSE a.link_type_v2 END AS link_type_v2
             , a.cost_id
             , a.ad_id
             , a.sucai_id
             , a.created_at
             , a.wx_rel_status
             , a.goods_name
             , a.xe_id
             , a.ifcollect
             , a.trade_state
             , a.member_status
             , a.sales_id
             , IF(b.user_id IS NOT NULL, 1, 0)                                                  ifbuy
             , NVL(b.pay_num, 0)                                                                pay_num
             , NVL(b.pay_sum, 0)                                                                pay_sum
             , IF(c.ifcome0 = 1, 1, 0)                                                          ifcome0
             , IF(c.ifok0 = 1, 1, 0)                                                            ifok0
             , IF(c.ifcome1 = 1, 1, 0)                                                          ifcome1
             , IF(c.ifok1 = 1, 1, 0)                                                            ifok1
             , IF(c.ifcome2 = 1, 1, 0)                                                          ifcome2
             , IF(c.ifok2 = 1, 1, 0)                                                            ifok2
             , IF(c.ifcome3 = 1, 1, 0)                                                          ifcome3
             , IF(c.ifok3 = 1, 1, 0)                                                            ifok3
             , IF(c.ifcome4 = 1, 1, 0)                                                          ifcome4
             , IF(c.ifok4 = 1, 1, 0)                                                            ifok4
             , IF(c.ifcome5 = 1, 1, 0)                                                          ifcome5
             , IF(c.ifok5 = 1, 1, 0)                                                            ifok5
             , IF(wx_rel_status IN (2, 3, 4) AND UNIX_TIMESTAMP(a.wx_add_time) - UNIX_TIMESTAMP(a.created_at) <= 300, 1,
                  0)                                                                            wx_active
             , IF(ifcollect = 1 AND UNIX_TIMESTAMP(a.collect_time) - UNIX_TIMESTAMP(a.wx_add_time) <= 3600, 1,
                  0)                                                                            collect_active
        FROM dw.dwd_xt_user a
                 LEFT JOIN buycourse b
                           ON a.xe_id = b.user_id
                               AND a.special_id = b.owner_class
                 LEFT JOIN (SELECT id
                                 , goods_id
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
                            FROM da.da_course_user_class_records
                            WHERE dt = '${datebuf}'
                            GROUP BY id
                                   , goods_id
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
                                   , ifok5) c
                           ON c.id = a.member_id
                               AND c.goods_id = a.special_id
        WHERE a.dt = '${datebuf}'
          AND TO_DATE(a.created_at) <= '${datebuf}'
          --11.13日新增剔除小糖私域-私域群活码链路
          AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码')
--     and to_date(created_at) >= '2024-07-06'
    )
-- 腾讯渠道素材id有多个，将素材id炸开
   , user_info1 AS
    (SELECT *
     FROM user_info
              LATERAL VIEW EXPLODE(SPLIT(sucai_id, ',')) exploded_sucaiids AS sucaiid)
   , mid AS
    ( -- 按日+sucaiid维度聚合用户
        SELECT TO_DATE(created_at)                                                                AS d_date
             --     ,cat
             --     ,platform
             --     ,platform_name
             --     ,price
             --     ,link_type_v2
             --     ,mobile
             --     ,pos
             , cost_id
             , ad_id
             , sucaiid
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))                                                                    AS user_num           -- 例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4), member_id,
                        NULL))                                                                    AS wx_num             -- 加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4) AND wx_active = 1, member_id,
                        NULL))                                                                    AS wx_active_num      -- 主动加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1,
                        member_id,
                        NULL))                                                                    AS collect_num        -- 填问卷uv
             , COUNT(IF(
                member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1 AND
                collect_active = 1, member_id,
                NULL))                                                                            AS collect_active_num -- 主动问卷uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifbuy,
                      0))                                                                         AS pay_user_num       -- 购买正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num,
                      0))                                                                         AS pay_num            -- 正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                      0))                                                                         AS pay_sum            -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome0,
                      0))                                                                         AS ifcome0            -- 导学课到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok0,
                      0))                                                                         AS ifok0              -- 导学课完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome1,
                      0))                                                                         AS ifcome1            -- D1到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok1,
                      0))                                                                         AS ifok1              -- D1完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome2,
                      0))                                                                         AS ifcome2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok2,
                      0))                                                                         AS ifok2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome3,
                      0))                                                                         AS ifcome3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok3,
                      0))                                                                         AS ifok3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome4,
                      0))                                                                         AS ifcome4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok4,
                      0))                                                                         AS ifok4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome5,
                      0))                                                                         AS ifcome5
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok5,
                      0))                                                                         AS ifok5
        FROM user_info1
        GROUP BY TO_DATE(created_at)
               --     ,cat
               --     ,platform
               --     ,platform_name
               --     ,price
               --     ,link_type_v2
               --     ,mobile
               --     ,pos
               , cost_id
               , ad_id
               , sucaiid)

--关联消耗和聚合的用户数
   , r1 AS
    (SELECT COALESCE(a.d_date, b.d_date)                            AS d_date
          , COALESCE(a.cat, '无')                                   AS cat
          , COALESCE(a.platform, '无')                              AS platform_name
          , COALESCE(a.pos, '无')                                   AS pos
          , COALESCE(a.price, '无')                                 AS price
          , COALESCE(a.link_type_v2, '无')                          AS link_type_v2
          , COALESCE(a.mobile, '无')                                AS mobile
          , COALESCE(a.agent, '无')                                 AS agent
          , CONCAT('id_', COALESCE(a.cost_id, 'other'))             AS cost_id
          , CONCAT('id_', COALESCE(a.ad_id, 'other'))               AS ad_id
          , CONCAT('id_', COALESCE(a.sucai_id, b.sucaiid, 'other')) AS sucai_id
          , COALESCE(a.sucai_name, '无')                            AS sucai_name
          , a.sucai_type
          , NVL(cost, 0)                                            AS cost
          , NVL(cost_real, 0)                                       AS cost_real
          , NVL(submit_num, 0)                                      AS submit_num
          , NVL(payment_num, 0)                                     AS payment_num
          , NVL(user_num, 0)                                        AS user_num
          , NVL(wx_num, 0)                                          AS wx_num
          --, NVL(wx_active_num, 0)                                   AS wx_active_num
          , NVL(collect_num, 0)                                     AS collect_num
          --, NVL(collect_active_num, 0)                              AS collect_active_num
          , NVL(pay_user_num, 0)                                    AS pay_user_num
          , NVL(pay_num, 0)                                         AS pay_num
          , NVL(pay_sum, 0)                                         AS pay_sum
          , NVL(pay_sum / cost_real, 0)                             AS roi
          , NVL(pay_num / user_num * 100, 0)            AS conv_rate
          , NVL(cost_real / user_num, 0)                AS cac
          , NVL(wx_num / payment_num * 100, 0)          AS wx_rate
          , NVL(wx_active_num / payment_num * 100, 0)   AS wx_active_rate
          , NVL(collect_num / user_num * 100, 0)        AS collect_rate
          , NVL(collect_active_num / user_num * 100, 0) AS collect_active_rate
          , NVL(ifcome0 / user_num * 100, 0)               ifcome0_rate
          , NVL(ifok0 / user_num * 100, 0)                 ifok0_rate
          , NVL(ifcome1 / user_num * 100, 0)               ifcome1_rate
          , NVL(ifok1 / user_num * 100, 0)                 ifok1_rate
          , NVL(ifcome2 / user_num * 100, 0)               ifcome2_rate
          , NVL(ifok2 / user_num * 100, 0)                 ifok2_rate
          , NVL(ifcome3 / user_num * 100, 0)               ifcome3_rate
          , NVL(ifok3 / user_num * 100, 0)                 ifok3_rate
          , NVL(ifcome4 / user_num * 100, 0)               ifcome4_rate
          , NVL(ifok4 / user_num * 100, 0)                 ifok4_rate
          , NVL(ifcome5 / user_num * 100, 0)               ifcome5_rate
          , NVL(ifok5 / user_num * 100, 0)                 ifok5_rate
          , NVL(wx_active_num,0)                                    AS wx_active_num
          , NVL(collect_active_num,0)                               AS collect_active_num
          , NVL(ifcome0, 0)                                         AS ifcome0
          , NVL(ifok0, 0)                                           AS ifok0
          , NVL(ifcome1, 0)                                         AS ifcome1
          , NVL(ifok1, 0)                                           AS ifok1
          , NVL(ifcome2, 0)                                         AS ifcome2
          , NVL(ifok2, 0)                                           AS ifok2
          , NVL(ifcome3, 0)                                         AS ifcome3
          , NVL(ifok3, 0)                                           AS ifok3
          , NVL(ifcome4, 0)                                         AS ifcome4
          , NVL(ifok4, 0)                                           AS ifok4
          , NVL(ifcome5, 0)                                         AS ifcome5
          , NVL(ifok5, 0)                                           AS ifok5
          , NVL(view_count, 0) as view_count--曝光次数
          , NVL(valid_click_count, 0) as valid_click_count --点击次数
          , NVL(conversions_count, 0) as conversions_count --目标转化量
          , NVL(conversions_rate, 0) as conversions_rate --目标转化率
          , NVL(conversions_cost, 0) as conversions_cost--目标转化成本
          , NVL(video_outer_play_count, 0) as video_outer_play_count--有效播放数
          , NVL(video_outer_play_rate, 0) as video_outer_play_rate--有效播放率
          , NVL(video_outer_play_cost, 0) as video_outer_play_cost--有效播放成本
          , NVL(video_outer_play_time_count, 0) as video_outer_play_time_count--平均有效播放时长
          , NVL(video_outer_play10_count, 0) as video_outer_play10_count--10%进度播放次数
          , NVL(video_outer_play25_count, 0) as video_outer_play25_count--25%进度播放次数
          , NVL(video_outer_play50_count, 0) as video_outer_play50_count--50%进度播放次数
          , NVL(video_outer_play75_count, 0) as video_outer_play75_count--75%进度播放次数
          , NVL(video_outer_play90_count, 0) as video_outer_play90_count--90%进度播放次数
          , NVL(video_outer_play95_count, 0) as video_outer_play95_count--95%进度播放次数
          , NVL(video_outer_play100_count, 0) as video_outer_play100_count--100%进度播放次数
          , NVL(video_outer_play3s_count, 0) as video_outer_play3s_count--3s播放完成次数
          , NVL(video_outer_play5s_count, 0) as video_outer_play5s_count--5s播放完成次数
          , NVL(video_outer_play7s_count, 0) as video_outer_play7s_count--7s播放完成次数
     FROM cost_api a
              LEFT JOIN mid b
                        ON a.d_date = b.d_date
                            -- and a.cat = b.cat
-- and a.platform = b.platform_name
-- and a.pos = b.pos
-- and a.price = b.price
-- and a.link_type_v2 = b.link_type_v2
-- and a.mobile = b.mobile
                            AND a.cost_id = b.cost_id
                            AND a.ad_id = b.ad_id
                            AND a.sucai_id = b.sucaiid)

   /*, result AS (SELECT d_date
                     --,'11_品类x渠道x版位x价格x新链路x手机号x代理x账户x计划x素材' as grouptype
                     , cat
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
                     , SUM(cost)                                             AS cost
                     , SUM(cost_real)                                        AS cost_real
                     , SUM(submit_num)                                       AS submit_num
                     , SUM(payment_num)                                      AS payment_num
                     , SUM(user_num)                                         AS user_num
                     , SUM(wx_num)                                           AS wx_num
                     , SUM(collect_num)                                      AS collect_num
                     , SUM(pay_user_num)                                     AS pay_user_num
                     , SUM(pay_num)                                          AS pay_num
                     , SUM(pay_sum)                                          AS pay_sum
                     , NVL(SUM(pay_sum) / SUM(cost_real), 0)                 AS roi
                     , NVL(SUM(pay_num) / SUM(user_num) * 100, 0)            AS conv_rate
                     , NVL(SUM(cost_real) / SUM(user_num), 0)                AS cac
                     , NVL(SUM(wx_num) / SUM(payment_num) * 100, 0)          AS wx_rate
                     , NVL(SUM(wx_active_num) / SUM(payment_num) * 100, 0)   AS wx_active_rate
                     , NVL(SUM(collect_num) / SUM(user_num) * 100, 0)        AS collect_rate
                     , NVL(SUM(collect_active_num) / SUM(user_num) * 100, 0) AS collect_active_rate
                     , NVL(SUM(ifcome0) / SUM(user_num) * 100, 0)               ifcome0_rate
                     , NVL(SUM(ifok0) / SUM(user_num) * 100, 0)                 ifok0_rate
                     , NVL(SUM(ifcome1) / SUM(user_num) * 100, 0)               ifcome1_rate
                     , NVL(SUM(ifok1) / SUM(user_num) * 100, 0)                 ifok1_rate
                     , NVL(SUM(ifcome2) / SUM(user_num) * 100, 0)               ifcome2_rate
                     , NVL(SUM(ifok2) / SUM(user_num) * 100, 0)                 ifok2_rate
                     , NVL(SUM(ifcome3) / SUM(user_num) * 100, 0)               ifcome3_rate
                     , NVL(SUM(ifok3) / SUM(user_num) * 100, 0)                 ifok3_rate
                     , NVL(SUM(ifcome4) / SUM(user_num) * 100, 0)               ifcome4_rate
                     , NVL(SUM(ifok4) / SUM(user_num) * 100, 0)                 ifok4_rate
                     , NVL(SUM(ifcome5) / SUM(user_num) * 100, 0)               ifcome5_rate
                     , NVL(SUM(ifok5) / SUM(user_num) * 100, 0)                 ifok5_rate
                     , SUM(wx_active_num)                                    AS wx_active_num
                     , SUM(collect_active_num)                               AS collect_active_num
                     , SUM(ifcome0)                                          AS ifcome0
                     , SUM(ifok0)                                            AS ifok0
                     , SUM(ifcome1)                                          AS ifcome1
                     , SUM(ifok1)                                            AS ifok1
                     , SUM(ifcome2)                                          AS ifcome2
                     , SUM(ifok2)                                            AS ifok2
                     , SUM(ifcome3)                                          AS ifcome3
                     , SUM(ifok3)                                            AS ifok3
                     , SUM(ifcome4)                                          AS ifcome4
                     , SUM(ifok4)                                            AS ifok4
                     , SUM(ifcome5)                                          AS ifcome5
                     , SUM(ifok5)                                            AS ifok5
                FROM r1
                -- where cat is not null
-- and cat <> '无'

                GROUP BY d_date
                       , cat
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
                       , sucai_type)*/

INSERT
OVERWRITE
TABLE
app.c_app_course_daily_tencentsucai_dashboard
PARTITION
(
dt = '${datebuf}'
)
SELECT *
FROM r1
WHERE platform_name IN ('腾讯');

DFS -touchz /dw/app/c_app_course_daily_tencentsucai_dashboard/dt=${datebuf}/_SUCCESS;

