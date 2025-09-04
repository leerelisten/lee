-- 计算口径
-- 1. 每日只计算最近10天的例子数据
-- 2. 关联click表时，只取例子created_at 15天前和3天后的点击和回传数据。


CREATE TABLE IF NOT EXISTS dws.dws_place_order_ad_parse
(
    place_order_id bigint COMMENT 'place_order_id',
    member_id      bigint COMMENT 'member_id',
    special_id STRING COMMENT '期次ID',
    platform STRING COMMENT '平台',
    report_link STRING COMMENT 'report_link',
    created_at     DATETIME COMMENT '创建时间',
    wx_rel_status  int COMMENT '微信状态',
    wx_add_time    DATETIME COMMENT '加微时间',
    cost_id STRING COMMENT '账户ID',
    ad_id STRING COMMENT 'AD计划ID',
    sucai_id STRING COMMENT 'AD素材ID',
    cost_id_fb STRING COMMENT 'facebook账户',
    country_code STRING COMMENT '国家编码'

) COMMENT '训练营订单AD解析表';


DROP TABLE IF EXISTS dwd.dwd_place_order_ad_parse_dt;
CREATE TABLE dwd.dwd_place_order_ad_parse_dt AS
SELECT od.id               AS place_order_id
     , od.member_id
     , od.special_id
     , od.platform
     , od.report_link
     , od.created_at
     , wx.wx_rel_status
     , wx.wx_add_time
     , DATE(od.created_at) AS dt
FROM mysql_tdlive.tdlive.place_order od
         LEFT JOIN
     dwd.dwd_place_order_added_wx wx
     ON od.id = wx.place_order_id
WHERE DATE(od.created_at) = '${datebuf}';

-- 第一步：拉取 MySQL 数据
DROP TABLE IF EXISTS tmp.tmp_raw_click;
CREATE TABLE tmp.tmp_raw_click AS
SELECT *
FROM mysql_2016hd.2016hd.marketing_ad_click
WHERE DATE(created_at) BETWEEN DATE_SUB('${datebuf}', 7) AND '${datebuf}'
  AND click_id IS NOT NULL;


DROP TABLE IF EXISTS tmp.tencent_click;
CREATE TABLE tmp.tencent_click AS
SELECT click_id
     -- 只取视频ID
     , REGEXP_EXTRACT(REGEXP_REPLACE(
                              REGEXP_REPLACE(REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'),
                                                                  '$.element_info'), '\\"',
                                                     '"'), '^"', ''), '"$', ''), '"id":"(\\d+)","type":"VIDEO"',
                      1)                                                                                 tx_sucai_id
     , REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.impression_id'), '"',
               '')                                                                                       impression_id
     , REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.request_id'), '"', '') request_id
     , REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.adgroup_id'), '"', '') tx_adid
FROM tmp.tmp_raw_click
WHERE DATE(created_at) BETWEEN DATE_SUB('${datebuf}', 7) AND '${datebuf}'
  AND click_id IS NOT NULL
  AND JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.adgroup_id') IS NOT NULL
  AND platform = 'tencent';

DROP TABLE IF EXISTS tmp.tencent_click;
CREATE TABLE tmp.tencent_click AS
SELECT click_id
     , REGEXP_REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.element_info'), '[^0-9,]',
                      '')                                                                                tx_sucai_id
     , REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.impression_id'), '"',
               '')                                                                                       impression_id
     , REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.request_id'), '"', '') request_id
     , REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.adgroup_id'), '"', '') tx_adid
FROM tmp.tmp_raw_click
WHERE DATE(created_at) BETWEEN DATE_SUB('${datebuf}', 7) AND '${datebuf}'
  AND click_id IS NOT NULL
  AND JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.adgroup_id') IS NOT NULL
  AND platform = 'tencent';


