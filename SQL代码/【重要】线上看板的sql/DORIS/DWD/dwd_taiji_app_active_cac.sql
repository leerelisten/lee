
-- full join 历史最新的激活CAC数据 更新记录
CREATE TABLE IF NOT EXISTS dwd.dwd_taiji_app_active_cac
(
      `id`   bigint  NOT NULL AUTO_INCREMENT
     , `platform`         STRING COMMENT '渠道'
    ,`oaid_md5`         STRING COMMENT 'OAID'
    ,`qudao`         STRING COMMENT '标签'
    ,`callback`         STRING COMMENT '回传链接'
    ,`parse_callback`   STRING COMMENT '解析回传链接'
    ,`cost_id`          STRING COMMENT '账号ID'
    ,`promotion_id`     STRING COMMENT '计划ID'
    ,`material_id`      STRING COMMENT '素材ID'
    ,`cost`             FLOAT  COMMENT '账面消耗'
    ,`cost_real`        FLOAT  COMMENT '实际消耗'
    ,`palan_active_cnt` BIGINT COMMENT '计划激活次数'
    ,`real_active_cac`  DOUBLE COMMENT '真实激活CAC'
    ,`click_time`       STRING COMMENT '点击时间'
    ,`cdate`            STRING COMMENT '点击日期'
    ,`created_at`       STRING COMMENT '创建时间'
    ,`updated_at`       STRING COMMENT '更新时间'
    ,`is_used`          INT    COMMENT 'CAC是否被领用'
    ,`dt`               STRING  COMMENT '时间分区'
)
    COMMENT '太极APP激活_计划CAC'
;

set exec_mem_limit=16G;
-- 先排除oaid_md5 为空的情况,然后暂时排除oaid_md5或者 andriod_md5 为空的 不唯一的情况
DROP TABLE IF EXISTS tmp.base_data_taiji_app;
CREATE TABLE IF NOT EXISTS tmp.base_data_taiji_app AS
SELECT MAX(id)                  AS id
     , MAX(platform)            AS platform
     , oaid_md5                 AS oaid_md5
     , MAX(gps_adid)            AS gps_adid
     , MAX(qudao)               AS qudao
     , MAX(callback)            AS callback
     , MAX(created_at)          AS created_at
     , MAX(updated_at)          AS updated_at
FROM mysql_cpa.cpa.ocpc_taiji_report
WHERE oaid_md5 <> ''
  AND oaid_md5 NOT IN (
                       'cd9e459ea708a948d5c2f5a6ca8838cf', '1c0c5b2341116e60cf6aaab265ac6527',
                       '10014c471f4431c24c986ef7887eef1c', '10eab6008d5642cf42abd2aa41f847cb',
                       '9e2e06c3ff91660f753a11251031a7d6', '1e7555cd7a7b5c916ac1fca7040f616e',
                       '7b069cd43956f22eb410c1b777ea1ea0', '3290fce0c739997f7071914ba2c0f313',
                       '6719178fbd7bbe2e4d7640a045d4a0ed', '103e6929206460f4c0675b3d9e21fde6',
                       'f2d12a2af3ef4acee7dfc36afc50807d', '742d4aebb5e0f267e6ed8627253c383c',
                       'faf7931a5a6b72f85ab5b20dc577cc4a', '2a1f720e9b5ea90beaa8e408a1e6e7f5',
                       '97f271ba97c6d90bd705f192076af3d3', 'cd49314edf4adedde243f3dd36e1b08c',
                       'b515d7e2a5df77d52af58f8928e02e70', 'e1377f98a0a161fab8c0656194491022',
                       'ac39e641f5b3ce2b14fa93e8ad569698', 'ada433062c06ce7eacdc91de423a569c',
                       'c65d20b135658d1a54b9efdf159cf5a1', '1fd525278c6b7dc05b1e7f02d8184bf0',
                       '63e3cc563800d77e24c978509bc977f9', '275e618a57a141aeb44a3920423c6c03',
                       '69dfad3e278d86fa239d3186b336e931', 'cedb56c19175c8d101e49c2afdf73837',
                       '0acf337871c557722e6c8479211cf0c6'
    )
  AND event_type = 'active'
 -- AND  to_date(created_at) = `current_date`()
GROUP BY oaid_md5;

-- 分渠道分别解析 太极APP的激活归因问题

