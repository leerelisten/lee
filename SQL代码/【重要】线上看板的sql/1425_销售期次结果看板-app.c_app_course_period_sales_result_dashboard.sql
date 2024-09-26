SET mapred.job.name="c_app_course_period_sales_result_dashboard#2024-09-25";
USE app;


SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;

CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_period_sales_result_dashboard
(
    goods_name              STRING COMMENT '期次',
    department              STRING COMMENT '部门',
    total_roi               float COMMENT 'ROI',
    total_user_num          int COMMENT '例子数(个)',
    total_cost_real         float COMMENT '实际消耗(元)',
    total_pay_num           float COMMENT '正价课订单数',
    total_pay_sum           float COMMENT '正价课GMV',
    sales_name              STRING COMMENT '销售',
    user_num                int COMMENT '例子数(个)',
    roi_D4                  float COMMENT 'D4ROI',
    roi_D5                  float COMMENT 'D5ROI',
    roi_D6                  float COMMENT 'D6ROI',
    roi                     float COMMENT 'ROI',
    conv_rate_d4            float COMMENT 'D4转化率(%)',
    conv_rate_d5            float COMMENT 'D5转化率(%)',
    conv_rate_d6            float COMMENT 'D6转化率(%)',
    conv_rate               float COMMENT '转化率(%)',
    cost_real               float COMMENT '实际消耗(元)',
    pay_num_d4              float COMMENT 'D4正价课订单数',
    pay_sum_d4              float COMMENT 'D4正价课GMV',
    pay_num_d4_24h          float COMMENT 'D4正价课订单数(24H)',
    pay_sum_d4_24h          float COMMENT 'D4正价课GMV(24H)',
    pay_num_d5              float COMMENT 'D5正价课订单数',
    pay_sum_d5              float COMMENT 'D5正价课GMV',
    pay_num_d6              float COMMENT 'D6正价课订单数',
    pay_sum_d6              float COMMENT 'D6正价课GMV',
    pay_num                 float COMMENT '正价课订单数',
    pay_sum                 float COMMENT '正价课GMV',

    last_period_goods_name  string COMMENT '上期次',
    last_period_roi         float COMMENT '上期次ROI',
    last_period_conv_rate   float COMMENT '上期转化率(%)',

    last_2period_goods_name string COMMENT '上两期期次',
    last_2period_roi        float COMMENT '上两期次ROI',
    last_2period_conv_rate  float COMMENT '上两期转化率(%)',

    last_3period_goods_name string COMMENT '上三期期次',
    last_3period_roi        float COMMENT '上三期次ROI',
    last_3period_conv_rate  float COMMENT '上三期转化率(%)',

    last_4period_goods_name string COMMENT '上四期期次',
    last_4period_roi        FLOAT COMMENT '上四期次ROI',
    last_4period_conv_rate  float COMMENT '上四期转化率(%)'
)
    COMMENT '培训主题数仓-销售期次结果报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_period_sales_result_dashboard';


-- 销售部门维度汇总
CREATE TEMPORARY TABLE department_result AS
SELECT goods_name
     , department
     , roi       AS total_roi
     , cost_real AS total_cost_real
     , pay_num   AS total_pay_num
     , pay_sum   AS total_pay_sum
FROM app.c_app_course_period_sales_dashboard
WHERE dt = '2024-09-25'
  AND grouptype = '2_期次x部门'
  AND goods_name LIKE CONCAT('【', DATE_FORMAT(DATE_ADD(CURRENT_DATE(), -7), 'YYMMdd'), '期】%');


-- 销售本周期结果
CREATE TEMPORARY TABLE this_period_result AS
SELECT goods_name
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
     , NVL(pay_num_D4 / user_num, 0) AS conv_rate_d4
     , NVL(pay_num_D5 / user_num, 0) AS conv_rate_d5
     , NVL(pay_num_D6 / user_num, 0) AS conv_rate_d6
FROM app.c_app_course_period_sales_dashboard
WHERE dt = '2024-09-25'
  AND grouptype = '4_期次x部门x组x销售'
  AND goods_name LIKE CONCAT('【', DATE_FORMAT(DATE_ADD(CURRENT_DATE(), -8), 'YYMMdd'), '期】%');


-- CREATE TEMPORARY TABLE sale_result AS
-- SELECT b.*, ROW_NUMBER() OVER (PARTITION BY b.sales_name ORDER BY b.goods_name DESC) AS rank
-- FROM this_period_result a
--          LEFT JOIN
--      (SELECT *
--       FROM app.c_app_course_period_sales_dashboard
--       WHERE dt = '2024-09-25'
--         AND grouptype = '4_期次x部门x组x销售'
--         AND SUBSTR(goods_name, 2, 6) <= DATE_FORMAT(DATE_ADD(CURRENT_DATE(), -8), 'YYMMdd')
--         AND user_num > 0
--         AND cost_real > 0) b
--      ON a.sales_name = b.sales_name;


