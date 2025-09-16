-- 25.7.21 张动预测ROI需求，临时计算当天数据

-- DROP TABLE IF exists dwd.dwd_app_taiji_click;
create  table IF NOT EXISTS dwd.dwd_app_taiji_click
(
     id       bigint  NOT NULL AUTO_INCREMENT,
    `oaid_md5`       string comment 'oaid_md5',
    `idfa_md5`       string,
    `from_platform`  string comment '渠道',
    `contents`       string comment 'JSON信息',
    `parse_callback` string comment '解析回传',
    `promotionid`    string comment '解析计划ID',
    `material_id`    string comment '解析素材ID',
    `created_at`     string comment '点击时间',
    dt               STRING comment '分区字段'
)
    COMMENT 'DWD层太极APP点击解析计划表';

USE dwd;
DELETE FROM dwd.dwd_app_taiji_click
WHERE dt IN (CAST(date_sub(CURDATE(), INTERVAL 1 DAY) AS STRING ),CAST(CURDATE() AS STRING));
INSERT  INTO dwd.dwd_app_taiji_click(oaid_md5, idfa_md5, from_platform, contents, parse_callback, promotionid, material_id, created_at, dt)
-- 解析点击表
SELECT
       oaid_md5
     , idfa_md5
     , platform     AS from_platform
     , regexp_replace(contents, '[\r\n]+', '') AS contents
     , CASE
           WHEN platform  RLIKE 'toutiao'  THEN regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}'), '$.callback'),'"','')
           WHEN platform  = 'huawei_ads'   THEN regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}'), '$.callback'),'"','')
           WHEN platform  = 'huawei_ocpx'  THEN regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}'), '$.callback'),'"','')
           WHEN platform  RLIKE 'vivo'     THEN regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}'), '$.request_id'),'"','')
           WHEN platform  = 'kuaishou'     THEN regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}'), '$.callback'),'"','')
           WHEN platform  RLIKE 'baidu'    THEN regexp_replace(regexp_extract(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}'), '$.callback_url'), '(&s=[^&]+.*?&ext_info=[^&]+)', 1),'"','')
           ELSE COALESCE(
                   CAST(regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}'), '$.callback'),'"','') AS STRING),'无回传'
                        )
        END  AS parse_callback
      , CASE WHEN platform  RLIKE 'gdt'      THEN regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.adgroup_id'),'"', '')
           WHEN platform  RLIKE 'toutiao'    THEN regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.promotionid'),'"', '')
           WHEN platform  = 'huawei_ads'     THEN regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.campaign_id'),'"', '')
           WHEN platform  = 'huawei_ocpx'    THEN regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.adid'),'"', '')
           WHEN platform  = 'kuaishou'       THEN regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.campaignid'),'"', '')
           WHEN platform  RLIKE 'vivo'       THEN regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.plan_id'),'"', '')
           WHEN platform  RLIKE 'oppo'       THEN regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.plan_id'),'"', '')
           WHEN platform  RLIKE 'baidu'      THEN regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.pid'),'"', '')
           ELSE COALESCE(
                    CAST(regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.promotionid') ,'"','')AS STRING),
                    CAST(regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.ad_id') ,'"','')AS STRING),
                    CAST(regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.campaign_id') ,'"','')AS STRING),
                    CAST(regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.campaignid') ,'"','')AS STRING),
                    CAST(regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.plan_id') ,'"','')AS STRING),
                    CAST(regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.pid'),'"','') AS STRING)
                        )
        END  AS promotionid
    -- ,regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', '') ,'{}') ,'$.material_id'),'"','') AS material_id
      , CASE
            WHEN platform RLIKE 'baidu' THEN regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', ''), '{}'), '$.aid'), '"', '')
            WHEN platform RLIKE 'gdt' THEN regexp_replace(regexp_extract(regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', ''), '{}'), '$.element_info'), '\\\\', ''), '"id":"([^"]*)","type":"VIDEO"', 1), '"', '')
            ELSE regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(contents, '[\r\n]+', ''), '{}'), '$.material_id'), '"', '')
        END AS material_id
     ,created_at
    , to_date(created_at) as dt
FROM mysql_cpa.cpa.ocpc_taiji_feedback
where oaid_md5 <> '' and oaid_md5 is not null
and created_at >= curdate()
;
set exec_mem_limit=8G;
-- 插入昨天的点击数据
INSERT  INTO dwd.dwd_app_taiji_click ( oaid_md5, idfa_md5, from_platform, contents, parse_callback, promotionid, material_id, created_at, dt)
select
       oaid_md5,
       idfa_md5,
       from_platform,
       contents,
       parse_callback,
       promotionid,
       material_id,
       created_at,
       dt
FROM wuhan_hive.dwd.dwd_app_taiji_click_dt
    where dt = CAST(date_sub(CURDATE(), INTERVAL 1 DAY) AS STRING );





