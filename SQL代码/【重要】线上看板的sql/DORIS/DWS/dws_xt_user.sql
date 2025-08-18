

CREATE TABLE IF NOT EXISTS dws.dws_xt_user
(
    place_order_id bigint COMMENT '继承place_order id',
    member_id STRING,
    created_at     DATETIME COMMENT '创建时间',
    report_link STRING COMMENT 'report_link',
    ad_department STRING COMMENT '投放部门',
    platform STRING COMMENT '渠道',
    platform_name STRING COMMENT '渠道(中文)',
    h5_id STRING COMMENT 'h5id',
    h5_owner_name STRING COMMENT 'H5归属人',
    pos STRING COMMENT '版位',
    price STRING COMMENT '价格',
    cost_id STRING COMMENT '投放账户id',
    ad_id STRING COMMENT '投放计划id',
    sucai_id STRING COMMENT '投放素材id 集合',
    vsucai_id STRING COMMENT '投放视频素材id',
    sales_id STRING COMMENT '销售id',
    trade_state STRING COMMENT '交易状态',
    member_status  INT COMMENT '用户状态',
    special_id STRING COMMENT '专栏id',
    goods_name STRING COMMENT '期次名称',
    cat         STRING COMMENT '品类',
    process_type   string COMMENT 'AI/人工',
     ai_version    int COMMENT 'AI版本'
)
    COMMENT '培训业务-期次用户明细-中间表';


USE dws;

DROP TABLE IF EXISTS base_user_row_data;
CREATE TABLE base_user_row_data AS
SELECT t1.id                                               AS place_order_id
     , t1.member_id
     , t3.category                                            cat
     , t1.platform
     , t1.h5_id
     , t1.p_source
     , t1.report_link
     , CASE
           WHEN t1.p_source = '' OR t1.p_source IS NULL
               THEN NVL(SUBSTR(SUBSTRING_INDEX(t1.report_link, 'p_source=', -1), 1, 3), '无')
           ELSE t1.p_source
    END                                                    AS p_source_1 -- 为匹配手工h5维表中的p_source为空的定义为“无”的情况
     , CASE
           WHEN t1.platform = 'douyin' AND t1.report_link RLIKE 'live_' -- 优化判断方式,避免reportlink中无意包含了live字段
               THEN 'live'
           ELSE '无'
    END                                                    AS live       -- 为匹配手工h5维表中头条渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
     , CASE
           WHEN t1.platform = 'baidu'
               THEN CASE
                        WHEN t1.report_link RLIKE 'a_id=ss'
                            THEN 'a_id=ss'
                        WHEN t1.report_link RLIKE 'a_id=xxl'
                            THEN 'a_id=xxl'
                        ELSE '无'
               END
           ELSE '无'
    END                                                    AS a_id       -- 为匹配手工h5维表中百度渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
     , CASE
           WHEN t1.platform = 'wx' AND t1.report_link RLIKE 'form_type=2'
               THEN 'form_type=2'
           ELSE '无'
    END                                                    AS form_type  -- 为匹配手工h5维表中腾讯渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
     , t1.openid
     , t4.unionid                                                        -- 微信从place_member中取
     , t4.mobile                                           AS phone      -- 手机号从place_member中取
     , t1.sales_id
     , t1.created_at
     , t1.pay_time
     , t1.price / 100                                      AS pay_price
     , t1.transaction_id
     , t1.out_trade_no
     , t1.refund_time
     , t1.refund_price
     , t1.updated_at
     , t1.trade_state
     , t1.refunds
     , t1.member_status
     , t1.ip
     , t1.wx_rel_status
     , t1.special_id
     , REGEXP_REPLACE(TRIM(t3.goods_name), '【2024', '【24') AS goods_name
     , t1.mch_id
     , t5.xe_id
     , if(t6.training_camp_id is not null and t6.sales_id is not null,'AI','人工') as process_type
     , t6.ai_version
FROM (SELECT * FROM mysql_tdlive.tdlive.place_order WHERE DATE(created_at) = '${datebuf}') t1
         INNER JOIN mysql_tdlive.tdlive.xiaoe_special t3
                    ON t1.special_id = t3.xe_id
         LEFT JOIN mysql_tdlive.tdlive.place_member t4
                   ON t1.member_id = t4.id
         LEFT JOIN mysql_tdlive.tdlive.xiaoe_member t5
                   ON t1.member_id = t5.id
         LEFT JOIN dwd.dwd_crm_projects t6
                   ON t1.special_id = t6.training_camp_id
                     and t1.sales_id = t6.sales_id
