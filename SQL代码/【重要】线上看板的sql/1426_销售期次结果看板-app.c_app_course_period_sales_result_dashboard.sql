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

drop TABLE app.c_app_course_period_sales_result_dashboard;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_period_sales_result_dashboard
(
    d_date                 string COMMENT '日期',
    goods_name             string COMMENT '期次',
    department             string COMMENT '部门',
    user_group             string COMMENT '小组',
    sales_name             string COMMENT '销售',
    sales_level            string COMMENT '销售层级',
    R_value_reach_rate     float COMMENT '两期次目标达成率均值',
    2period_r_squared      double COMMENT '两期平均达成R值',
    2period_goal_r_squared double COMMENT '两期平均目标R值',
    goal_r_squared         double COMMENT '本期次目标R值',
    user_num               int COMMENT '本期次例子数（个）',
    pay_user_num_d4        int COMMENT '本期次D4购买例子数（个）',
    pay_num_d4             float COMMENT '本期次D4正价课订单数（单）',
    pay_sum_d4             float COMMENT '本期次D4正价课GMV（元）',
    r_squared_d4           double COMMENT '本期次D4R值',
    pay_user_num_d8        int COMMENT '本期次D8购买例子数（个）',
    pay_num_d8             float COMMENT '本期次D8正价课订单数（单）',
    pay_sum_d8             float COMMENT '本期次D8正价课GMV（元）',
    pay_user_num           int COMMENT '本期次购买例子数（个）',
    pay_num                float COMMENT '本期次正价课订单数（单）',
    pay_sum                float COMMENT '本期次正价课GMV（元）',


    L1_goods_name          string COMMENT 'last期次',
    L1_goal_r_squared      double COMMENT 'last期次目标R值',
    L1_user_num            int COMMENT 'last期次例子数（个）',
    L1_pay_user_num_d4     int COMMENT 'last期次D4购买例子数（个）',
    L1_pay_num_d4          float COMMENT 'last期次D4正价课订单数（单）',
    L1_pay_sum_d4          float COMMENT 'last期次D4正价课GMV（元）',
    L1_pay_user_num_d8     int COMMENT 'last期次D8购买例子数（个）',
    L1_pay_num_d8          float COMMENT 'last期次D8正价课订单数（单）',
    L1_pay_sum_d8          float COMMENT 'last期次D8正价课GMV（元）',
    L1_pay_user_num        int COMMENT 'last期次购买例子数（个）',
    L1_pay_sum             float COMMENT 'last期次正价课订单数（单）',
    L1_pay_num             float COMMENT 'last期次正价课GMV（元）',
    L1_conv_rate           float COMMENT 'last期次转化率',
    L1_r_squared           float COMMENT 'last期次R值',


    L2_goods_name          string COMMENT 'last2期次',
    L2_goal_r_squared      double COMMENT 'last2期次目标R值',
    L2_user_num            int COMMENT 'last2期次例子数（个）',
    L2_pay_user_num_d4     int COMMENT 'last2期次D4购买例子数（个）',
    L2_pay_num_d4          float COMMENT 'last2期次D4正价课订单数（单）',
    L2_pay_sum_d4          float COMMENT 'last2期次D4正价课GMV（元）',
    L2_pay_user_num_d8     int COMMENT 'last2期次D8购买例子数（个）',
    L2_pay_num_d8          float COMMENT 'last2期次D8正价课订单数（单）',
    L2_pay_sum_d8          float COMMENT 'last2期次D8正价课GMV（元）',
    L2_pay_user_num        int COMMENT 'last2期次购买例子数（个）',
    L2_pay_sum             float COMMENT 'last2期次正价课订单数（单）',
    L2_pay_num             float COMMENT 'last2期次正价课GMV（元）',
    L2_conv_rate           float COMMENT 'last2期次转化率',
    L2_r_squared           float COMMENT 'last2期次R值',


    L3_goods_name          string COMMENT 'last3期次',
    L3_goal_r_squared      double COMMENT 'last3期次目标R值',
    L3_user_num            int COMMENT 'last3期次例子数（个）',
    L3_pay_user_num_d4     int COMMENT 'last3期次D4购买例子数（个）',
    L3_pay_num_d4          float COMMENT 'last3期次D4正价课订单数（单）',
    L3_pay_sum_d4          float COMMENT 'last3期次D4正价课GMV（元）',
    L3_pay_user_num_d8     int COMMENT 'last3期次D8购买例子数（个）',
    L3_pay_num_d8          float COMMENT 'last3期次D8正价课订单数（单）',
    L3_pay_sum_d8          float COMMENT 'last3期次D8正价课GMV（元）',
    L3_pay_user_num        int COMMENT 'last3期次购买例子数（个）',
    L3_pay_sum             float COMMENT 'last3期次正价课订单数（单）',
    L3_pay_num             float COMMENT 'last3期次正价课GMV（元）',
    L3_conv_rate           float COMMENT 'last3期次转化率',
    L3_r_squared           float COMMENT 'last3期次R值',


    L4_goods_name          string COMMENT 'last4期次',
    L4_goal_r_squared      double COMMENT 'last4期次目标R值',
    L4_user_num            int COMMENT 'last4期次例子数（个）',
    L4_pay_user_num_d4     int COMMENT 'last4期次D4购买例子数（个）',
    L4_pay_num_d4          float COMMENT 'last4期次D4正价课订单数（单）',
    L4_pay_sum_d4          float COMMENT 'last4期次D4正价课GMV（元）',
    L4_pay_user_num_d8     int COMMENT 'last4期次D8购买例子数（个）',
    L4_pay_num_d8          float COMMENT 'last4期次D8正价课订单数（单）',
    L4_pay_sum_d8          float COMMENT 'last4期次D8正价课GMV（元）',
    L4_pay_user_num        int COMMENT 'last4期次购买例子数（个）',
    L4_pay_sum             float COMMENT 'last4期次正价课订单数（单）',
    L4_pay_num             float COMMENT 'last4期次正价课GMV（元）',
    L4_conv_rate           float COMMENT 'last4期次转化率',
    L4_r_squared           float COMMENT 'last4期次R值'
)
    COMMENT '培训主题数仓-销售期次结果报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_period_sales_result_dashboard';