-- 头条  解析拿里面的callback
DROP TABLE IF EXISTS tmp.taiji_app_toutiao_active_parse;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_toutiao_active_parse AS
SELECT
      platform
    , oaid_md5
    , qudao
    , callback
   --  , get_json_object(callback,'$.context.ad.callback') AS parse_callback
     ,regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(callback, '[\r\n]+', '') ,'{}'), '$.context.ad.callback'),'"','') AS parse_callback
    , created_at
    , updated_at
FROM tmp.base_data_taiji_app
WHERE platform RLIKE 'toutiao';

-- 快手 解析 通过 call_back去反向找 feedback里面的点击记录
-- http://ad.partner.gifshow.com/track/activate?callback=CkNW3G5Fg47a-P9FC_-q1vfZ5_kCtp3jMU5DKPnUdwnB-lGiVDkQ-s_H93S0NoU1pG0Qty_Faf0fvw_HiWQ6FbFWCbcsHa15ZfU9oBfb3Rnqlbae1HQhpfEvbo9Ji8hAvVG9V2c-AlbYAtxWBBg0hTa_YonkZDaSc5y1J8xHK79AaPVyIHyOrt_GA_Y6pZgWJhRJOASQPZbUL9CRMSfH8ei1LBFij7jsG4dMpNfPyWiqdcpEI8MXjaIuHwVhCnbD&event_type=1&event_time=1745066581643
-- http://ad.partner.gifshow.com/track/activate?callback=CkNW3G5Fg47a-P9FC_-q1vfZ5_kCtp3jMU5DKPnUdwnB-lGiVDkQ-s_H93S0NoU1pG0Qty_Faf0fvw_HiWQ6FbFWCbcsHa15ZfU9oBfb3Rnqlbae1HQhpfEvbo9Ji8hAvVG9V2c-AlbYAtxWBBg0hTa_YonkZDaSc5y1J8xHK79AaPVyIHyOrt_GA_Y6pZgWJhRJOASQPZbUL9CRMSfH8ei1LBFij7jsG4dMpNfPyWiqdcpEI8MXjaIuHwVhCnbD",
-- 27171082ca4ebd3fe24d606323aa12cc oaid_md5
DROP TABLE IF EXISTS tmp.taiji_app_kuaishou_active_parse;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_kuaishou_active_parse AS
SELECT
      platform
    , oaid_md5
    , qudao
    , callback
    , regexp_replace(callback, '&event_type=.*', '') AS parse_callback
    , created_at
    , updated_at
FROM tmp.base_data_taiji_app
WHERE platform RLIKE 'kuaishou';

-- huawei_渠道的解析 huawei_ocpx 解析里面的 callback 与feedback里面的callback 关联
-- huawei_ads 里面的 callback 直接拿
DROP TABLE IF EXISTS tmp.taiji_app_huawei_active_parse;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_huawei_active_parse AS
SELECT
      platform
    , oaid_md5
    , qudao
    , callback
   --  ,`if`(platform ='huawei_ocpx', get_json_object(callback,'$.callBack'),callback) AS parse_callback
    ,`if`(platform ='huawei_ocpx', regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(callback, '[\r\n]+', '') ,'{}'), '$.callBack'),'"',''),callback) AS parse_callback
    , created_at
    , updated_at
FROM tmp.base_data_taiji_app
WHERE platform RLIKE 'huawei';

-- 百度解析 call直接是一个
-- 后续和点击关联只能卡最近一条的点击记录没有直接的关联键
-- http://ocpc.baidu.com/ocpcapi/cb/actionCb?a_type=activate&a_value=0&s=3869426611780659192&ext_info=HhGWIY4DHHKPw7Rq0HmLnjf1Pj0d0HbYPjn4n1b1n6DznWcKnf7jfYw7nD7DwW01PDD4fHnswRnYfR7jwHRdwjPaP1TsPfDznYmYP1f4njFKPRNDnbnvPD7Kn19anDFAfHfvwDfYwZkyNjNufdnLRd6KnHTdnjbsrHf3PfDkn0DvPj0s0HDKn0Ds0Hn3PWbYnWmvnHDLrj0vPHbkrHcKnHDsnWTsn1f4rjbvP0Dz0fDz0H0&join_type=oaid&sign=f145025ddf60059aa0c004adb9850c16
-- "callback_url":"http://ocpc.baidu.com/ocpcapi/cb/actionCb?a_type={{ATYPE}}&a_value={{AVALUE}}&s=3869426611780659192&ext_info=HhGWIY4DHHKPw7Rq0HmLnjf1Pj0d0HbYPjn4n1b1n6DznWcKnf7jfYw7nD7DwW01PDD4fHnswRnYfR7jwHRdwjPaP1TsPfDznYmYP1f4njFKPRNDnbnvPD7Kn19anDFAfHfvwDfYwZkyNjNufdnLRd6KnHTdnjbsrHf3PfDkn0DvPj0s0HDKn0Ds0Hn3PWbYnWmvnHDLrj0vPHbkrHcKnHDsnWTsn1f4rjbvP0Dz0fDz0H0",
-- 三条点击记录重复度过高
-- ac20379fe6336852c51c16962ebe9ab1 oaid_md5
DROP TABLE IF EXISTS tmp.taiji_app_baidu_active_parse;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_baidu_active_parse AS
SELECT
      platform
    , oaid_md5
    , qudao
    , callback
    -- , regexp_extract(callback,'(&s=[^&]+&ext_info=[^&]+)&', 1)      AS parse_callback
    , regexp_extract(callback, '(&s=[^&]+.*?&ext_info=[^&]+)', 1)      AS parse_callback
    , created_at
    , updated_at
