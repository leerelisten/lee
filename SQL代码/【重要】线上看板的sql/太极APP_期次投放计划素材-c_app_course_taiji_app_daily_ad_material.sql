SET mapred.job.name="太极APP期次账号计划素材cac#${datebuf}";
USE app;
CREATE TABLE IF NOT EXISTS app.app_course_taiji_app_period_adid_material
(
    d_date                  STRING COMMENT '日期',
    is_abroad               STRING COMMENT '海外/国内',
    goods_name              STRING COMMENT '期次',
    grouptype               STRING COMMENT '分组类型',
    h5_cat                  string COMMENT 'h5_品类',
    h5_ad_department        string COMMENT 'h5_投放部门',
    h5_platform_name        string COMMENT 'h5_渠道',
    h5_pos                  string COMMENT 'h5_版位',
    h5_id                string COMMENT 'h5id',
    h5_owner_name        string COMMENT 'h5归属人',
    cost_cat               string COMMENT '投放_品类',
    cost_ad_department     string COMMENT '投放_投放部门',
    cost_platform_name     string COMMENT '投放_渠道',
    cost_pos               string COMMENT '投放_版位',
    price                string COMMENT '价格',
    link_type_v2         string COMMENT '链路类型(新)',
    mobile               string COMMENT '收集手机号',
    cost_id              string COMMENT '账户',
    ad_id                string COMMENT '计划',
    sucai_id             string COMMENT '素材ID',
    cost                 float COMMENT '账面消耗(元)',
    cost_real            float COMMENT '实际消耗(元)',
    cost_real_weighted   float COMMENT '天_加权实际消耗(元）',
--     compensation_cost    float COMMENT '赔付金额(元)',
    submit_num           int COMMENT '表单填写例子数(个)',
    payment_num          int COMMENT '支付成功例子数(个)',
    user_num             int COMMENT '例子数(个)',
    wx_num               int COMMENT '加微例子数(个)',
    collect_num          int COMMENT '填问卷例子数(个)',
    get_ticket_num       int COMMENT '领劵例子数(个)',  --新增
    pay_num_D4           float COMMENT 'D4正价课订单数(单)',
    pay_sum_D4           float COMMENT 'D4正价课GMV(元)',
    roi_D4               float COMMENT 'D4ROI',
    roi_D4_weighted      float COMMENT '天_加权D4ROI',
    pay_num_D5           float COMMENT 'D5正价课订单数(单)',
    pay_sum_D5           float COMMENT 'D5正价课GMV(元)',
    pay_num_D7           float COMMENT 'D7正价课订单数(单)',
    pay_sum_D7           float COMMENT 'D7正价课GMV(元)',
    pay_num_D8           float COMMENT 'D8正价课订单数(单)',
    pay_sum_D8           float COMMENT 'D8正价课GMV(元)',
    pay_num_D9           float COMMENT 'D9正价课订单数(单)',
    pay_sum_D9           float COMMENT 'D9正价课GMV(元)',
    pay_num_D14          float COMMENT 'D14正价课订单数(单)',
    pay_sum_D14          float COMMENT 'D14正价课GMV(元)',
    pay_user_num         int COMMENT   '购买正价课例子数(个)',
    pay999_user_num      int COMMENT   '购买999正价课例子数(个)',
    pay1980_user_num     int COMMENT   '购买1980正价课例子数(个)',
    pay_num              float COMMENT '正价课订单数(单)',
    pay_sum              float COMMENT '正价课GMV(元)',
    roi_D5               float COMMENT 'D5ROI',
    roi_D7               float COMMENT 'D7ROI',
    roi_D8               float COMMENT 'D8ROI',
    roi_D8_weighted      float COMMENT '天_加权D8ROI',
    roi_D9               float COMMENT 'D9ROI',
    roi_D14              float COMMENT 'D14ROI',
    roi                  float COMMENT 'ROI',
    roi_weighted         float COMMENT '加权ROI',
    conv_rate            float COMMENT '转化率(%)',
    cac                  float COMMENT 'CAC(元/个)',
    cac_weighted         float COMMENT '天_加权CAC(元/个)',
    wx_rate              float COMMENT '加微率(%)',
    wx_active_rate       float COMMENT '主动加微率(%)',
    collect_rate         float COMMENT '问卷率(%)',
    collect_active_rate  float COMMENT '主动问卷率(%)',
    get_ticket_rate      float COMMENT '领劵率(%)',     --新增
    get_ticket_conv_rate float COMMENT '领劵转化率(%)', --新增
    ifcome0_rate         float COMMENT '导学课到课率(%)',
    ifok0_rate           float COMMENT '导学课完课率(%)',
    ifcome1_rate         float COMMENT 'D1到课率(%)',
    ifok1_rate           float COMMENT 'D1完课率(%)',
    ifcome2_rate         float COMMENT 'D2到课率(%)',
    ifok2_rate           float COMMENT 'D2完课率(%)',
    ifcome3_rate         float COMMENT 'D3到课率(%)',
    ifok3_rate           float COMMENT 'D3完课率(%)',
    ifcome4_rate         float COMMENT 'D4到课率(%)',
    ifok4_rate           float COMMENT 'D4完课率(%)',
    ifcome5_rate         float COMMENT 'D5到课率(%)',
    ifok5_rate           float COMMENT 'D5完课率(%)',
    wx_active_num        int COMMENT '主动加微例子数(个)',
    collect_active_num   int COMMENT '主动填问卷例子数(个)',
    ifcome0              int COMMENT '导学课到课例子数(个)',
    ifok0                int COMMENT '导学课完课例子数(个)',
    ifcome1              int COMMENT 'D1到课例子数(个)',
    ifok1                int COMMENT 'D1完课例子数(个)',
    ifcome2              int COMMENT 'D2到课例子数(个)',
    ifok2                int COMMENT 'D2完课例子数(个)',
    ifcome3              int COMMENT 'D3到课例子数(个)',
    ifok3                int COMMENT 'D3完课例子数(个)',
    ifcome4              int COMMENT 'D4到课例子数(个)',
    ifok4                int COMMENT 'D4完课例子数(个)',
    ifcome5              int COMMENT 'D5到课例子数(个)',
    ifok5                int COMMENT 'D5完课例子数(个)',
    m_olduv_rate         float COMMENT '重复例子占比(%)',
    m_olduv_rate30       float COMMENT '重复例子占比(30天)(%)',
    pay_num_d3           int COMMENT 'D3正价课订单数(单)',
    pay_sum_d3           int COMMENT 'D3正价课GMV(元)',
    roi_d3               decimal(10, 6) COMMENT 'D3ROI',
    pay_num_d6           int COMMENT 'D6正价课订单数(单)',
    pay_sum_d6           int COMMENT 'D6正价课GMV(元)',
    roi_d6               decimal(10, 6) COMMENT 'D6ROI',
    pay_num_d10          int COMMENT 'D10正价课订单数(单)',
    pay_sum_d10          int COMMENT 'D10正价课GMV(元)',
    roi_d10              decimal(10, 6) COMMENT 'D10ROI',
    process_type         STRING COMMENT 'AI/人工',
    cost_real_price_weighted    float COMMENT '账户链路价格_加权实际消耗(元）',
    cac_price_weighted         float COMMENT '账户链路价格_加权CAC(元/个）',
    roi_D4_price_weighted      float COMMENT '账户链路价格_加权D4ROI',
    roi_D8_price_weighted      float COMMENT '账户链路价格_加权D8ROI',
    roi_price_weighted         float COMMENT '账户链路价格_加权ROI',
    permission           STRING  COMMENT '权限字段'
)
    COMMENT '培训主题数仓-太极APP_投放计划素材期次'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/app_course_taiji_app_period_adid_material'
