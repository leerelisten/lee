-- tittle
-- 期次 分组类型
-- 部门 组 销售
-- 账面支出 实际支出
-- 例子数 加微例子数 填问卷例子数 D4订单数 D4GMV D4ROI 正价课例子数 正价课订单数 正价课金额 ROI=正价课金额/实际支出 转化率=正价课订单数/例子数 实际CAC=实际支出/例子数
-- 主动加微率 主动问卷填写率 导学课到课率 导学课完课率 D1-D5到课完课率
-- 主动加微例子数 主动问卷填写例子数 导学课到课例子数 导学课完课例子数 D1-D5到课完课例子数

-- 分组类型:
-- 1_期次
-- 2_期次x渠道
-- 3_期次x渠道x版位
-- 4_期次x部门
-- 5_期次x部门x组
-- 6_期次x部门x组x销售
-- 7_期次x渠道x版位X部门
-- 8_期次x渠道x版位X部门X组
-- 9_期次x渠道x版位X部门X组X销售


-- 已按照期次报表兼容人工导入的消耗


SET mapred.job.name="c_app_course_period_sale_deliver_dashboard#${datebuf}";
USE app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_period_sale_deliver_dashboard
(
    d_date              STRING COMMENT '日期',
    goods_name          STRING COMMENT '期次',
    grouptype           STRING COMMENT '分组类型',
    cat                 string COMMENT '品类', --20241125新增品类
    platform_name       string COMMENT '渠道',
    pos                 string COMMENT '版位',
    department          STRING COMMENT '部门',
    user_group          STRING COMMENT '组',
    sales_name          STRING COMMENT '销售',
    cost                float COMMENT '账面消耗(元)',
    cost_real           float COMMENT '实际消耗(元)',
    user_num            int COMMENT '例子数(个)',
    wx_num              int COMMENT '加微例子数(个)',
    collect_num         int COMMENT '填问卷例子数(个)',
    wx_active_num       int COMMENT '主动加微例子数(个)',--调整位置20241126
    collect_active_num  int COMMENT '主动填问卷例子数(个)',--调整位置20241126
    payment_num         int COMMENT '支付成功例子数(个)',  --新增20241126
    interest_num        int COMMENT '太极兴趣度例子数(个)',--新增20241126
    influence_num       int COMMENT '太极紧迫度例子数(个)',--新增20241126
    sex_num             int COMMENT '太极女性例子数(个)',--新增20241126
    age_num             int COMMENT '太极50岁以上例子数(个)',--新增20241126
    pay_num_D4          float COMMENT 'D4正价课订单数(单)',
    pay_sum_D4          float COMMENT 'D4正价课GMV(元)',
    pay_num_D4_24h      float COMMENT 'D4正价课订单数(单)(24H)',
    pay_sum_D4_24h      float COMMENT 'D4正价课GMV(24H)',
    pay_num_D5          float COMMENT 'D5正价课订单数(单)',
    pay_sum_D5          float COMMENT 'D5正价课GMV(元)',
    pay_num_D6          float COMMENT 'D6正价课订单数(单)',
    pay_sum_D6          float COMMENT 'D6正价课GMV(元)',
    roi_D4              float COMMENT 'D4ROI',
    roi_D5              float COMMENT 'D5ROI',
    roi_D6              float COMMENT 'D6ROI',
    pay_num_D7          float COMMENT 'D7正价课订单数(单)',
    pay_sum_D7          float COMMENT 'D7正价课GMV(元)',
    pay_num_D14         float COMMENT 'D14正价课订单数(单)',
    pay_sum_D14         float COMMENT 'D14正价课GMV(元)',
    pay_user_num        int COMMENT '购买正价课例子数(个)',
    pay_num             float COMMENT '正价课订单数(单)',
    pay_sum             float COMMENT '正价课GMV(元)',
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
    permission          STRING COMMENT '权限用户'
)
    COMMENT '培训主题数仓-投放&销售数据期次报表(添加渠道、版位)'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_period_sale_deliver_dashboard';

SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;


