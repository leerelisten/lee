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
    pay_num             float COMMENT '正价课订单数(个)',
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
    ifok5               int COMMENT 'D5完课例子数(个)'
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

WITH base AS
    (SELECT t1.cdate              AS dt
          , t2.d_cat              AS cat
          , t2.d_platform         AS platform
          , t2.price              AS price
          , t2.collect_phone_type AS mobile
          , t2.link_type_v1
          , t2.link_type_v2
          , t2.d_pos              AS pos
          , t2.open_agent         AS open_agent
          , t2.operation_agent    AS operation_agent
          , t2.material_agent     AS material_agent
          , t1.advertiser_id      AS costid
          , t1.promotion_id       AS adid
          , t1.material_id        AS sucaiid
          , t1.material_name      AS sucainame
          , t1.type               AS sucaitype
          , t1.cost
          , t1.show_cnt           AS dv
          , t1.click_cnt          AS ck
          , t2.ad_method          AS type
          , t2.full_version_name  AS advertiser_name
          , pay_count             AS pay_count
          , convert_cnt           AS convert_cnt
          , douyin_type
     FROM (SELECT cdate         --抓取日期
                , platform      --渠道
                , advertiser_id --账户id
                , promotion_id  --计划id
                , material_id   -- 素材id
                , material_name -- 素材名称
                , type          -- 素材类型
                , cost          --账户消耗
                , show_cnt      --曝光pv
                , click_cnt     --点击pv
                , pay_count     --付费(支付1元)pv
                , convert_cnt   --转化(加微)pv
           FROM dw.hd2016_marketing_report_material --api抓取的原始数据
           WHERE cdate >= '2024-06-29'
             AND material_name <> '--' --过滤这个是基于什么原因不明确，先沿用之前的
          ) t1
              LEFT JOIN
          (SELECT cost_id                                                             -- 账户id
                , d_cat                                                               -- 品类
                , d_platform                                                          -- 渠道
                , price                                                               -- 价格
                , collect_phone_type                                                  -- 手机手机号类型
                , CONCAT(NVL(price, ''), NVL(collect_phone_type, '')) AS link_type_v1 -- 链路类型(旧)
                , d_linktype                                          AS link_type_v2
                , d_pos                                                               -- 版位
                , open_agent                                                          -- 开户代理
                , operation_agent                                                     -- 运营代理
                , material_agent                                                      -- 素材代理
                , ad_method                                                           -- 自投/代投
                , full_version_name                                                   -- 完整名称
                , CASE
                      WHEN cost_id IN (
                                       '1799179576207372', '1803724956425216', '1803724878692378', '1803724959689737',
                                       '1794472206435465'
                          )
                          THEN '二类'
                      ELSE '其他'
                  END                                                 AS douyin_type
           FROM (SELECT *
                      , ROW_NUMBER() OVER (PARTITION BY cost_id ORDER BY updated_at DESC) AS rnum
                 FROM dw.tdlive_dim_place_costname
                 WHERE dt = DATE_SUB(CURRENT_DATE, 1)) tmp
           WHERE rnum = 1) t2
          ON t1.advertiser_id = t2.cost_id)

   , cost_by_sucaiid AS (SELECT dt AS     d_date
                              , cat
                              , platform
                              , price
                              , mobile
                              , link_type_v1
                              , link_type_v2
                              , pos
                              , operation_agent
                              , advertiser_name
                              , costid
                              , adid
                              , sucaiid -- 20240815
                              , sucainame
                              , sucaitype
                              , type
                              , cost
                              , CASE
                                    WHEN dt <= '2024-10-13' THEN
                                        -- 20241013前数据不再调整
                                        CASE
                                            -- 20240222调整
                                            WHEN costid = '30999549'
                                                THEN 0 --20240527快手该账户实际消耗为0
                                            WHEN platform = '抖音' AND pos = '头条信息流' AND
                                                 costid IN ('1780084400875661', '1783239915216971')
                                                THEN IF(dt <= '2024-02-29', NVL(cost, 0) / (1 + 0.02),
                                                        NVL(cost, 0) / (1 + 0.045))
                                            WHEN platform = '抖音' AND type = '自投'
                                                THEN CASE
                                                         WHEN dt < '2024-01-01' THEN NVL(cost, 0) / (1 + 0.07)
                                                         ELSE CASE
                                                                  WHEN NVL(cat, '') = '太极' AND
                                                                       (operation_agent LIKE '%创彩%' OR operation_agent LIKE '%迈科%')
                                                                      THEN NVL(cost, 0) / (1 + 0.02)
                                                             --20240513新增
                                                                  WHEN operation_agent LIKE '%创研%'
                                                                      THEN NVL(cost, 0) / (1 + 0.045)
                                                                  ELSE NVL(cost, 0) / (1 + 0.06)
                                                             END
                                                END
                                            --20240308调整
                                            WHEN platform = '腾讯' AND type = '代投' AND operation_agent LIKE '%京雅%'
                                                THEN NVL(cost, 0) / (1 + 0.04)
                                            WHEN platform = '腾讯' AND type = '自投' AND operation_agent LIKE '%京雅%'
                                                THEN NVL(cost, 0) / (1 + 0.05)
                                            WHEN platform = '抖音' AND type = '代投' AND operation_agent LIKE '%万韬%'
                                                THEN NVL(cost, 0) / (1 + 0.03) --20240522新增 代投新代理
                                            WHEN platform = '抖音' AND type = '代投'
                                                THEN IF(dt < '2024-01-01', NVL(cost, 0) / (1 + 0.03),
                                                        NVL(cost, 0) / (1 + 0.02))
                                            WHEN platform = '腾讯' AND type = '自投'
                                                THEN CASE
                                                         WHEN dt < '2023-09-10'
                                                             THEN NVL(cost, 0) / (1 + 0.12)
                                                         WHEN dt < '2024-06-01'
                                                             THEN NVL(cost, 0) / (1 + 0.1)
                                                         ELSE NVL(cost, 0) / (1 + 0.08)
                                                END --20240627腾讯自投返点自240601起改为8%(不含京雅自投，京雅只提供素材不开户)
                                            WHEN platform = '腾讯' AND type = '代投'
                                                THEN IF(dt < '2023-09-10', NVL(cost, 0) / (1 + 0.06),
                                                        IF(dt < '2024-01-01', NVL(cost, 0) / (1 + 0.05),
                                                           NVL(cost, 0) / (1 + 0.04)))
                                            WHEN platform = '快手' AND type = '自投'
                                                THEN IF(dt < '2024-01-01', NVL(cost, 0) / (1 + 0.1),
                                                        NVL(cost, 0) / (1 + 0.08))
                                            WHEN platform = '快手' AND type = '代投'
                                                THEN IF(dt < '2023-11-07', NVL(cost, 0) / (1 + 0.06),
                                                        IF(dt < '2024-01-01', NVL(cost, 0) / (1 + 0.05),
                                                           NVL(cost, 0) / (1 + 0.02)))
                                            WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%新慧%'
                                                THEN NVL(cost, 0) / (1 + 0.45) --20231110调整
                                            WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%新慧%'
                                                THEN NVL(cost, 0) / (1 + 0.2)
                                            WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%君子%'
                                                THEN NVL(cost, 0) / (1 + 0.45) --20231213调整
                                            WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%君子%'
                                                THEN NVL(cost, 0) / (1 + 0.2)
                                            WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%海河%'
                                                THEN NVL(cost, 0) / (1 + 0.5)
                                            WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%海河%'
                                                THEN NVL(cost, 0) / (1 + 0.3)
                                            WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%一周%'
                                                THEN NVL(cost, 0) / (1 + 0.5)
                                            WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%一周%'
                                                THEN NVL(cost, 0) / (1 + 0.3)
                                            WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%鑫鼎润宏%'
                                                THEN NVL(cost, 0) / (1 + 0.5) --20240105调整
                                            WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%鑫鼎润宏%'
                                                THEN NVL(cost, 0) / (1 + 0.3)
                                            WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%星选%'
                                                THEN NVL(cost, 0) / (1 + 0.45) --20240122调整
                                            WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%星选%'
                                                THEN NVL(cost, 0) / (1 + 0.2)
                                            WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%赢宝%'
                                                THEN NVL(cost, 0) / (1 + 0.45) --20240123调整
                                            WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%赢宝%'
                                                THEN NVL(cost, 0) / (1 + 0.2)
                                            WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%掌聚%'
                                                THEN NVL(cost, 0) / (1 + 0.5) --20240223调整
                                            WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%掌聚%'
                                                THEN NVL(cost, 0) / (1 + 0.25)
                                            WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%原生泸州%'
                                                THEN NVL(cost, 0) / (1 + 0.5) --20240313调整
                                            WHEN platform = '百度' AND pos = '百度信息流' AND
                                                 (operation_agent LIKE '%聚胜%' OR operation_agent LIKE '%优矩%')
                                                THEN CASE
                                                         WHEN type = '代投'
                                                             THEN NVL(cost, 0) / (1 + 0.35)
                                                         WHEN type = '自投'
                                                             THEN NVL(cost, 0) / (1 + 0.41)
                                                END
                                            WHEN platform = '百度' AND pos = '百度搜索' AND
                                                 (operation_agent LIKE '%聚胜%' OR operation_agent LIKE '%优矩%')
                                                THEN CASE
                                                         WHEN type = '代投'
                                                             THEN NVL(cost, 0) / (1 + 0.26)
                                                         WHEN type = '自投'
                                                             THEN NVL(cost, 0) / (1 + 0.32)
                                                END
                                            WHEN platform = '百度' AND pos = '百度信息流'
                                                THEN NVL(cost, 0) / (1 + 0.4)
                                            WHEN platform = '百度' AND pos = '百度搜索'
                                                THEN NVL(cost, 0) / (1 + 0.25)
                                            WHEN platform = '百度' AND pos = '百度直播付费流'
                                                THEN NVL(cost, 0) / (1 + 0.35)
                                            WHEN platform IN ('oppp', 'vivo') AND type = '代投'
                                                THEN NVL(cost, 0) / (1 + 0.12)
                                            WHEN platform = '喜马拉雅' AND type = '代投'
                                                THEN NVL(cost, 0) / (1 + 0.12) ---20240328 喜马拉雅渠道可以抓取到消耗，新增对应的渠道以及版位以及返点定义
                                            WHEN platform = '腾讯公众号关注' AND type = '自投'
                                                THEN NVL(cost, 0) / (1 + 0.03)
                                            WHEN platform = '腾讯公众号关注' AND type = '代投'
                                                THEN NVL(cost, 0) / (1 + 0.08) -- 20240813 新增腾讯公众号关注的返点
                                            ELSE NVL(cost, 0)
                                            END
                                    WHEN dt >= '2024-10-14' THEN
                                        -- 20241014后数据以当天和杨雯文确认的媒体政策为准
                                        CASE
                                            -- 本地推未接入消耗
                                            -- when platform = '抖音' and pos = '本地推' and open_agent rlike '创研' and type = '自投'
                                            --    then nvl(cost, 0) / (1 + 0.02)
                                            -- when platform = '抖音' and pos = '本地推' and open_agent rlike '成都易视创新' and type = '自投'
                                            --    then nvl(cost, 0) / (1 + 0.02)
                                            WHEN platform = '抖音' AND pos = '千川直播' AND open_agent RLIKE '创研' AND type = '自投'
                                                THEN NVL(cost, 0) / (1 + 0.00)
                                            WHEN platform = '抖音' AND pos = '千川直播' AND open_agent RLIKE '速及' AND type = '自投'
                                                THEN NVL(cost, 0) / (1 + 0.01)
                                            WHEN platform = '抖音' AND pos = '头条直播付费流' AND open_agent RLIKE '云漾' AND type = '代投'
                                                THEN NVL(cost, 0) / (1 + 0.02)
                                            WHEN platform = '抖音' AND
                                                 pos IN ('头条直播付费流', '头条信息流', '头条信息流(广州)')
                                                AND open_agent = '鲸鱼' AND type = '代投'
                                                THEN CASE
                                                         WHEN douyin_type = '二类' THEN NVL(cost, 0) / (1 + 0.02)
                                                         ELSE NVL(cost, 0) / (1 + 0.01) END
                                            WHEN platform = '抖音' AND
                                                 pos IN ('头条直播付费流', '头条信息流', '头条信息流(广州)')
                                                AND open_agent = '创研' AND type = '自投'
                                                THEN CASE
                                                         WHEN douyin_type = '二类' THEN NVL(cost, 0) / (1 + 0.045)
                                                         ELSE NVL(cost, 0) / (1 + 0.015) END
                                            WHEN platform = '抖音' AND
                                                 pos IN ('头条直播付费流', '头条信息流', '头条信息流(广州)')
                                                AND open_agent = '速及' AND type = '自投'
                                                THEN CASE
                                                         WHEN douyin_type = '二类' THEN NVL(cost, 0) / (1 + 0.06)
                                                         ELSE NVL(cost, 0) / (1 + 0.035) END
                                            WHEN platform = '快手' AND open_agent RLIKE '速及' AND type = '代投'
                                                THEN NVL(cost, 0) / (1 + 0.02)
                                            WHEN platform = '快手' AND open_agent RLIKE '微盟' AND type = '代投'
                                                THEN NVL(cost, 0) / (1 + 0.05)
                                            WHEN platform = '快手' AND open_agent RLIKE '微盟' AND type = '自投'
                                                THEN NVL(cost, 0) / (1 + 0.08)
                                            WHEN platform = '腾讯' AND open_agent RLIKE '微盟' AND type = '自投'
                                                THEN NVL(cost, 0) / (1 + 0.08)
                                            WHEN platform = '腾讯' AND open_agent RLIKE '微盟' AND type = '代投'
                                                THEN NVL(cost, 0) / (1 + 0.03)
                                            WHEN platform = '腾讯' AND open_agent RLIKE '京雅' AND
                                                 material_agent RLIKE '京雅' AND type = '代投'
                                                THEN NVL(cost, 0) / (1 + 0.05)
                                            WHEN platform = '腾讯' AND open_agent RLIKE '京雅' AND
                                                 material_agent NOT RLIKE '京雅' AND type = '代投'
                                                THEN NVL(cost, 0) / (1 + 0.08)
                                            WHEN platform = '百度' AND type = '代投' AND pos = '百度搜索'
                                                THEN NVL(cost, 0) / (1 + 0.26)
                                            WHEN platform = '百度' AND type = '自投' AND pos = '百度搜索'
                                                THEN NVL(cost, 0) / (1 + 0.35)
                                            WHEN platform = '百度' AND type = '代投' AND pos = '百度信息流'
                                                THEN NVL(cost, 0) / (1 + 0.32)
                                            WHEN platform = '百度' AND type = '自投' AND pos = '百度信息流'
                                                THEN NVL(cost, 0) / (1 + 0.41)
                                            ELSE NVL(cost, 0)
                                            END
        END                        AS     cost_real
                              , dv AS     show_cnt
                              , ck AS     click_cnt
                              , pay_count pay_cnt
                              , convert_cnt
                         FROM base)
   , cost_api AS
    (SELECT d_date                                                                                    -- 投放日期
          , cat                                                                                       -- 品类
          , CASE WHEN platform = '腾讯pcad' THEN '腾讯' ELSE platform END             AS platform-- 渠道
          , price                                                                                     -- 价格
          , CASE
                WHEN mobile IN ('收集手机号', '收号', '有号', '授号', '小程序授权手机号') THEN '有手机号'
                WHEN mobile IN ('无', '无号', '无手机号') THEN '无手机号'
                ELSE '无手机号' END                                                   AS mobile-- 收集手机号
          , CASE
                WHEN link_type_v2 = '小程序' THEN '小程序加微'
                WHEN link_type_v2 = '新一键' THEN '新一键授权'
                WHEN link_type_v2 = '获客' THEN '获客助手'
                ELSE link_type_v2 END                                                 AS link_type_v2 -- 链路类型(新),获客助手等
          , pos                                                                                       -- 版位
          , costid                                                                    AS cost_id      -- 账户id
          , advertiser_name                                                                           -- 账户名称
          , CONCAT_WS('-', SPLIT(advertiser_name, '-')[1], SPLIT(advertiser_name, '-')[2],
                      SPLIT(advertiser_name, '-')[3], SPLIT(advertiser_name, '-')[4]) AS agent
          , adid                                                                      AS ad_id        -- 计划id
          , sucaiid                                                                   AS sucai_id     -- 素材id
          , sucainame                                                                 AS sucai_name   -- 素材名称
          , sucaitype                                                                 AS sucai_type   -- 素材类型
          , cost                                                                                      -- 账面消耗
          , cost_real                                                                                 -- 实际消耗
     FROM cost_by_sucaiid
     WHERE d_date >= '2024-06-29'
--     and dt >= '2024-06-29'
        --and d_date >= '2024-06-29'
--     and d_date >= '2024-07-06'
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
          AND (a.platform_name != '小糖私域' AND a.pos != '私域群活码')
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
          , COALESCE(a.price, '无')                                 AS price
          , COALESCE(a.link_type_v2, '无')                          AS link_type_v2
          , COALESCE(a.mobile, '无')                                AS mobile
          , COALESCE(a.pos, '无')                                   AS pos
          , COALESCE(a.agent, '无')                                 AS agent
          , CONCAT('id_', COALESCE(a.cost_id, 'other'))             AS cost_id
          , COALESCE(a.advertiser_name, '')                         AS cost_name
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
          , NVL(wx_active_num, 0)                                   AS wx_active_num
          , NVL(collect_num, 0)                                     AS collect_num
          , NVL(collect_active_num, 0)                              AS collect_active_num
          , NVL(pay_user_num, 0)                                    AS pay_user_num
          , NVL(pay_num, 0)                                         AS pay_num
          , NVL(pay_sum, 0)                                         AS pay_sum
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

   , result AS (SELECT d_date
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
                       , sucai_type)

INSERT
OVERWRITE
TABLE
app.c_app_course_daily_tencentsucai_dashboard
PARTITION
(
dt = '${datebuf}'
)
SELECT *
FROM result
WHERE platform_name IN ('腾讯');

DFS -touchz /dw/app/c_app_course_daily_tencentsucai_dashboard/dt=${datebuf}/_SUCCESS;

