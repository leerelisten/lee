

-- 建表思路  口径：
-- 渠道：抖音、腾讯、百度
-- 数据来源：取自 投放素材报表、百度素材报表、腾讯素材报表(只取的视频)
-- 平均点击单价(元/次)	账面消耗/点击数
-- 点击率(%)	点击/曝光
-- 转化率(%)	转化数/点击
-- 转化成本(元/次)	账面消耗/转化数
-- 付费成本(元/次)	账面消耗/付费次数
-- 有效获客成本(加微成本)(元/次)	账面消耗/有效获客
-- 有效播放成本(元/次)	账面消耗/有效播放数
-- 有效播放率(%)	有效播放数/点击次数
-- 3秒播放率(%)	3s播放完成次数/（抖音分母：总播放数、腾讯、百度分母：曝光）
-- 完播率(%)	100%进度播放次数/（抖音分母：总播放数、腾讯、百度分母：曝光0）
-- 2025-05-22 新增 加微率  =加微例子数/例子数(%)',D1到课率 =到课数/例子数(%),D1完课率 =完课数/例子数(%) 增加周维度 , 月/周、投放部门、品类渠道汇总


SET mapred.job.name="c_app_lexue_sucai_month_report#${datebuf}";

CREATE TABLE IF NOT EXISTS app.c_app_lexue_sucai_month_report
(
    d_date                   STRING COMMENT '分区日期',
    date_dim                 STRING COMMENT '日期维度(月/周)',
    month_week               STRING COMMENT '时间区间',
    ad_department            STRING COMMENT '投放部门',
    cat                      string COMMENT '品类',
    platform_name            STRING COMMENT '平台名称',
    sucai_id                 STRING COMMENT '素材ID',
    sucai_name               STRING COMMENT '素材名称',
    sucai_url                STRING COMMENT '素材链接',
    director                 STRING COMMENT '编导',
    post_production          STRING COMMENT '后期',
    items                    STRING COMMENT '项目',
    content_type             STRING COMMENT '内容类型',
    cost                     DECIMAL(19,4) COMMENT '账面消耗(元)',
    cost_real                DECIMAL(19,4) COMMENT '实际消耗(元)',
    roi_D4                   DECIMAL(19,4) COMMENT 'D4ROI',
    roi_D7                   DECIMAL(19,4) COMMENT 'D7ROI',
    roi_D8                   DECIMAL(19,4) COMMENT 'D8ROI',
    roi_D10                  DECIMAL(19,4) COMMENT 'D10ROI',
    roi                      DECIMAL(19,4) COMMENT 'ROI',
    show_cnt                 BIGINT COMMENT '曝光量(次)',
    click_cnt                BIGINT COMMENT '点击量(次)',
    avg_click_price          DECIMAL(19,4) COMMENT '平均点击单价(元/次)',
    click_rate               DECIMAL(19,4) COMMENT '点击率(%) ',
    convert_cnt              BIGINT COMMENT '转化数(次)',
    cov_rate                 DECIMAL(19,4) COMMENT '转化率(%) ',
    cov_price                DECIMAL(19,4) COMMENT '转化成本(元/次)',
    game_pay_count           BIGINT COMMENT '付费次数(次)',
    pay_price                DECIMAL(19,4) COMMENT '付费成本(元/次)',
    customer_effective_price DECIMAL(19,4) COMMENT '有效获客成本(元/次) ',
    valid_play_price         DECIMAL(19,4) COMMENT '有效播放成本(元/次) ',
    valid_rate               DECIMAL(19,4) COMMENT '有效播放率(%)',
    play_3s_rate             DECIMAL(19,4) COMMENT '3秒播放率(%)',
    play_rate                DECIMAL(19,4) COMMENT '完播率(%)',
    wx_rate                  DECIMAL(19,4) COMMENT '加微率(%)',
    d1_come_rate             DECIMAL(19,4) COMMENT 'D1到课率(%)',
    d1_ok_rate               DECIMAL(19,4) COMMENT 'D1完课率(%)',
    permission               STRING        COMMENT '权限用户'
)COMMENT '素材看板-月维度'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_lexue_sucai_month_report';