;

SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;


-- 太极APP的消耗数据直接使用原始的账户ID
DROP TABLE if EXISTS cost;
CREATE TEMPORARY TABLE cost AS
    (SELECT cost_id
          , ad_id
          , sucai_id
          , d_date
          , max(sucai_name) AS sucai_name
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_sucaiid
     WHERE dt = '${datebuf}'
     GROUP BY cost_id
            , ad_id
            , sucai_id
            , d_date);

--抖音赔付数据
-- DROP TABLE compensation;
-- CREATE TEMPORARY TABLE compensation AS
-- SELECT advertiser_id     AS account_id
--      , promotion_id
--      , start_date
--      , end_date
--      , compensate_amount AS compensation_amount
-- FROM dwd.dwd_douyin_adid_compensate_amount
-- WHERE dt = '${datebuf}'
-- ;

DROP TABLE IF EXISTS users;
CREATE TEMPORARY TABLE users AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT a.member_id
          , a.cat
          , a.ad_department
          , a.platform
          , a.platform_name
          , a.department
          , a.user_group
          , a.h5_id
          , a.h5_owner_name
          , a.pos
          , a.price
          , a.mobile
          , a.link_type_v1
          , a.link_type_v2
          , a.cost_id
          , a.cost_id2
          , a.active_cost_id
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
          , a.sales_name
          , a.ifbuy
          , a.first_pay_time
          , a.pay_num
          , a.pay_sum
          , a.pay_num_D4
          , a.pay_sum_D4
          , a.pay_num_D4_24h
          , a.pay_sum_D4_24h
          , a.pay_num_D5
          , a.pay_sum_D5
          , a.pay_num_D6
          , a.pay_sum_D6
          , a.pay_num_D7
          , a.pay_sum_D7
          , a.pay_num_D8
          , a.pay_sum_D8
          , a.pay_num_D9
          , a.pay_sum_D9
          , a.pay_num_D14
          , a.pay_sum_D14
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
          , a.wx_active
          , a.collect_active
          , a.cac
          , a.cac_real
          , a.d_date
          , a.is_get_ticket
          , a.is_abroad
          , a.pay_num_D1
          , a.pay_sum_D1
          , a.pay_num_D2
          , a.pay_sum_D2
          , a.pay_num_D3
          , a.pay_sum_D3
          , a.pay_num_D10
          , a.pay_sum_D10
          , a.is_old_user
          , a.is_old_user_30
          ,`if`( a.department like '%AI%','AI','人工') AS process_type
     FROM dws.dws_sale_taiji_app_camping_user_day  a
     WHERE  TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       AND a.dt ='${datebuf}'
       --这里先注释掉 背景：20250403 发现业务方有 期次包含“测试”二字 但是数据是需要的
