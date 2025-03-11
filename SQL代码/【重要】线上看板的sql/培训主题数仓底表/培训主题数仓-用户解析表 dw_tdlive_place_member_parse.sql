-- alter table dw.tdlive_place_member_parse change column col1 d_platform_big	string	comment	 '扩展-聚合渠道(头条、腾讯、百度、快手)';
-- alter table dw.tdlive_place_member_parse add columns (d_ifwx_alldays int COMMENT '扩展-是否加v(1是、0否),unionid匹配加v表') cascade;
-- alter table dw.tdlive_place_member_parse add columns (d_trade_state string comment '扩展-支付状态，place_order表') cascade;
CREATE EXTERNAL TABLE IF NOT EXISTS dw.tdlive_place_member_parse --6月17日之后
(
    id                  int COMMENT 'ID自增',
    platform            string COMMENT '平台',
    platform_id         string COMMENT '平台用户id',
    aid                 string COMMENT '投放计划id',
    cid                 string COMMENT '投放素材id',
    p_source            string COMMENT '渠道编号',
    openid              string COMMENT '微信openid',
    unionid             string COMMENT '微信unionid',
    mobile              string COMMENT '手机号',
    age                 string COMMENT '年龄',
    sales_id            int COMMENT '绑定销售id',
    h5_id               int COMMENT 'h5素材id',
    sms_pay             int COMMENT '发送支付成功短信',
    report_link         string COMMENT '转化回传',
    created_at          string COMMENT '创建时间',
    updated_at          string COMMENT '更新时间',
    intention_level     int COMMENT '意向等级 1无 2甲、3已、4丙、',
    home_work_num       int COMMENT '作业完成次数',
    max_sale_status     int COMMENT '最大销售状态 1无转化2待付款3已关闭 4已付款-直播5已付款-追单',
    d_created_dt        string COMMENT '扩展-创建日期',
    d_platform          string COMMENT '扩展-渠道(头条、头条直播、百度搜索、百度信息流等)',
    d_adid              string COMMENT '解析-投放id(广告计划id)',
    d_if1yuan           int COMMENT '扩展-是否支付1元(1是、0否)sales_id>0表示支付1元并分配销售的)',
    d_ifwx              int COMMENT '扩展-当天是否加v(1是、0否)unionid匹配加v表',
    d_cat               string COMMENT '扩展-品类(古典舞、形体、太极、其他)',
    d_price             string COMMENT '扩展-h5id价格',
    d_pricetype         int COMMENT '扩展-h5id价格类型(0、1)=0为0元链接<>0为1元链接',
    d_if1yuan_order     int COMMENT '扩展-是否支付1元(1是、0否)place_order表判定'--20230915改成12天内支付
    ,
    d_price_order       int COMMENT '扩展-支付金额place_order表',
    d_ifrefunds_order   int COMMENT '扩展-是否退款place_order表',
    d_platform_big      string COMMENT '扩展-聚合渠道(头条、腾讯、百度、快手)',
    d_pos               string COMMENT '扩展-版位(头条直播、头条信息流、百度搜索、百度信息流、腾讯视频号、腾讯朋友圈等（腾讯从20230801开始区分）)',
    d_platform_old      string COMMENT '归因前渠道',
    d_report_link_old   string COMMENT '归因前link',
    xe_id               string COMMENT '小鹅通ID'--20230914:近1月新增
    ,
    is_get_ticket       string COMMENT '是否领卷 1 否 2是'--20230914:近1月新增
    ,
    special_id          string COMMENT '专栏ID'--20230914:近1月新增
    ,
    corpid              string COMMENT '企业微信id'--20230914:近1月新增
    ,
    d_goods_name        string COMMENT '专栏'--20230914:近1月新增
    ,
    d_goods_name_period string COMMENT '期次'--20230914:近1月新增
    ,
    d_toufang_source    string COMMENT '扩展-前端例子来源20230918开始',
    d_ifwx_12days       int COMMENT '扩展-近12天内是否加v(1是、0否)unionid匹配加v表',
    d_ifwx_alldays      int COMMENT '扩展-是否加v(1是、0否)unionid匹配加v表',
    d_trade_state       string COMMENT '扩展-支付状态place_order表',
    d_sales_name        string COMMENT '扩展-销售姓名place_sales表'--20231009新增
    ,
    d_department        string COMMENT '扩展-部门place_sales表',
    d_user_group        string COMMENT '扩展-组place_sales表',
    d_sucai_id          string COMMENT '解析-素材id',
    d_link_type         string COMMENT '链路类型'--1--小程序助手 2--获客助手 3--企微活码 4--其他
    ,
    d_link_type_v2      string COMMENT '链路类型v2'
)
    COMMENT '直播舞蹈大单课训练营用户表解析扩展(全量表)'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/olap/db/tdlive_place_member_parse/';

SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=4096;
SET mapreduce.reduce.memory.mb=4096;
SET hive.execution.engine = tez;

WITH place_order AS
    (SELECT TO_DATE(created_at) dt
          , member_id
          , price
          , refunds --退款大概24小时窗口，所以会有延迟
          , trade_state
     FROM dw.tdlive_place_order --存在单用户出现多次
     WHERE trade_state IS NOT NULL
       AND TRIM(trade_state) <> ''
     GROUP BY TO_DATE(created_at)
            , member_id
            , price
            , refunds
            , trade_state)
-- 20230908渠道归因
   , log AS
    (SELECT CAST(TRIM(member_id) AS int) member_id
          , platform
          , report_link
          , TO_DATE(created_at)          dt
     FROM (SELECT member_id
                , platform
                , report_link
                , created_at
                , ROW_NUMBER() OVER (PARTITION BY member_id ORDER BY created_at) rank
           FROM dw.tdlive_place_report_log
           WHERE TO_DATE(created_at) >= '2023-09-07'
             AND event_type IN ('EVENT_PAY', 'EVENT_PAY_IN', 'EVENT_PAY_IN2')
             AND CAST(TRIM(member_id) AS int) > 0) a
     WHERE rank = 1)
   , refunds AS
    (SELECT dt
          , member_id
     FROM place_order
     WHERE refunds = 1)
   , log_choose AS
    (SELECT t1.member_id
          , t1.platform
          , t1.report_link
     FROM log t1
              LEFT JOIN refunds t2
                        ON t1.dt = t2.dt
                            AND t1.member_id = t2.member_id
     WHERE t2.member_id IS NULL
     GROUP BY t1.member_id
            , t1.platform
            , t1.report_link)
   , base AS (SELECT t1.id
                   , NVL(t2.platform, t1.platform)               platform
                   , t1.platform_id
                   , t1.aid
                   , t1.cid
                   , t1.p_source
                   , t1.openid
                   , t1.unionid
                   , t1.mobile
                   , t1.age
                   , t1.sales_id
                   , t1.h5_id
                   , t1.sms_pay
                   , NVL(t2.report_link, t1.report_link)         report_link
                   , t1.created_at
                   , t1.updated_at
                   , t1.intention_level
                   , t1.home_work_num
                   , t1.max_sale_status
                   , t1.platform                                 platform_old
                   , t1.report_link                              report_link_old
                   , t1.xe_id
                   , t1.is_get_ticket
                   , t1.special_id
                   , t1.corpid
                   , t3.goods_name
                   , SPLIT(SPLIT(t3.goods_name, '】')[0], '【')[1] goods_name_period
                   -- 20230919调整：新渠道没进入归因log表，改用member表
                   , CASE
                         WHEN NVL(t2.report_link, t1.report_link) LIKE '%p_channel%'
                             AND NVL(t2.report_link, t1.report_link) LIKE '%tmk%'
                             THEN 'tmk'
                         WHEN NVL(t2.report_link, t1.report_link) LIKE '%p_channel%'
                             AND NVL(t2.report_link, t1.report_link) LIKE '%piaoquan%'
                             THEN 'piaoquan'
        END                                                      channel
                   , t1.p_source                                 source
                   , ''                                          tx_sucai_id
              FROM (SELECT *
                    FROM dw.tdlive_place_member --课程用户表
                    WHERE TO_DATE(created_at) <= '${datebuf}'
                      AND h5_id <> 1) t1
                       LEFT JOIN log_choose t2
                                 ON t1.id = t2.member_id
                       LEFT JOIN
                   (SELECT xe_id
                         , goods_name
                    FROM dw.tdlive_xiaoe_special
                    GROUP BY xe_id
                           , goods_name) t3
                   ON t1.special_id = t3.xe_id)

   , addwx AS
    ( --单用户出现多次的，天域抽取部分核验为销售
        SELECT ex_unionid
             , TO_DATE(created_at) dt
        FROM dw.tdlive_place_contact --加v表
        WHERE LENGTH(TRIM(ex_unionid)) > 1 --排除空
        GROUP BY ex_unionid
               , TO_DATE(created_at))

   , base_add_baidu_aid AS
    (
--20240108增加百度投放id信息,放置到aid字段中
-- 2024年4、5月增加腾讯(pcad)的投放id素材id解析,前者放置到aid字段中
-- 20240702增加抖音(直播)的投放id信息,放置到aid字段中
-- base:
-- id,platform,platform_id,aid,cid,p_source,openid,unionid,mobile,age,
-- sales_id,h5_id,sms_pay,report_link,created_at,updated_at,intention_level,
-- home_work_num,max_sale_status,platform_old,report_link_old,xe_id,is_get_ticket,
-- special_id,corpid,goods_name,goods_name_period,channel,source
        SELECT *
        FROM base
        WHERE platform NOT IN ('baidu', 'wx', 'wxmini', 'wxpcad', 'manual', 'douyin')
        UNION ALL
        SELECT id
             , platform
             , platform_id
             , CASE
                   WHEN t1.platform = 'wxpcad' THEN t3.tx_adid
                   WHEN t1.platform = 'douyin' THEN t4.adid
                   ELSE t2.adid
            END aid
             , cid
             , p_source
             , openid
             , unionid
             , mobile
             , age
             , sales_id
             , h5_id
             , sms_pay
             , report_link
             , created_at
             , updated_at
             , intention_level
             , home_work_num
             , max_sale_status
             , platform_old
             , report_link_old
             , xe_id
             , is_get_ticket
             , special_id
             , corpid
             , goods_name
             , goods_name_period
             , channel
             , source
             , t3.tx_sucai_id
        FROM (SELECT *
                   , SPLIT(report_link, 'bd_vid=')[1]                          bd_vid
                   --, substr(report_link, instr(report_link, 'qz_gdt') + 7, 20) qz_gdt
                   --, SUBSTRING_INDEX(SUBSTRING_INDEX(SUBSTRING_INDEX(report_link, 'qz_gdt = ', -1), '&', 1), ' = ', -1) qz_gdt
                   , REGEXP_EXTRACT(report_link, 'qz_gdt=([a-zA-Z0-9]+)', 1)   qz_gdt
                   , REGEXP_EXTRACT(report_link, 'clickid=([a-zA-Z0-9.]+)', 1) clickid
              FROM base
              WHERE platform IN ('baidu', 'wx', 'wxmini', 'wxpcad', 'manual', 'douyin')) t1
                 LEFT JOIN
             (SELECT *
              FROM (SELECT click_id
                         , GET_JSON_OBJECT(report_link_json, '$.pid')                         adid
                         , ROW_NUMBER() OVER (PARTITION BY click_id ORDER BY created_at DESC) rank
                    FROM dw.hd2016_marketing_ad_click --一个click_id仅对应一条记录，防止存在脏数据取最新记录
                    WHERE click_id IS NOT NULL
                      AND GET_JSON_OBJECT(report_link_json, '$.pid') IS NOT NULL
                      AND platform = 'baidu') temp
              WHERE rank = 1) t2
             ON t1.bd_vid = t2.click_id
                 LEFT JOIN
             (SELECT *
              FROM (SELECT click_id
                         , GET_JSON_OBJECT(report_link_json, '$.dynamic_creative_id')         tx_sucai_id
                         , GET_JSON_OBJECT(report_link_json, '$.adgroup_id')                  tx_adid
                         , ROW_NUMBER() OVER (PARTITION BY click_id ORDER BY created_at DESC) rank
                    FROM dw.hd2016_marketing_ad_click --一个click_id仅对应一条记录，防止存在脏数据取最新记录
                    WHERE click_id IS NOT NULL
                      AND GET_JSON_OBJECT(report_link_json, '$.dynamic_creative_id') IS NOT NULL
                      --and get_json_object(report_link_json, '$.account_id') <> '-'
                      AND platform = 'tencent') temp
              WHERE rank = 1) t3
             ON t1.qz_gdt = t3.click_id
                 LEFT JOIN
             (SELECT *
              FROM (SELECT click_id
                         , GET_JSON_OBJECT(report_link_json, '$.promotion_id')                adid
                         , ROW_NUMBER() OVER (PARTITION BY click_id ORDER BY created_at DESC) rank
                    FROM dw.hd2016_marketing_ad_click --一个click_id仅对应一条记录，防止存在脏数据取最新记录
                    WHERE click_id IS NOT NULL
                      AND GET_JSON_OBJECT(report_link_json, '$.promotion_id') IS NOT NULL
                      AND platform = 'douyin') temp
              WHERE rank = 1) t4
             ON t1.clickid = t4.click_id)
   , mid AS
    (SELECT *
          , CASE
                WHEN source = ''
                    OR source IS NULL
                    THEN '无'
                ELSE source
            END                    p_source_1
          --为匹配手工h5维表中的p_source为空的定义为“无”的情况

          , CASE
                WHEN platform = 'douyin'
                    AND report_link LIKE '%live%'
                    THEN 'live'
                ELSE '无'
            END                    live
          --为匹配手工h5维表中头条渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”

          , CASE
                WHEN platform = 'baidu'
                    THEN
                    CASE
                        WHEN report_link LIKE '%a_id=ss%'
                            THEN 'a_id=ss'
                        WHEN report_link LIKE '%a_id=xxl%'
                            THEN 'a_id=xxl'
                        ELSE '无'
                        END
                ELSE '无'
            END                    a_id
          --为匹配手工h5维表中百度渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”

          , CASE
                WHEN platform = 'wx'
                    AND report_link LIKE '%form_type=2%'
                    THEN 'form_type=2'
                ELSE '无'
            END                    form_type
          --为匹配手工h5维表中腾讯渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”

          , TO_DATE(created_at)    d_created_dt
          , CASE
                WHEN platform = 'douyin'
                    AND report_link LIKE '%promotionid%'
                    THEN
                    CASE
                        WHEN SUBSTR(report_link, INSTR(report_link, 'promotionid') + 12, 19) RLIKE '^\\d+$'
                            AND LENGTH(SUBSTR(report_link, INSTR(report_link, 'promotionid') + 12, 19)) = 19 --19位数字
                            THEN SUBSTR(report_link, INSTR(report_link, 'promotionid') + 12, 19)
                        ELSE
                            CASE
                                WHEN report_link LIKE '%adid%'
                                    AND SUBSTR(report_link, INSTR(report_link, 'adid') + 5, 16) RLIKE '^\\d+$'
                                    AND LENGTH(SUBSTR(report_link, INSTR(report_link, 'adid') + 5, 16)) = 16 --16位数字
                                    THEN SUBSTR(report_link, INSTR(report_link, 'adid') + 5, 16)
                                END
                        END
            --解析抖音非直播渠道下的投放计划ID情况A

                WHEN platform = 'douyin'
                    AND report_link LIKE '%adid%'
                    AND SUBSTR(report_link, INSTR(report_link, 'adid') + 5, 16) RLIKE '^\\d+$'--数字
                    AND LENGTH(SUBSTR(report_link, INSTR(report_link, 'adid') + 5, 16)) = 16
                    THEN SUBSTR(report_link, INSTR(report_link, 'adid') + 5, 16)
            --解析抖音非直播渠道下的投放计划ID情况B

                WHEN platform = 'douyin' --20240702新增抖音直播
                    AND aid RLIKE '^\\d+$'--数字
                    AND LENGTH(aid) = 19
                    THEN aid
            --抖音直播渠道下从“click”中关联得到的投放计划id

                WHEN platform = 'wx'
                    AND SUBSTR(report_link, INSTR(report_link, 'wx_aid') + 7, 11) RLIKE '^\\d+$'--数字
                    AND LENGTH(SUBSTR(report_link, INSTR(report_link, 'wx_aid') + 7, 11)) = 11
                    THEN SUBSTR(report_link, INSTR(report_link, 'wx_aid') + 7, 11)
            --解析腾讯渠道下投放计划ID情况A

                WHEN platform = 'wx' --20230908兼容10位
                    AND SUBSTR(report_link, INSTR(report_link, 'wx_aid') + 7, 10) RLIKE '^\\d+$'--数字
                    AND LENGTH(SUBSTR(report_link, INSTR(report_link, 'wx_aid') + 7, 10)) = 10
                    THEN SUBSTR(report_link, INSTR(report_link, 'wx_aid') + 7, 10)
            --解析腾讯渠道下投放计划ID情况B

                WHEN platform = 'wxmini'
                    AND SUBSTR(report_link, INSTR(report_link, 'weixinadinfo') + 13, 11) RLIKE '^\\d+$'--数字
                    AND LENGTH(SUBSTR(report_link, INSTR(report_link, 'weixinadinfo') + 13, 11)) = 11
                    THEN SUBSTR(report_link, INSTR(report_link, 'weixinadinfo') + 13, 11)
            --解析腾讯渠道下投放计划ID情况C

                WHEN platform = 'wxmini' --20230908兼容10位
                    AND SUBSTR(report_link, INSTR(report_link, 'weixinadinfo') + 13, 10) RLIKE '^\\d+$'--数字
                    AND LENGTH(SUBSTR(report_link, INSTR(report_link, 'weixinadinfo') + 13, 10)) = 10
                    THEN SUBSTR(report_link, INSTR(report_link, 'weixinadinfo') + 13, 10)
            --解析腾讯渠道下投放计划ID情况D

                WHEN platform = 'kuaishou' --20231221新增快手
                    AND SUBSTR(report_link, INSTR(report_link, 'aid') + 4, 10) RLIKE '^\\d+$'--数字
                    AND LENGTH(SUBSTR(report_link, INSTR(report_link, 'aid') + 4, 10)) = 10
                    THEN SUBSTR(report_link, INSTR(report_link, 'aid') + 4, 10)
            --解析快手渠道下投放计划ID情况

                WHEN platform = 'oppo' --20240315新增oppo
                    AND SUBSTR(report_link, INSTR(report_link, 'mastplanid') + 11, 9) RLIKE '^\\d+$'--数字
                    AND LENGTH(SUBSTR(report_link, INSTR(report_link, 'mastplanid') + 11, 9)) = 9
                    THEN SUBSTR(report_link, INSTR(report_link, 'mastplanid') + 11, 9)
            --解析oppo渠道下投放计划ID情况

                WHEN platform = 'wxpcad' THEN aid
            --当渠道为“腾讯pcad”时直接返回已经从“click”中关联得到的投放计划id

                WHEN platform = 'baidu' --20240108新增百度
                    AND aid RLIKE '^\\d+$'--数字
                    AND LENGTH(aid) = 9
                    THEN aid
            --当渠道为“百度”时直接返回已经从“click”中关联得到的投放计划id

                ELSE 'other'
            END                    d_adid
          --解析拿到投放计划ID

          , CASE
                WHEN platform = 'douyin'
                    AND report_link LIKE '%promotionid%'--20231225增加头条2.0素材id
                    THEN
                    CASE
                        WHEN SUBSTR(report_link, INSTR(report_link, 'material_id') + 12, 19) RLIKE '^\\d+$'--数字
                            AND LENGTH(SUBSTR(report_link, INSTR(report_link, 'material_id') + 12, 19)) = 19 --19位
                            THEN SUBSTR(report_link, INSTR(report_link, 'material_id') + 12, 19)
                        END
                WHEN platform IN ('wx', 'wxmini', 'wxpcad', 'manual')
                    AND report_link LIKE '%qz_gdt%'
                    AND tx_sucai_id IS NOT NULL
                    THEN tx_sucai_id
            END                    d_sucai_id
          --解析拿到素材ID

          , IF(sales_id > 0, 1, 0) d_if1yuan

          , CASE
                WHEN TO_DATE(created_at) >= '2023-09-18'
                    THEN --20230920增加例子来源
                    CASE
                        WHEN platform = 'staff_share' THEN '海报裂变'
                        WHEN platform = 'share' THEN '前端裂变（转介绍）'
                        ELSE '投放'
                        END
            END                    d_toufang_source
     FROM base_add_baidu_aid)


