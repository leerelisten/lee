-- 1425:销售期次结果看板
-- 汪娇需求：销售期次结果看板开发
--

SET mapred.job.name="c_app_course_period_sales_result_dashboard#${datebuf}";
USE app;


SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;

CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_period_sales_result_dashboard
(
    d_date                  STRING COMMENT '日期',
    goods_name              STRING COMMENT '期次',
    department              STRING COMMENT '部门',
    total_roi               float COMMENT 'ROI',
    total_user_num          int COMMENT '例子数(个)',
    total_cost_real         float COMMENT '实际消耗(元)',
    sales_name              STRING COMMENT '销售',
    user_num                int COMMENT '例子数(个)',
    roi_D4                  float COMMENT 'D4ROI',
    roi                     float COMMENT 'ROI',
    conv_rate_d4            float COMMENT 'D4转化率(%)',
    R_Squared_d4            float COMMENT 'D4R值',
    conv_rate               float COMMENT '转化率(%)',
    R_Squared               float COMMENT 'R值',
    cost_real               float COMMENT '实际消耗(元)',
    pay_sum_d4              float COMMENT 'D4正价课GMV(元)',
    pay_sum                 float COMMENT '正价课GMV(元)',
    pay_num_d4              float COMMENT 'D4正价课订单数(单)',
    pay_num_d4_24h          float COMMENT 'D4正价课订单数(单)(24H)',
    pay_num_d5              float COMMENT 'D5正价课订单数(单)',
    pay_num_d6              float COMMENT 'D6正价课订单数(单)',
    pay_num                 float COMMENT '正价课订单数(单)',
    last_period_goods_name  string COMMENT '上期次',
    last_period_conv_rate   float COMMENT '上期次转化率(%)',
    last_period_R_Squared   float COMMENT '上期次R值',
    last_2period_goods_name string COMMENT '上两期期次',
    last_2period_conv_rate  float COMMENT '上两期次转化率(%)',
    last_2period_R_Squared  float COMMENT '上两期次R值',
    last_3period_goods_name string COMMENT '上三期期次',
    last_3period_conv_rate  float COMMENT '上三期次转化率(%)',
    last_3period_R_Squared  float COMMENT '上三期次R值',
    last_4period_goods_name string COMMENT '上四期期次',
    last_4period_conv_rate  float COMMENT '上四期次转化率(%)',
    last_4period_R_Squared  float COMMENT '上四期次R值'
)
    COMMENT '培训主题数仓-销售期次结果报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_period_sales_result_dashboard';


-- 取最新周期完结的期次
CREATE TEMPORARY TABLE recent_period AS
SELECT goods_name, rn
FROM (SELECT *, RANK() OVER (ORDER BY SUBSTR(goods_name, 2, 6) DESC) AS rn
      FROM app.c_app_course_period_sales_dashboard
      WHERE dt = '${datebuf}'
--         AND goods_name LIKE '%太极%'
        AND cat = '太极'
        AND grouptype = '1_海内外x品类x期次'
        and goods_name RLIKE '•5天训练营$'
        AND SUBSTR(goods_name, 2, 6) <= DATE_FORMAT(DATE_ADD('${datebuf}', -6), 'YYMMdd')
        AND user_num >= 30
        AND cost_real > 0) a
WHERE rn IN (1, 2)
;

-- 销售部门维度汇总   根据期次关联出部门指标
DROP TABLE department_result;
CREATE TEMPORARY TABLE department_result AS
SELECT b.goods_name
     , a.department
     , a.roi       AS total_roi
     , a.cost_real AS total_cost_real
     , a.user_num  AS total_user_num
     , a.pay_num   AS total_pay_num
     , a.pay_sum   AS total_pay_sum
FROM (SELECT *
      FROM app.c_app_course_period_sales_dashboard
      WHERE dt = '${datebuf}'
        AND cat = '太极'
        AND grouptype = '2_海内外x品类x期次x部门'
        AND department IN ('销售一部', '销售二部', '销售三部')) a
         INNER JOIN
         (SELECT goods_name FROM recent_period WHERE rn = 1) b
         ON a.goods_name = b.goods_name
