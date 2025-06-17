CREATE TABLE IF NOT EXISTS dwd.dwd_sales_goal_period_detail
(
    goods_period STRING COMMENT '商品周期/商品名称',
    flag         STRING COMMENT '标识类型(如AI)',
    department   STRING COMMENT '部门名称',
    sales_name   STRING COMMENT '销售名称',
    r_value      DOUBLE COMMENT 'R值',
    user_num     INT COMMENT '用户数量',
    cost_real    float COMMENT '实际成本',
    cac          float COMMENT '客户获取成本',
    start_date   string COMMENT '期次开始时间',
    d4_time      STRING COMMENT 'D4截止时间',
    end_date     string COMMENT 'D8结束时间'
)
    COMMENT '部门用户信息分析表'
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE;

--销售目标底表
DROP TABLE IF EXISTS department_user_info;
CREATE TEMPORARY TABLE department_user_info AS
SELECT SUBSTR(TRIM(goods_name), 2, 6)               AS goods_period
     , SPLIT(department, '-')[0]              AS flag
     , SPLIT(department, '-')[1]              AS department
     , sales_name
     , SUM(user_num)                          AS user_num
     , SUM(cost_real)                         AS cost_real
     , NVL(SUM(cost_real) / SUM(user_num), 0) AS cac
FROM app.c_app_course_period_sale_deliver_dashboard
WHERE dt = '${datebuf}'
  AND grouptype = '9_海内外x期次x品类x投放部门x渠道x版位X部门X组X销售'
  AND cat = '太极'
  AND sales_name <> 'ALL-汇总'
  and goods_name rlike '武当秘传太极养生功•5天训练营'
  AND SUBSTR(TRIM(goods_name), 2, 6) >= '250101'
GROUP BY SUBSTR(TRIM(goods_name), 2, 6)
       , SPLIT(department, '-')[0]
       , SPLIT(department, '-')[1]
       , sales_name
;

--关联目标R值表 这里没有人工的R值 暂且填充0
DROP TABLE IF EXISTS r_value_data;
CREATE TEMPORARY TABLE r_value_data AS
SELECT goods_period
     , flag
     , department
     , sales_name
     , IF(b.type IS NOT NULL AND b.goods_name IS NOT NULL, b.r_value, 0)                                  AS r_value
     , user_num
     , cost_real
     , cac
     , DATE_FORMAT(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', a.goods_period), 'yyyyMMdd')), 'yyyy-MM-dd') AS start_date
     , DATE_ADD(DATE_FORMAT(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', a.goods_period), 'yyyyMMdd')), 'yyyy-MM-dd'),
                8)                                                                                        AS end_date
FROM department_user_info a
         LEFT JOIN
     (
         SELECT 'AI'           AS type
              , goods_name
              , `ai_r-squared` AS r_value
         FROM ods.ods_xiaoe_sale_goal_dashboard) b
     ON a.goods_period = b.goods_name
         AND a.flag = b.type
         AND a.department <> '其他'
;

INSERT OVERWRITE TABLE dwd.dwd_sales_goal_period_detail

SELECT CONCAT(goods_period, '期')                        AS goods_period
     , flag
     , department
     , sales_name
     , r_value
     , user_num
     , cost_real
     , cac
     , start_date
     , CONCAT(DATE_ADD(start_date, 3), ' ', '21:30:00') AS d4_time
     , concat(end_date,' ','00:00:00') as end_time
FROM r_value_data

