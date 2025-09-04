SET mapred.job.name="c_app_course_daily_livecost_dashboard#${datebuf}";
USE app;
CREATE TABLE IF NOT EXISTS app.c_app_course_daily_livecost_dashboard
(
    d_date              string COMMENT '日期',
    grouptype           string COMMENT '分组',
    cat                 string COMMENT '品类',
    ad_department_h5    string COMMENT 'h5投放部门',
    ad_department_cost  string COMMENT '账户投放部门',
    platform_name       string COMMENT '渠道',
    pos                 string COMMENT '版位',
    h5_id               string COMMENT 'H5ID',
    h5_owner_name       string COMMENT 'H5归属人',
    price               string COMMENT '价格(元)',
    link_type_v2        string COMMENT '链路类型(新)',
    mobile              string COMMENT '收集手机号',
    agent               string COMMENT '代理',
    cost_id             string COMMENT '账户id',
    cost                float COMMENT '账面消耗(元)',
    cost_real           float COMMENT '实际消耗(元)',
    compensation_cost   float COMMENT '赔付金额(元)',
    submit_num          INT COMMENT '表单填写例子数(个)',
    payment_num         INT COMMENT '支付成功例子数(个)',
    user_num            INT COMMENT '例子数(个)',
    wx_num              INT COMMENT '加微例子数(个)',
    collect_num         INT COMMENT '填问卷例子数(个)',
    pay_num_D4          float COMMENT 'D4正价课订单数(单)',
    pay_sum_D4          float COMMENT 'D4正价课GMV(元)',
    roi_D4              float COMMENT 'ROI_D4',
    pay_num_D8          float COMMENT 'D8正价课订单数(单)',
    pay_sum_D8          float COMMENT 'D8正价课GMV(元)',
    roi_D8              float COMMENT 'ROI_D8',
    cac                 float COMMENT '账面CAC',
    cac_real            float COMMENT '实际CAC',
    conv_rate           float COMMENT '转化率=正价课订单数/例子数(%)',
    wx_rate             float COMMENT '加微率=加微例子数/例子数(%)',
    wx_active_rate      float COMMENT '主动加微率=主动加微例子数/例子数(%)',
    collect_rate        float COMMENT '问卷率=填问卷例子数/例子数(%)',
    collect_active_rate float COMMENT '主动问卷率=主动填问卷例子数/例子数(%)',
    d0_come_rate        float COMMENT '导学课到课率(%)',
    d0_ok_rate          float COMMENT '导学课完课率(%)',
    d1_come_rate        float COMMENT 'D1到课率(%)',
    d1_ok_rate          float COMMENT 'D1完课率(%)',
    d2_come_rate        float COMMENT 'D2到课率(%)',
    d2_ok_rate          float COMMENT 'D2完课率(%)',
    d3_come_rate        float COMMENT 'D3到课率(%)',
    d3_ok_rate          float COMMENT 'D3完课率(%)',
    d4_come_rate        float COMMENT 'D4到课率(%)',
    d4_ok_rate          float COMMENT 'D4完课率(%)',
    d5_come_rate        float COMMENT 'D5到课率(%)',
    d5_ok_rate          float COMMENT 'D5完课率(%)',
    m_olduv_rate        float COMMENT '重复例子占比(历史至今)(%)',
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
    olduser_num30       int COMMENT '重复例子(30天)(个)'
)
    COMMENT '培训主题数仓-app层-直播账户粒度日报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_daily_livecost_dashboard';

SET hive.execution.engine=mr;
SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;