;


TRUNCATE TABLE dws.dws_xt_user;
INSERT INTO dws.dws_xt_user
SELECT t1.place_order_id
     , t1.member_id
     , t1.created_at
     , t1.report_link
     , t2.ad_department
     , t1.platform
     , t2.platform_name
     , t1.h5_id
     , t2.h5_owner_name
     , t2.platform_section  AS pos
     , t2.price
     , t3.cost_id
     , t3.ad_id
     , t3.sucai_id
     , CAST(NULL AS string) AS vsucai_id
     , t1.sales_id
     , t1.trade_state
     , t1.member_status
     , t1.special_id
     , sp.goods_name
     , sp.cat
     , t1.process_type
     , t1.ai_version

FROM base_user_row_data t1
         LEFT JOIN dws.dws_place_order_ad_parse t3
                   ON t1.place_order_id = t3.place_order_id
         LEFT JOIN (SELECT * FROM wuhan_hive.dwd.dwd_xiaoe_special) sp
                         ON t1.special_id = sp.special_id
         LEFT JOIN
     (SELECT h5_id
           , category                               AS                                        cat
           , ad_department
           , platform
           , NVL(IF(pltf.long_name = '腾讯pcad', '腾讯', pltf.long_name), platform)           platform_name    -- 20240808 添加腾讯公众号关注渠道，与肖傲沟通和腾讯区分开来
           , CASE
                 WHEN platform_section = '腾讯视频号付费流' THEN '腾讯视频号直播付费流'
                 WHEN platform_section = '腾讯视频号免费流' THEN '腾讯视频号直播免费流'
                 WHEN platform_section = '腾讯视频号直播' THEN '腾讯视频号直播免费流'
                 WHEN platform_section = '腾讯视频号' AND
                      platform IN ('wx', 'wxpcad', 'wxyoulianghui', 'wxyoulianhui')
                     THEN '腾讯视频号信息流'
             -- 24.12.30 数据标准化暂时添加到此
                 ELSE IF(platform_section IS NULL OR platform_section IN ('其它', ''), '其他',
                         platform_section) END                                                platform_section -- 20240808 腾讯公众号关注渠道的腾讯视频号不做映射处理，与肖傲确认，和腾讯渠道下面的腾讯视频号是两码事
           , CONCAT(CAST(CASE
                             WHEN PMOD(price, 100) = 0 THEN CAST(ROUND(price / 100, 0) AS INT)
                             ELSE CAST(ROUND(price / 100, 2) AS STRING) END AS STRING), '元',
                    IF(mobile_show IN (1, 2), '有手机号', '无手机号'))                        link_type
           , NVL(lt.long_name, '无')                                                          d_link_type
           , IF(mobile_show IN (1, 2), '有手机号', '无手机号')                                mobile
           , CONCAT(CAST(CASE
                             WHEN PMOD(price, 100) = 0 THEN CAST(ROUND(price / 100, 0) AS INT)
                             ELSE CAST(ROUND(price / 100, 2) AS STRING) END AS STRING), '元') price
           , SUBSTRING_INDEX(sa.clean_name, '_', 0) AS                                        h5_owner_name
           , h5.start_date
           , h5.end_date
      FROM wuhan_hive.dim.dim_place_h5_zip h5
               LEFT JOIN (SELECT full_name, long_name
                          FROM wuhan_hive.ods.ods_place_config
                          WHERE TYPE = 'platform'
                            AND parent_name = '') pltf
                         ON h5.platform = pltf.full_name
               LEFT JOIN (SELECT full_name, long_name
                          FROM wuhan_hive.ods.ods_place_config
                          WHERE TYPE = 'link_type') lt
                         ON h5.link_type = lt.full_name
               LEFT JOIN (SELECT id, clean_name FROM wuhan_hive.dwd.dwd_place_sales) sa
                         ON h5.owner_uid = sa.id) t2

     ON t1.h5_id = t2.h5_id AND DATE(t1.created_at) BETWEEN t2.start_date AND t2.end_date
;