--        AND a.goods_name NOT LIKE '%测试%'
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码
    );

-- 根据激活解析的 账户 计划 素材ID 来解析账号
DROP TABLE IF EXISTS user_num;
CREATE TEMPORARY TABLE user_num AS
    (SELECT active_cost_id as cost_id2
          , ad_id
          , sucai_id
          , d_date
          , COUNT(*) num
     FROM users
     WHERE  member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
     -- and to_date(created_at) >= '2024-07-01'
     GROUP BY active_cost_id
            , ad_id
            , sucai_id
            , d_date
        );

DROP TABLE day_parse_rate;
CREATE TEMPORARY TABLE
    day_parse_rate AS
SELECT d_date,
       total_num,
       parse_nums,
       parse_nums / total_num AS parse_rate
FROM (SELECT d_date
           , COUNT(*)                              total_num
           , SUM(`if`(cost_id2 ='99999' OR sucai_id is null, 0, 1)) AS parse_nums -- 前置已处理为 99999
      FROM users
      WHERE member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
      -- and to_date(created_at) >= '2024-07-01'
      GROUP BY d_date) T;

--
-- DROP TABLE IF EXISTS peifu1;
-- CREATE TEMPORARY TABLE peifu1 AS
--     (SELECT a.account_id
--           , a.promotion_id
--           , a.start_date
--           , a.end_date
--           , b.d_date
--           , SUM(num) OVER (PARTITION BY a.account_id,a.promotion_id,a.start_date,a.end_date) AS user_num
--           , a.compensation_amount
--      FROM compensation a
--               LEFT JOIN user_num b
--                         ON a.account_id = b.cost_id2 AND a.promotion_id=b.ad_id
--                             AND a.start_date <= b.d_date AND a.end_date >= b.d_date);

-- DROP TABLE IF EXISTS peifu2;
-- CREATE TEMPORARY TABLE peifu2 AS
-- SELECT account_id                          AS cost_id
--      , promotion_id                        AS ad_id
--      , d_date
--      , SUM(compensation_amount / user_num) AS compensation_cac
-- FROM peifu1
-- GROUP BY account_id,promotion_id,d_date
-- ;
--

DROP TABLE IF EXISTS cac;
CREATE TEMPORARY TABLE cac AS
SELECT cost_id
     , ad_id
     , sucai_id
     , t.d_date
     , cac
     , cac_real
     , cac_real * day_parse_rate.parse_rate AS cac_real_weighted -- 加权的CAC_REAL
FROM (SELECT a.cost_id
           , a.ad_id
           , a.sucai_id
           , a.d_date
           , NVL(a.cost / b.num, 0)      AS cac
           , NVL(a.cost_real / b.num, 0) AS cac_real
      FROM cost a
               LEFT JOIN user_num b
                         ON a.cost_id = b.cost_id2
                             AND a.ad_id = b.ad_id
                             AND a.sucai_id = b.sucai_id
                             AND a.d_date = b.d_date) T
         LEFT JOIN day_parse_rate
                   ON t.d_date = day_parse_rate.d_date
;


DROP TABLE IF EXISTS user_info_v1;
CREATE TEMPORARY TABLE user_info_v1 AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id
             , a.cat
             , a.ad_department
             , a.platform_name
             , a.h5_id
             , a.h5_owner_name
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
             , a.cost_id2                                                                    AS cost_id        -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
             , a.active_cost_id                                                              AS active_cost_id -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
             , a.ad_id
             , a.sucai_id
             , a.ifbuy
             , a.pay_num
             , a.pay_sum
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
             , a.wx_active
             , a.collect_active
            -- 人为定义非标等渠道的消耗
             , COALESCE(a.cac, d.cac, 0)                                                     AS cac
             , COALESCE(a.cac_real, d.cac_real, 0)                                           AS cac_real
             , COALESCE(d.cac_real_weighted, 0)                                              AS cac_real_weighted
             -- , COALESCE(p.compensation_cac, 0)                                               AS compensation_cac
             , a.pay_num_D4
             , a.pay_sum_D4
             , a.pay_num_D5
             , a.pay_sum_D5
             , a.pay_num_D7
             , a.pay_sum_D7
             , a.pay_num_D8
             , a.pay_sum_D8
             , a.pay_num_D9
             , a.pay_sum_D9
             , a.pay_num_D14
             , a.pay_sum_D14
             , a.is_get_ticket
             , a.is_abroad
             , a.pay_num_D1
             , a.pay_sum_D1
             , a.pay_num_D2
             , a.pay_sum_D2
             , a.pay_num_D3
             , a.pay_sum_D3
             , a.pay_num_D6
             , a.pay_sum_D6
             , a.pay_num_D10
             , a.pay_sum_D10
             , a.is_old_user
             , a.is_old_user_30
             , a.process_type
             , a.d_date
             ,NVL(cost_zip.price,a.price )  AS cost_price
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.ad_id = a.ad_id
                               AND d.sucai_id = a.sucai_id
                               AND d.d_date = a.d_date
                 -- LEFT JOIN peifu2 p ON a.d_date = p.d_date AND a.cost_id2 = p.cost_id AND a.ad_id = p.ad_id
                 LEFT JOIN dim.dim_place_costname_zip cost_zip
                           ON cost_zip.cost_id = a.cost_id2
                               AND a.d_date BETWEEN cost_zip.start_date AND cost_zip.end_date);