-- 取最新周期完结的期次
DROP TABLE IF EXISTS recent_period;
CREATE TEMPORARY TABLE recent_period AS
SELECT goods_name, rn
FROM (SELECT *, RANK() OVER (ORDER BY SUBSTR(goods_name, 2, 6) DESC) AS rn
      FROM app.c_app_course_period_sales_dashboard
      WHERE dt = '${datebuf}'
--         AND goods_name LIKE '%太极%'
        AND cat = '太极'
        AND is_abroad = '国内'
        AND grouptype = '1_海内外x品类x期次'
--         AND goods_name RLIKE '•5天训练营$'
        AND SUBSTR(goods_name, 2, 6) <= DATE_FORMAT(DATE_ADD('${datebuf}', -6), 'YYMMdd')
        AND user_num >= 30
        AND cost_real > 0) a
WHERE rn = 1
;

-- 销售部门维度汇总   根据期次关联出小组指标
DROP TABLE group_result;
CREATE TEMPORARY TABLE group_result AS
SELECT b.goods_name
     , a.department
     , a.user_group
     , a.roi       AS total_roi
     , a.cost_real AS total_cost_real
     , a.user_num  AS total_user_num
     , a.pay_num   AS total_pay_num
     , a.pay_sum   AS total_pay_sum
     , a.pay_sum_d4
     , a.pay_num_d4
     , a.pay_user_num_d4
     , a.pay_sum_d8
     , a.pay_num_d8
     , a.pay_user_num_d8
FROM (SELECT *
      FROM app.c_app_course_period_sales_dashboard
      WHERE dt = '${datebuf}'
        AND cat = '太极'
        AND grouptype = '3_海内外x品类x期次x部门x组'
        AND department IN ('AI-销售一部',
                           'AI-销售二部')) a
         INNER JOIN
         (SELECT goods_name FROM recent_period WHERE rn = 1) b
         ON a.goods_name = b.goods_name;


-- 销售本周期结果
DROP TABLE IF EXISTS this_period_result;
CREATE TEMPORARY TABLE this_period_result AS
SELECT b.goods_name
     , c.`ai_r-squared`                         AS goal_R_Squared
     , a.department
     , a.user_group
     , a.sales_name
     , a.user_num
     , a.cost_real
     , a.pay_user_num
     , a.pay_num
     , a.pay_sum

     , a.pay_user_num_d4
     , a.pay_num_D4
     , a.pay_sum_D4

     , a.pay_user_num_d8
     , a.pay_num_d8
     , a.pay_sum_d8

     , a.conv_rate
     , a.conv_rate * 19.80                         R_Squared

     , NVL(a.pay_num_D4 / a.user_num, 0) * 1980 AS R_Squared_d4