--  api抓取的消耗数据
DROP TABLE cost_api;
CREATE TEMPORARY TABLE cost_api AS
    (SELECT d_date          --  投放日期
          , cat             --  品类
          , platform--  渠道
          , if(cost_id rlike '抖音-千川直播（虚拟）-',cost_id,price) as price      --  价格
          , if(cost_id rlike '抖音-千川直播（虚拟）-',cost_id,mobile) as mobile--  收集手机号
          , if(cost_id rlike '抖音-千川直播（虚拟）-',cost_id,link_type_v2) as link_type_v2  --  链路类型(新),获客助手等
          , pos             --  版位
          , cost_id         --  账户id
          , if(cost_id rlike '抖音-千川直播（虚拟）-',cost_id,advertiser_name) as advertiser_name --  账户名称
          , if(cost_id rlike '抖音-千川直播（虚拟）-',cost_id,agent) as agent
          , if(cost_id rlike '抖音-千川直播（虚拟）-',cost_id,ad_id) as ad_id   --  计划id
          , cost            --  账面消耗
          , cost_real       --  实际消耗
          , case when cost_id = '直播一组-千川直播（虚拟）' then '直播一部-千川直播（虚拟）录入'
                 when cost_id = '直播一组-千川直播（虚拟）八段锦' then '直播一部-千川直播（虚拟）八段锦录入'
                 else ad_department end as ad_department
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '${datebuf}'
       AND d_date <= '${datebuf}'
       AND (pos NOT RLIKE '千川' OR d_date >= '2025-07-14' OR cost_id rlike '直播一组-千川直播（虚拟）')
       AND !(d_date >= '2025-07-14' AND cost_id rlike '直播一组-千川直播（虚拟）')
    )

;

DROP TABLE mid;
CREATE TEMPORARY TABLE mid AS
    ( --  按日+adid维度聚合用户
        SELECT TO_DATE(created_at)                                                                AS d_date
             , cat
             , ad_department
             , platform
             , platform_name
             , price
             , link_type_v1
             , link_type_v2
             , mobile
             , pos
             , h5_id                                                                                                    --  多了h5_id
             , nvl(h5_owner_name,'未知') as h5_owner_name
             , cost_id2 as cost_id
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))                                                                    AS user_num           --  例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4), member_id,
                        NULL))                                                                    AS wx_num             --  加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4) AND wx_active = 1, member_id,
                        NULL))                                                                    AS wx_active_num      --  主动加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1,
                        member_id,
                        NULL))                                                                    AS collect_num        --  填问卷uv
             , COUNT(IF(
                member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1 AND
                collect_active = 1, member_id,
                NULL))                                                                            AS collect_active_num --  主动问卷uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifbuy,
                      0))                                                                         AS pay_user_num       --  购买正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num,
                      0))                                                                         AS pay_num            --  正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                      0))                                                                         AS pay_sum            --  正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome0,
                      0))                                                                         AS ifcome0            --  导学课到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok0,
                      0))                                                                         AS ifok0              --  导学课完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome1,
                      0))                                                                         AS ifcome1            --  D1到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok1,
                      0))                                                                         AS ifok1              --  D1完课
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
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, is_old_user,
                      0))                                                                         AS olduser_num        --  老用户例子数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, is_old_user_30,
                      0))                                                                         AS olduser_num30      --  老用户例子数30
             , SUM(COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                            NULL)))
                   OVER (PARTITION BY TO_DATE(created_at)
                       --                        , cat
--                        , platform
--                        , platform_name
--                        , price
--                        , link_type_v1
--                        , link_type_v2
--                        , mobile
--                        , pos
                       ,cost_id2)                                                             AS user_num_all       --  日+计划粒度的总用户 --  250117 增加维度，解决消耗和1416不一致问题
             , SUM(COUNT(member_id))
                   OVER (PARTITION BY TO_DATE(created_at)
                       --                        , cat
--                        , platform
--                        , platform_name
--                        , price
--                        , link_type_v1
--                        , link_type_v2
--                        , mobile
--                        , pos
                       , cost_id2)                                                             AS submit_num_all     --  250120 日+计划粒度的总提交表单用户
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D4,
                      0))                                                                         AS pay_num_D4         --  正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D4,
                      0))                                                                         AS pay_sum_D4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D8,
                      0))                                                                         AS pay_num_D8         --  正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D8,
                      0))                                                                         AS pay_sum_D8

        FROM (SELECT * FROM dws.dws_sale_camping_user_day WHERE dt = '${datebuf}') user_info
        GROUP BY TO_DATE(created_at)
               , cat
               , ad_department
               , platform
               , platform_name
               , price
               , link_type_v1
               , link_type_v2
               , mobile
               , pos
               , h5_id --  多了h5_id
               , nvl(h5_owner_name,'未知')
               , cost_id2);