UNION ALL
SELECT b.goods_name
     , a.department
     , a.roi       AS total_roi
     , a.cost_real AS total_cost_real
     , a.user_num  AS total_user_num
     , a.pay_num   AS total_pay_num
     , a.pay_sum   AS total_pay_sum
FROM (SELECT *
      FROM app.c_app_course_period_sales_dashboard
      WHERE dt = '${datebuf}'
        AND cat = '太极'
        AND grouptype = '2_海内外x品类x期次x部门'
        AND department = '销售X部') a
         INNER JOIN
         (SELECT goods_name FROM recent_period WHERE rn = 2) b
         ON a.goods_name = b.goods_name;


-- 销售本周期结果
CREATE TEMPORARY TABLE this_period_result AS
SELECT b.goods_name
     , department
     , sales_name
     , user_num
     , cost_real
     , pay_num
     , pay_sum
     , pay_num_D4
     , pay_sum_D4
     , pay_num_D4_24h
     , pay_sum_D4_24h
     , pay_num_D5
     , pay_sum_D5
     , pay_num_D6
     , pay_sum_D6
     , roi
     , roi_D4
     , roi_D5
     , roi_D6
     , conv_rate
     , conv_rate * 19.80                       R_Squared
     , NVL(pay_num_D4 / user_num, 0) * 100  AS conv_rate_d4
     , NVL(pay_num_D4 / user_num, 0) * 1980 AS R_Squared_d4
     , NVL(pay_num_D5 / user_num, 0) * 100  AS conv_rate_d5
     , NVL(pay_num_D6 / user_num, 0) * 100  AS conv_rate_d6
FROM (SELECT *
      FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY goods_name,sales_name ORDER BY user_group DESC ) AS rn
            FROM app.c_app_course_period_sales_dashboard
            WHERE dt = '${datebuf}'
              AND grouptype = '4_海内外x品类x期次x部门x组x销售'
--               AND goods_name LIKE '%太极%'
              AND cat = '太极'
              AND department IN ('销售一部', '销售二部', '销售三部')
              AND user_num >= 30
              AND cost_real > 0) aa
      WHERE rn = 1) a
         INNER JOIN
         (SELECT * FROM recent_period WHERE rn = 1) b
         ON a.goods_name = b.goods_name
UNION ALL
SELECT b.goods_name
     , department
     , sales_name
     , user_num
     , cost_real
     , pay_num
     , pay_sum
     , pay_num_D4
     , pay_sum_D4
     , pay_num_D4_24h
     , pay_sum_D4_24h
     , pay_num_D5
     , pay_sum_D5
     , pay_num_D6
     , pay_sum_D6
     , roi
     , roi_D4
     , roi_D5
     , roi_D6
     , conv_rate
     , conv_rate * 19.80                       R_Squared
     , NVL(pay_num_D4 / user_num, 0) * 100  AS conv_rate_d4
     , NVL(pay_num_D4 / user_num, 0) * 1980 AS R_Squared_d4
     , NVL(pay_num_D5 / user_num, 0) * 100  AS conv_rate_d5
     , NVL(pay_num_D6 / user_num, 0) * 100  AS conv_rate_d6
FROM (SELECT *
      FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY goods_name,sales_name ORDER BY user_group DESC ) AS rn
            FROM app.c_app_course_period_sales_dashboard
            WHERE dt = '${datebuf}'
              AND grouptype = '4_海内外x品类x期次x部门x组x销售'
--               AND goods_name LIKE '%太极%'
              AND cat = '太极'
              AND department = '销售X部'
              AND user_num >= 30
              AND cost_real > 0) aa
      WHERE rn = 1) a
         INNER JOIN
         (SELECT * FROM recent_period WHERE rn = 2) b
         ON a.goods_name = b.goods_name;



CREATE TEMPORARY TABLE sale_result AS
SELECT b.*
     , b.conv_rate * 19.80                                                      AS R_Squared
     , ROW_NUMBER() OVER (PARTITION BY b.sales_name ORDER BY b.goods_name DESC) AS rank
FROM this_period_result a
         LEFT JOIN
     (SELECT *
      FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY goods_name,sales_name ORDER BY user_group DESC ) AS rn
            FROM app.c_app_course_period_sales_dashboard
            WHERE dt = '${datebuf}'