-- 素材链接临时表
DROP TABLE IF EXISTS sucai_link;
CREATE TEMPORARY TABLE sucai_link AS
SELECT
     CONCAT('id_',material_id) AS material_id
    ,MAX(url) AS sucai_url
FROM ods.ods_marketing_material
WHERE type ='video'
    AND material_id IS NOT NULL
    AND TRIM(material_id) != ''
GROUP BY material_id
;

DROP TABLE platform_merge_data;
CREATE TEMPORARY TABLE platform_merge_data AS
--抖音
SELECT d_date
     , ad_department
     , cat
     , platform_name
     , sucai_id
     , sucai_name
     , cost
     , cost_real
     , pay_sum_D4
     , pay_sum_D7
     , pay_sum_D8
     , pay_sum_D10
     , pay_sum
     , click_cnt           -- 点击量
     , show_cnt            -- 曝光量
     , convert_cnt         -- 转化数
     , game_pay_count      -- 付费次数
     , customer_effective  -- 有效获客
     , total_play          -- 播放数
     , valid_play          -- 有效播放数
     , play_duration_3s    -- 3s播放数
     , play_100_feed_break -- 100%进度播放数
     , user_num            -- 例子数
     , wx_num              -- 加微数
     , ifcome1             -- D1到课数
     , ifok1               -- D1完课数
FROM app.c_app_course_daily_sucai_dashboard
WHERE dt = '${datebuf}'

UNION ALL
-- 抖音直播素材
SELECT d_date
     , ad_department
     , cat
     , '抖音直播' AS platform_name
     , sucai_id
     , sucai_name
     , cost
     , cost_real
     , pay_sum_D4
     , pay_sum_D7
     , pay_sum_D8
     , pay_sum_D10
     , pay_sum
     , click_cnt           -- 点击量
     , show_cnt            -- 曝光量
     , convert_cnt         -- 转化数
     , game_pay_count      -- 付费次数
     , customer_effective  -- 有效获客
     , total_play          -- 播放数
     , valid_play          -- 有效播放数
     , play_duration_3s    -- 3s播放数
     , play_100_feed_break -- 100%进度播放数
     , user_num            -- 例子数
     , wx_num              -- 加微数
     , ifcome1             -- D1到课数
     , ifok1               -- D1完课数
FROM app.c_app_course_daily_dyzbsucai_dashboard
WHERE dt = '${datebuf}'
  and group_type ='1_账户x计划x素材'
UNION ALL
--百度
SELECT d_date
     , ad_department
     , cat
     , platform_name
     , sucai_id
     , sucai_name
     , cost
     , cost_real
     , pay_sum_D4
     , pay_sum_D7
     , pay_sum_D8
     , pay_sum_D10
     , pay_sum
     , click              AS click_cnt           -- 点击量
     , impression         AS show_cnt            -- 曝光量
     , ocpcTargetTrans    AS convert_cnt         -- 转化数
     , NULL               AS game_pay_count      -- 付费次数
     , NULL               AS customer_effective  -- 有效获客
     , NULL               AS total_play          -- 播放数
     , effectivePlayCount AS valid_play          -- 有效播放数
     , NULL               AS play_duration_3s    -- 3s播放数
     , playCount4         AS play_100_feed_break -- 100%进度播放数
     , user_num                                  -- 例子数
     , wx_num                                    -- 加微数
     , ifcome1                                   -- D1到课数
     , ifok1                                     -- D1完课数