--关联h5手工维表
   , mid_v1 AS (SELECT t1.id
                     , t1.platform
                     , t1.platform_id
                     , t1.aid
                     , t1.cid
                     , t1.p_source
                     , t1.openid
                     , t1.unionid
                     , t1.mobile
                     , t1.age
                     , t1.sales_id
                     , t1.h5_id
                     , t1.sms_pay
                     , t1.report_link
                     , t1.created_at
                     , t1.updated_at
                     , t1.intention_level
                     , t1.home_work_num
                     , t1.max_sale_status
                     , t1.platform_old
                     , t1.report_link_old
                     , t1.xe_id
                     , t1.is_get_ticket
                     , t1.special_id
                     , t1.corpid
                     , t1.goods_name
                     , t1.goods_name_period
                     , t1.channel
                     , t1.source
                     , t1.tx_sucai_id
                     , t1.d_created_dt
                     , t1.d_adid
                     , t1.d_sucai_id
                     , t1.d_if1yuan
                     , t1.d_toufang_source
                     , t2.d_cat
                     , t2.platform_type
                     , t2.d_pos
                     , t2.link_type
                FROM (SELECT *
                           , CONCAT(live, '-', a_id, '-', form_type) dbt_live_aid_formtype ---组合参数，为了匹配h5手工维表
                      FROM mid) t1
                         LEFT JOIN
                     (SELECT platform              --渠道参数
                           , h5_id
                           , dbt_live_aid_formtype --组合参数
                           , platform_type         --渠道信息
                           , d_pos                 --版位信息
                           , d_cat                 --品类信息
                           , link_type             --链路类型
                           , CASE
                                 WHEN p_source = '1' THEN '001'
                                 WHEN p_source = '2' THEN '002'
                                 WHEN p_source = '3' THEN '003'
                                 WHEN p_source = '4' THEN '004'
                                 WHEN p_source = '5' THEN '005'
                                 WHEN p_source = '6' THEN '006'
                                 WHEN p_source = '7' THEN '007'
                                 WHEN p_source = '8' THEN '008'
                                 WHEN p_source = '9' THEN '009'
                                 ELSE p_source END p_source_1
                      FROM dim.tdlive_place_h5_history
                      WHERE FROM_UNIXTIME(UNIX_TIMESTAMP(updated_at, 'yyyy/MM/dd'), 'yyyy-MM-dd') = '2024-05-15') t2
                     ON t1.platform = t2.platform
                         AND t1.h5_id = t2.h5_id
                         AND t1.p_source_1 = t2.p_source_1
                         AND t1.dbt_live_aid_formtype = t2.dbt_live_aid_formtype
    --and t1.d_created_dt<='2024-05-15'
)

