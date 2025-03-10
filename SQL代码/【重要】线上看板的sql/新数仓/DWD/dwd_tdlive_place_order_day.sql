-- 解析json

-- 解析目标：qz_gdt、clickid、gdt_vid
-- 解析：promotionid、ad_id、wx_aid、weixinadinfo、aid、mastplanid、baidu_adid、adgroup_id
DROP TEMPORARY FUNCTION IF EXISTS parse_url2;
CREATE TEMPORARY FUNCTION parse_url2 AS 'com.td.bigdata.udf.UrlToJsonUDF' USING JAR 'hdfs:///user/admin/parse_url-2.0-SNAPSHOT.jar';

CREATE TABLE IF NOT EXISTS dwd.dwd_place_order_dt
(
    `id`                 INT COMMENT 'ID自增',
    `member_id`          INT COMMENT '用户ID',
    `out_trade_no`       STRING COMMENT '订单号',
    `transaction_id`     STRING COMMENT '微信交易号',
    `price`              INT COMMENT '支付金额',
    `openid`             STRING COMMENT '支付openid',
    `trade_state`        STRING COMMENT '通知返回支付状态',
    `refunds`            INT COMMENT '是否退款',
    `created_at`         STRING COMMENT '创建时间',
    `updated_at`         STRING COMMENT '更新时间',
    `mch_id`             STRING COMMENT '微信商户号 小糖1513678111，乐学1640062978',
    `special_id`         STRING COMMENT '专栏ID',
    `h5_id`              INT COMMENT 'h5素材id',
    `sales_id`           INT COMMENT '分配销售',
    `platform`           STRING COMMENT '平台',
    `report_link`        STRING COMMENT '转化回传',
    `ip`                 STRING COMMENT 'ip',
    `wx_rel_status`      SMALLINT COMMENT '1=>未添加微信,2=>已添加微信,3=>单向好友',
    `department`         INT COMMENT 'sales_id部门',
    `user_group`         INT COMMENT 'sales_id用户组',
    `p_source`           STRING COMMENT '渠道编号',
    `pay_time`           STRING COMMENT '支付成功时间',
    `refund_time`        STRING COMMENT '退款成功时间',
    `refund_price`       INT COMMENT '退款金额',
    `member_status`      INT COMMENT '例子订单是否有效=1有效 =0无效',
    `source_order_id`    BIGINT COMMENT '来源订单ID',

    `click_id`           STRING COMMENT '点击ID',
    `bd_vid`             STRING COMMENT '',
    `qz_gdt`             STRING COMMENT '',
    `gdt_vid`            STRING COMMENT '',


    `douyin_promotionid` STRING COMMENT '抖音广告id',
    `douyin_ad_id`       STRING COMMENT '广告id(适用于百度、抖音、腾讯等)',
    `douyin_material_id` STRING COMMENT '广告素材id(抖音)',
    `kuaishou_aid`       STRING COMMENT '快手aid',

    `wx_aid`             STRING COMMENT '腾讯wx_aid',
    `wx_weixinadinfo`    STRING COMMENT '腾讯weixinadinfo',
    `wxmp_adgroup_id`    STRING COMMENT '腾讯adgroup_id',

    `baidu_adid`         STRING COMMENT '百度baidu_adid',
    `baidu_unitid`       STRING COMMENT '百度baidu_unitid',

    `oppo_mastplanid`    STRING COMMENT 'oppo渠道mastplanid'
)
    COMMENT 'DWD训练营订单表'
    PARTITIONED BY (
        `dt` STRING)
    STORED AS ORCFILE;

ALTER TABLE dwd.dwd_place_order_dt
    DROP IF EXISTS PARTITION (dt = '${datebuf}');
ALTER TABLE dwd.dwd_place_order_dt
    ADD IF NOT EXISTS PARTITION (dt = '${datebuf}');

DROP TABLE IF EXISTS result;
CREATE TEMPORARY TABLE result AS
SELECT id
     , member_id
     , out_trade_no
     , IF(transaction_id = '', NULL, transaction_id) AS transaction_id
     , price
     , IF(openid = '', NULL, openid)                 AS openid
     , IF(trade_state = '', NULL, trade_state)       AS trade_state
     , refunds
     , created_at
     , updated_at
     , IF(mch_id = '', NULL, mch_id)                 AS mch_id
     , special_id
     , h5_id
     , IF(sales_id = 0, NULL, sales_id)              AS sales_id
     , platform
     , report_link
     , ip
     , wx_rel_status
     , IF(department = 0, NULL, department)          AS department
     , IF(user_group = 0, NULL, user_group)          AS user_group
     , p_source
     , IF(pay_time = 'null', NULL, pay_time)         AS pay_time
     , IF(refund_time = 'null', NULL, refund_time)   AS refund_time
     , refund_price
     , member_status
     , source_order_id
     -- promotionid、ad_id、wx_aid、weixinadinfo、aid、mastplanid、baidu_adid、adgroup_id
     , PARSE_URL2(report_link)                       AS report_link_json
FROM dw.tdlive_place_order_dt
WHERE dt = '${datebuf}';