-- 按价格计算关联率
DROP TABLE day_price_parse_rate;
CREATE TEMPORARY TABLE
    day_price_parse_rate AS
SELECT d_date,
       cost_price,
       total_num,
       parse_nums,
       parse_nums / total_num AS parse_rate
FROM (SELECT d_date
           , cost_price
           , COUNT(*)                              total_num
           , SUM(`if`(cost_id ='99999', 0, 1)) AS parse_nums -- 前置已处理为 99999
      FROM user_info_v1
      WHERE member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
      -- and to_date(created_at) >= '2024-07-01'
      GROUP BY d_date
           ,cost_price) T;

DROP TABLE IF EXISTS user_info;
CREATE TABLE user_info AS
SELECT
    a.*,NVL(a.cac_real * b.parse_rate,0) AS cac_real_price_weighted
FROM user_info_v1 a
LEFT JOIN day_price_parse_rate b
ON a.d_date = b.d_date AND a.cost_price =b.cost_price;

DROP TABLE IF EXISTS mid;
CREATE TEMPORARY TABLE mid AS
    ( -- 按期次+投放属性聚合用户
        SELECT TO_DATE(user_info.created_at)                                                      AS d_date
             , user_info.is_abroad
             , user_info.goods_name
             , user_info.cat
             , user_info.ad_department
             , user_info.platform_name
             , user_info.price
             , user_info.link_type_v2
             , user_info.mobile
             , user_info.pos
             , user_info.process_type
             , user_info.h5_id
             , user_info.h5_owner_name
             , CONCAT('id_', active_cost_id)                                                      AS cost_id
             , CONCAT('id_', ad_id)                                                               AS ad_id
             , CONCAT('id_', sucai_id)                                                               AS sucai_id
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
            , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real_weighted,
                      0))                                                                         AS cost_real_weighted
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, user_info.cac_real_price_weighted,
                      0))                                                                         AS cost_real_price_weighted
--              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, compensation_cac,
--                       0))                                                                         AS compensation_cac  --赔付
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
             , COUNT(IF(
                member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND is_get_ticket = '2是',
                member_id,
                NULL))                                                                            AS get_ticket_num     -- 领券uv

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifbuy,
                      0))                                                                         AS pay_user_num       -- 购买正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND pay_num = 0.5,
                      ifbuy,
                      0))                                                                         AS pay999_user_num    -- 购买999正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND pay_num = 1,
                      ifbuy,
                      0))                                                                         AS pay1980_user_num   -- 购买1980正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num,
                      0))                                                                         AS pay_num            -- 正价课订单数
             , SUM(IF(
                member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND is_get_ticket = '2是',
                pay_num,
                0))                                                                               AS get_ticket_pay_num -- 领券订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                      0))                                                                         AS pay_sum            -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D4,
                      0))                                                                         AS pay_num_D4         -- 正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D4,
                      0))                                                                         AS pay_sum_D4         -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D5,
                      0))                                                                         AS pay_num_D5         -- D5正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D5,
                      0))                                                                         AS pay_sum_D5         -- D5正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D7,
                      0))                                                                         AS pay_num_D7         -- D7正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D7,
                      0))                                                                         AS pay_sum_D7         -- D7正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D8,
                      0))                                                                         AS pay_num_D8         -- D8正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D8,
                      0))                                                                         AS pay_sum_D8         -- D8正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D9,
                      0))                                                                         AS pay_num_D9         -- D9正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D9,
                      0))                                                                         AS pay_sum_D9         -- D9正价课GMV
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

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, is_old_user,
                      0))                                                                         AS olduser_num        -- 老用户例子数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, is_old_user_30,
                      0))                                                                         AS olduser_num30      -- 老用户例子数30
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D3,
                      0))                                                                         AS pay_num_D3         -- D3正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D3,
                      0))                                                                         AS pay_sum_D3         -- D3正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D6,
                      0))                                                                         AS pay_num_D6         -- D6正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D6,
                      0))                                                                         AS pay_sum_D6         -- D6正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D10,
                      0))                                                                         AS pay_num_D10        -- D10正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D10,
                      0))                                                                         AS pay_sum_D10        -- D10正价课GMV
        FROM user_info
        GROUP BY TO_DATE(user_info.created_at)
               , user_info.is_abroad
               , user_info.goods_name
               , user_info.cat
               , user_info.ad_department
               , user_info.platform_name
               , user_info.price
               , user_info.link_type_v2
               , user_info.mobile
               , user_info.pos
               , user_info.h5_id
               , user_info.h5_owner_name
               , user_info.active_cost_id
               , user_info.process_type
               , CONCAT('id_', ad_id)
               , CONCAT('id_', sucai_id)
        );