--关联线上h5落地页配置维表
   , mid_v2 AS (SELECT t3.id
                     , t3.platform
                     , t3.platform_id
                     , t3.aid
                     , t3.cid
                     , t3.p_source
                     , t3.openid
                     , t3.unionid
                     , t3.mobile
                     , t3.age
                     , t3.sales_id
                     , t3.h5_id
                     , t3.sms_pay
                     , t3.report_link
                     , t3.created_at
                     , t3.updated_at
                     , t3.intention_level
                     , t3.home_work_num
                     , t3.max_sale_status
                     , t3.platform_old
                     , t3.report_link_old
                     , t3.xe_id
                     , t3.is_get_ticket
                     , t3.special_id
                     , t3.corpid
                     , t3.goods_name
                     , t3.goods_name_period
                     , t3.channel
                     , t3.source
                     , t3.tx_sucai_id
                     , t3.d_created_dt
                     , t3.d_adid
                     , t3.d_sucai_id
                     , t3.d_if1yuan
                     , t3.d_toufang_source
                     , t4.category         d_cat
                     , t4.platform         platform_type
                     , t4.platform_section d_pos
                     , t4.link_type
                FROM mid t3
                         LEFT JOIN
                     (SELECT h5_id
                           , category         --品类信息
                           , platform         --渠道信息
                           , platform_section --版位信息
                           , link_type        --链路类型
                      FROM (SELECT h5_id
                                 , category
                                 , CASE
                                       WHEN platform = 'douyin' THEN '抖音'
                                       WHEN platform IN ('wx', 'wxpcad', 'wxyoulianghui') THEN '腾讯'
                                       WHEN platform = 'baidu' THEN '百度'
                                       WHEN platform = 'oppo' THEN 'oppo'
                                       WHEN platform = 'vivo' THEN 'vivo'
                                       WHEN platform = 'kuaishou' THEN '快手'
                                       WHEN platform = 'ximalaya' THEN '喜马拉雅'
                                       WHEN platform = 'huawei' THEN '华为'
                                       WHEN platform = 'feibiao' THEN '非标'
                                       WHEN platform = 'sdkjuhe' THEN 'SDK聚合'
                                       WHEN platform = 'tangdouapp' THEN '糖豆'
                                       WHEN platform = 'share' THEN '前段转介绍'
                                       WHEN platform = 'staff_share' THEN '后端转介绍'
                                       WHEN platform = 'other' THEN '其他'
                                       WHEN platform = 'manual' THEN '导入'
                                       ELSE platform END                                               platform
                                 , CASE
                                       WHEN platform_section = '腾讯视频号付费流' THEN '腾讯视频号直播付费流'
                                       WHEN platform_section = '腾讯视频号免费流' THEN '腾讯视频号直播免费流'
                                       WHEN platform_section = '腾讯视频号直播' THEN '腾讯视频号直播免费流'
                                       WHEN platform_section = '腾讯视频号' THEN '腾讯视频号信息流'
                                       ELSE platform_section
                              END                                                                      platform_section
                                 , CONCAT(CAST(CASE
                                                   WHEN PMOD(price, 100) = 0
                                                       THEN CAST(ROUND(price / 100, 0) AS int)
                                                   ELSE CAST(ROUND(price / 100, 2) AS string)
                              END AS string), '元', IF(mobile_show IN (1, 2), '有手机号', '无手机号')) link_type
                                 , ROW_NUMBER() OVER (PARTITION BY h5_id ORDER BY updated_at DESC)     row_1 --取更新后的最新一条
                            FROM dim.dim_place_h5
                            WHERE TO_DATE(created_at) >= '2024-05-15'
                            GROUP BY h5_id
                                   , category
                                   , platform
                                   , platform_section
                                   , CONCAT(CAST(CASE
                                                     WHEN PMOD(price, 100) = 0
                                                         THEN CAST(ROUND(price / 100, 0) AS int)
                                                     ELSE CAST(ROUND(price / 100, 2) AS string)
                                END AS string), '元', IF(mobile_show IN (1, 2), '有手机号', '无手机号'))
                                   , updated_at) tt
                      WHERE row_1 = 1) t4
                     ON t3.h5_id = t4.h5_id
    --and t1.d_created_dt=t3.d_created_dt
    --and t1.d_created_dt>='2024-05-16'
)