FROM (SELECT *
      FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY goods_name,sales_name ORDER BY user_group DESC ) AS rn
            FROM app.c_app_course_period_sales_dashboard
            WHERE dt = '${datebuf}'
              AND grouptype = '4_海内外x品类x期次x部门x组x销售'
              AND is_abroad = '国内'
              AND cat = '太极'
              AND department IN ('AI-销售一部',
                                 'AI-销售二部')
              AND user_num >= 30
              AND cost_real > 0) aa
      WHERE rn = 1) a
         INNER JOIN
         (SELECT * FROM recent_period WHERE rn = 1) b
         ON a.goods_name = b.goods_name
         LEFT JOIN ods.ods_xiaoe_sale_goal_dashboard c
                   ON SUBSTR(a.goods_name, 2, 6) = c.goods_name;


DROP TABLE IF EXISTS sale_result;
CREATE TEMPORARY TABLE sale_result AS
SELECT b.*
     , b.conv_rate * 19.80                                                      AS R_Squared
     , ROW_NUMBER() OVER (PARTITION BY b.sales_name ORDER BY b.goods_name DESC) AS rank
FROM this_period_result a
         LEFT JOIN
     (SELECT aa.*, c.`ai_r-squared` AS goal_R_Squared
      FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY goods_name,sales_name ORDER BY user_group DESC ) AS rn
            FROM app.c_app_course_period_sales_dashboard
            WHERE dt = '${datebuf}'
              AND cat = '太极'
              AND grouptype = '4_海内外x品类x期次x部门x组x销售'
              AND SUBSTR(goods_name, 2, 6) <= DATE_FORMAT(DATE_ADD('${datebuf}', -6), 'YYMMdd')
              AND user_num >= 30
              AND cost_real > 0) aa
               LEFT JOIN
           ods.ods_xiaoe_sale_goal_dashboard c
           ON SUBSTR(aa.goods_name, 2, 6) = c.goods_name
      WHERE rn = 1) b
     ON a.sales_name = b.sales_name
         AND SUBSTR(a.goods_name, 2, 6) >= SUBSTR(b.goods_name, 2, 6);


-- 销售上周期结果
DROP TABLE L1_result;
CREATE TEMPORARY TABLE L1_result AS
SELECT goods_name      AS L1_goods_name
     , goal_R_Squared  AS L1_goal_R_Squared
     , department
     , user_group
     , sales_name

     , user_num        AS L1_user_num
     , cost_real

     , pay_user_num_d4 AS L1_pay_user_num_d4
     , pay_sum_d4      AS L1_pay_sum_d4
     , pay_num_d4      AS L1_pay_num_d4

     , pay_user_num_d8 AS L1_pay_user_num_d8
     , pay_num_d8      AS L1_pay_sum_d8
     , pay_sum_d8      AS L1_pay_num_d8

     , pay_user_num    AS L1_pay_user_num
     , pay_num         AS L1_pay_num
     , pay_sum         AS L1_pay_sum
     , conv_rate       AS L1_conv_rate
     , R_Squared       AS L1_R_Squared
FROM sale_result
WHERE rank = 2;

-- 销售上2周期结果
drop TABLE L2_result;
CREATE TEMPORARY TABLE L2_result AS
SELECT goods_name      AS L2_goods_name
     , goal_R_Squared  AS L2_goal_R_Squared
     , department
     , user_group
     , sales_name

     , user_num        AS L2_user_num
     , cost_real       AS L2_cost_real

     , pay_user_num_d4 AS L2_pay_user_num_d4
     , pay_sum_d4      AS L2_pay_sum_d4
     , pay_num_d4      AS L2_pay_num_d4

     , pay_user_num_d8 AS L2_pay_user_num_d8
     , pay_num_d8      AS L2_pay_num_d8
     , pay_sum_d8      AS L2_pay_sum_d8

     , pay_user_num    AS L2_pay_user_num
     , pay_num         AS L2_pay_num
     , pay_sum         AS L2_pay_sum
     , conv_rate       AS L2_conv_rate
     , R_Squared       AS L2_R_Squared
FROM sale_result
WHERE rank = 3;


-- 销售上3周期结果
drop TABLE L3_result;
CREATE TEMPORARY TABLE L3_result AS
SELECT goods_name      AS L3_goods_name
     , goal_R_Squared  AS L3_goal_R_Squared
     , department
     , user_group
     , sales_name

     , user_num        AS L3_user_num
     , cost_real       AS L3_cost_real

     , pay_user_num_d4 AS L3_pay_user_num_d4
     , pay_sum_d4      AS L3_pay_sum_d4
     , pay_num_d4      AS L3_pay_num_d4

     , pay_user_num_d8 AS L3_pay_user_num_d8
     , pay_num_d8      AS L3_pay_num_d8
     , pay_sum_d8      AS L3_pay_sum_d8

     , pay_user_num    AS L3_pay_user_num
     , pay_num         AS L3_pay_num
     , pay_sum         AS L3_pay_sum
     , conv_rate       AS L3_conv_rate
     , R_Squared       AS L3_R_Squared
