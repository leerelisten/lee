DROP TABLE dwd.dwd_marketing_ad_click_dt;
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



INSERT OVERWRITE TABLE dwd.dwd_marketing_ad_click_dt PARTITION (dt = '${datebuf}')
SELECT id
     , platform
     , click_id
     , report_link
     , report_link_json
     , created_at
     , bd_vid
     , qz_gdt
     , gdt_vid
     , IF(LENGTH(douyin_promotionid) = 19, douyin_promotionid, NULL)  AS douyin_promotionid
     , douyin_creative_id
     , IF(LENGTH(douyin_adid) = 16, douyin_adid, NULL)                AS douyin_adid
     , IF(LENGTH(douyin_material_id) = 19, douyin_material_id, NULL)  AS douyin_material_id
     , IF(LENGTH(kuaishou_aid) = 10, kuaishou_aid, NULL)              AS kuaishou_aid
     , IF(LENGTH(wx_aid) = 11, wx_aid, NULL)                          AS wx_aid
     , IF(LENGTH(wx_weixinadinfo) IN (10, 11), wx_weixinadinfo, NULL) AS wx_weixinadinfo
     , IF(LENGTH(wxmp_adgroup_id) = 11, wxmp_adgroup_id, NULL)        AS wxmp_adgroup_id
     , wx_impression_id
     , wx_element_info
     , IF(LENGTH(baidu_adid) = 11, baidu_adid, NULL)                  AS baidu_adid
     , IF(LENGTH(baidu_unitid) IN (10, 11), baidu_unitid, NULL)       AS baidu_unitid
     , baidu_pid
     , baidu_sucai_id
     , IF(LENGTH(oppo_mastplanid) = 9, oppo_mastplanid, NULL)         AS oppo_mastplanid
FROM (SELECT id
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


      FROM (SELECT id
                 , platform
                 , click_id
                 , report_link
                 -- 避免大小写问题，eg：避免promotionId有大写字母解析不出来的情况
                 , LOWER(report_link_json) AS report_link_json
                 , created_at
            FROM dw.hd2016_marketing_ad_click
            WHERE TO_DATE(created_at) = '${datebuf}') a) aa;