--合并历史以及当前线上落地页维表
   , mid_v3 AS
    (SELECT *
     FROM (SELECT *
           FROM mid_v1

           UNION ALL

           SELECT *
           FROM mid_v2) tt
     WHERE d_cat <> ''
        OR d_cat IS NOT NULL)


   , department AS (--id,name,department,user_group

    SELECT id
         , name
         -- department,
         , CASE
               WHEN department = 100 THEN '其他'
               WHEN department = 200 THEN '教学服务部'
               WHEN department = 300 THEN '北京内容'
               WHEN department = 400 THEN '销售一部'
               WHEN department = 500 THEN '销售二部'
               WHEN department = 600 THEN '武汉内容'
               ELSE '其他'
        END department
         -- user_group,
         , CASE
               WHEN user_group = 401 THEN '杨烨A组'
               WHEN user_group = 402 THEN '叶建民B组'
               WHEN user_group = 403 THEN '李普球C组'
               WHEN user_group = 404 THEN '刘坤D组'
               WHEN user_group = 405 THEN '陈桑榆E组'
               WHEN user_group = 406 THEN '赵子豪F组'
               WHEN user_group = 407 THEN '尉中哲G组'
               WHEN user_group = 408 THEN '夏栋粱H组'
               WHEN user_group = 409 THEN '黄凯芬I组'
               WHEN user_group = 410 THEN '金科J组'
               WHEN user_group = 413 THEN '李京K组(离职)'
               WHEN user_group = 412 THEN '龙星明L组'
               WHEN user_group = 414 THEN '向怡M组'
               WHEN user_group = 415 THEN '尼加提N组'
               WHEN user_group = 416 THEN '朱宇航P组'
               WHEN user_group = 417 THEN '鞠超O组'
               WHEN user_group = 418 THEN '形体组'
               WHEN user_group = 419 THEN '宋少波Q组'
               WHEN user_group = 420 THEN '何平R组'
               WHEN user_group = 421 THEN '王闯S组'
               WHEN user_group = 422 THEN '吴迎港T组'
               WHEN user_group = 423 THEN '付世伟U组'
               WHEN user_group = 424 THEN '红美Y组'
               WHEN user_group = 425 THEN '李媛V组'
               WHEN user_group = 426 THEN '许浩X组'
               WHEN user_group = 427 THEN '艾文佳W组'
               WHEN user_group = 428 THEN '成冠Z组'
               WHEN user_group = 429 THEN '曹玉飞A2组'
               WHEN user_group = 501 THEN '舞蹈组'
               WHEN user_group = 502 THEN '钢琴组'
               WHEN user_group = 503 THEN '张勇小组'
               WHEN user_group = 504 THEN '余华谦小组'
               WHEN user_group = 505 THEN '危立聪小组'
               WHEN user_group = 506 THEN '康鑫组'
               WHEN user_group = 507 THEN '李树慧组'
               WHEN user_group = 508 THEN '王文一组'
               WHEN user_group = 509 THEN '杨西跃组'
               WHEN user_group = 510 THEN '蒋鹏组'
               WHEN user_group = 511 THEN '黄家安组'
               WHEN user_group = 512 THEN '刘洋组'
               WHEN user_group = 513 THEN '廖成组'
               WHEN user_group = 514 THEN '孙万军组'
               WHEN user_group = 515 THEN '周卫组'
               WHEN user_group = 516 THEN '范铭劲组'
               WHEN user_group = 517 THEN '聂羽组'
               WHEN user_group = 518 THEN '沈倩文组'
               WHEN user_group = 519 THEN '龙泽林组'
               WHEN user_group = 520 THEN '李铭组'
               WHEN user_group = 521 THEN '杨俊峰组'
               WHEN user_group = 522 THEN '吴昊小组'
               WHEN user_group = 523 THEN '章其明组'
               WHEN user_group = 430 THEN '陈靖彪Z组'--20231208新增
               WHEN user_group = 431 THEN '刘闯A6组'
               WHEN user_group = 432 THEN '邹娣AA组'
               WHEN user_group = 524 THEN '杨小浒小组'
               WHEN user_group = 525 THEN '郑巍槐组'
               ELSE '其他'
        END user_group

    FROM dw.tdlive_place_sales
    -- where status=1??
)


