-- 初始化脚本过后 每天只解析今天的点击数据
-- 25.09.12 新增八段锦APP的点击数据 点击解析步骤
CREATE TABLE IF NOT EXISTS dwd.dwd_app_taiji_click_dt
(
    oaid_md5       STRING COMMENT 'oaid_md5',
    idfa_md5       STRING COMMENT '',
    from_platform  STRING COMMENT '渠道',
    contents       STRING COMMENT 'JSON信息',
    parse_callback STRING COMMENT '解析回传',
    promotionid    STRING COMMENT '解析计划ID',
    material_id    STRING COMMENT '解析素材ID',
    created_at     STRING COMMENT '点击时间',
    app_flag       STRING COMMENT '太极APP、八段锦APP、舞蹈APP'
)
    COMMENT '太极APP点击解析表'
    PARTITIONED BY (
        `dt` string COMMENT '分区字段 yyyy-MM-dd')
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE;
-- 动态分区

SET hive.exec.dynamic.partition = true;
SET hive.exec.dynamic.partition.mode = nonstrict;
SET hive.exec.max.dynamic.partitions=1000;
SET hive.exec.max.dynamic.partitions.pernode=1000;
SET hive.exec.max.created.files=1000000;
-- 初始化脚本
INSERT OVERWRITE TABLE dwd.dwd_app_taiji_click_dt PARTITION (dt )
SELECT
       oaid_md5
     , idfa_md5
     , platform AS from_platform
     , contents
     , CASE
           WHEN platform  RLIKE 'toutiao'  THEN get_json_object(contents, '$.callback')
           WHEN platform  = 'huawei_ads'   THEN get_json_object(contents, '$.callback')
           WHEN platform  = 'huawei_ocpx'  THEN get_json_object(contents, '$.callback')
           WHEN platform  RLIKE 'vivo'     THEN get_json_object(contents, '$.request_id')
           WHEN platform  = 'kuaishou'     THEN get_json_object(contents, '$.callback')
           WHEN platform  RLIKE 'baidu'    THEN regexp_extract(get_json_object(contents, '$.callback_url'), '(&s=[^&]+.*?&ext_info=[^&]+)', 1)
           ELSE COALESCE(
                   CAST(get_json_object(contents, '$.callback') AS STRING),'无回传'
                        )
        END  AS parse_callback
      , CASE WHEN platform  RLIKE 'gdt'      THEN get_json_object(contents, '$.adgroup_id')
           WHEN platform  RLIKE 'toutiao'  THEN get_json_object(contents, '$.promotionid')
           WHEN platform  = 'huawei_ads'   THEN get_json_object(contents, '$.campaign_id')
           WHEN platform  = 'huawei_ocpx'  THEN get_json_object(contents, '$.adid')
           WHEN platform  = 'kuaishou'     THEN get_json_object(contents, '$.campaignid')
           WHEN platform  RLIKE 'vivo'     THEN get_json_object(contents, '$.plan_id')
           WHEN platform  RLIKE 'oppo'     THEN get_json_object(contents, '$.plan_id')
           WHEN platform  RLIKE 'baidu'    THEN get_json_object(contents, '$.pid')
           ELSE COALESCE(
                    CAST(get_json_object(contents, '$.promotionid') AS STRING),
                    CAST(get_json_object(contents, '$.ad_id') AS STRING),
                    CAST(get_json_object(contents, '$.campaign_id') AS STRING),
                    CAST(get_json_object(contents, '$.campaignid') AS STRING),
                    CAST(get_json_object(contents, '$.plan_id') AS STRING),
                    CAST(get_json_object(contents, '$.pid') AS STRING)
                        )
        END  AS promotionid
    --  ,`if`(platform like '%baidu%',get_json_object(contents, '$.aid'),get_json_object(contents, '$.material_id')) AS material_id
     ,CASE WHEN platform like '%baidu%' THEN get_json_object(contents, '$.aid')
           WHEN  platform LIKE '%gdt%'THEN   regexp_extract( get_json_object(contents, '$.element_info'),'"id":"([^"]*)","type":"VIDEO"', 1) 
       ELSE get_json_object(contents, '$.material_id') END  AS material_id
     ,created_at
     ,'太极APP' AS app_flag
     ,dt
FROM ods.ods_ocpc_taiji_feedback
where oaid_md5 <> ''
and dt ='${datebuf}'


UNION ALL
SELECT
       oaid_md5
     , idfa_md5
     , platform AS from_platform
     , contents
     , CASE
           WHEN platform  RLIKE 'toutiao'  THEN get_json_object(contents, '$.callback')
           WHEN platform  = 'huawei_ads'   THEN get_json_object(contents, '$.callback')
           WHEN platform  = 'huawei_ocpx'  THEN get_json_object(contents, '$.callback')
           WHEN platform  RLIKE 'vivo'     THEN get_json_object(contents, '$.request_id')
           WHEN platform  = 'kuaishou'     THEN get_json_object(contents, '$.callback')
           WHEN platform  RLIKE 'baidu'    THEN regexp_extract(get_json_object(contents, '$.callback_url'), '(&s=[^&]+.*?&ext_info=[^&]+)', 1)
           ELSE COALESCE(
                   CAST(get_json_object(contents, '$.callback') AS STRING),'无回传'
                        )
        END  AS parse_callback
      , CASE WHEN platform  RLIKE 'gdt'      THEN get_json_object(contents, '$.adgroup_id')
           WHEN platform  RLIKE 'toutiao'  THEN get_json_object(contents, '$.promotionid')
           WHEN platform  = 'huawei_ads'   THEN get_json_object(contents, '$.campaign_id')
           WHEN platform  = 'huawei_ocpx'  THEN get_json_object(contents, '$.adid')
           WHEN platform  = 'kuaishou'     THEN get_json_object(contents, '$.campaignid')
           WHEN platform  RLIKE 'vivo'     THEN get_json_object(contents, '$.plan_id')
           WHEN platform  RLIKE 'oppo'     THEN get_json_object(contents, '$.plan_id')
           WHEN platform  RLIKE 'baidu'    THEN get_json_object(contents, '$.pid')
           ELSE COALESCE(
                    CAST(get_json_object(contents, '$.promotionid') AS STRING),
                    CAST(get_json_object(contents, '$.ad_id') AS STRING),
                    CAST(get_json_object(contents, '$.campaign_id') AS STRING),
                    CAST(get_json_object(contents, '$.campaignid') AS STRING),
                    CAST(get_json_object(contents, '$.plan_id') AS STRING),
                    CAST(get_json_object(contents, '$.pid') AS STRING)
                        )
        END  AS promotionid
    --  ,`if`(platform like '%baidu%',get_json_object(contents, '$.aid'),get_json_object(contents, '$.material_id')) AS material_id
     ,CASE WHEN platform like '%baidu%' THEN get_json_object(contents, '$.aid')
           WHEN  platform LIKE '%gdt%'THEN   regexp_extract( get_json_object(contents, '$.element_info'),'"id":"([^"]*)","type":"VIDEO"', 1)
       ELSE get_json_object(contents, '$.material_id') END  AS material_id
     ,created_at
     ,'八段锦APP' AS app_flag
     ,dt
FROM ods.ods_ocpc_lexuebaduanjin_feedback
where oaid_md5 <> ''
 and dt ='${datebuf}'
;