-- 用账户日CAC进行计算
WITH cost AS
    (SELECT cost_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '${datebuf}'
     GROUP BY cost_id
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
       AND a.goods_name NOT LIKE '%测试%'
       --11.13日新增剔除小糖私域-私域群活码链路
       AND (platform_name != '小糖私域' OR pos != '私域群活码'))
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
             , a.department
             , a.user_group
             , SPLIT(REGEXP_REPLACE(TRIM(a.sales_name), '[0-9]号|[0-9]', ''), '（')[0]        AS sales_name
             , a.cost_id2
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
             ,g.interest
             ,g.influence
             ,g.sex
             ,g.age
             , CASE
            -- 11.24日调整花螺40,kol直播60,达人koc50,其它40
                   WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                        a.pos NOT IN ('KOL直播', '花螺直播', '达人KOC') THEN 40
                   WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = '花螺直播'
                       THEN 40
                   WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = 'KOL直播' THEN 60
                   WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                        a.pos = '达人KOC' THEN 50
            -- 11.18日调整花螺定价
                   WHEN TO_DATE(a.created_at) >= '2024-11-18' AND a.platform_name = '非标' AND a.pos = '花螺直播'
                       THEN 60
            -- 11.12日调整KOL定价
                   WHEN TO_DATE(a.created_at) >= '2024-11-12' AND a.platform_name = '非标' AND a.pos = 'KOL直播' THEN 80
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
            -- 11.24日调整花螺40,kol直播60,达人koc50,其它40
                   WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                        a.pos NOT IN ('KOL直播', '花螺直播', '达人KOC') THEN 40
                   WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = '花螺直播'
                       THEN 40
                   WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND a.pos = 'KOL直播' THEN 60
                   WHEN TO_DATE(a.created_at) >= '2024-11-24' AND a.platform_name = '非标' AND
                        a.pos = '达人KOC' THEN 50
            -- 11.18日调整花螺定价
                   WHEN TO_DATE(a.created_at) >= '2024-11-18' AND a.platform_name = '非标' AND a.pos = '花螺直播'
                       THEN 60
            -- 11.12日调整KOL定价
                   WHEN TO_DATE(a.created_at) >= '2024-11-12' AND a.platform_name = '非标' AND a.pos = 'KOL直播' THEN 80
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
                            b.first_pay_time IS NOT NULL
                           THEN IF(b.first_pay_time >=
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) -
                                            3 * 24 * 3600) < 79020
                           , b.first_pay_num, 0) -- 9点57后30分钟，24.10.16张远要求，改成921点57分
                       WHEN a.goods_name RLIKE '八段锦|5天训练营' AND b.first_pay_time IS NOT NULL
                           THEN IF(b.first_pay_time >=
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < 21.5
                           , b.first_pay_num, 0) -- 改为直播结束后30分钟
                       WHEN a.goods_name NOT RLIKE '八段锦|5天训练营' AND b.first_pay_time IS NOT NULL
                           THEN IF(b.first_pay_time >=
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5 / 6)
                           , b.first_pay_num, 0)
                       WHEN a.goods_name RLIKE '晨课' AND b.first_pay_time IS NOT NULL
                           THEN IF(b.first_pay_time >=
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < 8.5
                           , b.first_pay_num, 0) -- 0910起有晨课班,时间节点为早上8.30
                       ELSE 0 END, 0)                                                        AS pay_num_D4
             , NVL(CASE
                       WHEN a.goods_name RLIKE '线上训练营' AND SUBSTR(a.goods_name, 2, 6) >= '240930' AND
                            b.first_pay_time IS NOT NULL
                           THEN IF(b.first_pay_time >=
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) -
                                            3 * 24 * 3600) < 79020
                           , b.first_pay_sum, 0) -- 21点57后30分钟，24.10.16张远要求，改成921点57分
                       WHEN a.goods_name RLIKE '八段锦|5天训练营' AND b.first_pay_time IS NOT NULL
                           THEN IF(b.first_pay_time >=
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < 21.5
                           , b.first_pay_sum, 0)
                       WHEN a.goods_name NOT RLIKE '八段锦|5天训练营' AND b.first_pay_time IS NOT NULL
                           THEN IF(b.first_pay_time >=
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5 / 6)
                           , b.first_pay_sum, 0)
                       WHEN a.goods_name RLIKE '晨课' AND b.first_pay_time IS NOT NULL
                           THEN IF(b.first_pay_time >=
                                   TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                     SUBSTR(a.goods_name, 4, 2),
                                                     SUBSTR(a.goods_name, 6, 2)))
                                       AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                                             TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-',
                                                                                 CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                                 SUBSTR(a.goods_name, 4, 2),
                                                                                 SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                            3 * 24) < 8.5
                           , b.first_pay_sum, 0) -- 0910起有晨课班,时间节点为早上8.30
                       ELSE 0 END, 0)                                                        AS pay_sum_D4

             -- 24.09.25汪娇需求新增截止到D4，24点的数据
             , IF(b.first_pay_time >=
                  TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                    SUBSTR(a.goods_name, 6, 2)))
                      AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                            TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                SUBSTR(a.goods_name, 4, 2),
                                                                SUBSTR(a.goods_name, 6, 2))))) / 3600 - 3 * 24) < 24
            , b.first_pay_num, 0)                                                            AS pay_num_D4_24h
             , IF(b.first_pay_time >=
                  TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                    SUBSTR(a.goods_name, 6, 2)))
                      AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                            TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                SUBSTR(a.goods_name, 4, 2),
                                                                SUBSTR(a.goods_name, 6, 2))))) / 3600 - 3 * 24) < 24
            , b.first_pay_sum, 0)                                                            AS pay_sum_D4_24h


             , IF(b.first_pay_time >=
                  TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                    SUBSTR(a.goods_name, 6, 2)))
                      AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                            TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                SUBSTR(a.goods_name, 4, 2),
                                                                SUBSTR(a.goods_name, 6, 2))))) / 3600 - 4 * 24) < 24
            , b.first_pay_num, 0)                                                            AS pay_num_D5
             , IF(b.first_pay_time >=
                  TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                    SUBSTR(a.goods_name, 6, 2)))
                      AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                            TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                SUBSTR(a.goods_name, 4, 2),
                                                                SUBSTR(a.goods_name, 6, 2))))) / 3600 - 4 * 24) < 24
            , b.first_pay_sum, 0)                                                            AS pay_sum_D5


             , IF(b.first_pay_time >=
                  TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                    SUBSTR(a.goods_name, 6, 2)))
                      AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                            TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                SUBSTR(a.goods_name, 4, 2),
                                                                SUBSTR(a.goods_name, 6, 2))))) / 3600 - 5 * 24) < 24
            , b.first_pay_num, 0)                                                            AS pay_num_D6
             , IF(b.first_pay_time >=
                  TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                    SUBSTR(a.goods_name, 6, 2)))
                      AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                            TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                SUBSTR(a.goods_name, 4, 2),
                                                                SUBSTR(a.goods_name, 6, 2))))) / 3600 - 5 * 24) < 24
            , b.first_pay_sum, 0)                                                            AS pay_sum_D6


             , IF(b.first_pay_time >=
                  TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                    SUBSTR(a.goods_name, 6, 2)))
                      AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                            TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                SUBSTR(a.goods_name, 4, 2),
                                                                SUBSTR(a.goods_name, 6, 2))))) / 3600 - 6 * 24) < 24
            , b.first_pay_num, 0)                                                            AS pay_num_D7
             , IF(b.first_pay_time >=
                  TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                    SUBSTR(a.goods_name, 6, 2)))
                      AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                            TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                SUBSTR(a.goods_name, 4, 2),
                                                                SUBSTR(a.goods_name, 6, 2))))) / 3600 - 6 * 24) < 24
            , b.first_pay_sum, 0)                                                            AS pay_sum_D7

             , IF(b.first_pay_time >=
                  TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                    SUBSTR(a.goods_name, 6, 2)))
                      AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                            TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                SUBSTR(a.goods_name, 4, 2),
                                                                SUBSTR(a.goods_name, 6, 2))))) / 3600 - 13 * 24) < 24
            , b.first_pay_num, 0)                                                            AS pay_num_D14
             , IF(b.first_pay_time >=
                  TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                    SUBSTR(a.goods_name, 6, 2)))
                      AND ((TO_UNIX_TIMESTAMP(b.first_pay_time) -
                            TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                SUBSTR(a.goods_name, 4, 2),
                                                                SUBSTR(a.goods_name, 6, 2))))) / 3600 - 13 * 24) < 24
            , b.first_pay_sum, 0)                                                            AS pay_sum_D14

        FROM users a
                 LEFT JOIN (SELECT *
                            FROM dw.dws_sale_buy_course_day
                            WHERE dt = '${datebuf}') b -- 最终转化数据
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
                 LEFT JOIN (
                     --20241126 康斌新增画像数据
                        SELECT member_id
                             , goods_name
                             , IF(
                                    taiji_interest IN ('曾经线上或线下学习过太极，计划提高', '知道太极养生对健康的帮助，想学习太极'), 1,
                                    0)                                                                                                       interest --太极兴趣度例子数
                             , IF(taiji_influence IN ('有时影响生活，需要调理改善', '影响不大，或已经找到改善方式'), 1, 0) influence  --太极紧迫度例子数
                             , IF(sex = '女', 1, 0)                                                                      sex --女性例子数
                             , IF(age_level IN ('56-60岁', '66-70岁', '71岁及以上', '51-55岁', '61-65岁'), 1, 0)         age --50岁以上例子数
                        FROM app.c_app_course_xt_user_profile
                        WHERE dt = '${datebuf}'
                        AND goods_name RLIKE '太极'--限制太极
                     )g
                     ON a.member_id = g.member_id
                       and a.goods_name = g.goods_name
        WHERE a.dt = '${datebuf}'
          AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                             SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
          AND a.created_at >= '2024-05-01'
          AND a.goods_name NOT LIKE '%测试%')
   , mid AS
    ( -- 按期次+投放属性聚合用户
        SELECT TO_DATE(created_at)                                                                AS d_date
             , goods_name
             , cat
             , department
             , user_group
             , platform_name
             , pos
             , sales_name
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num  --支付成功例子数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, interest,
                      0))                                                                         AS interest_num --太极兴趣度例子数

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, influence,
                      0))                                                                         AS influence_num --太极紧迫度例子数

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, sex,
                      0))                                                                         AS sex_num --太极女性度例子数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, age,
                      0))                                                                         AS age_num --太极50岁以上例子数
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
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D4_24h,
                      0))                                                                         AS pay_num_D4_24h     -- 截止到D4的24点点正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D4_24h,
                      0))                                                                         AS pay_sum_D4_24h     -- 截止到D4的24点点正价课GMV


             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D5,
                      0))                                                                         AS pay_num_D5         -- D5正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D5,
                      0))                                                                         AS pay_sum_D5         -- D5正价课GMV

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D6,
                      0))                                                                         AS pay_num_D6         -- D6正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D6,
                      0))                                                                         AS pay_sum_D6         -- D6正价课GMV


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
               , department
               , user_group
               , platform_name
               , pos
               , sales_name)

   , r1 AS
    (SELECT '${datebuf}'                                          AS d_date
          , goods_name
          , CASE
                WHEN GROUPING__ID = 31 THEN '1_期次x品类'
                WHEN GROUPING__ID = 15 THEN '2_期次x品类x渠道'
                WHEN GROUPING__ID = 7 THEN  '3_期次x品类x渠道x版位'
                WHEN GROUPING__ID = 27 THEN '4_期次x品类x部门'
                WHEN GROUPING__ID = 25 THEN '5_期次x品类x部门x组'
                WHEN GROUPING__ID = 24 THEN '6_期次x品类x部门x组x销售'
                WHEN GROUPING__ID = 3 THEN  '7_期次x品类x渠道x版位X部门'
                WHEN GROUPING__ID = 1 THEN  '8_期次x品类x渠道x版位X部门X组'
                WHEN GROUPING__ID = 0 THEN  '9_期次x品类x渠道x版位X部门X组X销售'
            END                                                   AS grouptype
          -- ,GROUPING__ID
          , NVL(cat,'ALL-汇总')                                   AS cat        --20241125新增品类
          , NVL(platform_name, 'ALL-汇总')                        AS platform_name
          , NVL(pos, 'ALL-汇总')                                  AS pos
          , NVL(department, 'ALL-汇总')                           AS department
          , NVL(user_group, 'ALL-汇总')                           AS user_group
          , NVL(sales_name, 'ALL-汇总')                           AS sales_name
          , SUM(cost)                                             AS cost
          , SUM(cost_real)                                        AS cost_real
          , SUM(user_num)                                         AS user_num
          , SUM(wx_num)                                           AS wx_num
          , SUM(collect_num)                                      AS collect_num
          , SUM(wx_active_num)                                    AS wx_active_num  --20241126调整位置
          , SUM(collect_active_num)                               AS collect_active_num --20241126调整位置
          , SUM(payment_num)                                      AS payment_num --支付成功例子数
          , sum(interest_num)                                     AS interest_num --太极兴趣度例子数
          , sum(influence_num)                                    AS influence_num --太极紧迫度例子数
          , sum(sex_num)                                          AS sex_num  --太极女性例子数
          , sum(age_num)                                          AS age_num  --太极50岁以上例子数
          , SUM(pay_num_D4)                                       AS pay_num_D4
          , SUM(pay_sum_D4)                                       AS pay_sum_D4
          , SUM(pay_num_D4_24h)                                   AS pay_num_D4_24h
          , SUM(pay_sum_D4_24h)                                   AS pay_sum_D4_24h
          , SUM(pay_num_D5)                                       AS pay_num_D5
          , SUM(pay_sum_D5)                                       AS pay_sum_D5
          , SUM(pay_num_D6)                                       AS pay_num_D6
          , SUM(pay_sum_D6)                                       AS pay_sum_D6
          , NVL(SUM(pay_sum_D4) / SUM(cost_real), 0)              AS roi_D4
          , NVL(SUM(pay_sum_D5) / SUM(cost_real), 0)              AS roi_D5
          , NVL(SUM(pay_sum_D6) / SUM(cost_real), 0)              AS roi_D6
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
          , NVL(SUM(ifcome0) / SUM(user_num) * 100, 0)            AS ifcome0_rate
          , NVL(SUM(ifok0) / SUM(user_num) * 100, 0)              AS ifok0_rate
          , NVL(SUM(ifcome1) / SUM(user_num) * 100, 0)            AS ifcome1_rate
          , NVL(SUM(ifok1) / SUM(user_num) * 100, 0)              AS ifok1_rate
          , NVL(SUM(ifcome2) / SUM(user_num) * 100, 0)            AS ifcome2_rate
          , NVL(SUM(ifok2) / SUM(user_num) * 100, 0)              AS ifok2_rate
          , NVL(SUM(ifcome3) / SUM(user_num) * 100, 0)            AS ifcome3_rate
          , NVL(SUM(ifok3) / SUM(user_num) * 100, 0)              AS ifok3_rate
          , NVL(SUM(ifcome4) / SUM(user_num) * 100, 0)            AS ifcome4_rate
          , NVL(SUM(ifok4) / SUM(user_num) * 100, 0)              AS ifok4_rate
          , NVL(SUM(ifcome5) / SUM(user_num) * 100, 0)            AS ifcome5_rate
          , NVL(SUM(ifok5) / SUM(user_num) * 100, 0)              AS ifok5_rate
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
            , cat
            , platform_name
            , pos
            , department
            , user_group
            , sales_name
         GROUPING SETS (
              (goods_name,cat)
            , (goods_name,cat,platform_name)
            , (goods_name,cat,platform_name, pos)
            , (goods_name,cat,department)
            , (goods_name,cat,department, user_group)
            , (goods_name,cat,department, user_group, sales_name)
            , (goods_name,cat,platform_name, pos, department)
            , (goods_name,cat,platform_name, pos, department, user_group)
            , (goods_name,cat,platform_name, pos, department, user_group, sales_name)
         ))


INSERT
OVERWRITE
TABLE
app.c_app_course_period_sale_deliver_dashboard
PARTITION
(
dt = '${datebuf}'
)
SELECT r1.*
     -- 24.10.09 新增给内容4部罗昊、王雅婷单独开瑜伽权限
     , CONCAT(IF(cat='瑜伽', 'luohao@tangdou.com,wangyating@tangdou.com,yangchen@tangdou.com,', ''),
              CONCAT(
                      'yinky@tangdou.com,zhangy@tangdou.com,zhangd@tangdou.com,zhout@tangdou.com,wangdonglei@tangdou.com,zhengm@tangdou.com,tangwenqi@tangdou.com,liyifei@tangdou.com,kangbin@tangdou.com,shuchang@tangdou.com,xieliang@tangdou.com,'
                  , CASE
                        WHEN  ((platform_name  = '百度' and pos in ('百度直播付费流')) or
                               (platform_name  = '腾讯'and pos in
                                                         (
                                                          '腾讯视频号直播免费流','腾讯视频号直播付费流','视频号召回'
                                                             )))
                            then 'zhanghuijing@tangdou.com'
                        else '' end

              )) AS permission
FROM r1;