INSERT
OVERWRITE
TABLE
dw.tdlive_place_member_parse
PARTITION
(
dt = '${datebuf}'
)

SELECT --t1.*,
    t1.id
     , t1.platform
     , t1.platform_id
     , t1.aid
     , t1.cid
     , t1.p_source
     , t1.openid
     , t1.unionid
     , t1.mobile
     , t1.age
     , t1.sales_id
     , t1.h5_id
     , t1.sms_pay
     , t1.report_link
     , t1.created_at
     , t1.updated_at
     , t1.intention_level
     , t1.home_work_num
     , t1.max_sale_status
     , t1.d_created_dt
     , t1.platform_type
     , t1.d_adid
     , t1.d_if1yuan
     , MAX(IF(t3.ex_unionid IS NOT NULL, 1, 0))   d_ifwx
     , NVL(t1.d_cat, '其他')                      cat
     , t2.price
     , CASE
           WHEN t2.price = 0 THEN 0
           WHEN t2.price = 600 THEN 6
           WHEN t2.price = 990 THEN 9.9 --20240425新增9.9元价格
           ELSE 1 END                             pricetype
     , MAX(IF(t4.member_id IS NOT NULL, 1, 0))    d_if1yuan_order
     , t4.price                                   d_price_order
     , t4.refunds                                 d_ifrefunds_order
     , t1.platform_type
     , t1.d_pos
     , t1.platform_old
     , t1.report_link_old
     , t1.xe_id
     , t1.is_get_ticket
     , t1.special_id
     , t1.corpid
     , t1.goods_name
     , t1.goods_name_period
     , t1.d_toufang_source
     , MAX(IF(t3_2.ex_unionid IS NOT NULL, 1, 0)) d_ifwx_12days
     , MAX(IF(t3_3.ex_unionid IS NOT NULL, 1, 0)) d_ifwx_alldays
     , t4.trade_state
     , t5.name
     , t5.department
     , t5.user_group
     , t1.d_sucai_id
     , CASE
           WHEN t2.link_type = 1 THEN '小程序'
           WHEN t2.link_type = 2 THEN '获客助手'
           WHEN t2.link_type = 3 THEN '活码'
           WHEN t2.link_type = 4 THEN '新一键授权'
    END                                           link_type
     , t1.link_type
