drop TABLE dwd.dwd_marketing_ad_click_dt;
CREATE TABLE IF NOT EXISTS dwd.dwd_marketing_ad_click_dt
(
    `id`                 bigint COMMENT 'ID自增',
    `platform`           string COMMENT '平台',
    `click_id`           string COMMENT '点击ID',
    `report_link`        string COMMENT '上报链接',
    `report_link_json`   string COMMENT '参数提取成json',
    `created_at`         string COMMENT '上报时间',

    `bd_vid`             string,
    `qz_gdt`             string,
    `gdt_vid`            string,

    `douyin_promotionid` string,
    `douyin_creative_id` string,
    `douyin_adid`        string,
    `douyin_material_id` string,

    `kuaishou_aid`       string,

    `wx_aid`             string,
    `wx_weixinadinfo`    string,

    `wxmp_adgroup_id`    string,
    `wx_impression_id`   string,
    `wx_element_info`    string,

    `baidu_adid`         string,
    `baidu_unitid`       string,
    `baidu_pid`          string,
    `baidu_sucai_id`     string,

    `oppo_mastplanid`    string
)
    COMMENT '广告点击表'
    PARTITIONED BY (dt date COMMENT '分区日期')
    STORED AS ORCFILE;


-- 开启动态分区
SET hive.exec.dynamic.partition=true;
-- 设置非严格模式
SET hive.exec.dynamic.partition.mode=nonstrict;
SET hive.support.concurrency=false;
-- 设置最大分区数，默认为100个
SET hive.exec.max.dynamic.partitions=100000;
SET hive.exec.max.dynamic.partitions.pernode=100000;


INSERT OVERWRITE TABLE dwd.dwd_marketing_ad_click_dt PARTITION (dt)
SELECT id
     , platform
     , click_id
     , report_link
     , report_link_json
     , created_at
     , GET_JSON_OBJECT(report_link_json, '$.bd_vid')                                        AS bd_vid
     , GET_JSON_OBJECT(report_link_json, '$.qz_gdt')                                        AS qz_gdt
     , GET_JSON_OBJECT(report_link_json, '$.gdt_vid')                                       AS gdt_vid


     , GET_JSON_OBJECT(report_link_json, '$.promotionid')                                   AS douyin_promotionid
     , IF(platform = 'douyin', GET_JSON_OBJECT(report_link_json, '$.creative_id'), NULL)    AS douyin_creative_id
     , GET_JSON_OBJECT(report_link_json, '$.adid')                                          AS douyin_adid
     , GET_JSON_OBJECT(report_link_json, '$.material_id')                                   AS douyin_material_id

     , IF(platform = 'kuaishou', GET_JSON_OBJECT(report_link_json, '$.aid'), NULL)          AS kuaishou_aid

     , GET_JSON_OBJECT(report_link_json, '$.wx_aid')                                        AS wx_aid
     , GET_JSON_OBJECT(report_link_json, '$.weixinadinfo')                                  AS wx_weixinadinfo

     , GET_JSON_OBJECT(report_link_json, '$.adgroup_id')                                    AS wxmp_adgroup_id
     , IF(platform = 'tencent', GET_JSON_OBJECT(report_link_json, '$.impression_id'), NULL) AS wx_impression_id
     , IF(platform = 'tencent', REGEXP_REPLACE(GET_JSON_OBJECT(report_link_json, '$.element_info'), '[^0-9,]',
                                               ''), NULL)                                   AS wx_element_info


     , GET_JSON_OBJECT(report_link_json, '$.baidu_adid')                                    AS baidu_adid
     , GET_JSON_OBJECT(report_link_json, '$.baidu_unitid')                                  AS baidu_unitid
     , IF(platform = 'baidu', GET_JSON_OBJECT(report_link_json, '$.pid'), NULL)             AS baidu_pid
     , IF(platform = 'baidu', GET_JSON_OBJECT(report_link_json, '$.aid'), NULL)             AS baidu_sucai_id


     , GET_JSON_OBJECT(report_link_json, '$.mastplanid')                                    AS oppo_mastplanid


     , TO_DATE(created_at)                                                                  AS dt
FROM dw.hd2016_marketing_ad_click;

