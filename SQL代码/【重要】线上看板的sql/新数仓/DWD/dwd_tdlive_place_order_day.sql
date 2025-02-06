-- 解析json

-- 解析目标：qz_gdt、clickid、gdt_vid
-- 解析：promotionid、ad_id、wx_aid、weixinadinfo、aid、mastplanid、baidu_adid、adgroup_id
DROP TEMPORARY FUNCTION IF EXISTS parse_url2;
CREATE TEMPORARY FUNCTION parse_url2 AS 'com.td.bigdata.udf.UrlToJsonUDF' USING JAR 'hdfs:///user/admin/parse_url-1.0-SNAPSHOT.jar';




CREATE TABLE IF NOT EXISTS dwd.dwd_tdlive_place_order_day
(
    id               int COMMENT 'ID自增',
    member_id        int COMMENT '用户ID',
    out_trade_no     string COMMENT '订单号',
    transaction_id   string COMMENT '微信交易号',
    price            int COMMENT '支付金额',
    openid           string COMMENT '支付openid',
    trade_state      string COMMENT '通知返回支付状态',
    refunds          int COMMENT '是否退款',
    created_at       string COMMENT '创建时间',
    updated_at       string COMMENT '更新时间',
    mch_id           string COMMENT '微信商户号 小糖1513678111，乐学1640062978',
    special_id       string COMMENT '专栏ID',
    h5_id            int COMMENT 'h5素材id',
    sales_id         int COMMENT '分配销售',
    platform         string COMMENT '平台',
    report_link      string COMMENT '转化回传',
    ip               string COMMENT 'ip',
    wx_rel_status    smallint COMMENT '1=>未添加微信,2=>已添加微信,3=>单向好友',
    department       int COMMENT 'sales_id部门',
    user_group       int COMMENT 'sales_id用户组',
    p_source         string COMMENT '渠道编号',
    pay_time         string COMMENT '支付成功时间',
    refund_time      string COMMENT '退款成功时间',
    refund_price     int COMMENT '退款金额',
    member_status    int COMMENT '例子订单是否有效=1有效 =0无',
    -- 解析：promotionid、ad_id、wx_aid、weixinadinfo、aid、mastplanid、baidu_adid、adgroup_id
    report_link_json string COMMENT '转化回传json',
    promotionid      string COMMENT '抖音promotionid',
    ad_id            string COMMENT '广告id(适用于百度、抖音、腾讯等)',
    wx_aid           string COMMENT '腾讯wx_aid',
    weixinadinfo     string COMMENT '腾讯weixinadinfo',
    kuaishou_aid     string COMMENT '快手aid',
    mastplanid       string COMMENT 'oppo渠道mastplanid',
    baidu_adid       string COMMENT '百度baidu_adid',
    adgroup_id       string COMMENT '腾讯adgroup_id'
)
    COMMENT 'DWD层训练营订单表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE;

ALTER TABLE dwd.dwd_tdlive_place_order_day
    DROP IF EXISTS PARTITION (dt = '${datebuf}');
ALTER TABLE dwd.dwd_tdlive_place_order_day
    ADD IF NOT EXISTS PARTITION (dt = '${datebuf}');


CREATE TEMPORARY TABLE result AS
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
     -- promotionid、ad_id、wx_aid、weixinadinfo、aid、mastplanid、baidu_adid、adgroup_id
     , PARSE_URL2(report_link) AS report_link_json
FROM dw.tdlive_place_order_dt
WHERE dt = '${datebuf}'
  AND report_link != '';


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
     , report_link_json
     -- promotionid、ad_id、wx_aid、weixinadinfo、aid、mastplanid、baidu_adid、adgroup_id
     , GET_JSON_OBJECT(GET_JSON_OBJECT(report_link_json, '$.params'), '$.promotionid')                   AS promotionid
     , GET_JSON_OBJECT(GET_JSON_OBJECT(report_link_json, '$.params'), '$.ad_id')                         AS ad_id
     , GET_JSON_OBJECT(GET_JSON_OBJECT(report_link_json, '$.params'), '$.wx_aid')                        AS wx_aid
     , SPLIT(GET_JSON_OBJECT(GET_JSON_OBJECT(report_link_json, '$.params'), '$.weixinadinfo'), '\\.')[0] AS weixinadinfo
     , GET_JSON_OBJECT(GET_JSON_OBJECT(report_link_json, '$.params'), '$.aid')                           AS aid
     , GET_JSON_OBJECT(GET_JSON_OBJECT(report_link_json, '$.params'), '$.mastplanid')                    AS mastplanid
     , GET_JSON_OBJECT(GET_JSON_OBJECT(report_link_json, '$.params'), '$.baidu_adid')                    AS baidu_adid
     , GET_JSON_OBJECT(GET_JSON_OBJECT(report_link_json, '$.params'), '$.adgroup_id')                    AS adgroup_id
FROM result;


-- 过滤部分脏数据

INSERT
    OVERWRITE
    TABLE dwd.dwd_tdlive_place_order_day PARTITION (dt = '${datebuf}')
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
     , report_link_json
     , IF(promotionid = '0' OR promotionid = '__PROMOTION_ID__', NULL, promotionid) AS promotionid
     , ad_id
     , IF(wx_aid = 'xxx' OR wx_aid = '0', NULL, wx_aid)                             AS wx_aid
     , IF(weixinadinfo = 'xxx' OR weixinadinfo = '0', NULL, weixinadinfo)           AS weixinadinfo
     , IF(aid = 'sdk01' OR aid = '__AID__' OR aid = '32', NULL, aid)                AS aid
     , mastplanid
     , IF(baidu_adid = '{planid}', NULL, baidu_adid)                                AS baidu_adid
     , adgroup_id
FROM aaaa;