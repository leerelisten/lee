--建表思路
--1.NULL值规范处理、脏数据处理、日期格式化
CREATE TABLE IF NOT EXISTS dwd.dwd_place_order_detail
(
    place_order_id   bigint COMMENT 'place_order_id',
    areacode         string COMMENT '国家码如CN',
    province         string COMMENT '省',
    city             string COMMENT '市',
    ua               string COMMENT 'ua',
    os               string COMMENT '系统 ios android 等',
    created_at       string COMMENT '创建时间'
)
    COMMENT 'dwd层-CRM订单详情表'
    STORED AS orcfile;
;

INSERT OVERWRITE TABLE dwd.dwd_place_order_detail
SELECT  place_order_id
       ,CASE WHEN province='中国香港' THEN 'HK'
             WHEN province='中国台湾' THEN 'TW'
             WHEN province='澳门特别行政区' THEN 'MO'
             ELSE areacode
        END areacode
       ,province
       ,city
       ,ua
       ,os
       ,created_at
FROM ods.ods_place_order_detail
;

