CREATE TABLE IF NOT EXISTS dwd.dwd_place_report_log_dt
(
    `id`                 bigint COMMENT 'ID自增',
    `member_id`          string COMMENT '用户Id',
    `platform`           string COMMENT '平台',
    `event_type`         string COMMENT '上报事件',
    `report_link`        string COMMENT '上报链接',
    `param_json`         string COMMENT '参数提取成json',

    `clickid`            string,

    `bd_vid`             string,
    `qz_gdt`             string,
    `gdt_vid`            string,

    `douyin_promotionid` string,
    `douyin_adid`        string,
    `douyin_material_id` string,
    `kuaishou_aid`       string,

    `wx_aid`             string,
    `wx_weixinadinfo`    string,
    `wxmp_adgroup_id`    string,

    `baidu_adid`         string,
    `baidu_unitid`       string,

    `oppo_mastplanid`    string,

    `created_at`         string COMMENT '上报时间',
    `report_link_md5`    string COMMENT 'report_link md5值',
    `place_order_id`     string COMMENT '订单id',
    `h5_id`              string COMMENT 'h5_id'
)
    COMMENT '回传表'
    PARTITIONED BY (dt date COMMENT '分区日期')
    STORED AS ORCFILE;



ALTER TABLE dwd.dwd_place_report_log_dt
    ADD IF NOT EXISTS PARTITION (dt = '${datebuf}');
ALTER TABLE dwd.dwd_place_report_log_dt
    DROP IF EXISTS PARTITION (dt = '${datebuf}');


INSERT OVERWRITE TABLE dwd.dwd_place_report_log_dt PARTITION (dt = '${datebuf}')
SELECT id
     , member_id
     , platform
     , event_type
     , report_link
     , param_json
     , clickid
     , bd_vid
     , qz_gdt
     , gdt_vid
     , IF(LENGTH(douyin_promotionid) = 19, douyin_promotionid, NULL)  AS douyin_promotionid
     , IF(LENGTH(douyin_adid) = 16, douyin_adid, NULL)                AS douyin_adid
     , IF(LENGTH(douyin_material_id) = 19, douyin_material_id, NULL)  AS douyin_material_id
     , IF(LENGTH(kuaishou_aid) = 10, kuaishou_aid, NULL)              AS kuaishou_aid
     , IF(LENGTH(wx_aid) = 11, wx_aid, NULL)                          AS wx_aid
     , IF(LENGTH(wx_weixinadinfo) IN (10, 11), wx_weixinadinfo, NULL) AS wx_weixinadinfo
     , IF(LENGTH(wxmp_adgroup_id) = 11, wxmp_adgroup_id, NULL)        AS wxmp_adgroup_id
     , IF(LENGTH(baidu_adid) = 11, baidu_adid, NULL)                  AS baidu_adid
     , IF(LENGTH(baidu_unitid) IN (10, 11), baidu_unitid, NULL)       AS baidu_unitid
     , IF(LENGTH(oppo_mastplanid) = 9, oppo_mastplanid, NULL)         AS oppo_mastplanid
     , created_at
     , report_link_md5
     , place_order_id
     , h5_id
FROM (SELECT id
           , member_id
           , platform
           , event_type
           , report_link
           , param_json
           , GET_JSON_OBJECT(param_json, '$.clickid')      AS clickid

           , GET_JSON_OBJECT(param_json, '$.bd_vid')       AS bd_vid
           , GET_JSON_OBJECT(param_json, '$.qz_gdt')       AS qz_gdt
           , GET_JSON_OBJECT(param_json, '$.gdt_vid')      AS gdt_vid


           , GET_JSON_OBJECT(param_json, '$.promotionid')  AS douyin_promotionid
           , GET_JSON_OBJECT(param_json, '$.adid')         AS douyin_adid
           , GET_JSON_OBJECT(param_json, '$.material_id')  AS douyin_material_id

           , GET_JSON_OBJECT(param_json, '$.aid')          AS kuaishou_aid


           , GET_JSON_OBJECT(param_json, '$.wx_aid')       AS wx_aid
           , GET_JSON_OBJECT(param_json, '$.weixinadinfo') AS wx_weixinadinfo

           , GET_JSON_OBJECT(param_json, '$.adgroup_id')   AS wxmp_adgroup_id

           , GET_JSON_OBJECT(param_json, '$.baidu_adid')   AS baidu_adid
           , GET_JSON_OBJECT(param_json, '$.baidu_unitid') AS baidu_unitid

           , GET_JSON_OBJECT(param_json, '$.mastplanid')   AS oppo_mastplanid


           , created_at
           , report_link_md5
           , place_order_id
           , h5_id
      FROM (SELECT id
                 , member_id
                 , platform
                 , event_type
                 , report_link
                 , LOWER(param_json)   AS param_json
                 , created_at
                 , report_link_md5
                 , place_order_id
                 , h5_id
                 , TO_DATE(created_at) AS dt
            FROM dw.tdlive_place_report_log) a
      WHERE TO_DATE(created_at) = '${datebuf}') a;