--  这里用户的度量是按天、H5ID、adid的粒度算的


DROP TABLE IF EXISTS compensate_data;
CREATE TEMPORARY TABLE compensate_data AS
SELECT a.advertiser_id
     , a.start_date
     , a.end_date
     , b.d_date
     , a.compensate_amount
     , NVL(b.user_num, 0) AS user_num
     , NVL(SUM(b.user_num) OVER ( PARTITION BY a.advertiser_id,a.start_date,a.end_date),
           0)             AS num --  区间内总例子数
FROM (
         --  计划粒度赔付金额
         SELECT advertiser_id
              , start_date
              , end_date
              , SUM(CAST(compensate_amount AS FLOAT)) AS compensate_amount
         FROM dwd.dwd_douyin_adid_compensate_amount
         WHERE dt = '${datebuf}'
         GROUP BY advertiser_id
                , start_date
                , end_date) a
         LEFT JOIN
     (SELECT d_date
           , cost_id
           , SUM(user_num) AS user_num
      FROM mid
      GROUP BY d_date
             , cost_id) b --  例子
     ON a.advertiser_id = b.cost_id
         AND a.start_date <= b.d_date AND a.end_date >= b.d_date
;


--  分摊赔付金额 非空耗部分
DROP TABLE IF EXISTS no_waster_process_data;
CREATE TEMPORARY TABLE no_waster_process_data AS
SELECT advertiser_id
     , compensate_amount
     , start_date
     , end_date
     , d_date
     , user_num
     , num
     , (NVL(user_num / num, 0) * compensate_amount) AS peifu_amount --  按照加权分摊
FROM compensate_data
WHERE user_num > 0
;


--  user_num = 0 但是能关联上d_date ,按照天数均分赔付金额
DROP TABLE IF EXISTS waste_process_data;
CREATE TEMPORARY TABLE waste_process_data AS
SELECT           advertiser_id
     , compensate_amount
     , start_date
     , end_date
     , d_date
     , user_num
     , num
     , SUM(NVL(compensate_amount / num1, 0)) AS peifu_amount
FROM  (SELECT   advertiser_id
            , compensate_amount
            , start_date
            , end_date
            , d_date
            , user_num
            , num
            , COUNT(*) OVER ( PARTITION BY advertiser_id,start_date,end_date) AS num1
       FROM (SELECT advertiser_id
                  , compensate_amount
                  , start_date
                  , end_date
                  , b.date_id AS d_date
                  , user_num
                  , num
             FROM (SELECT *
                   FROM compensate_data
                   WHERE user_num = 0
                     AND num = 0 --  如果总例子数大于0 说明这个赔付分到这个区间内的其他日期上了
                  ) a
                      LEFT JOIN
                  (
                      --  关联日期为表填充数据
                      SELECT *
                      FROM dim.dim_natural_date) b
                  ON b.date_id >= a.start_date
                      AND b.date_id <= a.end_date) aa) a
GROUP BY  advertiser_id
       , compensate_amount
       , start_date
       , end_date
       , d_date
       , user_num
       , num;



--  赔付金额汇总
DROP TABLE IF EXISTS waste_all_data;
CREATE TEMPORARY TABLE waste_all_data AS
SELECT d_date
     , advertiser_id
     , SUM(peifu_amount) AS peifu_amount
