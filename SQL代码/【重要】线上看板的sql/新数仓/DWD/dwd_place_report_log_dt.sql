CREATE TABLE IF NOT EXISTS dwd.dwd_place_report_log_dt
(
    `id`              bigint COMMENT 'ID自增',
    `member_id`       string COMMENT '用户Id',
    `platform`        string COMMENT '平台',
    `event_type`      string COMMENT '上报事件',
    `report_link`     string COMMENT '上报链接',
    `param_json`      string COMMENT '参数提取成json',

    `raw_click_id`    string COMMENT '原始点击ID',

    `created_at`      string COMMENT '上报时间',
    `report_link_md5` string COMMENT 'report_link md5值',
    `place_order_id`  string COMMENT '订单id',
    `h5_id`           string COMMENT 'h5_id',

    click_id          string COMMENT '点击ID',
    ad_id             string COMMENT '计划ID',
    sucai_id          string COMMENT '素材ID'

)
    COMMENT 'DWD层回传表'
    PARTITIONED BY (dt date COMMENT '分区日期')
    STORED AS ORCFILE;



ALTER TABLE dwd.dwd_place_report_log_dt
    ADD IF NOT EXISTS PARTITION (dt = '${datebuf}');
ALTER TABLE dwd.dwd_place_report_log_dt
    DROP IF EXISTS PARTITION (dt = '${datebuf}');


CREATE TEMPORARY TABLE parse_json AS
SELECT id
     , IF(member_id = 0, NULL, member_id)                             AS member_id
     , platform
     , event_type
     , report_link
     , param_json
     , clickid                                                        AS raw_click_id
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
     , IF(LENGTH(baidu_adid) = 9, baidu_adid, NULL)                   AS baidu_adid
     , IF(LENGTH(baidu_unitid) IN (10, 11), baidu_unitid, NULL)       AS baidu_unitid
     , IF(LENGTH(oppo_mastplanid) = 9, oppo_mastplanid, NULL)         AS oppo_mastplanid
     , IF(LENGTH(fb_campaign_id) = 18, fb_campaign_id, NULL)          AS fb_campaign_id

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
           , GET_JSON_OBJECT(param_json, '$.clickid')                       AS clickid

           , GET_JSON_OBJECT(param_json, '$.bd_vid')                        AS bd_vid
           , GET_JSON_OBJECT(param_json, '$.qz_gdt')                        AS qz_gdt
           , GET_JSON_OBJECT(param_json, '$.gdt_vid')                       AS gdt_vid


           , GET_JSON_OBJECT(param_json, '$.promotionid')                   AS douyin_promotionid
           , GET_JSON_OBJECT(param_json, '$.adid')                          AS douyin_adid
           , GET_JSON_OBJECT(param_json, '$.material_id')                   AS douyin_material_id

           , GET_JSON_OBJECT(param_json, '$.aid')                           AS kuaishou_aid


           , GET_JSON_OBJECT(param_json, '$.wx_aid')                        AS wx_aid
           , SPLIT(GET_JSON_OBJECT(param_json, '$.weixinadinfo'), '\\.')[0] AS wx_weixinadinfo

           , GET_JSON_OBJECT(param_json, '$.adgroup_id')                    AS wxmp_adgroup_id

           , GET_JSON_OBJECT(param_json, '$.baidu_adid')                    AS baidu_adid
           , GET_JSON_OBJECT(param_json, '$.baidu_unitid')                  AS baidu_unitid

           , GET_JSON_OBJECT(param_json, '$.mastplanid')                    AS oppo_mastplanid
           , GET_JSON_OBJECT(param_json, '$.campaign_id')                   AS fb_campaign_id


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
      WHERE dt = '${datebuf}') a;

CREATE TEMPORARY TABLE report_log AS
SELECT id
     , member_id
     , platform
     , event_type
     , report_link
     , param_json
     , raw_click_id
     , created_at
     , report_link_md5
     , place_order_id
     , h5_id
     , CASE
           WHEN platform = 'baidu' THEN bd_vid
           WHEN platform IN ('wx', 'wxmini', 'wxpcad', 'manual', 'wxmp', 'tencent') THEN gdt_vid
           ELSE raw_click_id
    END AS click_id

     , CASE platform
    -- 抖音优先订单表的report_link,其次report_link带的点击，其次回传，其次回传的点击
           WHEN 'douyin' THEN NVL(douyin_promotionid, douyin_adid)
           WHEN 'wx' THEN NVL(wx_aid, wx_weixinadinfo)
           WHEN 'wxmini' THEN wx_weixinadinfo
           WHEN 'wxmp' THEN wxmp_adgroup_id
           WHEN 'kuaishou' THEN kuaishou_aid
           WHEN 'oppo' THEN oppo_mastplanid
    -- 百度优先订单表的点击，其次report_link
           WHEN 'baidu' THEN baidu_adid
           WHEN 'facebook' THEN fb_campaign_id
    END AS ad_id

     , CASE
    -- 抖音优先订单表的report_link,其次report_link带的点击，其次回传，其次回传的点击
           WHEN platform = 'douyin' THEN douyin_material_id
           WHEN platform = 'baidu' THEN baidu_unitid
    END AS sucai_id
FROM parse_json;


-- 为避免回传数据产生重复，对place_order_id不为空的进行剔重
INSERT OVERWRITE TABLE dwd.dwd_place_report_log_dt PARTITION (dt = '${datebuf}')
SELECT id
     , member_id
     , platform
     , event_type
     , report_link
     , param_json
     , raw_click_id
     , created_at
     , report_link_md5
     , place_order_id
     , h5_id
     , click_id
     , ad_id
     , sucai_id
FROM (SELECT id
           , member_id
           , platform
           , event_type
           , report_link
           , param_json
           , raw_click_id
           , created_at
           , report_link_md5
           , place_order_id
           , h5_id
           , click_id
           , ad_id
           , sucai_id
           , ROW_NUMBER() OVER (PARTITION BY place_order_id,event_type ORDER BY created_at DESC) AS rn
      FROM report_log
      WHERE place_order_id != 0) a
WHERE rn = 1
UNION ALL
SELECT id
     , member_id
     , platform
     , event_type
     , report_link
     , param_json
     , raw_click_id
     , created_at
     , report_link_md5
     , place_order_id
     , h5_id
     , click_id
     , ad_id
     , sucai_id
FROM report_log
WHERE place_order_id = 0