DROP TABLE IF exists c_app_course_period_adid_dashboard_temp;
CREATE TEMPORARY TABLE c_app_course_period_adid_dashboard_temp AS
    (SELECT '${datebuf}'                                                AS d_date
          , is_abroad
          , goods_name
          , CASE GROUPING__ID
                WHEN 385 THEN '1_海内外x期次x品类x投放部门x渠道x版位x价格x新链路x手机号x激活账户x激活计划x素材' -- Binary: 000000110000
                WHEN 384 THEN '2_海内外x期次x品类x投放部门x渠道x版位x价格x新链路x手机号x激活账户x激活计划x素材xAI/人工' -- Binary: 000000110000
                WHEN 1   THEN '3_海内外x期次x品类x投放部门x渠道x版位x价格x新链路x手机号x激活账户x激活计划x素材xh5_idx归属人' -- Binary: 000000000000
                WHEN 0   THEN '4_海内外x期次x品类x投放部门x渠道x版位x价格x新链路x手机号x激活账户x激活计划x素材xh5_idx归属人xAI/人工' -- Binary: 000000000000
            END                                                        AS grouptype
          , NVL(cat, 'ALL-汇总')                                        AS h5_cat               --20241125新增品类
          , NVL(ad_department, 'ALL-汇总')                              AS h5_ad_department
          , NVL(platform_name, 'ALL-汇总')                              AS h5_platform_name
          , NVL(pos, 'ALL-汇总')                                        AS h5_pos
          , NVL(h5_id, 'ALL-汇总')                                      AS h5_id
          , NVL(h5_owner_name, '未知')                                  AS h5_owner_name
          , NVL(price, 'ALL-汇总')                                      AS price
          , NVL(link_type_v2, 'ALL-汇总')                               AS link_type_v2
          , NVL(mobile, 'ALL-汇总')                                     AS mobile
          , NVL(cost_id, 'ALL-汇总')                                    AS cost_id
          , NVL(ad_id, 'ALL-汇总')                                      AS ad_id
          , NVL(sucai_id, 'ALL-汇总')                                   AS sucai_id
          , NVL(process_type, 'ALL-汇总')                               AS process_type
          , SUM(COST)                                                   AS COST
          , SUM(cost_real)                                              AS cost_real
          , SUM(cost_real_weighted)                                     AS cost_real_weghted
          , SUM(cost_real_price_weighted)                               AS cost_real_price_weighted   -- 按账户链路价格关联率的CAC
--           , SUM(compensation_cac)                                       AS compensation_cost --赔付金额
          , SUM(submit_num)                                             AS submit_num
          , SUM(payment_num)                                            AS payment_num
          , SUM(user_num)                                               AS user_num
          , SUM(wx_num)                                                 AS wx_num
          , SUM(collect_num)                                            AS collect_num
          , SUM(get_ticket_num)                                         AS get_ticket_num
          , SUM(pay_num_D3)                                             AS pay_num_D3
          , SUM(pay_sum_D3)                                             AS pay_sum_D3
          , SUM(pay_num_D4)                                             AS pay_num_D4
          , SUM(pay_sum_D4)                                             AS pay_sum_D4
          , NVL(SUM(pay_sum_D4) / SUM(cost_real), 0)                    AS roi_D4
          , NVL(SUM(pay_sum_D4) / SUM(cost_real_weighted), 0)           AS roi_D4_weighted
          , NVL(SUM(pay_sum_D4) / SUM(cost_real_price_weighted), 0)     AS roi_D4_price_weighted
          , SUM(pay_num_D5)                                             AS pay_num_D5
          , SUM(pay_sum_D5)                                             AS pay_sum_D5
          , SUM(pay_num_D6)                                             AS pay_num_D6
          , SUM(pay_sum_D6)                                             AS pay_sum_D6
          , SUM(pay_num_D7)                                             AS pay_num_D7
          , SUM(pay_sum_D7)                                             AS pay_sum_D7
          , SUM(pay_num_D8)                                             AS pay_num_D8
          , SUM(pay_sum_D8)                                             AS pay_sum_D8
          , SUM(pay_num_D9)                                             AS pay_num_D9
          , SUM(pay_sum_D9)                                             AS pay_sum_D9
          , SUM(pay_num_D10)                                            AS pay_num_D10
          , SUM(pay_sum_D10)                                            AS pay_sum_D10
          , SUM(pay_num_D14)                                            AS pay_num_D14
          , SUM(pay_sum_D14)                                            AS pay_sum_D14
          , SUM(pay_user_num)                                           AS pay_user_num
          , SUM(pay999_user_num)                                        AS pay999_user_num
          , SUM(pay1980_user_num)                                       AS pay1980_user_num
          , SUM(pay_num)                                                AS pay_num
          , SUM(pay_sum)                                                AS pay_sum
          , NVL(SUM(pay_sum_D3) / SUM(cost_real), 0)                    AS roi_D3
          , NVL(SUM(pay_sum_D5) / SUM(cost_real), 0)                    AS roi_D5
          , NVL(SUM(pay_sum_D6) / SUM(cost_real), 0)                    AS roi_D6

          , NVL(SUM(pay_sum_D7) / SUM(cost_real), 0)                    AS roi_D7
          , NVL(SUM(pay_sum_D8) / SUM(cost_real), 0)                    AS roi_D8
          , NVL(SUM(pay_sum_D8) / SUM(cost_real_weighted), 0)           AS roi_D8_weighted
          , NVL(SUM(pay_sum_D8) / SUM(cost_real_price_weighted), 0)     AS roi_D8_price_weighted
          , NVL(SUM(pay_sum_D9) / SUM(cost_real), 0)                    AS roi_D9

          , NVL(SUM(pay_sum_D10) / SUM(cost_real), 0)                   AS roi_D10
          , NVL(SUM(pay_sum_D14) / SUM(cost_real), 0)                   AS roi_D14
          , NVL(SUM(pay_sum) / SUM(cost_real), 0)                       AS roi
          , NVL(SUM(pay_sum) / SUM(cost_real_weighted), 0)              AS roi_weighted
          , NVL(SUM(pay_sum) / SUM(cost_real_price_weighted), 0)        AS roi_price_weighted
          , NVL(SUM(pay_num) / SUM(user_num) * 100, 0)                  AS conv_rate
          , NVL(SUM(cost_real) / SUM(user_num), 0)                      AS cac
          , NVL(SUM(cost_real_weighted) / SUM(user_num), 0)             AS cac_weighted
          , NVL(SUM(cost_real_price_weighted) / SUM(user_num), 0)       AS cac_price_weighted
          , NVL(SUM(wx_num) / SUM(payment_num) * 100, 0)                AS wx_rate
          , NVL(SUM(wx_active_num) / SUM(payment_num) * 100, 0)         AS wx_active_rate
          , NVL(SUM(collect_num) / SUM(user_num) * 100, 0)              AS collect_rate
          , NVL(SUM(collect_active_num) / SUM(user_num) * 100, 0)       AS collect_active_rate
          , NVL(SUM(get_ticket_num) / SUM(user_num) * 100, 0)           AS get_ticket_rate
          , NVL(SUM(get_ticket_pay_num) / SUM(get_ticket_num) * 100, 0) AS get_ticket_conv_rate
          , NVL(SUM(ifcome0) / SUM(user_num) * 100, 0)                  AS ifcome0_rate
          , NVL(SUM(ifok0) / SUM(user_num) * 100, 0)                    AS ifok0_rate
          , NVL(SUM(ifcome1) / SUM(user_num) * 100, 0)                  AS ifcome1_rate
          , NVL(SUM(ifok1) / SUM(user_num) * 100, 0)                    AS ifok1_rate
          , NVL(SUM(ifcome2) / SUM(user_num) * 100, 0)                  AS ifcome2_rate
          , NVL(SUM(ifok2) / SUM(user_num) * 100, 0)                    AS ifok2_rate
          , NVL(SUM(ifcome3) / SUM(user_num) * 100, 0)                  AS ifcome3_rate
          , NVL(SUM(ifok3) / SUM(user_num) * 100, 0)                    AS ifok3_rate
          , NVL(SUM(ifcome4) / SUM(user_num) * 100, 0)                  AS ifcome4_rate
          , NVL(SUM(ifok4) / SUM(user_num) * 100, 0)                    AS ifok4_rate
          , NVL(SUM(ifcome5) / SUM(user_num) * 100, 0)                  AS ifcome5_rate
          , NVL(SUM(ifok5) / SUM(user_num) * 100, 0)                    AS ifok5_rate
          , SUM(wx_active_num)                                          AS wx_active_num
          , SUM(collect_active_num)                                     AS collect_active_num
          , SUM(ifcome0)                                                AS ifcome0
          , SUM(ifok0)                                                  AS ifok0
          , SUM(ifcome1)                                                AS ifcome1
          , SUM(ifok1)                                                  AS ifok1
          , SUM(ifcome2)                                                AS ifcome2
          , SUM(ifok2)                                                  AS ifok2
          , SUM(ifcome3)                                                AS ifcome3
          , SUM(ifok3)                                                  AS ifok3
          , SUM(ifcome4)                                                AS ifcome4
          , SUM(ifok4)                                                  AS ifok4
          , SUM(ifcome5)                                                AS ifcome5
          , SUM(ifok5)                                                  AS ifok5
          , NVL(SUM(olduser_num) / SUM(user_num) * 100, 0)              AS m_olduv_rate-- 老用户例子占比
          , NVL(SUM(olduser_num30) / SUM(user_num) * 100, 0)            AS m_olduv_rate30-- 老用户例子占比30
     FROM mid
     GROUP BY is_abroad
            , goods_name
            , cat
            , ad_department
            , platform_name
            , pos
            , h5_id
            , h5_owner_name
            , price
            , link_type_v2
            , mobile
            , cost_id
            , ad_id
            , sucai_id
            , process_type
         GROUPING SETS (
             (is_abroad, goods_name, cat, ad_department, platform_name, pos, price, link_type_v2, mobile
            , cost_id,ad_id,sucai_id)                                                      -- 000000110000001
            ,(is_abroad, goods_name, cat, ad_department, platform_name, pos, price, link_type_v2, mobile
            , cost_id,ad_id,sucai_id,process_type)                                            -- 00000011000000
            , (is_abroad, goods_name, cat, ad_department, platform_name, pos, price, link_type_v2, mobile
            , cost_id,ad_id,sucai_id,h5_id, h5_owner_name)                -- 000000000001
           , (is_abroad, goods_name, cat, ad_department, platform_name, pos, price, link_type_v2, mobile
            , cost_id,ad_id,sucai_id,h5_id, h5_owner_name,process_type)   -- 000000000000
         ));