FROM app.c_app_course_daily_baidusucai_dashboard
WHERE dt = '${datebuf}'
UNION ALL
--腾讯
SELECT a.*
FROM (
         SELECT d_date
              , ad_department
              , cat
              , platform_name
              , sucai_id
              , sucai_name
              , cost
              , cost_real
              , pay_sum_D4
              , pay_sum_D7
              , pay_sum_D8
              , pay_sum_D10
              , pay_sum
              , valid_click_count         AS click_cnt           --点击量
              , view_count                AS show_cnt            --曝光量
              , conversions_count         AS convert_cnt         --转化数
              , NULL                      AS game_pay_count      --付费次数
              , NULL                      AS customer_effective  --有效获客
              , NULL                      AS total_play          --播放数
              , video_outer_play_count    AS valid_play          --有效播放数
              , video_outer_play3s_count  AS play_duration_3s    --3s播放数
              , video_outer_play100_count AS play_100_feed_break --100%进度播放数
              , user_num                                        -- 例子数
              , wx_num                                          -- 加微数
              , ifcome1                                         -- D1到课数
              , ifok1                                           -- D1完课数
         FROM app.c_app_course_daily_tencentsucai_dashboard a
         WHERE dt = '${datebuf}'
     ) a
         JOIN
     (
         SELECT d_date
              , CONCAT('id_', sucai_id) AS sucai_id
         FROM da.da_course_daily_cost_by_sucaiid
         WHERE dt = '${datebuf}'
           AND platform = '腾讯'
           AND pos IN ('腾讯公众号', '腾讯朋友圈', '腾讯视频号信息流','腾讯视频号信息流(北京)','腾讯朋友圈(北京)')
           AND sucai_type = 'video'
         GROUP BY d_date, CONCAT('id_', sucai_id)
     ) b
     ON a.d_date = b.d_date
         AND a.sucai_id = b.sucai_id
;

DROP TABLE process_type_data;
CREATE TEMPORARY TABLE process_type_data AS
SELECT d_date
     , ad_department
     , cat
     , platform_name
     , sucai_id
     , sucai_name
     , CASE
           WHEN sucai_name RLIKE '邓' THEN '邓壮'
           WHEN sucai_name RLIKE '琦' THEN '陈琪琦'
           WHEN sucai_name RLIKE '婉' THEN '张婉茹'
           WHEN sucai_name RLIKE '洁' THEN '周嘉洁'
           WHEN sucai_name RLIKE 'D' THEN '邓壮'
           WHEN sucai_name RLIKE 'C' THEN '陈琪琦'
           WHEN sucai_name RLIKE 'Z' THEN '张婉茹'
           WHEN sucai_name RLIKE 'J' THEN '周嘉洁'
           WHEN sucai_name RLIKE 'PH' THEN '周嘉洁'
           else '无'
    END AS bian_dao
     , CASE
           WHEN sucai_name RLIKE '雪|rxx' THEN '阮小雪'
           WHEN sucai_name RLIKE '坚|QJ' THEN '瞿坚'
           WHEN sucai_name RLIKE '慧|ch' THEN '陈慧'
           WHEN sucai_name RLIKE '可|hyk' THEN '黄钰可'
           WHEN sucai_name RLIKE '欣|hrx' THEN '侯冉欣'
           WHEN sucai_name RLIKE '祥' THEN '张昆祥'
           WHEN sucai_name RLIKE '铭' THEN '孙思铭'
           else '无'
    END AS houqi
     , CASE
           WHEN sucai_name RLIKE 'ZB1|1组' THEN '直播1组'
           WHEN sucai_name RLIKE 'ZB3|3组' THEN '直播3组'
           WHEN sucai_name RLIKE 'ZB4|4组' THEN '直播4组'
           WHEN sucai_name RLIKE 'ZB6|6组' THEN '直播6组'
           WHEN sucai_name RLIKE 'ZB7|7组' THEN '直播7组'
           WHEN sucai_name RLIKE 'ZB8|8组' THEN '直播8组'
           else '无'
    END AS items
     , CASE
           WHEN sucai_name RLIKE '老师|师父' THEN 'IP老师实拍'
           WHEN sucai_name RLIKE '演员' THEN '演员实拍'
           WHEN sucai_name RLIKE '原创混剪' THEN '原创混剪'
           WHEN sucai_name RLIKE '后期混剪' THEN '后期混剪'
           WHEN sucai_name RLIKE '数字人' THEN '数字人AI混剪'
           ELSE '无'
    END AS content_type
     , cost
     , cost_real
     , pay_sum_D4
     , pay_sum_D7
     , pay_sum_D8
     , pay_sum_D10
     , pay_sum
     , click_cnt           --点击量
     , show_cnt            --曝光量
     , convert_cnt         --转化数
     , game_pay_count      --付费次数
     , customer_effective  --有效获客
     , total_play          --播放数
     , valid_play          --有效播放数
     , play_duration_3s    --3s播放数
     , play_100_feed_break --100%进度播放数
     , user_num            -- 例子数
     , wx_num              -- 加微数
     , ifcome1             -- D1到课数
     , ifok1               -- D1完课数