-- 抖音、百度、腾讯解析
DROP TABLE IF EXISTS dwd.usr_dbt_parse;
CREATE TABLE dwd.usr_dbt_parse AS
SELECT usr.place_order_id
     , usr.member_id
     , usr.special_id
     , usr.platform
     , usr.report_link
     , usr.created_at
     , usr.wx_rel_status
     , usr.wx_add_time
     , CASE
           WHEN usr.platform IN ('wx', 'wxmini', 'wxpcad', 'wxyoulianghui', 'wxyoulianhui')
               THEN COALESCE(tx2.tx_adid, tx1.tx_adid, tx3.tx_adid)
           WHEN usr.platform = 'douyin'
               THEN dy.adid
           WHEN usr.platform = 'baidu'
               THEN bd.adid
           ELSE NULL
    END                                                            ad_id
     , COALESCE(tx2.tx_sucai_id, tx1.tx_sucai_id, tx3.tx_sucai_id) tx_sucai_id
     , bd.baidu_sucai_id
     , dy.dy_sucai_id
FROM (SELECT *
           , SUBSTRING_INDEX(SUBSTRING_INDEX(report_link, 'bd_vid=', -1), '&', 1) bd_vid
           , REGEXP_EXTRACT(report_link, 'qz_gdt=([a-zA-Z0-9]+)', 1)              qz_gdt
           , REGEXP_EXTRACT(report_link, 'clickid=([a-zA-Z0-9.]+)', 1)            clickid
           , REGEXP_EXTRACT(report_link, 'gdt_vid=([a-zA-Z0-9]+)', 1)             gdt_vid
      FROM dwd.dwd_place_order_ad_parse_dt) usr
-- 百度
         LEFT JOIN
     (SELECT click_id
           , REGEXP_REPLACE(JSON_EXTRACT(report_link_json, '$.pid'), '"', '') adid
           , REGEXP_REPLACE(JSON_EXTRACT(report_link_json, '$.aid'), '"', '') baidu_sucai_id
      FROM tmp.tmp_raw_click
      WHERE DATE(created_at) BETWEEN DATE_SUB('${datebuf}', 7) AND '${datebuf}'
        AND click_id IS NOT NULL
        AND REGEXP_REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}')
                               , '$.pid'), '"', '') IS NOT NULL
        AND platform = 'baidu') bd
     ON usr.bd_vid = bd.click_id
         AND usr.platform = 'baidu'
-- 腾讯
         LEFT JOIN
     tmp.tencent_click tx1
     ON usr.qz_gdt = tx1.click_id
         AND usr.platform IN ('wx', 'wxmini', 'wxpcad', 'wxyoulianghui', 'wxyoulianhui')
         LEFT JOIN
     tmp.tencent_click tx2
     ON usr.gdt_vid = tx2.impression_id
         AND usr.platform IN ('wx', 'wxmini', 'wxpcad', 'wxyoulianghui', 'wxyoulianhui')
         LEFT JOIN
     tmp.tencent_click tx3
     ON usr.gdt_vid = tx3.request_id
         AND usr.platform IN ('wx', 'wxmini', 'wxpcad', 'wxyoulianghui', 'wxyoulianhui')
-- 抖音
         LEFT JOIN
     (SELECT click_id
           , REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.promotion_id'), '"', '') adid
           , REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.creative_id'), '"',
                     '')                                                                                         creative_id
           , REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'),
                                  '$.video_material_id'), '"', '')                                               dy_sucai_id
      FROM tmp.tmp_raw_click
      WHERE DATE(created_at) BETWEEN DATE_SUB('${datebuf}', 7) AND '${datebuf}'
        AND click_id IS NOT NULL
        AND REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}')
                        , '$.promotion_id'), '"', '') IS NOT NULL
        AND platform = 'douyin') dy
     ON usr.clickid = dy.click_id
         AND usr.platform = 'douyin';


TRUNCATE TABLE dws.dws_place_order_ad_parse;
INSERT INTO dws.dws_place_order_ad_parse
SELECT t0.place_order_id
     , t0.member_id
     , t0.special_id
     , t0.platform
     , t0.report_link
     , t0.created_at
     , t0.wx_rel_status
     , t0.wx_add_time
     , mk.cost_id
     , t0.ad_id
     , REPLACE(t0.sucai_id, '"', '') AS sucai_id
     , t0.cost_id_fb
     , t6.country_code