FROM tmp.base_data_taiji_app
WHERE platform RLIKE 'baidu';
-- http://ocpc.baidu.com/ocpcapi/cb/actionCb?a_type=activate&a_value=0&s=5231605451378626967&o=1745965298646&actType=34&ext_info=AFD3joiNTIzMTYwNTQ1MTM3ODYyNjk2NyIsImkiOiIxNTAxIiwiaiI6IjE2NTM4IiwiayI6Ik5qWTJPVEUwTnpjPSIsImwiOiI1MjMxNjA1NDUxMzc4NjI2OTY3XzE3NDU5NjUyOTg2NDYiLCJtIjoiMTc0NTk2NTI5ODY0NiIsIm4iOiIxNSIsIm8iOiIxODciLCJwIjoiMyIsInEiOiIyIiwiciI6IjQiLCJzIjoiNzAwMCIsInQiOiIxNjgzMzEwMDc4NzY5IiwieCI6IjEwMDEiLCJ5IjoiIiwieiI6IjAifQ==yMiI6ImZhbHNlIiwiMjQiOiIyOSIsIjI1IjoiMCIsIjI4IjoiMF8wIiwiMjkiOiIzNCIsIjMxIjoiMSIsIjMyIjoiZmFsc2UiLCIzMyI6IjIiLCIzNCI6IjAiLCIzNiI6IjAiLCIzNyI6IjAiLCIzOCI6IjE2MzE0MDYxYjA2OGU1OTEwY2U4MzA0ZjkwM2I1ZGM1OGVlM2ZhNmQxZjY0OTQ0ZGRlNmQ1M2Y2ZjVkNTRmNzAiLCIzOSI6IjQiLCI0IjoiMCIsIjQwIjoiMTE3MTA1MDQ5MTUiLCI0MyI6IjAiLCI0OSI6IjAiLCI1IjoiMCIsIjUxIjoiMTc0NTk2NTI2MDY1NCIsIjYiOiIiLCI3IjoiMTMwNDk4MDgwOTI4NDA4ODEzMzMiLCI4IjoiMCIsIjkiOiIxIiwiYSI6IjE3M0JFQzg3QUIzQ0I4NzkwQkY5RDk0NENDNDIxQTI4fFZWUlg0UDNVViIsImMiOiJXRUxGQVJFTUFYTFAiLCJkIjoiOTM1MDUxNTg1IiwiZSI6IjExNzEwNTA0OTE1IiwiZiI6IjEwNzQ1MjA2NTc2MjIiLCJnIjoiNj
-- http://ad.partner.gifshow.com/track/activate?callback=2qv8M1SgX8UbcoJvV1Wb8K_Dmo0VzmLF2TM2quxCbyDRAqaT0KpdhlqDE5JEOqhyFR7VpZ59dM5fR_TaVWFvxRCxBp5HA_JLKHGnybjcEjag3vpftnuQLijQWliJmTGkMr0GsECjkyFSwUweUCVWgzuD43jKnlQP-AoxFUC1lKrCNtcuscNFE2RMG39EfaKnNDmXazvAHc202bVwl8I4Hg&event_type=1&event_time=1737083581917
-- http://ad.partner.gifshow.com/track/activate?callback=2qv8M1SgX8UbcoJvV1Wb8K_Dmo0VzmLF2TM2quxCbyDRAqaT0KpdhlqDE5JEOqhyFR7VpZ59dM5fR_TaVWFvxRCxBp5HA_JLKHGnybjcEjag3vpftnuQLijQWliJmTGkMr0GsECjkyFSwUweUCVWgzuD43jKnlQP-AoxFUC1lKrCNtcuscNFE2RMG39EfaKnNDmXazvAHc202bVwl8I4Hg