DROP TABLE IF EXISTS aaaa;
CREATE TEMPORARY TABLE aaaa AS
SELECT id
     , member_id
     , out_trade_no
     , transaction_id
     , price
     , openid
     , trade_state
     , refunds
     , created_at
     , updated_at
     , mch_id
     , special_id
     , h5_id
     , sales_id
     , platform
     , report_link
     , ip
     , wx_rel_status
     , department
     , user_group
     , p_source
     , pay_time
     , refund_time
     , refund_price
     , member_status
     , source_order_id
     , report_link_json
     -- promotionid、ad_id、wx_aid、weixinadinfo、aid、mastplanid、baidu_adid、adgroup_id
     , GET_JSON_OBJECT(report_link_json, '$.params.platform')                      AS platform2
     , GET_JSON_OBJECT(report_link_json, '$.params.h5_id')                         AS h5_id2
     , GET_JSON_OBJECT(report_link_json, '$.params.clickid')                       AS click_id

     , GET_JSON_OBJECT(report_link_json, '$.params.bd_vid')                        AS bd_vid
     , GET_JSON_OBJECT(report_link_json, '$.params.qz_gdt')                        AS qz_gdt
     , GET_JSON_OBJECT(report_link_json, '$.params.gdt_vid')                       AS gdt_vid

     , GET_JSON_OBJECT(report_link_json, '$.params.promotionid')                   AS douyin_promotionid
     , GET_JSON_OBJECT(report_link_json, '$.params.adid')                          AS douyin_adid
     , GET_JSON_OBJECT(report_link_json, '$.params.material_id')                   AS douyin_material_id

     , GET_JSON_OBJECT(report_link_json, '$.params.aid')                           AS kuaishou_aid

     , GET_JSON_OBJECT(report_link_json, '$.params.wx_aid')                        AS wx_aid
     , SPLIT(GET_JSON_OBJECT(report_link_json, '$.params.weixinadinfo'), '\\.')[0] AS wx_weixinadinfo

     , GET_JSON_OBJECT(report_link_json, '$.params.adgroup_id')                    AS wxmp_adgroup_id

     , GET_JSON_OBJECT(report_link_json, '$.params.baidu_adid')                    AS baidu_adid
     , GET_JSON_OBJECT(report_link_json, '$.params.baidu_unitid')                  AS baidu_unitid

     , GET_JSON_OBJECT(report_link_json, '$.params.mastplanid')                    AS oppo_mastplanid
FROM result;


-- 过滤部分脏数据

INSERT
    OVERWRITE
    TABLE dwd.dwd_place_order_dt PARTITION (dt = '${datebuf}')
SELECT id
     , member_id
     , out_trade_no
     , IF(transaction_id = '', NULL, transaction_id)                                                     AS transaction_id
     , price
     , IF(openid = '', NULL, openid)                                                                     AS openid
     , IF(trade_state = '', NULL, trade_state)                                                           AS trade_state
     , refunds
     , created_at
     , updated_at
     , IF(mch_id = '', NULL, mch_id)                                                                     AS mch_id
     , special_id
     , IF(h5_id2 != '', h5_id2, h5_id)                                                                   AS h5_id
     , IF(sales_id = 0, NULL, sales_id)                                                                  AS sales_id
     , IF(platform2 != '', platform2, platform)                                                          AS platform
     , report_link
     , ip
     , wx_rel_status
     , IF(department = 0, NULL, department)                                                              AS department
     , IF(user_group = 0, NULL, user_group)                                                              AS user_group
     , p_source
     , IF(pay_time = 'null', NULL, pay_time)                                                             AS pay_time
     , IF(refund_time = 'null', NULL, refund_time)                                                       AS refund_time
     , refund_price
     , member_status
     , source_order_id

     , IF(click_id = '__CLICKID__', NULL, click_id)                                                      AS click_id
     , bd_vid
     , IF(qz_gdt IN ('__tracestring__', 'This_Is_A_Example_Trace-String!'), NULL, qz_gdt)                AS qz_gdt
     , IF(gdt_vid = 'xxx', NULL, gdt_vid)                                                                AS gdt_vid


     , IF(douyin_promotionid = '0' OR douyin_promotionid = '__PROMOTION_ID__', NULL,
          douyin_promotionid)                                                                            AS douyin_promotionid
     , IF(douyin_adid = '__AID__', NULL, douyin_adid)                                                    AS douyin_ad_id
     , IF(douyin_material_id IN ('__MID3__', '0'), NULL, douyin_material_id)                             AS douyin_material_id

     , IF(kuaishou_aid = 'sdk01' OR kuaishou_aid = '__AID__' OR kuaishou_aid = '32', NULL, kuaishou_aid) AS kuaishou_aid

     , IF(wx_aid = 'xxx' OR wx_aid = '0', NULL, wx_aid)                                                  AS wx_aid
     , IF(LENGTH(wx_weixinadinfo) = 11, NULL, wx_weixinadinfo)                                           AS weixinadinfo

     , wxmp_adgroup_id

     , IF(LENGTH(baidu_adid) IN (10, 11), NULL, baidu_adid)                                              AS baidu_adid
     , baidu_unitid

     , oppo_mastplanid
FROM aaaa;