FROM platform_merge_data
;

DROP TABLE result_base;
CREATE TEMPORARY TABLE result_base AS
SELECT '${datebuf}'                                                  AS d_date
     , '月'                                                          AS date_dim
     , CONCAT(TRUNC(d_date, 'MM'), '至', LAST_DAY(d_date))           AS month_week
     , IF(ad_department = '其他', '无', ad_department)                AS ad_department
     , cat
     , platform_name
     , NVL(sucai_id,'月-汇总')                                        AS sucai_id
     , NVL(sucai_name,'月-汇总')                                      AS sucai_name
     , NVL(bian_dao,'月-汇总')                                        AS bian_dao
     , NVL(houqi,'月-汇总')                                           AS houqi
     , NVL(items,'月-汇总')                                           AS items
     , NVL(content_type,'月-汇总')                                    AS content_type
     , SUM(cost)                                                     AS cost
     , SUM(cost_real)                                                AS cost_real
     , NVL(SUM(pay_sum_D4) / SUM(cost_real), 0)                      AS roi_D4
     , NVL(SUM(pay_sum_D7) / SUM(cost_real), 0)                      AS roi_D7
     , NVL(SUM(pay_sum_D8) / SUM(cost_real), 0)                      AS roi_D8
     , NVL(SUM(pay_sum_D10) / SUM(cost_real), 0)                     AS roi_D10
     , NVL(SUM(pay_sum) / SUM(cost_real), 0)                         AS roi
     , SUM(show_cnt)                                                 AS show_cnt                 --曝光
     , SUM(click_cnt)                                                AS click_cnt                --点击
     , NVL(SUM(cost) / SUM(click_cnt), 0)                            AS avg_click_price          --平均点击单价
     , NVL(SUM(click_cnt) / SUM(show_cnt) * 100, 0)                  AS click_rate               --点击率
     , SUM(convert_cnt)                                              AS convert_cnt              --转化数
     , NVL(SUM(convert_cnt) / SUM(click_cnt) * 100, 0)               AS cov_rate                 --转化率
     , NVL(SUM(cost) / SUM(convert_cnt), 0)                          AS cov_price                --转化成本
     , NVL(SUM(game_pay_count), 0)                                   AS game_pay_count           --付费次数
     , NVL(SUM(cost) / SUM(game_pay_count), 0)                       AS pay_price                --付费成本
     , NVL(SUM(cost) / SUM(customer_effective), 0)                   AS customer_effective_price --有效获客成本
     , NVL(SUM(cost) / SUM(valid_play), 0)                           AS valid_play_price         --有效播放成本
     , IF(platform_name = '抖音', NVL(SUM(valid_play) / SUM(total_play) * 100, 0), NVL(SUM(valid_play) / SUM(show_cnt) * 100, 0))
                                                                     AS valid_rate               --有效播放率
     , IF(platform_name = '抖音', NVL(SUM(play_duration_3s) / SUM(total_play) * 100, 0), NVL(SUM(play_duration_3s) / SUM(show_cnt) * 100, 0))
                                                                     AS play_3s_rate             --3s播放率
     , IF(platform_name = '抖音', NVL(SUM(play_100_feed_break) / SUM(total_play) * 100, 0), NVL(SUM(play_100_feed_break) / SUM(show_cnt) * 100, 0))
                                                                     AS play_rate                --完播率
     , NVL(SUM(wx_num)  / SUM(user_num) * 100, 0)                    AS wx_rate                  --加微率
     , NVL(SUM(ifcome1) / SUM(user_num) * 100, 0)                    AS d1_come_rate             --D1到课率
     , NVL(SUM(ifok1)   / SUM(user_num) * 100, 0)                    AS d1_ok_rate               --D1完课率
FROM process_type_data
where  SUBSTR(d_date, 1, 7) >= '2025-01'
GROUP BY  CONCAT(TRUNC(d_date, 'MM'), '至', LAST_DAY(d_date))
       , IF(ad_department = '其他', '无', ad_department)
       , cat
       , platform_name
       , sucai_id
       , sucai_name
       , bian_dao
       , houqi
       , items
       , content_type