--               AND goods_name LIKE '%太极%'
              AND cat = '太极'
              AND grouptype = '4_海内外x品类x期次x部门x组x销售'
              AND SUBSTR(goods_name, 2, 6) <= DATE_FORMAT(DATE_ADD('${datebuf}', -6), 'YYMMdd')
              AND user_num >= 30
              AND cost_real > 0) aa
      WHERE rn = 1) b
     ON a.sales_name = b.sales_name
         AND SUBSTR(a.goods_name, 2, 6) >= SUBSTR(b.goods_name, 2, 6);


-- 销售上周期结果
CREATE TEMPORARY TABLE last_period_result AS
SELECT goods_name AS last_period_goods_name
     , sales_name
     , roi        AS last_period_roi
     , conv_rate  AS last_period_conv_rate
     , R_Squared  AS last_period_R_Squared
FROM sale_result
WHERE rank = 2;

-- 销售上2周期结果
CREATE TEMPORARY TABLE last_2period_result AS
SELECT goods_name AS last_2period_goods_name
     , sales_name
     , roi        AS last_2period_roi
     , conv_rate  AS last_2period_conv_rate
     , R_Squared  AS last_2period_R_Squared
FROM sale_result
WHERE rank = 3;


-- 销售上3周期结果
CREATE TEMPORARY TABLE last_3period_result AS
SELECT goods_name AS last_3period_goods_name
     , sales_name
     , roi        AS last_3period_roi
     , conv_rate  AS last_3period_conv_rate
     , R_Squared  AS last_3period_R_Squared
FROM sale_result
WHERE rank = 4;


-- 销售上4周期结果
CREATE TEMPORARY TABLE last_4period_result AS
SELECT goods_name AS last_4period_goods_name
     , sales_name
     , roi        AS last_4period_roi
     , conv_rate  AS last_4period_conv_rate
     , R_Squared  AS last_4period_R_Squared
FROM sale_result
WHERE rank = 5;


-- 销售上5周期结果
CREATE TEMPORARY TABLE last_5period_result AS
SELECT goods_name AS last_5period_goods_name
     , sales_name
     , roi        AS last_5period_roi
     , conv_rate  AS last_5period_conv_rate
     , R_Squared  AS last_5period_R_Squared
FROM sale_result
WHERE rank = 6;


INSERT OVERWRITE TABLE app.c_app_course_period_sales_result_dashboard PARTITION (dt = '${datebuf}')
SELECT '${datebuf}' AS d_date
     , deprt.goods_name
     , deprt.department
     , deprt.total_roi
     , deprt.total_user_num
     , deprt.total_cost_real

     , this.sales_name
     , this.user_num
     , this.roi_D4
     , this.roi
     , this.conv_rate_d4
     , this.R_Squared_d4
     , this.conv_rate
     , this.R_Squared
     , this.cost_real
     , this.pay_sum_D4
     , this.pay_sum
     , this.pay_num_D4
     , this.pay_num_D4_24h
     , this.pay_num_D5
     , this.pay_num_D6
     , this.pay_num

     , last.last_period_goods_name
     , last.last_period_conv_rate
     , last.last_period_R_Squared

     , last2.last_2period_goods_name
     , last2.last_2period_conv_rate
     , last2.last_2period_R_Squared

     , last3.last_3period_goods_name
     , last3.last_3period_conv_rate
     , last3.last_3period_R_Squared

     , last4.last_4period_goods_name
     , last4.last_4period_conv_rate
     , last4.last_4period_R_Squared
FROM department_result deprt
         LEFT JOIN this_period_result this ON deprt.department = this.department AND deprt.goods_name = this.goods_name
         LEFT JOIN last_period_result last ON this.sales_name = last.sales_name
         LEFT JOIN last_2period_result last2
                   ON last.sales_name = last2.sales_name
         LEFT JOIN last_3period_result last3
                   ON last.sales_name = last3.sales_name
         LEFT JOIN last_4period_result last4
                   ON last.sales_name = last4.sales_name
         LEFT JOIN last_5period_result last5
                   ON last.sales_name = last5.sales_name
WHERE deprt.department != '其他'
-- 24.09.26 和汪娇沟通这两个人是AI测试，先剔除掉，后面在手动更改
-- 24.11.22删除筛选
--   AND this.sales_name NOT IN ('曹筱晨', '何永超');