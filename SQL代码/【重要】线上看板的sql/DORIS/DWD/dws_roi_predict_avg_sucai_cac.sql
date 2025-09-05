CREATE TABLE IF NOT EXISTS dws.dws_roi_predict_avg_sucai_cac_dt
(
    d_date STRING COMMENT '日期',
    cost_id STRING COMMENT '账户ID',
    ad_id STRING COMMENT '计划ID',
    sucai_id STRING COMMENT '素材ID',
    cost_real      DECIMAL(10, 2) COMMENT '实际消耗(元)',
    user_num       INT COMMENT '例子数(个)',
    cac            DECIMAL(10, 2) COMMENT 'cac',
    goods_name STRING COMMENT '期次名称',
    cat STRING COMMENT '品类',
    today_user_num INT COMMENT '今日素材例子数'
)
    COMMENT '' PARTITIONED BY (dt STRING COMMENT '日期分区')
    STORED AS ORC;


-- 处理非视频号的计划cac数据
DROP TABLE IF EXISTS flag_data;
CREATE TEMPORARY TABLE flag_data AS
SELECT '${datebuf}'   AS                      d_date
     , cost_id
     , ad_id
     , sucai_id
     , SUM(cost_real) AS                      cost_real
     , SUM(user_num)  AS                      user_num
     , NVL(SUM(cost_real) / SUM(user_num), 0) cac
FROM (SELECT *
           , IF(cost_real > 0 AND user_num = 0, 1, 0) AS if_waste  -- 是否空耗
           , IF(cost_real = 0 AND user_num = 0, 1, 0) AS if_paichu -- 是否需要排除
           , IF(cost_real = 0 AND user_num > 0, 1, 0) AS if_ziran  -- 是否自然流
      FROM (SELECT d_date
                 , cost_id
                 , ad_id
                 , sucai_id
                 , SUM(cost_real) AS cost_real
                 , SUM(user_num)  AS user_num
            FROM dws.dws_sucai_waste_cost_dt
            WHERE dt = DATE_SUB('${datebuf}', 1)
              AND cost_id NOT RLIKE '太极APP|视频号直播|千川直播'
            GROUP BY d_date, cost_id, ad_id, sucai_id) a
      WHERE cost_id <> 'id_SUCCESS') aa
WHERE if_waste = 0
  AND if_paichu = 0
  AND if_ziran = 0
  AND TO_DATE(d_date) > DATE_SUB(CURRENT_DATE(), 6) -- 近5天数据取平均值
GROUP BY cost_id, ad_id, sucai_id
;


-- 单独处理视频号
DROP TABLE IF EXISTS video_data;
CREATE TEMPORARY TABLE video_data AS
SELECT goods_name
     , CONCAT_WS(
        '-',
        CONCAT('20', SUBSTR(goods_name, 2, 2)),
        SUBSTR(goods_name, 4, 2),
        SUBSTR(goods_name, 6, 2))                                                       AS d_date
     , SUBSTR(goods_name, 2, 6)                                                         AS goods_period
     , cost_id
     , SUM(cost_real)                                                                   AS cost_real
     , SUM(user_num)                                                                    AS user_num
     , ROW_NUMBER() OVER (PARTITION BY cost_id ORDER BY SUBSTR(goods_name, 2, 6) DESC ) AS rn
FROM app.c_app_course_period_ad_dashboard
WHERE dt = DATE_SUB('${datebuf}', 1)
  AND grouptype = '10_海内外x期次x品类x投放部门x渠道x版位x价格x新链路x手机号x账户'
  AND ad_department = '直播二部'
  AND SUBSTR(goods_name, 2, 6) <= DATE_FORMAT(DATE_SUB(CURRENT_TIMESTAMP(), 0), 'yyMMdd')
  AND cost_id <> 'id_99999'
  AND cost_id RLIKE '视频号直播'
  AND cost_id NOT RLIKE '测试'
  AND cost_real > 0
GROUP BY goods_name, cost_id
;


DROP TABLE IF EXISTS result_cac_data;
CREATE TEMPORARY TABLE result_cac_data AS
SELECT d_date
     , cost_id
     , ad_id
     , sucai_id
     , cost_real
     , user_num
     , cac
FROM flag_data
UNION ALL

SELECT '${datebuf}'   AS                      d_date
     , cost_id
     , cost_id        AS                      ad_id
     , cost_id        AS                      sucai_id
     , SUM(cost_real) AS                      cost_real
     , SUM(user_num)  AS                      user_num
     , NVL(SUM(cost_real) / SUM(user_num), 0) cac
FROM video_data
WHERE rn <= 2 -- 只取近2期
GROUP BY cost_id, cost_id
;

MSCK
REPAIR TABLE dw.dws_xt_user;
DROP TABLE today_user_num;
CREATE TEMPORARY TABLE today_user_num AS
SELECT goods_name
     , cat
     , CONCAT('id_', ad_id)    AS ad_id
     , CONCAT('id_', sucai_id) AS sucai_id
     , COUNT(1)                AS cnt
FROM dw.dws_xt_user
WHERE dt = '${datebuf}'
  AND trade_state IN ('PREPARE', 'SUCCESS')
  AND member_status = 1
  AND sales_id > 0
  AND process_type = 'AI'
  AND ad_id IS NOT NULL
GROUP BY goods_name
       , cat
       , ad_id
       , sucai_id;

INSERT OVERWRITE TABLE dws.dws_roi_predict_avg_sucai_cac_dt PARTITION (dt = '${datebuf}')
SELECT d_date
     , cost_id
     , result_cac_data.ad_id
     , result_cac_data.sucai_id
     , cost_real
     , user_num
     , cac
     , today_user_num.goods_name
     , today_user_num.cat
     , NVL(today_user_num.cnt, 0) AS today_user_num
FROM result_cac_data
         LEFT JOIN
     today_user_num
     ON result_cac_data.ad_id = today_user_num.ad_id
         AND result_cac_data.sucai_id = today_user_num.sucai_id
WHERE cac > 0;