FROM (SELECT t1.place_order_id
           , t1.member_id
           , t1.special_id
           , t1.platform
           , t1.report_link
           , t1.created_at
           , t1.wx_rel_status
           , t1.wx_add_time
           , CASE
                 WHEN t1.platform = 'douyin' AND t1.report_link RLIKE 'promotionid'
                     THEN
                     CASE
                         WHEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'promotionid') + 12, 19) RLIKE '^\\d+$'
                             AND LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'promotionid') + 12, 19)) =
                                 19
                             THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'promotionid') + 12, 19)
                         ELSE
                             CASE
                                 WHEN t1.report_link LIKE 'adid'
                                     AND
                                      SUBSTR(t1.report_link, INSTR(t1.report_link, 'adid') + 5, 16) RLIKE '^\\d+$'
                                     AND LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'adid') + 5, 16)) =
                                         16
                                     THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'adid') + 5, 16)
                                 END
                         END


                 WHEN t1.platform = 'douyin'
                     AND t1.report_link LIKE 'adid'
                     AND SUBSTR(t1.report_link, INSTR(t1.report_link, 'adid') + 5, 16) RLIKE '^\\d+$'
                     AND LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'adid') + 5, 16)) = 16
                     THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'adid') + 5, 16)


                 WHEN t1.platform = 'douyin'
                     AND t1.ad_id RLIKE '^\\d+$'
                     AND LENGTH(t1.ad_id) = 19
                     THEN t1.ad_id

                 WHEN t1.platform = 'douyin' AND t1.ad_id IS NULL AND t3.report_link LIKE 'promotionid'
                     THEN
                     CASE
                         WHEN SUBSTR(t3.report_link, INSTR(t3.report_link, 'promotionid') + 12, 19) RLIKE '^\\d+$'
                             AND LENGTH(SUBSTR(t3.report_link, INSTR(t3.report_link, 'promotionid') + 12, 19)) =
                                 19
                             THEN SUBSTR(t3.report_link, INSTR(t3.report_link, 'promotionid') + 12, 19)
                         END

                 WHEN t1.platform = 'douyin' AND t1.ad_id IS NULL AND t3.report_link NOT LIKE 'promotionid'
                     THEN t4.adid

                 WHEN t1.platform = 'wx'
                     AND SUBSTR(t1.report_link, INSTR(t1.report_link, 'wx_aid') + 7, 11) RLIKE '^\\d+$'
                     AND LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'wx_aid') + 7, 11)) = 11
                     THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'wx_aid') + 7, 11)


                 WHEN t1.platform = 'wx'
                     AND SUBSTR(t1.report_link, INSTR(t1.report_link, 'wx_aid') + 7, 10) RLIKE '^\\d+$'
                     AND LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'wx_aid') + 7, 10)) = 10
                     THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'wx_aid') + 7, 10)


                 WHEN t1.platform IN ('wx', 'wxmini', 'wxpcad')
                     AND SUBSTR(t1.report_link, INSTR(t1.report_link, 'weixinadinfo=') + 13, 11) RLIKE '^\\d+$'
                     AND LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'weixinadinfo=') + 13, 11)) = 11
                     THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'weixinadinfo=') + 13, 11)


                 WHEN t1.platform = 'wxmini'
                     AND SUBSTR(t1.report_link, INSTR(t1.report_link, 'weixinadinfo') + 13, 10) RLIKE '^\\d+$'
                     AND LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'weixinadinfo') + 13, 10)) = 10
                     THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'weixinadinfo') + 13, 10)


                 WHEN t1.platform = 'kuaishou'
                     AND SUBSTR(t1.report_link, INSTR(t1.report_link, 'aid') + 4, 10) RLIKE '^\\d+$'
                     AND LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'aid') + 4, 10)) = 10
                     THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'aid') + 4, 10)


                 WHEN t1.platform = 'oppo'
                     AND SUBSTR(t1.report_link, INSTR(t1.report_link, 'mastplanid') + 11, 9) RLIKE '^\\d+$'
                     AND LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'mastplanid') + 11, 9)) = 9
                     THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'mastplanid') + 11, 9)

