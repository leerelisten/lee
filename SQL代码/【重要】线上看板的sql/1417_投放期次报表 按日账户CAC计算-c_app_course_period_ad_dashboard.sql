-- tittle
-- 投放日期 分组类型 
-- 品类 渠道 链路 版位 代理 账户id 计划id 
-- 账面支出 实际支出
-- 表单填写uv 支付成功uv 例子数(分配销售uv) 加微uv 问卷填写uv 正价课订单数 正价课金额 ROI=正价课金额/实际支出 转化率=正价课订单数/分配销售uv 实际CAC=实际支出/分配销售uv 
-- 主动加微率 主动问卷填写率 导学课到课率 导学课完课率 D1-D5到课完课率
-- 主动加微uv 主动问卷填写uv 导学课到课uv 导学课完课uv D1-D5到课完课uv
-- #账面CAC=账面支出/分配销售uv #加微CAC=实际支出/加微uv #主动加微uv #主动问卷填写uv  #D1-D7到课完课作业uv #素材id #购买正价课uv
-- #回传预留: 提交表单回传 支付成功回传 加微成功回传 问卷填写回传 导学课到课回传 D1到课回传

-- 1_期次
-- 2_期次x渠道
-- 3_期次x渠道x版位
-- 4_期次x价格
-- 5_期次x渠道x版位x价格
-- 6_期次x渠道x版位x价格x新链路
-- 7_期次x渠道x版位x价格x新链路x手机号
-- 8_期次x渠道x版位x价格x新链路x手机号x账户

-- 已兼容人工导入的消耗