-- vivo 渠道的解析 需要卡激活时间最近的一次点击记录
DROP TABLE IF EXISTS tmp.taiji_app_vivo_active_parse;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_vivo_active_parse AS
SELECT
      platform
    , oaid_md5
    , qudao
    , callback
    -- , get_json_object(callback, '$.dataList.requestId')  AS parse_callback
    , regexp_replace(JSON_EXTRACT(json_parse_error_to_value(regexp_replace(callback, '[\r\n]+', '') ,'{}'), '$.dataList.requestId'),'"','')  AS parse_callback
    , created_at
    , updated_at
FROM tmp.base_data_taiji_app
WHERE platform RLIKE 'vivo';

-- oppo 渠道的解析 需要卡激活时间最近的一次点击记录
DROP TABLE IF EXISTS tmp.taiji_app_oppo_active_parse;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_oppo_active_parse AS
SELECT
      platform
    , oaid_md5
    , qudao
    , callback
    , callback AS parse_callback
    , created_at
    , updated_at
FROM tmp.base_data_taiji_app
WHERE platform RLIKE 'oppo';

-- 腾讯gdt(广点通）  渠道的解析 需要卡激活时间最近的一次点击记录
DROP TABLE IF EXISTS tmp.taiji_app_tencent_active_parse;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_tencent_active_parse AS
SELECT
      platform
    , oaid_md5
    , qudao
    , callback
    , callback AS parse_callback
    , created_at
    , updated_at
FROM tmp.base_data_taiji_app
WHERE platform RLIKE 'gdt';

-- 拿点击解析里面的 callback ，用作与激活表 关联
DROP TABLE IF EXISTS tmp.taiji_app_device_click;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_device_click AS
SELECT
     oaid_md5
    ,idfa_md5
    ,from_platform
    ,contents
    ,parse_callback
    ,promotionid
    ,material_id
    ,created_at
FROM dwd.dwd_app_taiji_click
WHERE dt >=DATE_SUB(curdate(),interval 4  DAY) -- 卡最近 4 天的点击记录 不然数据量有点大
;

-- 能关联的直接关联 toutiao huawei kuaishou baidu汇总一个表

DROP TABLE IF EXISTS tmp.taiji_app_active_click_relation;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_active_click_relation AS
SELECT platform,
       oaid_md5,
       qudao,
       callback,
       parse_callback,
       created_at,
       updated_at
FROM tmp.taiji_app_toutiao_active_parse
UNION ALL
SELECT platform,
       oaid_md5,
       qudao,
       callback,
       parse_callback,
       created_at,
       updated_at
FROM tmp.taiji_app_kuaishou_active_parse
UNION ALL
SELECT platform,
       oaid_md5,
       qudao,
       callback,
       parse_callback,
       created_at,
       updated_at
FROM tmp.taiji_app_huawei_active_parse
UNION ALL
SELECT platform,
       oaid_md5,
       qudao,
       callback,
       parse_callback,
       created_at,
       updated_at
FROM tmp.taiji_app_vivo_active_parse
;

-- 不能直接关联的 腾讯gdt vivo oppo 的卡最近一次点击时间归因
DROP TABLE IF EXISTS tmp.taiji_app_active_click_recent;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_active_click_recent AS
SELECT platform,
       oaid_md5,
       qudao,
       callback,
       parse_callback,
       created_at,
       updated_at
FROM tmp.taiji_app_tencent_active_parse
UNION ALL
SELECT platform,
       oaid_md5,
       qudao,
       callback,
       parse_callback,
       created_at,
       updated_at
FROM tmp.taiji_app_oppo_active_parse
;


-- 尝试直接关联点击表
--
DROP TABLE IF EXISTS tmp.click_relation_mid_1;
CREATE TABLE IF NOT EXISTS tmp.click_relation_mid_1
AS          SELECT  oaid_md5
                   ,MAX(idfa_md5)      AS idfa_md5
                   ,MAX(from_platform) AS from_platform
                   ,MAX(contents)      AS contents
                   ,parse_callback
                   ,MAX(promotionid)   AS promotionid
                   ,MAX(material_id)   AS material_id
                   ,MAX(created_at)    AS created_at
          FROM tmp.taiji_app_device_click
         WHERE from_platform RLIKE 'toutiao|kuaishou|huawei|vivo'
         GROUP BY oaid_md5
                , parse_callback;


DROP TABLE IF EXISTS tmp.click_relation_mid_2;
CREATE TABLE IF NOT EXISTS tmp.click_relation_mid_2
AS          SELECT  oaid_md5
                   ,MAX(idfa_md5)      AS idfa_md5
                   ,MAX(from_platform) AS from_platform
                   ,MAX(contents)      AS contents
                   ,parse_callback
                   ,MAX(promotionid)   AS promotionid
                   ,MAX(material_id)   AS material_id
                   ,MAX(created_at)    AS created_at
          FROM tmp.taiji_app_device_click
         WHERE from_platform RLIKE 'baidu'
         GROUP BY oaid_md5
                , parse_callback;


DROP TABLE IF EXISTS tmp.taiji_app_active_click_relation_result;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_active_click_relation_result AS
SELECT a.platform
     , a.oaid_md5
     , a.qudao
     , a.callback
     , a.parse_callback
     , mid1.promotionid   AS promotion_id
     , mid1.created_at    AS click_time
     , mid1.material_id   AS material_id
     , a.created_at
     , a.updated_at
FROM tmp.taiji_app_active_click_relation a
    LEFT JOIN tmp.click_relation_mid_1 mid1
        ON a.oaid_md5 = mid1.oaid_md5 AND mid1.parse_callback = a.parse_callback
UNION ALL
SELECT   a.platform
       , a.oaid_md5
       , a.qudao
       , a.callback
       , a.parse_callback
       , mid2.promotionid   AS promotion_id
       , mid2.created_at    AS click_time
       , mid2.material_id   AS material_id
       , a.created_at
       , a.updated_at
FROM tmp.taiji_app_baidu_active_parse a
LEFT JOIN tmp.click_relation_mid_2 mid2
ON a.oaid_md5 = mid2.oaid_md5 AND mid2.parse_callback  RLIKE a.parse_callback

;

-- 检查是否发散 左表数据 250711
-- 关联过后数据条数
-- Select
--     count(1) as cnt -- 250711
-- from tmp.taiji_app_active_click_relation_result;
-- 卡最近的一次点击记录
-- SET mapred.reduce.tasks = 10;
DROP TABLE IF EXISTS tmp.taiji_app_active_click_recent_result;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_active_click_recent_result AS
WITH b AS (SELECT *
           FROM tmp.taiji_app_device_click
           WHERE from_platform RLIKE 'oppo|gdt')
SELECT platform
     , oaid_md5
     , qudao
     , callback
     , parse_callback
     , promotion_id
     , material_id
     , click_time
     , created_at
     , updated_at
FROM (SELECT a.platform
           , a.oaid_md5
           , a.qudao
           , a.callback
           , a.parse_callback
           , b.promotionid                                                                       AS promotion_id
           , b.material_id                                                                       AS material_id
           , b.created_at                                                                        AS click_time
           , a.created_at
           , a.updated_at
           , ROW_NUMBER() OVER (PARTITION BY a.oaid_md5,a.created_at ORDER BY b.created_at DESC) AS rn
      FROM tmp.taiji_app_active_click_recent a
               LEFT JOIN b
                         ON (a.oaid_md5 = b.oaid_md5 AND a.created_at >= b.created_at)) T
WHERE rn = 1;
-- taiji_app_active_click_recent 51808
-- SELECT COUNT(1) AS cnt -- 51808
-- FROM tmp.taiji_app_active_click_recent_result
-- ;
-- 最终的结果表
DROP TABLE IF EXISTS tmp.taiji_app_active_click_final_result;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_active_click_final_result AS
SELECT platform
     , oaid_md5
     , qudao
     , callback
     , parse_callback
     , promotion_id
     , material_id
     , click_time
     , DATE_FORMAT(click_time, 'yyyy-MM-dd') AS cdate
     , created_at
     , updated_at
FROM tmp.taiji_app_active_click_recent_result
UNION ALL
SELECT platform
     , oaid_md5
     , qudao
     , callback
     , parse_callback
     , promotion_id
     , material_id
     , click_time
     , DATE_FORMAT(click_time, 'yyyy-MM-dd') AS cdate
     , created_at
     , updated_at
FROM tmp.taiji_app_active_click_relation_result;

-- 计划激活消耗 CAC中间表
DROP TABLE IF EXISTS tmp.taiji_app_active_click_cac;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_active_click_cac AS
WITH plan_active AS (SELECT promotion_id
                          , cdate
                          , COUNT(1) AS palan_active_cnt
                     FROM tmp.taiji_app_active_click_final_result
                     GROUP BY promotion_id
                            , cdate)

SELECT plan_active.cdate
     , plan_active.promotion_id
     , a.row_cost_id                                                         AS cost_id
     , a.cost
     , a.cost_real
     , plan_active.palan_active_cnt
     , IF(palan_active_cnt = 0, 0, NVL(a.cost_real, 0) / palan_active_cnt) AS real_active_cac
FROM plan_active
         LEFT JOIN (SELECT d_date
                         , platform
                         , pos
                         , ad_department
                         , name
                         , advertiser_name
                         , cost_id
                         , row_cost_id -- 原始账号ID
                         , ad_id
                         , type
                         , cost
                         , cost_real
                    FROM wuhan_hive.da.da_course_daily_cost_by_adid
                    WHERE dt = '${datebuf}'
                    ) a
                   ON a.ad_id = plan_active.promotion_id
                        AND a.d_date = plan_active.cdate;


DROP TABLE IF EXISTS tmp.taiji_app_active_click_final_day;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_active_click_final_day AS
SELECT platform
     , oaid_md5
     , qudao
     , callback
     , parse_callback
     , b.cost_id
     , a.promotion_id
     , a.material_id
     , b.cost
     , b.cost_real
     , b.palan_active_cnt
     , b.real_active_cac
     , click_time
     , a.cdate
     , created_at
     , updated_at
     , 0 AS is_used -- 重新计算的激活CAC数据,更新为未被领用
FROM tmp.taiji_app_active_click_final_result a
         LEFT JOIN tmp.taiji_app_active_click_cac b
                   ON a.promotion_id = b.promotion_id
                       AND a.cdate = b.cdate
;

TRUNCATE TABLE dwd.dwd_taiji_app_active_cac;
INSERT INTO   dwd.dwd_taiji_app_active_cac(platform, oaid_md5, `qudao`, callback, parse_callback, cost_id, promotion_id, material_id, cost, cost_real, palan_active_cnt, real_active_cac, click_time, cdate, created_at, updated_at, is_used, dt)
WITH latest_data AS (SELECT platform,
                            oaid_md5,
                            `qudao   `,
                            callback,
                            parse_callback,
                            cost_id,
                            promotion_id,
                            material_id,
                            cost,
                            cost_real,
                            palan_active_cnt,
                            real_active_cac,
                            click_time,
                            cdate,
                            created_at,
                            updated_at,
                            is_used
                     FROM wuhan_hive.dwd.dwd_taiji_app_active_cac_dt
                     WHERE dt = (
                         -- 获取最新分区的数据
                         SELECT MAX(dt) AS release_dt
                         FROM wuhan_hive.dwd.dwd_taiji_app_active_cac_dt))

SELECT NVL(final_data.platform, latest_data.platform)                 AS platform
     , NVL(final_data.oaid_md5, latest_data.oaid_md5)                 AS oaid_md5
     , NVL(final_data.qudao, `qudao   `)                                 AS qudao
     , NVL(final_data.callback, latest_data.callback)                 AS callback
     , NVL(final_data.parse_callback, latest_data.parse_callback)     AS parse_callback
     , NVL(final_data.cost_id, latest_data.cost_id)                   AS cost_id
     , NVL(final_data.promotion_id, latest_data.promotion_id)         AS promotion_id
     , NVL(final_data.material_id, latest_data.material_id)           AS material_id
     , NVL(final_data.cost, latest_data.cost)                         AS cost
     , NVL(final_data.cost_real, latest_data.cost_real)               AS cost_real
     , NVL(final_data.palan_active_cnt, latest_data.palan_active_cnt) AS palan_active_cnt
     , NVL(final_data.real_active_cac, latest_data.real_active_cac)   AS real_active_cac
     , NVL(final_data.click_time, latest_data.click_time)             AS click_time
     , NVL(final_data.cdate, latest_data.cdate)                       AS cdate
     , NVL(final_data.created_at, latest_data.created_at)             AS created_at
     , NVL(final_data.updated_at, latest_data.updated_at)             AS updated_at
     , NVL(final_data.is_used, latest_data.is_used)                   AS is_used
     ,`current_date`()                                                AS dt
FROM latest_data
         FULL JOIN tmp.taiji_app_active_click_final_day final_data
                   ON latest_data.oaid_md5 = final_data.oaid_md5;