FROM sale_result
WHERE rank = 4;


-- 销售上4周期结果
drop TABLE L4_result;
CREATE TEMPORARY TABLE L4_result AS
SELECT goods_name      AS L4_goods_name
     , goal_R_Squared  AS L4_goal_R_Squared
     , department
     , user_group
     , sales_name

     , user_num        AS L4_user_num
     , cost_real       AS L4_cost_real

     , pay_user_num_d4 AS L4_pay_user_num_d4
     , pay_sum_d4      AS L4_pay_sum_d4
     , pay_num_d4      AS L4_pay_num_d4

     , pay_user_num_d8 AS L4_pay_user_num_d8
     , pay_num_d8      AS L4_pay_num_d8
     , pay_sum_d8      AS L4_pay_sum_d8

     , pay_user_num    AS L4_pay_user_num
     , pay_num         AS L4_pay_num
     , pay_sum         AS L4_pay_sum
     , conv_rate       AS L4_conv_rate
     , R_Squared       AS L4_R_Squared
FROM sale_result
WHERE rank = 5;


-- 销售上5周期结果
drop TABLE L5_result;
CREATE TEMPORARY TABLE L5_result AS
SELECT goods_name      AS L5_goods_name
     , goal_R_Squared  AS L5_goal_R_Squared
     , department
     , user_group
     , sales_name

     , user_num        AS L5_user_num
     , cost_real       AS L5_cost_real

     , pay_user_num_d4 AS L5_pay_user_num_d4
     , pay_sum_d4      AS L5_pay_sum_d4
     , pay_num_d4      AS L5_pay_num_d4

     , pay_user_num_d8 AS L5_pay_user_num_d8
     , pay_num_d8      AS L5_pay_num_d8
     , pay_sum_d8      AS L5_pay_sum_d8

     , pay_user_num    AS L5_pay_user_num
     , pay_num         AS L5_pay_num
     , pay_sum         AS L5_pay_sum
     , conv_rate       AS L5_conv_rate
     , R_Squared       AS L5_R_Squared
FROM sale_result
WHERE rank = 6;

drop TABLE result;
CREATE TEMPORARY TABLE result AS
SELECT '${datebuf}'                                   AS d_date
     , this.goods_name
     , this.department
     , this.user_group
     , this.sales_name


     , ((this.pay_sum_d8 - this.pay_sum_D4) +
        (last.L1_pay_num_d8 - last.L1_pay_sum_d4)) /
       ((this.user_num - this.pay_user_num_d4) +
        (last.L1_user_num - last.L1_pay_user_num_d4)) AS 2period_R_Squared


     , (this.goal_R_Squared * (this.user_num - this.pay_user_num_d4) +
        last.L1_goal_R_Squared * (last.L1_user_num - last.L1_pay_user_num_d4)) /
       ((this.user_num - this.pay_user_num_d4) +
        (last.L1_user_num - last.L1_pay_user_num_d4)) AS 2period_goal_R_Squared
     , this.goal_R_Squared
     , this.user_num
     , this.pay_user_num_d4
     , this.pay_num_D4
     , this.pay_sum_D4
     , this.R_Squared_d4
     , this.pay_user_num_d8
     , this.pay_num_d8
     , this.pay_sum_d8
     , this.pay_user_num
     , this.pay_num
     , this.pay_sum


     , last.L1_goods_name
     , last.L1_goal_R_Squared
     , last.L1_user_num
     , last.L1_pay_user_num_d4
     , last.L1_pay_num_d4
     , last.L1_pay_sum_d4
     , last.L1_pay_user_num_d8
     , last.L1_pay_num_d8
     , last.L1_pay_sum_d8
     , last.L1_pay_user_num
     , last.L1_pay_sum
     , last.L1_pay_num
     , last.L1_conv_rate
     , last.L1_R_Squared

     , last2.L2_goods_name
     , last2.L2_goal_R_Squared
     , last2.L2_user_num
     , last2.L2_pay_user_num_d4
     , last2.L2_pay_num_d4
     , last2.L2_pay_sum_d4
     , last2.L2_pay_user_num_d8
     , last2.L2_pay_num_d8
     , last2.L2_pay_sum_d8
     , last2.L2_pay_user_num
     , last2.L2_pay_sum
     , last2.L2_pay_num
     , last2.L2_conv_rate
     , last2.L2_R_Squared

     , last3.L3_goods_name
     , last3.L3_goal_R_Squared
     , last3.L3_user_num
     , last3.L3_pay_user_num_d4
     , last3.L3_pay_num_d4
     , last3.L3_pay_sum_d4
     , last3.L3_pay_user_num_d8
     , last3.L3_pay_num_d8
     , last3.L3_pay_sum_d8
     , last3.L3_pay_user_num
     , last3.L3_pay_sum
     , last3.L3_pay_num
     , last3.L3_conv_rate
     , last3.L3_R_Squared

     , last4.L4_goods_name
     , last4.L4_goal_R_Squared
     , last4.L4_user_num
     , last4.L4_pay_user_num_d4
     , last4.L4_pay_num_d4
     , last4.L4_pay_sum_d4
     , last4.L4_pay_user_num_d8
     , last4.L4_pay_num_d8
     , last4.L4_pay_sum_d8
     , last4.L4_pay_user_num
     , last4.L4_pay_sum
     , last4.L4_pay_num
     , last4.L4_conv_rate
     , last4.L4_R_Squared