FROM mid_v3 t1
         LEFT JOIN
     (
         -- 品类
         SELECT id
              , CASE
                    WHEN bussiness_line = 'appkphtrc9e6132' THEN '古典舞'--原 舞蹈
                    WHEN bussiness_line = 'appgxppmvex5184' THEN '形体'
                    WHEN bussiness_line = 'appcafhwq5q8671' THEN CASE
                                                                     WHEN id IN (81, 140, 233, 300, 310)
                                                                         THEN '养生' --20240523新增 300 310
                                                                     WHEN id IN (195, 196, 201, 207, 208, 209, 238, 239, 281, 282, 278, 279, 280)
                                                                         THEN '瑜伽'
                                                                     ELSE '太极' END
                    ELSE '其他'
             END cat
              , price     -- =0为0元链接，<>0为1元链接
              , link_type --
         FROM dim.place_h5 --落地页表
         WHERE id <> 1
         GROUP BY id, CASE
                          WHEN bussiness_line = 'appkphtrc9e6132' THEN '古典舞'--原 舞蹈
                          WHEN bussiness_line = 'appgxppmvex5184' THEN '形体'
                          WHEN bussiness_line = 'appcafhwq5q8671' THEN CASE
                                                                           WHEN id IN (81, 140, 233, 300, 310) THEN '养生'
                                                                           WHEN id IN (195, 196, 201, 207, 208, 209, 238, 239, 281, 282, 278, 279, 280)
                                                                               THEN '瑜伽'
                                                                           ELSE '太极' END
                          ELSE '其他'
             END
                , price
                , link_type) t2
     ON t1.h5_id = t2.id
         LEFT JOIN addwx t3--当天加v
                   ON t1.unionid = t3.ex_unionid AND t1.d_created_dt = t3.dt

         LEFT JOIN addwx t3_2--12天内加v
                   ON t1.unionid = t3_2.ex_unionid AND t3_2.dt >= t1.d_created_dt AND
                      t3_2.dt <= DATE_ADD(t1.d_created_dt, 11)

         LEFT JOIN addwx t3_3--后续加v
                   ON t1.unionid = t3_3.ex_unionid

         LEFT JOIN place_order t4