DROP TABLE IF EXISTS result_base;
CREATE TEMPORARY TABLE IF NOT EXISTS result_base AS
SELECT a.d_date
     , a.is_abroad
     , a.goods_name
     , a.grouptype
     , a.h5_cat
     , a.h5_ad_department
     , a.h5_platform_name
     , a.h5_pos
     , a.h5_id
     , a.h5_owner_name
     , NVL(b.d_cat        ,'未知')     AS cost_cat
     , NVL(b.ad_department,'未知')     AS cost_ad_department
     , NVL(b.d_platform   ,'未知')     AS cost_platform_name
     , NVL(b.d_pos        ,'未知')     AS cost_pos
     , a.price
     , a.link_type_v2
     , a.mobile
     , a.cost_id
     , a.ad_id
     , a.sucai_id
     , a.cost
     , a.cost_real
     , a.cost_real_weghted
     , a.submit_num
     , a.payment_num
     , a.user_num
     , a.wx_num
     , a.collect_num
     , a.get_ticket_num
     , a.pay_num_D4
     , a.pay_sum_D4
     , a.roi_D4
     , a.roi_D4_weighted
     , a.roi_D4_price_weighted
     , a.pay_num_D5
     , a.pay_sum_D5
     , a.pay_num_D7
     , a.pay_sum_D7
     , a.pay_num_D8
     , a.pay_sum_D8
     , a.pay_num_D9
     , a.pay_sum_D9
     , a.pay_num_D14
     , a.pay_sum_D14
     , a.pay_user_num
     , a.pay999_user_num
     , a.pay1980_user_num
     , a.pay_num
     , a.pay_sum
     , a.roi_D5
     , a.roi_D7
     , a.roi_D8
     , a.roi_D8_weighted
     , a.roi_D8_price_weighted
     , a.roi_D9
     , a.roi_D14
     , a.roi
     , a.roi_weighted
     , a.roi_price_weighted
     , a.conv_rate
     , a.cac
     , a.cac_weighted
     , a.cac_price_weighted
     , a.wx_rate
     , a.wx_active_rate
     , a.collect_rate
     , a.collect_active_rate
     , a.get_ticket_rate
     , a.get_ticket_conv_rate
     , a.ifcome0_rate
     , a.ifok0_rate
     , a.ifcome1_rate
     , a.ifok1_rate
     , a.ifcome2_rate
     , a.ifok2_rate
     , a.ifcome3_rate
     , a.ifok3_rate
     , a.ifcome4_rate
     , a.ifok4_rate
     , a.ifcome5_rate
     , a.ifok5_rate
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
     , a.m_olduv_rate
     , a.m_olduv_rate30
     , a.pay_num_d3
     , a.pay_sum_d3
     , a.roi_d3
     , a.pay_num_d6
     , a.pay_sum_d6
     , a.roi_d6
     , a.pay_num_d10
     , a.pay_sum_d10
     , a.roi_d10
     , a.process_type
     , a.cost_real_price_weighted