FROM this_period_result this
         LEFT JOIN L1_result last
                   ON this.sales_name = last.sales_name
         LEFT JOIN L2_result last2
                   ON last.sales_name = last2.sales_name
         LEFT JOIN L3_result last3
                   ON last.sales_name = last3.sales_name
         LEFT JOIN L4_result last4
                   ON last.sales_name = last4.sales_name
         LEFT JOIN L5_result last5
                   ON last.sales_name = last5.sales_name;


INSERT OVERWRITE TABLE app.c_app_course_period_sales_result_dashboard PARTITION (dt = '${datebuf}')
SELECT d_date
     , goods_name
     , department
     , user_group
     , sales_name
     , CASE
           WHEN (2period_R_Squared / 2period_goal_R_Squared) >= 1.2 THEN 'S'
           WHEN (2period_R_Squared / 2period_goal_R_Squared) >= 0.9 THEN 'A'
           WHEN (2period_R_Squared / 2period_goal_R_Squared) >= 0.55 THEN 'B'
           ELSE 'C' END                             AS sale_level
     , (2period_R_Squared / 2period_goal_R_Squared) AS R_value_reach_rate
     , 2period_R_Squared
     , 2period_goal_R_Squared
     , goal_R_Squared
     , user_num
     , pay_user_num_d4
     , pay_num_D4
     , pay_sum_D4
     , R_Squared_d4
     , pay_user_num_d8
     , pay_num_d8
     , pay_sum_d8
     , pay_user_num
     , pay_num
     , pay_sum
     , L1_goods_name
     , L1_goal_R_Squared
     , L1_user_num
     , L1_pay_user_num_d4
     , L1_pay_num_d4
     , L1_pay_sum_d4
     , L1_pay_user_num_d8
     , L1_pay_num_d8
     , L1_pay_sum_d8
     , L1_pay_user_num
     , L1_pay_sum
     , L1_pay_num
     , L1_conv_rate
     , L1_R_Squared
     , L2_goods_name
     , L2_goal_R_Squared
     , L2_user_num
     , L2_pay_user_num_d4
     , L2_pay_num_d4
     , L2_pay_sum_d4
     , L2_pay_user_num_d8
     , L2_pay_num_d8
     , L2_pay_sum_d8
     , L2_pay_user_num
     , L2_pay_sum
     , L2_pay_num
     , L2_conv_rate
     , L2_R_Squared
     , L3_goods_name
     , L3_goal_R_Squared
     , L3_user_num
     , L3_pay_user_num_d4
     , L3_pay_num_d4
     , L3_pay_sum_d4
     , L3_pay_user_num_d8
     , L3_pay_num_d8
     , L3_pay_sum_d8
     , L3_pay_user_num
     , L3_pay_sum
     , L3_pay_num
     , L3_conv_rate
     , L3_R_Squared
     , L4_goods_name
     , L4_goal_R_Squared
     , L4_user_num
     , L4_pay_user_num_d4
     , L4_pay_num_d4
     , L4_pay_sum_d4
     , L4_pay_user_num_d8
     , L4_pay_num_d8
     , L4_pay_sum_d8
     , L4_pay_user_num
     , L4_pay_sum
     , L4_pay_num
     , L4_conv_rate
     , L4_R_Squared
FROM result order by R_value_reach_rate desc;