--                    on t1.d_created_dt = t4.dt and t1.id = t4.member_id;
                   ON t4.dt >= t1.d_created_dt
                       AND t4.dt <= DATE_ADD(t1.d_created_dt, 11)
                       AND t1.id = t4.member_id
         LEFT JOIN (SELECT id, name, department, user_group
                    FROM department
                    GROUP BY id, name, department, user_group) t5
                   ON t1.sales_id = t5.id
GROUP BY t1.id
       , t1.platform
       , t1.platform_id
       , t1.aid
       , t1.cid
       , t1.p_source
       , t1.openid
       , t1.unionid
       , t1.mobile
       , t1.age
       , t1.sales_id
       , t1.h5_id
       , t1.sms_pay
       , t1.report_link
       , t1.created_at
       , t1.updated_at
       , t1.intention_level
       , t1.home_work_num
       , t1.max_sale_status
       , t1.d_created_dt
       , t1.platform_type
       , t1.d_adid
       , t1.d_if1yuan
       , NVL(t1.d_cat, '其他')
       , t2.price
       , CASE
             WHEN t2.price = 0 THEN 0
             WHEN t2.price = 600 THEN 6
             WHEN t2.price = 990 THEN 9.9
             ELSE 1 END
       , t4.price
       , t4.refunds
       , t1.platform_type
       , t1.d_pos
       , t1.platform_old
       , t1.report_link_old
       , t1.xe_id
       , t1.is_get_ticket
       , t1.special_id
       , t1.corpid
       , t1.goods_name
       , t1.goods_name_period
       , t1.d_toufang_source
       , t4.trade_state
       , t5.name
       , t5.department
       , t5.user_group
       , t1.d_sucai_id
       , CASE
             WHEN t2.link_type = 1 THEN '小程序'
             WHEN t2.link_type = 2 THEN '获客助手'
             WHEN t2.link_type = 3 THEN '活码'
             WHEN t2.link_type = 4 THEN '新一键授权'
    END
       , t1.link_type;


DFS -touchz /olap/db/tdlive_place_member_parse/dt=${datebuf}/_SUCCESS;