FROM (
-- 空耗
         SELECT d_date
              , advertiser_id
              , CAST(peifu_amount AS float) AS peifu_amount
         FROM waste_process_data
-- 非空耗
         UNION ALL
         SELECT CAST(d_date AS string)      AS d_date
              , advertiser_id
              , SUM(CAST(peifu_amount AS float)) AS peifu_amount
         FROM no_waster_process_data
         GROUP BY d_date, advertiser_id) aa
GROUP BY d_date
       , advertiser_id
;


-- 消耗关联计算好的日赔付
DROP TABLE IF EXISTS cost_api2;
CREATE TEMPORARY TABLE cost_api2 AS
SELECT a.d_date                                 --  投放日期
     , a.cat                                    --  品类
     , a.platform--  渠道
     , a.price                                  --  价格
     , a.mobile--  收集手机号
     , a.link_type_v2                           --  链路类型(新),获客助手等
     , a.pos                                    --  版位
     , a.cost_id                                --  账户id
     , a.advertiser_name                        --  账户名称
     , a.agent
     , a.ad_department
     , SUM(a.cost)                 AS cost      --  账面消耗
     , SUM(a.cost_real)            AS cost_real --  实际消耗
     , SUM(NVL(b.peifu_amount, 0)) AS peifu_amount
FROM (SELECT d_date                 --  投放日期
           , cat                    --  品类
           , platform--  渠道
           , price                  --  价格
           , mobile--  收集手机号
           , link_type_v2           --  链路类型(新),获客助手等
           , pos                    --  版位
           , cost_id                --  账户id
           , advertiser_name        --  账户名称
           , agent
           , ad_department
           , SUM(cost)      AS cost --  账面消耗
           , SUM(cost_real) AS cost_real
      FROM cost_api
      GROUP BY d_date          --  投放日期
             , cat             --  品类
             , platform--  渠道
             , price           --  价格
             , mobile--  收集手机号
             , link_type_v2    --  链路类型(新),获客助手等
             , pos             --  版位
             , cost_id         --  账户id
             , advertiser_name --  账户名称
             , agent
             , ad_department) a
         LEFT JOIN
     waste_all_data b
     ON a.d_date = b.d_date
         AND a.cost_id = b.advertiser_id
GROUP BY a.d_date          --  投放日期
       , a.cat             --  品类
       , a.platform--  渠道
       , a.price           --  价格
       , a.mobile--  收集手机号
       , a.link_type_v2    --  链路类型(新),获客助手等
       , a.pos             --  版位
       , a.cost_id         --  账户id
       , a.advertiser_name --  账户名称
       , a.agent
       , a.ad_department
;