GROUPING SETS (
     ( CONCAT(TRUNC(d_date, 'MM'), '至', LAST_DAY(d_date)), IF(ad_department = '其他', '无', ad_department), cat, platform_name, sucai_id, sucai_name, bian_dao, houqi, items, content_type)
    ,( CONCAT(TRUNC(d_date, 'MM'), '至', LAST_DAY(d_date)), IF(ad_department = '其他', '无', ad_department), cat, platform_name)
    )

UNION ALL
SELECT '${datebuf}'                                                  AS d_date
     ,'周'                                                           AS date_dim
     ,  CONCAT(
                DATE_ADD(d_date, 1 - IF(DAYOFWEEK(d_date) = 1, 7, DAYOFWEEK(d_date) - 1)),
                '至',
                DATE_ADD(d_date, 7 - IF(DAYOFWEEK(d_date) = 1, 7, DAYOFWEEK(d_date) - 1))
        )                                                            AS month_week
     , IF(ad_department = '其他', '无', ad_department)                AS ad_department
     , cat
     , platform_name
     , NVL(sucai_id,'周-汇总')                                        AS sucai_id
     , NVL(sucai_name,'周-汇总')                                      AS sucai_name
     , NVL(bian_dao,'周-汇总')                                        AS bian_dao
     , NVL(houqi,'周-汇总')                                           AS houqi
     , NVL(items,'周-汇总')                                           AS items
     , NVL(content_type,'周-汇总')                                    AS content_type
     , SUM(cost)                                                     AS cost
     , SUM(cost_real)                                                AS cost_real
     , NVL(SUM(pay_sum_D4) / SUM(cost_real), 0)                      AS roi_D4
     , NVL(SUM(pay_sum_D7) / SUM(cost_real), 0)                      AS roi_D7
     , NVL(SUM(pay_sum_D8) / SUM(cost_real), 0)                      AS roi_D8
     , NVL(SUM(pay_sum_D10) / SUM(cost_real), 0)                     AS roi_D10
     , NVL(SUM(pay_sum) / SUM(cost_real), 0)                         AS roi
     , SUM(show_cnt)                                                 AS show_cnt                 --曝光
     , SUM(click_cnt)                                                AS click_cnt                --点击
     , NVL(SUM(cost) / SUM(click_cnt), 0)                            AS avg_click_price          --平均点击单价
     , NVL(SUM(click_cnt) / SUM(show_cnt) * 100, 0)                  AS click_rate               --点击率
     , SUM(convert_cnt)                                              AS convert_cnt              --转化数
     , NVL(SUM(convert_cnt) / SUM(click_cnt) * 100, 0)               AS cov_rate                 --转化率
     , NVL(SUM(cost) / SUM(convert_cnt), 0)                          AS cov_price                --转化成本
     , NVL(SUM(game_pay_count), 0)                                   AS game_pay_count           --付费次数
     , NVL(SUM(cost) / SUM(game_pay_count), 0)                       AS pay_price                --付费成本
     , NVL(SUM(cost) / SUM(customer_effective), 0)                   AS customer_effective_price --有效获客成本
     , NVL(SUM(cost) / SUM(valid_play), 0)                           AS valid_play_price         --有效播放成本
     , IF(platform_name = '抖音', NVL(SUM(valid_play) / SUM(total_play) * 100, 0), NVL(SUM(valid_play) / SUM(show_cnt) * 100, 0))
                                                                     AS valid_rate               --有效播放率
     , IF(platform_name = '抖音', NVL(SUM(play_duration_3s) / SUM(total_play) * 100, 0), NVL(SUM(play_duration_3s) / SUM(show_cnt) * 100, 0))
                                                                     AS play_3s_rate             --3s播放率
     , IF(platform_name = '抖音', NVL(SUM(play_100_feed_break) / SUM(total_play) * 100, 0), NVL(SUM(play_100_feed_break) / SUM(show_cnt) * 100, 0))
                                                                     AS play_rate                --完播率
     , NVL(SUM(wx_num)  / SUM(user_num) * 100, 0)                    AS wx_rate                  --加微率
     , NVL(SUM(ifcome1) / SUM(user_num) * 100, 0)                    AS d1_come_rate             --D1到课率
     , NVL(SUM(ifok1)   / SUM(user_num) * 100, 0)                    AS d1_ok_rate               --D1完课率