--  25.03.23 腾讯渠道解析不出来的，统一从提交表单的点击取数
                 WHEN t1.platform IN ('wxpcad', 'wxyoulianghui', 'wx', 'wxyoulianhui') THEN t1.ad_id


                 WHEN t1.platform = 'baidu'
                     THEN CASE
                              WHEN t1.ad_id IS NULL
                                  AND TRIM(REGEXP_EXTRACT(t1.report_link, 'baidu_adid=([0-9]+)', 1)) <>
                                      '' -- 20250613 正则匹配解析百度的计划ID 不卡长度
                                  AND REGEXP_EXTRACT(t1.report_link, 'baidu_adid=([0-9]+)', 1) IS NOT NULL
                                  THEN REGEXP_EXTRACT(t1.report_link, 'baidu_adid=([0-9]+)', 1)
                              WHEN t1.ad_id RLIKE '^\\d+$'
                                  AND (LENGTH(t1.ad_id) = 9 OR LENGTH(t1.ad_id) = 10) -- 20250529 百度计划ID有到10位的匹配新增
                                  THEN t1.ad_id END


                 WHEN t1.platform = 'wxmp'
                     AND SUBSTR(t1.report_link, INSTR(t1.report_link, 'adgroup_id') + 11, 11) RLIKE '^\\d+$'
                     AND LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'adgroup_id') + 11, 11)) = 11
                     THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'adgroup_id') + 11, 11)

                 WHEN LOWER(t1.platform) = 'facebook'
                     AND SUBSTR(t1.report_link, INSTR(t1.report_link, 'campaign_id=') + 12, 18) RLIKE '^\\d+$'
                     AND LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'campaign_id=') + 12, 18)) = 18
                     THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'campaign_id=') + 12, 18)

                 WHEN LOWER(t1.platform) = 'google'
                     AND SUBSTR(t1.report_link, INSTR(t1.report_link, 'campaignid=') + 11, 11) RLIKE '^\\d+$'
                     AND LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'campaignid=') + 11, 11)) = 11
                     THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'campaignid=') + 11, 11)

                 WHEN LOWER(t1.platform) = 'tiktok'
                     THEN REGEXP_EXTRACT(t1.report_link, '&campaign_id=(\\d+)', 1)

                 ELSE NULL
        END                                                                                               ad_id


           , CASE
                 WHEN t1.platform = 'douyin'
                     AND t1.report_link LIKE 'promotionid'
                     THEN
                     CASE
                         WHEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'material_id') + 12, 19) RLIKE
                              '^\\d+$'
                             AND
                              LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'material_id') + 12, 19)) =
                              19
                             THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'material_id') + 12, 19)
                         END
                 WHEN t1.platform = 'douyin'
                     AND t1.dy_sucai_id RLIKE '^\\d+$'
                     AND LENGTH(t1.dy_sucai_id) = 19
                     THEN t1.dy_sucai_id

                 WHEN t1.platform = 'douyin' AND t1.dy_sucai_id IS NULL AND
                      t3.report_link LIKE 'material_id'
                     THEN
                     CASE
                         WHEN SUBSTR(t3.report_link, INSTR(t3.report_link, 'material_id') + 12, 19) RLIKE
                              '^\\d+$'
                             AND
                              LENGTH(SUBSTR(t3.report_link, INSTR(t3.report_link, 'material_id') + 12, 19)) =
                              19
                             THEN SUBSTR(t3.report_link, INSTR(t3.report_link, 'material_id') + 12, 19)
                         END

                 WHEN t1.platform = 'douyin' AND t1.dy_sucai_id IS NULL AND
                      t3.report_link NOT LIKE 'material_id'
                     THEN t4.dy_sucai_id

                 WHEN t1.platform IN ('wx', 'wxmini', 'wxpcad', 'manual', 'wxyoulianghui', 'wxyoulianhui')
                     AND (t1.report_link LIKE 'gdt_vid' OR t1.report_link LIKE 'qz_gdt')
                     AND t1.tx_sucai_id IS NOT NULL
                     THEN t1.tx_sucai_id
        -- 20240821新增百度素材ID,用宏参数解析(百度搜索)
                 WHEN t1.platform = 'baidu'
                     AND SUBSTR(t1.report_link, INSTR(t1.report_link, 'baidu_unitid') + 13, 11) RLIKE
                         '^\\d+$'
                     AND LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'baidu_unitid') + 13, 11)) = 11
                     THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'baidu_unitid') + 13, 11)
        -- 20240926 汤文奇 百度搜索素材id采用单元id，单元id有10位也有11位的
                 WHEN t1.platform = 'baidu'
                     AND SUBSTR(t1.report_link, INSTR(t1.report_link, 'baidu_unitid') + 13, 10) RLIKE
                         '^\\d+$'
                     AND LENGTH(SUBSTR(t1.report_link, INSTR(t1.report_link, 'baidu_unitid') + 13, 10)) = 10
                     THEN SUBSTR(t1.report_link, INSTR(t1.report_link, 'baidu_unitid') + 13, 10)
                 WHEN t1.platform = 'baidu'
                     THEN t1.baidu_sucai_id -- 20240926 汤文奇 百度信息流用click表里的aid(创意id)
        END                                                                                               sucai_id
           , CASE
                 WHEN t1.platform = 'facebook'
                     THEN REGEXP_EXTRACT(t1.report_link, '&zh_id=(\\d+)', 1)
        END                                                                                               cost_id_fb
           , REGEXP_EXTRACT(t1.report_link, '&loc_physical_ms=(\\d+)', 1)                                 loc_physical_ms
           -- 20250312 汤文奇 解析facebook账户 如果计划解析不出来，直接从取zh_id
           , ROW_NUMBER() OVER (PARTITION BY t1.place_order_id,t1.wx_add_time ORDER BY t3.created_at ASC) rn -- 20240912 汤文奇 防止report表有重复数据去重
      FROM dwd.usr_dbt_parse t1
               LEFT JOIN
           mysql_tdlive.tdlive.place_report_log t3 -- 20240912 头条直播换直播间或者换渠道加微，需要从report表取加微回传链接，因为头条直播转化目标为加微
           ON DATE(t3.created_at) BETWEEN DATE_SUB('${datebuf}', 7) AND '${datebuf}'
               AND t1.member_id = t3.member_id
               AND t3.created_at >= t1.wx_add_time
               AND t3.created_at >= t1.created_at
               AND (UNIX_TIMESTAMP(t3.created_at) - UNIX_TIMESTAMP(t1.wx_add_time)) <= 60
               AND t3.event_type = 'EVENT_ADD_WX'
               LEFT JOIN
           (SELECT click_id
                 , REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.promotion_id'), '"',
                           '') AS adid
                 , REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.creative_id'), '"',
                           '')    creative_id
                 , REPLACE(JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.video_material_id'), '"',
                           '')    dy_sucai_id
            FROM tmp.tmp_raw_click
            WHERE DATE(created_at) BETWEEN DATE_SUB('${datebuf}', 7) AND '${datebuf}'
              AND click_id IS NOT NULL
              AND JSON_EXTRACT(json_parse_error_to_value(report_link_json, '{}'), '$.promotion_id') IS NOT NULL
              AND platform = 'douyin') t4
           ON t4.click_id = REGEXP_EXTRACT(t3.report_link, 'clickid=([a-zA-Z0-9.]+)', 1)) t0
         LEFT JOIN
     (SELECT criteria_id
           , country_code
      FROM wuhan_hive.ods.ods_geotargets) t6
     ON t0.loc_physical_ms = t6.criteria_id
         LEFT JOIN
     (SELECT advertiser_id AS cost_id
           , promotion_id  AS ad_id
      FROM mysql_2016hd.2016hd.marketing_report
      WHERE cdate <= '${datebuf}'
      GROUP BY advertiser_id
             , promotion_id) mk
     ON t0.ad_id = mk.ad_id
WHERE t0.rn = 1;