FROM c_app_course_period_adid_dashboard_temp a
         LEFT JOIN (SELECT
      concat('id_',cost_id)            as cost_id                                                  -- 账户id
     , operation_agent                                                          -- 开户代理
     , ad_method                                                           -- 自投/代投
     , full_version_name                                                   -- 完整名称
     , d_cat
     , d_platform
     , d_pos
     , ad_department
     , start_date
     , end_date
FROM dim.dim_place_costname_zip
where cost_id <> '') b
on a.cost_id = b.cost_id and a.d_date between b.start_date and b.end_date
;

-- 关联权限字段 ：太极APP，部门权限控制，使用账户 所属部门做权限控制
INSERT OVERWRITE TABLE app.app_course_taiji_app_period_adid_material PARTITION (dt ='${datebuf}')
SELECT   a.d_date
       , a.is_abroad
       , a.goods_name
       , a.grouptype
       , a.h5_cat
       , a.h5_ad_department
       , a.h5_platform_name
       , a.h5_pos
       , a.h5_id
       , a.h5_owner_name
       , a.cost_cat
       , a.cost_ad_department
       , a.cost_platform_name
       , a.cost_pos
       , a.price
       , a.link_type_v2
       , a.mobile
       , a.cost_id
       , a.ad_id
       , a.sucai_id
       , a.cost
       , a.cost_real
       , a.cost_real_weghted
       , a.submit_num
       , a.payment_num
       , a.user_num
       , a.wx_num
       , a.collect_num
       , a.get_ticket_num
       , a.pay_num_D4
       , a.pay_sum_D4
       , a.roi_D4
       , a.roi_D4_weighted
       , a.pay_num_D5
       , a.pay_sum_D5
       , a.pay_num_D7
       , a.pay_sum_D7
       , a.pay_num_D8
       , a.pay_sum_D8
       , a.pay_num_D9
       , a.pay_sum_D9
       , a.pay_num_D14
       , a.pay_sum_D14
       , a.pay_user_num
       , a.pay999_user_num
       , a.pay1980_user_num
       , a.pay_num
       , a.pay_sum
       , a.roi_D5
       , a.roi_D7
       , a.roi_D8
       , a.roi_D8_weighted
       , a.roi_D9
       , a.roi_D14
       , a.roi
       , a.roi_weighted
       , a.conv_rate
       , a.cac
       , a.cac_weighted
       , a.wx_rate
       , a.wx_active_rate
       , a.collect_rate
       , a.collect_active_rate
       , a.get_ticket_rate
       , a.get_ticket_conv_rate
       , a.ifcome0_rate
       , a.ifok0_rate
       , a.ifcome1_rate
       , a.ifok1_rate
       , a.ifcome2_rate
       , a.ifok2_rate
       , a.ifcome3_rate
       , a.ifok3_rate
       , a.ifcome4_rate
       , a.ifok4_rate
       , a.ifcome5_rate
       , a.ifok5_rate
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
       , a.m_olduv_rate
       , a.m_olduv_rate30
       , a.pay_num_d3
       , a.pay_sum_d3
       , a.roi_d3
       , a.pay_num_d6
       , a.pay_sum_d6
       , a.roi_d6
       , a.pay_num_d10
       , a.pay_sum_d10
       , a.roi_d10
       , a.process_type
       , a.cost_real_price_weighted
       , a.cac_price_weighted
       , a.roi_D4_price_weighted
       , a.roi_D8_price_weighted
       , a.roi_price_weighted
       , CONCAT_WS(',', COLLECT_SET(pm.emails)) AS permission