FROM process_type_data
WHERE SUBSTR(d_date, 1, 7) >= '2025-01'
GROUP BY
          CONCAT(
                DATE_ADD(d_date, 1 - IF(DAYOFWEEK(d_date) = 1, 7, DAYOFWEEK(d_date) - 1)),
                '至',
                DATE_ADD(d_date, 7 - IF(DAYOFWEEK(d_date) = 1, 7, DAYOFWEEK(d_date) - 1))
        )
       , IF(ad_department = '其他', '无', ad_department)
       , cat
       , platform_name
       , sucai_id
       , sucai_name
       , bian_dao
       , houqi
       , items
       , content_type
    GROUPING SETS (
       (  CONCAT(
                DATE_ADD(d_date, 1 - IF(DAYOFWEEK(d_date) = 1, 7, DAYOFWEEK(d_date) - 1)),
                '至',
                DATE_ADD(d_date, 7 - IF(DAYOFWEEK(d_date) = 1, 7, DAYOFWEEK(d_date) - 1))
         )
        , IF(ad_department = '其他', '无', ad_department), cat, platform_name, sucai_id, sucai_name, bian_dao, houqi
        , items, content_type)
       ,  ( CONCAT(
        DATE_ADD(d_date, 1 - IF(DAYOFWEEK(d_date) = 1, 7, DAYOFWEEK(d_date) - 1)),
                '至',
                DATE_ADD(d_date, 7 - IF(DAYOFWEEK(d_date) = 1, 7, DAYOFWEEK(d_date) - 1))
            )
        , IF(ad_department = '其他', '无', ad_department), cat, platform_name)
    )
;

INSERT OVERWRITE TABLE app.c_app_lexue_sucai_month_report PARTITION (dt = '${datebuf}')
SELECT  d_date
       ,date_dim
       ,month_week
       ,a.ad_department
       ,a.cat
       ,a.platform_name
       ,sucai_id
       ,sucai_name
       ,MAX(sl.sucai_url) AS sucai_url
       ,bian_dao
       ,houqi
       ,items
       ,content_type
       ,cost
       ,cost_real
       ,roi_D4
       ,roi_D7
       ,roi_D8
       ,roi_D10
       ,roi
       ,show_cnt
       ,click_cnt
       ,avg_click_price
       ,click_rate
       ,convert_cnt
       ,cov_rate
       ,cov_price
       ,game_pay_count
       ,pay_price
       ,customer_effective_price
       ,valid_play_price
       ,valid_rate
       ,play_3s_rate
       ,play_rate
       ,wx_rate
       ,d1_come_rate
       ,d1_ok_rate
       ,CONCAT_WS(',', COLLECT_SET(pm.emails)) AS permission
FROM result_base a
         LEFT JOIN
     (SELECT is_abroad
           , cat
           , platform_name
           , pos
           , ad_department
           , sale_department
           , sop_type
           , emails
      FROM dws.dws_report_permission_day
      WHERE dt = '${datebuf}'
        AND report_id = '1447') pm
     ON   (pm.cat = '全部' OR a.cat = pm.cat)
         AND (pm.platform_name = '全部' OR a.platform_name = pm.platform_name)
         AND (pm.ad_department = '全部' OR a.ad_department = pm.ad_department)
    LEFT JOIN sucai_link sl
     ON a.sucai_id = sl.material_id
GROUP BY  a.d_date
       , a. date_dim
       , a.month_week
       , a.ad_department
       , a.cat
       , a.platform_name
       , a.sucai_id
       , a.sucai_name
       , a.bian_dao
       , a.houqi
       , a.items
       , a.content_type
       , a.cost
       , a.cost_real
       , a.roi_D4
       , a.roi_D7
       , a.roi_D8
       , a.roi_D10
       , a.roi
       , a.show_cnt
       , a.click_cnt
       , a.avg_click_price
       , a.click_rate
       , a.convert_cnt
       , a.cov_rate
       , a.cov_price
       , a.game_pay_count
       , a.pay_price
       , a.customer_effective_price
       , a.valid_play_price
       , a.valid_rate
       , a.play_3s_rate
       , a.play_rate
       , a.wx_rate
       , a.d1_come_rate
       , a.d1_ok_rate