SET mapred.job.name="c_app_course_period_ad_dashboard#${datebuf}";
USE app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_period_ad_dashboard
(
    d_date              string COMMENT '日期',
    goods_name          string COMMENT '期次',
    grouptype           string COMMENT '分组类型',
    platform_name       string COMMENT '渠道',
    pos                 string COMMENT '版位',
    price               string COMMENT '价格',
    link_type_v2        string COMMENT '链路类型(新)',
    mobile              string COMMENT '收集手机号',
    cost_id             string COMMENT '账户',
    cost                float COMMENT '账面消耗(元)',
    cost_real           float COMMENT '实际消耗(元)',
    submit_num          int COMMENT '表单填写例子数(个)',
    payment_num         int COMMENT '支付成功例子数(个)',
    user_num            int COMMENT '例子数(个)',
    wx_num              int COMMENT '加微例子数(个)',
    collect_num         int COMMENT '填问卷例子数(个)',
    pay_num_D4          float COMMENT 'D4正价课订单数',
    pay_sum_D4          float COMMENT 'D4正价课GMV',
    roi_D4              float COMMENT 'D4ROI',
    pay_num_D7          float COMMENT 'D7正价课订单数',
    pay_sum_D7          float COMMENT 'D7正价课GMV',
    pay_num_D14         float COMMENT 'D14正价课订单数',
    pay_sum_D14         float COMMENT 'D14正价课GMV',
    pay_user_num        int COMMENT '购买正价课例子数(个)',
    pay_num             float COMMENT '正价课订单数',
    pay_sum             float COMMENT '正价课GMV',
    roi_D7              float COMMENT 'D7ROI',
    roi_D14             float COMMENT 'D14ROI',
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
    COMMENT '培训主题数仓-投放数据期次报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_period_ad_dashboard';

SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;


-- 改用账户日CAC进行计算
WITH cost AS
    (SELECT costid         AS cost_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '${datebuf}'
     GROUP BY costid
            , d_date)
   , users AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT *
          , CASE
                WHEN a.pos = '本地推直播' THEN '直播一组-本地推直播'
                WHEN a.pos = '腾讯视频号直播付费流' THEN '直播二组-视频号直播'
                WHEN a.pos = '千川直播' THEN '直播三组-千川直播'
                WHEN a.pos = '抖加' THEN '直播一组-抖加'
                WHEN a.pos = '小店随心推' THEN '直播一组-小店随心推'
                ELSE a.cost_id END             AS cost_id2
          , CASE
                WHEN a.pos IN ('千川直播', '腾讯视频号直播付费流', '本地推直播', '抖加', '小店随心推') THEN CONCAT_WS(
                        '-',
                        CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                        SUBSTR(a.goods_name, 4, 2),
                        SUBSTR(a.goods_name, 6, 2))
                ELSE TO_DATE(a.created_at) END AS d_date
     FROM dw.dwd_xt_user a
     WHERE a.dt = '${datebuf}'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       AND a.goods_name NOT LIKE '%测试%')
   , user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '${datebuf}'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
     -- and to_date(created_at) >= '2024-07-01'
     GROUP BY cost_id2
            , d_date)
   , cac AS
    (SELECT a.cost_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2
                            AND a.d_date = b.d_date)
   , buycourse AS
    ( -- 用户+归属期次对应的订单数和金额，不考虑退费
        SELECT a.user_id
             , a.owner_class
             -- ,b.cat -- 20240821去掉人为定义的品类
             , SUM(pay_num) pay_num
             , SUM(pay_sum) pay_sum
        FROM dw.tdlive_xiaoe_order_dt a
                 JOIN
             (SELECT xe_id
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN '太极'
                         WHEN TRIM(goods_name) LIKE '%唤活养生%' THEN '养生'
                         WHEN TRIM(goods_name) LIKE '%变美%' THEN '中医变美'
                         WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
                         WHEN TRIM(goods_name) RLIKE '(系统课|试学课)$|形韵课' THEN '古典舞' END AS cat
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%', 0.5, 1.0)
                         WHEN TRIM(goods_name) LIKE '%唤活养生%' THEN 1.0
                         WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN 1.0
                         WHEN TRIM(goods_name) LIKE '%变美%' THEN 1.0
                         WHEN TRIM(goods_name) RLIKE '系统课$|形韵课' THEN 1.0
                         WHEN TRIM(goods_name) RLIKE '试学课$' THEN 0.25
                         ELSE 0.0 END                                                            AS pay_num
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%', 999, 1980)
                         WHEN TRIM(goods_name) RLIKE '唤活养生|形韵课|瑜伽' THEN 1980
                         WHEN TRIM(goods_name) RLIKE '系统课$' THEN 3980
                         WHEN TRIM(goods_name) LIKE '%变美%' THEN 1980
                         WHEN TRIM(goods_name) RLIKE '试学课$' THEN 999
                         ELSE 0 END                                                              AS pay_sum
              FROM dw.tdlive_xiaoe_special
              WHERE goods_name NOT RLIKE '测试|定金|占座|老学员|回放'
                AND goods_name RLIKE '筑基|唤活养生|瑜伽|变美|形韵课|(系统课|试学课)$'
                AND price_high > 19900) b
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
   , buycourse_d4 AS
    ( -- 用于计算D4ROI相关数据
        SELECT a.user_id
             , a.owner_class
             --    ,b.cat -- 不使用自定义的品类，只使用用户小鹅通id+专栏id
             , a.pay_time
             , b.pay_num
             , b.pay_sum
             , ROW_NUMBER() OVER (PARTITION BY a.user_id,a.owner_class ORDER BY a.pay_time ASC) AS rnum -- 如果同一期支付多次 只取首次支付成功时间
        FROM dw.tdlive_xiaoe_order_dt a
                 JOIN
             (SELECT xe_id
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN '太极'
                         WHEN TRIM(goods_name) LIKE '%唤活养生%' THEN '养生'
                         WHEN TRIM(goods_name) LIKE '%变美%' THEN '中医变美'
                         WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
                         WHEN TRIM(goods_name) RLIKE '(系统课|试学课)$|形韵课' THEN '古典舞' END AS cat
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%', 0.5, 1.0)
                         WHEN TRIM(goods_name) LIKE '%唤活养生%' THEN 1.0
                         WHEN TRIM(goods_name) LIKE '%变美%' THEN 1.0
                         WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN 1.0
                         WHEN TRIM(goods_name) RLIKE '系统课$|形韵课' THEN 1.0
                         WHEN TRIM(goods_name) RLIKE '试学课$' THEN 0.25
                         ELSE 0.0 END                                                            AS pay_num
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%', 999, 1980)
                         WHEN TRIM(goods_name) RLIKE '唤活养生|形韵课|瑜伽' THEN 1980
                         WHEN TRIM(goods_name) LIKE '%变美%' THEN 1980
                         WHEN TRIM(goods_name) RLIKE '系统课$' THEN 3980
                         WHEN TRIM(goods_name) RLIKE '试学课$' THEN 999
                         ELSE 0 END                                                              AS pay_sum
              FROM dw.tdlive_xiaoe_special
              WHERE goods_name NOT RLIKE '测试|定金|占座|老学员|回放'
                AND goods_name RLIKE '筑基|变美'
                AND price_high > 19900) b
             ON a.resource_id = b.xe_id
        WHERE a.dt = '${datebuf}'
          AND TO_DATE(a.pay_time) <= '${datebuf}'
          -- AND to_date(a.pay_time) >= '2024-07-01'
          AND a.resource_type IN (8, 100008)
          AND a.order_state IN (1, 10, 11)
          AND a.price > 0
          AND a.xiaoe_order_type != '开放API导入订单'
          AND b.xe_id IS NOT NULL)
   , user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id
             , a.cat
             , a.platform_name
             , a.h5_id
             , a.p_source
             , a.pos
             , a.mobile
             , a.price
             , CASE WHEN a.link_type_v2 = '新一键' THEN '新一键授权' ELSE a.link_type_v2 END AS link_type_v2
             , a.created_at
             , a.wx_rel_status
             , a.goods_name
             , a.xe_id
             , a.ifcollect
             , a.trade_state
             , a.member_status
             , a.sales_id
             , a.cost_id2                                                                    AS cost_id -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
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
             -- 人为定义非标等渠道的消耗
             , CASE
            -- 11.04日调整非标版位定价
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos NOT IN ('KOL直播', '花螺直播', '达人KOC') THEN 50
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos = 'KOL直播' THEN 100
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos = '花螺直播' THEN 80
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos = '达人KOC' THEN 60

            -- 之前逻辑
                   WHEN a.platform_name = '非标' AND a.pos NOT IN ('花螺直播', 'KOL直播', '糖豆信息流', '达人KOC')
                       THEN 50
                   WHEN a.pos IN ('花螺直播', 'KOL直播') THEN IF(TO_DATE(a.created_at) >= '2024-10-16', 100, 120)
                   WHEN a.pos = '糖豆信息流' THEN 50
                   WHEN a.pos = '达人KOC' THEN 80
                   WHEN a.platform_name = '小糖私域' THEN 50
                   ELSE NVL(d.cac, 0) END                                                    AS cac
             , CASE
            -- 11.04日调整非标版位定价
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos NOT IN ('KOL直播', '花螺直播', '达人KOC') THEN 50
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos = 'KOL直播' THEN 100
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos = '花螺直播' THEN 80
                   WHEN TO_DATE(a.created_at) >= '2024-11-04' AND a.platform_name = '非标' AND
                        a.pos = '达人KOC' THEN 60

            -- 之前逻辑
                   WHEN a.platform_name = '非标' AND a.pos NOT IN ('花螺直播', 'KOL直播', '糖豆信息流', '达人KOC')
                       THEN 50
                   WHEN a.pos IN ('花螺直播', 'KOL直播') THEN IF(TO_DATE(a.created_at) >= '2024-10-16', 100, 120)
                   WHEN a.pos = '糖豆信息流' THEN 50
                   WHEN a.pos = '达人KOC' THEN 80
                   WHEN a.platform_name = '小糖私域' THEN 50
                   ELSE NVL(d.cac_real, 0) END                                               AS cac_real
             , NVL(CASE
                       -- 24.09.29更新，从0930期开始接下来要跑的“线上训练营”的版本d4是7点55上课，9点57下课哈
                       WHEN a.goods_name RLIKE '线上训练营' AND SUBSTR(a.goods_name, 2, 6) >= '240930' AND
                            e.pay_time IS NOT NULL
                           THEN IF(e.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) -
                                            3 * 24 * 3600) < 79020
                           , e.pay_num, 0) -- 9点57后30分钟，24.10.16张远要求，改成921点57分
                       WHEN a.goods_name RLIKE '八段锦|5天训练营' AND e.pay_time IS NOT NULL
                           THEN IF(e.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < 21.5
                           , e.pay_num, 0) -- 改为直播结束后30分钟
                       WHEN a.goods_name NOT RLIKE '八段锦|5天训练营' AND e.pay_time IS NOT NULL
                           THEN IF(e.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5 / 6)
                           , e.pay_num, 0)
                       WHEN a.goods_name RLIKE '晨课' AND e.pay_time IS NOT NULL
                           THEN IF(e.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < 8.5
                           , e.pay_num, 0) -- 0910起有晨课班,时间节点为早上8.30
                       ELSE 0 END, 0)                                                        AS pay_num_D4
             , NVL(CASE
                       WHEN a.goods_name RLIKE '线上训练营' AND SUBSTR(a.goods_name, 2, 6) >= '240930' AND
                            e.pay_time IS NOT NULL
                           THEN IF(e.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) -
                                            3 * 24 * 3600) < 79020
                           , e.pay_sum, 0) -- 9点57后30分钟，24.10.16张远要求，改成921点57分
                       WHEN a.goods_name RLIKE '八段锦|5天训练营' AND e.pay_time IS NOT NULL
                           THEN IF(e.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < 21.5
                           , e.pay_sum, 0)
                       WHEN a.goods_name NOT RLIKE '八段锦|5天训练营' AND e.pay_time IS NOT NULL
                           THEN IF(e.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5 / 6)
                           , e.pay_sum, 0)
                       WHEN a.goods_name RLIKE '晨课' AND e.pay_time IS NOT NULL
                           THEN IF(e.pay_time >
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < 8.5
                           , e.pay_sum, 0) -- 0910起有晨课班,时间节点为早上8.30
                       ELSE 0 END, 0)                                                        AS pay_sum_D4

             , IF(e.pay_time >
                  TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                    SUBSTR(a.goods_name, 6, 2)))
                      AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                            TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                SUBSTR(a.goods_name, 4, 2),
                                                                SUBSTR(a.goods_name, 6, 2))))) / 3600 - 6 * 24) < 24
            , e.pay_num, 0)                                                                  AS pay_num_D7
             , IF(e.pay_time >
                  TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                    SUBSTR(a.goods_name, 6, 2)))
                      AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                            TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                SUBSTR(a.goods_name, 4, 2),
                                                                SUBSTR(a.goods_name, 6, 2))))) / 3600 - 6 * 24) < 24
            , e.pay_sum, 0)                                                                  AS pay_sum_D7

             , IF(e.pay_time >
                  TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                    SUBSTR(a.goods_name, 6, 2)))
                      AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                            TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                SUBSTR(a.goods_name, 4, 2),
                                                                SUBSTR(a.goods_name, 6, 2))))) / 3600 - 13 * 24) < 24
            , e.pay_num, 0)                                                                  AS pay_num_D14
             , IF(e.pay_time >
                  TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                    SUBSTR(a.goods_name, 6, 2)))
                      AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                            TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                SUBSTR(a.goods_name, 4, 2),
                                                                SUBSTR(a.goods_name, 6, 2))))) / 3600 - 13 * 24) < 24
            , e.pay_sum, 0)                                                                  AS pay_sum_D14
        FROM users a
                 LEFT JOIN buycourse b -- 最终转化数据
                           ON a.xe_id = b.user_id
                               AND a.special_id = b.owner_class
            -- and a.cat = b.cat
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
                                   , ifok5) c -- 上课数据
                           ON c.id = a.member_id
                               AND c.goods_id = a.special_id
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date
                 LEFT JOIN (SELECT *
                            FROM buycourse_d4
                            WHERE rnum = 1) e -- d4转化数据
                           ON a.xe_id = e.user_id
                               AND a.special_id = e.owner_class)
   , mid AS
    ( -- 按期次+投放属性聚合用户
        SELECT TO_DATE(created_at)                                                                AS d_date
             , goods_name
             , cat
             , platform_name
             , price
             , link_type_v2
             , mobile
             , pos
             , CONCAT('id_', cost_id)                                                             AS cost_id
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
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
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D4,
                      0))                                                                         AS pay_num_D4         -- 正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D4,
                      0))                                                                         AS pay_sum_D4         -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D7,
                      0))                                                                         AS pay_num_D7         -- D7正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D7,
                      0))                                                                         AS pay_sum_D7         -- D7正价课GMV

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D14,
                      0))                                                                         AS pay_num_D14        -- D14正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D14,
                      0))                                                                         AS pay_sum_D14        -- D14正价课GMV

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
        FROM user_info
        GROUP BY TO_DATE(created_at)
               , goods_name
               , cat
               , platform_name
               , price
               , link_type_v2
               , mobile
               , pos
               , CONCAT('id_', cost_id))
   , c_app_course_period_ad_dashboard AS
    (SELECT '${datebuf}'                                          AS d_date
          , goods_name
          , CASE GROUPING__ID
                WHEN 63 THEN '1_期次'
                WHEN 31 THEN '2_期次x渠道'
                WHEN 15 THEN '3_期次x渠道x版位'
                WHEN 55 THEN '4_期次x价格'
                WHEN 7 THEN '5_期次x渠道x版位x价格'
                WHEN 3 THEN '6_期次x渠道x版位x价格x新链路'
                WHEN 1 THEN '7_期次x渠道x版位x价格x新链路x手机号'
                WHEN 0 THEN '8_期次x渠道x版位x价格x新链路x手机号x账户'
            END                                                   AS grouptype
          -- ,GROUPING__ID
          , NVL(platform_name, 'ALL-汇总')                        AS platform_name
          , NVL(pos, 'ALL-汇总')                                  AS pos
          , NVL(price, 'ALL-汇总')                                AS price
          , NVL(link_type_v2, 'ALL-汇总')                         AS link_type_v2
          , NVL(mobile, 'ALL-汇总')                               AS mobile
          , NVL(cost_id, 'ALL-汇总')                              AS cost_id
          , SUM(cost)                                             AS cost
          , SUM(cost_real)                                        AS cost_real
          , SUM(submit_num)                                       AS submit_num
          , SUM(payment_num)                                      AS payment_num
          , SUM(user_num)                                         AS user_num
          , SUM(wx_num)                                           AS wx_num
          , SUM(collect_num)                                      AS collect_num
          , SUM(pay_num_D4)                                       AS pay_num_D4
          , SUM(pay_sum_D4)                                       AS pay_sum_D4
          , NVL(SUM(pay_sum_D4) / SUM(cost_real), 0)              AS roi_D4
          , SUM(pay_num_D7)                                       AS pay_num_D7
          , SUM(pay_sum_D7)                                       AS pay_sum_D7
          , SUM(pay_num_D14)                                      AS pay_num_D14
          , SUM(pay_sum_D14)                                      AS pay_sum_D14
          , SUM(pay_user_num)                                     AS pay_user_num
          , SUM(pay_num)                                          AS pay_num
          , SUM(pay_sum)                                          AS pay_sum
          , NVL(SUM(pay_sum_D7) / SUM(cost_real), 0)              AS roi_D7
          , NVL(SUM(pay_sum_D14) / SUM(cost_real), 0)             AS roi_D14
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
     FROM mid
     GROUP BY goods_name
            , platform_name
            , pos
            , price
            , link_type_v2
            , mobile
            , cost_id
         GROUPING SETS (
            (goods_name)
            , (goods_name, platform_name)
            , (goods_name, platform_name, pos)
            , (goods_name, price)
            , (goods_name, platform_name, pos, price)
            , (goods_name, platform_name, pos, price, link_type_v2)
            , (goods_name, platform_name, pos, price, link_type_v2, mobile)
            , (goods_name, platform_name, pos, price, link_type_v2, mobile, cost_id)
         ))