FROM result_base a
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
                      AND report_id = '1454') pm
                   ON (pm.is_abroad = '全部'          OR a.is_abroad = pm.is_abroad)
                       AND (pm.cat = '全部'           OR a.h5_cat = pm.cat)
                       AND (pm.platform_name = '全部' OR a.h5_platform_name = pm.platform_name)
                       AND (pm.pos = '全部'           OR a.h5_pos = pm.pos)
                       AND (pm.ad_department = '全部' OR a.h5_ad_department = pm.ad_department)
GROUP BY
         a.d_date
       , a.is_abroad
       , a.goods_name
       , a.grouptype
       , a.h5_cat
       , a.h5_ad_department
       , a.h5_platform_name
       , a.h5_pos
       , a.h5_id
       , a.h5_owner_name
       , a.cost_cat
       , a.cost_ad_department
       , a.cost_platform_name
       , a.cost_pos
       , a.price
       , a.link_type_v2
       , a.mobile
       , a.cost_id
       , a.ad_id
       , a.sucai_id
       , a.cost
       , a.cost_real
       , a.cost_real_weghted
       , a.submit_num
       , a.payment_num
       , a.user_num
       , a.wx_num
       , a.collect_num
       , a.get_ticket_num
       , a.pay_num_D4
       , a.pay_sum_D4
       , a.roi_D4
       , a.roi_D4_weighted
       , a.pay_num_D5
       , a.pay_sum_D5
       , a.pay_num_D7
       , a.pay_sum_D7
       , a.pay_num_D8
       , a.pay_sum_D8
       , a.pay_num_D9
       , a.pay_sum_D9
       , a.pay_num_D14
       , a.pay_sum_D14
       , a.pay_user_num
       , a.pay999_user_num
       , a.pay1980_user_num
       , a.pay_num
       , a.pay_sum
       , a.roi_D5
       , a.roi_D7
       , a.roi_D8
       , a.roi_D8_weighted
       , a.roi_D9
       , a.roi_D14
       , a.roi
       , a.roi_weighted
       , a.conv_rate
       , a.cac
       , a.cac_weighted
       , a.wx_rate
       , a.wx_active_rate
       , a.collect_rate
       , a.collect_active_rate
       , a.get_ticket_rate
       , a.get_ticket_conv_rate
       , a.ifcome0_rate
       , a.ifok0_rate
       , a.ifcome1_rate
       , a.ifok1_rate
       , a.ifcome2_rate
       , a.ifok2_rate
       , a.ifcome3_rate
       , a.ifok3_rate
       , a.ifcome4_rate
       , a.ifok4_rate
       , a.ifcome5_rate
       , a.ifok5_rate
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
       , a.m_olduv_rate
       , a.m_olduv_rate30
       , a.pay_num_d3
       , a.pay_sum_d3
       , a.roi_d3
       , a.pay_num_d6
       , a.pay_sum_d6
       , a.roi_d6
       , a.pay_num_d10
       , a.pay_sum_d10
       , a.roi_d10
       , a.process_type
       , a.cost_real_price_weighted
       , a.cac_price_weighted
       , a.roi_D4_price_weighted
       , a.roi_D8_price_weighted
       , a.roi_price_weighted
;