-- 关联消耗和聚合的用户数
DROP TABLE IF EXISTS r1;
CREATE TEMPORARY TABLE r1 AS
    (SELECT COALESCE(a.d_date, b.d_date)                            AS d_date
          , COALESCE(b.cat, a.cat, '无')                            AS cat
          , COALESCE(a.ad_department,'无')                          AS ad_department_cost
          , COALESCE(b.ad_department,'无')                          AS ad_department_h5
          , COALESCE(b.platform_name, a.platform, '无')            AS platform_name
          , COALESCE(b.price, a.price, '无')                       AS price
          --  , COALESCE(CONCAT(a.price, a.mobile), '无')           AS link_type_v1
          , COALESCE(b.link_type_v2, a.link_type_v2, '无')         AS link_type_v2
          , COALESCE(b.mobile, a.mobile, '无')                     AS mobile
          , COALESCE(b.pos, a.pos, '无')                           AS pos
          , COALESCE(b.h5_id, '无')                                AS h5_id
          , NVL(b.h5_owner_name, '未知')                           AS h5_owner_name
          , COALESCE(a.agent, '无')                                AS agent
          , CONCAT('id_', COALESCE(a.cost_id, b.cost_id, 'other')) AS cost_id
          , COALESCE(a.advertiser_name, '')                        AS cost_name
          , COALESCE(cost * user_num / user_num_all, cost * submit_num / submit_num_all,
                     cost)                                         AS cost         --  20240823 tangwenqi 关联不上的消耗，取消耗，不做拆分处理
          , COALESCE(cost_real * user_num / user_num_all, cost_real * submit_num / submit_num_all,
                     cost_real)                                    AS cost_real    --  20240823 tangwenqi 关联不上的消耗，取消耗，不做拆分处理

          , COALESCE(peifu_amount * user_num / user_num_all, peifu_amount * submit_num / submit_num_all,
                     peifu_amount)                                 AS peifu_amount --  20240823 tangwenqi 关联不上的消耗，取消耗，不做拆分处理
          , NVL(submit_num, 0)                                     AS submit_num
          , NVL(payment_num, 0)                                    AS payment_num
          , NVL(user_num, 0)                                       AS user_num
          , NVL(olduser_num, 0)                                    AS olduser_num
          , NVL(olduser_num30, 0)                                  AS olduser_num30
          , NVL(wx_num, 0)                                         AS wx_num
          , NVL(wx_active_num, 0)                                  AS wx_active_num
          , NVL(collect_num, 0)                                    AS collect_num
          , NVL(collect_active_num, 0)                             AS collect_active_num
          , NVL(pay_user_num, 0)                                   AS pay_user_num
          , NVL(pay_num, 0)                                        AS pay_num
          , NVL(pay_sum, 0)                                        AS pay_sum
          , NVL(ifcome0, 0)                                        AS ifcome0
          , NVL(ifok0, 0)                                          AS ifok0
          , NVL(ifcome1, 0)                                        AS ifcome1
          , NVL(ifok1, 0)                                          AS ifok1
          , NVL(ifcome2, 0)                                        AS ifcome2
          , NVL(ifok2, 0)                                          AS ifok2
          , NVL(ifcome3, 0)                                        AS ifcome3
          , NVL(ifok3, 0)                                          AS ifok3
          , NVL(ifcome4, 0)                                        AS ifcome4
          , NVL(ifok4, 0)                                          AS ifok4
          , NVL(ifcome5, 0)                                        AS ifcome5
          , NVL(ifok5, 0)                                          AS ifok5
          , NVL(pay_num_D4, 0)                                     AS pay_num_D4
          , NVL(pay_sum_D4, 0)                                     AS pay_sum_D4
          , NVL(pay_num_D8, 0)                                     AS pay_num_D8
          , NVL(pay_sum_D8, 0)                                     AS pay_sum_D8
     FROM cost_api2 a FULL JOIN
          mid b
          ON a.d_date = b.d_date
              AND a.cost_id = b.cost_id);