INSERT
OVERWRITE
TABLE
app.c_app_course_period_ad_dashboard
PARTITION
(
dt = '${datebuf}'
)
SELECT d_date
     , goods_name
     , grouptype
     , platform_name
     , pos
     , price
     , link_type_v2
     , mobile
     , cost_id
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
     , pay_num_D7
     , pay_sum_D7
     , pay_num_D14
     , pay_sum_D14
     , pay_user_num
     , pay_num
     , pay_sum
     , roi_D7
     , roi_D14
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
     -- 24.10.09 新增给内容4部罗昊、王雅婷单独开瑜伽权限
     , CONCAT(IF(goods_name LIKE '%瑜伽%', 'luohao@tangdou.com,wangyating@tangdou.com,', ''),
              CONCAT(
                      'zhangd@tangdou.com,huangr@tangdou.com,zhengm@tangdou.com,zhout@tangdou.com,xieliang@tangdou.com,lihuaqi@tangdou.com,wangdonglei@tangdou.com,tangwenqi@tangdou.com,zhangy@tangdou.com,wangying1@tangdou.com,liyifei@tangdou.com,'
                  , CASE
                        WHEN platform_name = '抖音' AND pos = '头条直播付费流'
                            THEN 'yangyang@tangdou.com,chenfeng@tangdou.com,zhangwenwen@tangdou.com,xiaoao@tangdou.com,wuchong@tangdou.com,guoxuxin@tangdou.com,wangxuebing@tangdou.com,huangyanjun@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,mayuanfei@tangdou.com,shipuyu@tangdou.com,wangzy@tangdou.com,'
                        WHEN platform_name = '抖音' AND pos = '头条直播免费流'
                            THEN 'yangyang@tangdou.com,chenfeng@tangdou.com,zhangwenwen@tangdou.com,xiaoao@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,mayuanfei@tangdou.com,shipuyu@tangdou.com,wangzy@tangdou.com,'
                        WHEN platform_name = '抖音' AND pos = '本地推直播'
                            THEN 'yangyang@tangdou.com,chenfeng@tangdou.com,zhangwenwen@tangdou.com,xiaoao@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,mayuanfei@tangdou.com,shipuyu@tangdou.com,wangzy@tangdou.com,'
                        WHEN platform_name = '抖音' AND pos = '头条信息流'
                            THEN 'xiaoao@tangdou.com,huqinglan@tangdou.com,gannanxiao@tangdou.com,wangqi@tangdou.com,lihaixu@tangdou.com,caizhenglin@tangdou.com,panlongna@tangdou.com,yangwenwen@tangdou.com,tongjingxi@tangdou.com,wangzy@tangdou.com,chenghr@tangdou.com,'
                        WHEN platform_name = '抖音' AND pos = '头条信息流(广州)'
                            THEN 'tongjingxi@tangdou.com,huqinglan@tangdou.com,caizhenglin@tangdou.com,panlongna@tangdou.com,'
                        WHEN platform_name = '抖音' AND pos = '本地推信息流'
                            THEN 'xiaoao@tangdou.com,huqinglan@tangdou.com,gannanxiao@tangdou.com,wangqi@tangdou.com,lihaixu@tangdou.com,caizhenglin@tangdou.com,panlongna@tangdou.com,yangwenwen@tangdou.com,tongjingxi@tangdou.com,wangzy@tangdou.com,chenghr@tangdou.com,'
                        WHEN platform_name = '抖音' AND pos = '千川直播'
                            THEN 'xiaoao@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,mawenfei@tangdou.com,huangtingwei@tangdou.com,chenmingzhu@tangdou.com'
                        WHEN platform_name = '腾讯' AND pos = '腾讯视频号直播付费流'
                            THEN 'zhanghuijing@tangdou.com,huangtingwei@tangdou.com,chenmingzhu@tangdou.com,xiaoao@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,'
                        WHEN platform_name = '腾讯' AND pos = '腾讯视频号直播免费流'
                            THEN 'zhanghuijing@tangdou.com,huangtingwei@tangdou.com,chenmingzhu@tangdou.com,xiaoao@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,'
                        WHEN platform_name = '腾讯' AND pos = '腾讯公众号'
                            THEN 'xiaoao@tangdou.com,huqinglan@tangdou.com,miaoqishen@tangdou.com,gaocan@tangdou.com,caizhenglin@tangdou.com,panlongna@tangdou.com,yangwenwen@tangdou.com,tongjingxi@tangdou.com,wangzy@tangdou.com,chenghr@tangdou.com,'
                        WHEN platform_name = '腾讯' AND pos = '腾讯朋友圈'
                            THEN 'xiaoao@tangdou.com,huqinglan@tangdou.com,miaoqishen@tangdou.com,gaocan@tangdou.com,caizhenglin@tangdou.com,panlongna@tangdou.com,yangwenwen@tangdou.com,tongjingxi@tangdou.com,wangzy@tangdou.com,chenghr@tangdou.com,'
                        WHEN platform_name = '腾讯' AND pos = '腾讯视频号信息流'
                            THEN 'zhanghuijing@tangdou.com,huangtingwei@tangdou.com,chenmingzhu@tangdou.com,xiaoao@tangdou.com,miaoqishen@tangdou.com,gaocan@tangdou.com,caizhenglin@tangdou.com,panlongna@tangdou.com,yangwenwen@tangdou.com,huqinglan@tangdou.com,tongjingxi@tangdou.com,wangzy@tangdou.com'
                        WHEN platform_name = '腾讯' AND pos = '腾讯pcad'
                            THEN 'xiaoao@tangdou.com,huqinglan@tangdou.com,miaoqishen@tangdou.com,gaocan@tangdou.com,caizhenglin@tangdou.com,panlongna@tangdou.com,yangwenwen@tangdou.com,tongjingxi@tangdou.com,wangzy@tangdou.com,chenghr@tangdou.com,'
                        WHEN platform_name = '腾讯' AND pos = '腾讯视频号'
                            THEN 'zhanghuijing@tangdou.com,huangtingwei@tangdou.com,chenmingzhu@tangdou.com,xiaoao@tangdou.com,miaoqishen@tangdou.com,gaocan@tangdou.com,caizhenglin@tangdou.com,panlongna@tangdou.com,yangwenwen@tangdou.com,'
                        WHEN platform_name = '腾讯'
                            THEN 'huqinglan@tangdou.com,tongjingxi@tangdou.com,wangzy@tangdou.com'
                        WHEN platform_name = '腾讯pcad' AND pos = '腾讯公众号'
                            THEN 'xiaoao@tangdou.com,caizhenglin@tangdou.com,panlongna@tangdou.com,yangwenwen@tangdou.com'
                        WHEN platform_name = '腾讯pcad' AND pos = '腾讯朋友圈'
                            THEN 'xiaoao@tangdou.com,caizhenglin@tangdou.com,panlongna@tangdou.com,yangwenwen@tangdou.com'
                        WHEN platform_name = '腾讯pcad' AND pos = '腾讯视频号信息流'
                            THEN 'zhanghuijing@tangdou.com,huangtingwei@tangdou.com,chenmingzhu@tangdou.com,xiaoao@tangdou.com,caizhenglin@tangdou.com,panlongna@tangdou.com,yangwenwen@tangdou.com'
                        WHEN platform_name = '腾讯pcad' AND pos = '腾讯pcad'
                            THEN 'xiaoao@tangdou.com,caizhenglin@tangdou.com,panlongna@tangdou.com,yangwenwen@tangdou.com'
                        WHEN platform_name = '腾讯pcad' AND pos = '腾讯视频号'
                            THEN 'zhanghuijing@tangdou.com,huangtingwei@tangdou.com,chenmingzhu@tangdou.com,xiaoao@tangdou.com,caizhenglin@tangdou.com,panlongna@tangdou.com,yangwenwen@tangdou.com'
                        WHEN platform_name = '腾讯公众号关注' AND pos IS NOT NULL
                            THEN 'xiaoao@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,huqinglan@tangdou.com,tongjingxi@tangdou.com,wangzy@tangdou.com'
                        WHEN platform_name = '百度' AND pos = '百度搜索'
                            THEN 'xiaoao@tangdou.com,huqinglan@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,tongjingxi@tangdou.com,wangzy@tangdou.com,chenghr@tangdou.com,wangyutian@tangdou.com'
                        WHEN platform_name = '百度' AND pos = '百度信息流'
                            THEN 'xiaoao@tangdou.com,huqinglan@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,tongjingxi@tangdou.com,wangzy@tangdou.com,chenghr@tangdou.com,wangyutian@tangdou.com'
                        WHEN platform_name = '快手' AND pos = '快手信息流'
                            THEN 'xiaoao@tangdou.com,huqinglan@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,tongjingxi@tangdou.com,wangzy@tangdou.com,chenghr@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,'
                        WHEN platform_name = '快手' AND pos = '快手直播免费流'
                            THEN 'yangyang@tangdou.com,chenfeng@tangdou.com,zhangwenwen@tangdou.com,xiaoao@tangdou.com,wuchong@tangdou.com,guoxuxin@tangdou.com,wangxuebing@tangdou.com,huangyanjun@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,mayuanfei@tangdou.com,shipuyu@tangdou.com,wangzy@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,'
                        WHEN platform_name = '快手' AND pos = '快手直播付费流'
                            THEN 'yangyang@tangdou.com,chenfeng@tangdou.com,zhangwenwen@tangdou.com,xiaoao@tangdou.com,wuchong@tangdou.com,guoxuxin@tangdou.com,wangxuebing@tangdou.com,huangyanjun@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,mayuanfei@tangdou.com,shipuyu@tangdou.com,wangzy@tangdou.com,caizhenglin@tangdou.com,yangwenwen@tangdou.com,'
                        WHEN platform_name = '快手' THEN 'caizhenglin@tangdou.com,yangwenwen@tangdou.com,'
                        WHEN platform_name = '非标' AND pos IS NOT NULL
                            THEN 'caizhenglin@tangdou.com,yangwenwen@tangdou.com,panyijie@tangdou.com,chenmingzhu@tangdou.com,'
                        WHEN platform_name = 'SDK聚合' AND pos IS NOT NULL
                            THEN 'caizhenglin@tangdou.com,yangwenwen@tangdou.com,panyijie@tangdou.com,'
                        ELSE '' END))
    AS permission
FROM c_app_course_period_ad_dashboard;