-- 销售上周期结果
CREATE TEMPORARY TABLE last_period_result AS
SELECT goods_name AS last_period_goods_name
     , sales_name
     , roi        AS last_period_roi
     , conv_rate  AS last_period_conv_rate
FROM app.c_app_course_period_sales_dashboard
WHERE dt = '2024-09-25'
  AND grouptype = '4_期次x部门x组x销售'
  AND user_num > 0
  AND cost_real > 0
  AND goods_name LIKE CONCAT('【', DATE_FORMAT(DATE_ADD(CURRENT_DATE(), -18), 'YYMMdd'), '期】%');

-- 销售上2周期结果
CREATE TEMPORARY TABLE last_2period_result AS
SELECT goods_name AS last_2period_goods_name
     , sales_name
     , roi        AS last_2period_roi
     , conv_rate  AS last_2period_conv_rate
FROM app.c_app_course_period_sales_dashboard
WHERE dt = '2024-09-25'
  AND grouptype = '4_期次x部门x组x销售'
  AND user_num > 0
  AND cost_real > 0
  AND goods_name LIKE CONCAT('【', DATE_FORMAT(DATE_ADD(CURRENT_DATE(), -28), 'YYMMdd'), '期】%');


-- 销售上3周期结果
CREATE TEMPORARY TABLE last_3period_result AS
SELECT goods_name AS last_3period_goods_name
     , sales_name
     , roi        AS last_3period_roi
     , conv_rate  AS last_3period_conv_rate
FROM app.c_app_course_period_sales_dashboard
WHERE dt = '2024-09-25'
  AND grouptype = '4_期次x部门x组x销售'
  AND user_num > 0
  AND cost_real > 0
  AND goods_name LIKE CONCAT('【', DATE_FORMAT(DATE_ADD(CURRENT_DATE(), -38), 'YYMMdd'), '期】%');


-- 销售上4周期结果
CREATE TEMPORARY TABLE last_4period_result AS
SELECT goods_name AS last_4period_goods_name
     , sales_name
     , roi        AS last_4period_roi
     , conv_rate  AS last_4period_conv_rate
FROM app.c_app_course_period_sales_dashboard
WHERE dt = '2024-09-25'
  AND grouptype = '4_期次x部门x组x销售'
  AND user_num > 0
  AND cost_real > 0
  AND goods_name LIKE CONCAT('【', DATE_FORMAT(DATE_ADD(CURRENT_DATE(), -48), 'YYMMdd'), '期】%');


INSERT OVERWRITE TABLE app.c_app_course_period_sales_result_dashboard PARTITION (dt = '2024-09-25')
SELECT deprt.goods_name
     , deprt.department
     , deprt.total_roi
     , deprt.total_cost_real
     , deprt.total_pay_sum

     , this.sales_name
     , this.user_num
     , this.roi_D4
     , this.roi_d5
     , this.roi_D6
     , this.roi
     , this.conv_rate_d4
     , this.conv_rate_d5
     , this.conv_rate_d6
     , this.conv_rate
     , this.cost_real
     , this.pay_sum_D4
     , this.pay_sum_D4_24h
     , this.pay_num_D5
     , this.pay_num_D6
     , this.pay_sum
     , this.pay_num_D4
     , this.pay_num_D4_24h
     , this.pay_num_D5
     , this.pay_num_D6
     , this.pay_num

     , last.last_period_goods_name
     , last.last_period_roi
     , last.last_period_conv_rate

     , last2.last_2period_goods_name
     , last2.last_2period_roi
     , last2.last_2period_conv_rate

     , last3.last_3period_goods_name
     , last3.last_3period_roi
     , last3.last_3period_conv_rate

     , last4.last_4period_goods_name
     , last4.last_4period_roi
     , last4.last_4period_conv_rate
FROM department_result deprt
         LEFT JOIN this_period_result this ON deprt.department = this.department AND deprt.goods_name = this.goods_name
         LEFT JOIN last_period_result last ON this.sales_name = last.sales_name
         LEFT JOIN last_2period_result last2
                   ON last.sales_name = last2.sales_name
         LEFT JOIN last_3period_result last3
                   ON last.sales_name = last3.sales_name
         LEFT JOIN last_4period_result last4
                   ON last.sales_name = last4.sales_name;