DROP TABLE IF EXISTS result_adid;
CREATE TABLE result_adid AS
    (SELECT d_date
          , CASE
                WHEN GROUPING__ID = 3 THEN '0_H5ID'
                WHEN GROUPING__ID = 0 THEN '1_账户'
            END                                                      grouptype
          , cat
          , ad_department_cost
          , ad_department_h5
          , platform_name
          , pos
          , h5_id
          , h5_owner_name
          , price
          , link_type_v2
          , mobile
          , agent
          , cost_id
          , SUM(cost)                                             AS cost                --  账面消耗
          , SUM(cost_real)                                        AS cost_real           -- 实际消耗
          , SUM(peifu_amount)                                     AS compensation_cost   -- 赔付金额
          , SUM(submit_num)                                       AS submit_num          -- 提交
          , SUM(payment_num)                                      AS payment_num         -- 支付
          , SUM(user_num)                                         AS user_num            -- 例子数
          , SUM(wx_num)                                           AS wx_num              -- 加微数
          , sum(collect_num) as collect_num -- 问卷数
          --  ,sum(pay_user_num) as pay_user_num -- 购买正价课例子数
          , SUM(pay_num)                                          AS pay_num             -- 正价课订单数 ？？用哪个
          , SUM(pay_sum)                                          AS pay_sum             -- 正价课GMV
          , NVL(SUM(pay_sum) / SUM(cost_real), 0)                 AS roi                 --  roi
          , NVL(SUM(cost) / SUM(user_num), 0)                     AS cac                 --  账面cac
          , NVL(SUM(cost_real) / SUM(user_num), 0)                AS cac_real            --  实际cac
          , NVL(SUM(pay_num) / SUM(user_num) * 100, 0)            AS conv_rate           -- 转化率
          , NVL(SUM(wx_num) / SUM(payment_num) * 100, 0)          AS wx_rate             --  加微率
          , NVL(SUM(wx_active_num) / SUM(payment_num) * 100, 0)   AS wx_active_rate      -- 主动加微率
          , NVL(SUM(collect_num) / SUM(user_num) * 100, 0)        AS collect_rate        --  问卷率
          , NVL(SUM(collect_active_num) / SUM(user_num) * 100, 0) AS collect_active_rate -- 主动问卷率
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
          , SUM(olduser_num)                                      AS olduser_num
          , SUM(olduser_num30)                                    AS olduser_num30
          , NVL(SUM(olduser_num) / SUM(user_num) * 100, 0)        AS m_olduv_rate--  老用户例子占比
          , NVL(SUM(olduser_num30) / SUM(user_num) * 100, 0)      AS m_olduv_rate30--  老用户例子占比30
          , SUM(pay_num_D4)                                       AS pay_num_D4
          , SUM(pay_sum_D4)                                       AS pay_sum_D4
          , NVL(SUM(pay_sum_D4) / SUM(cost_real), 0)              AS roi_D4
          , SUM(pay_num_D8)                                       AS pay_num_D8
          , SUM(pay_sum_D8)                                       AS pay_sum_D8
          , NVL(SUM(pay_sum_D8) / SUM(cost_real), 0)              AS roi_D8
     FROM r1
     -- where cat is not null
-- and cat <> '无'
     GROUP BY d_date
            , cat
            , ad_department_cost
            , ad_department_h5
            , platform_name
            , pos
            , h5_id -- add
            , h5_owner_name
            , price
            , link_type_v2
            , mobile
            , agent
            , cost_id
         GROUPING SETS (
            (d_date, cat, ad_department_cost,ad_department_h5, platform_name, pos, h5_id, h5_owner_name, price
            , link_type_v2, mobile)
            , (d_date, cat, ad_department_cost,ad_department_h5, platform_name, pos, h5_id, h5_owner_name, price
            , link_type_v2, mobile, agent, cost_id)
         ));


INSERT OVERWRITE TABLE app.c_app_course_daily_livecost_dashboard PARTITION (dt = '${datebuf}')
SELECT d_date
     , grouptype
     , cat
     , NVL(ad_department_h5, 'ALL-汇总') AS ad_department_h5
     , NVL(ad_department_cost, 'ALL-汇总') AS ad_department_cost
     , platform_name
     , pos
     , h5_id
     , h5_owner_name
     , price
     , link_type_v2
     , mobile
     , COALESCE(agent, 'ALL-汇总')       name
     , COALESCE(cost_id, 'ALL-汇总')     costid
     , cost
     , cost_real
     , compensation_cost
     , submit_num
     , payment_num
     , user_num
     , wx_num
     , collect_num
     , pay_num_D4
     , pay_sum_D4
     , roi_D4
     , pay_num_D8
     , pay_sum_D8
     , roi_D8
     , cac
     , cac_real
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
     , m_olduv_rate
     , m_olduv_rate30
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
     , olduser_num
     , olduser_num30
FROM result_adid
WHERE platform_name = '抖音'
  AND pos LIKE '%直播%'
  AND pos <> '千川直播'
ORDER BY grouptype
       , cat
       , ad_department_h5
       , ad_department_cost
       , platform_name
       , pos
       , h5_id
       , h5_owner_name
       , price
       , link_type_v2
       , mobile
       , name
       , costid
;