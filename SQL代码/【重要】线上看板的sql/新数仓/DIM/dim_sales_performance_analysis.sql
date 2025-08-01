
CREATE TABLE IF NOT EXISTS dim.dim_sales_performance_analysis
(
    goods_name         STRING COMMENT '商品名称',
    period_sales       STRING COMMENT '销售期次名称',
    goods_period       STRING COMMENT '商品期次',
    department         STRING COMMENT '部门',
    ai_type_flag        STRING COMMENT '是否AI',
    user_group         STRING COMMENT '用户组/团队',
    sales_name         STRING COMMENT '销售人员姓名',
    sales_sop_type     STRING COMMENT '销售SOP类型',
    user_num           INT COMMENT '用户数量',
    cost_real          DECIMAL(18, 2) COMMENT '实际成本',
    cac                DECIMAL(18, 2) COMMENT '客户获取成本',
    start_date         string COMMENT '开始日期',
    d4_time            string COMMENT 'D4时间',
    end_time           string COMMENT '结束时间',
    operator_name      STRING COMMENT '运营人员姓名',
    is_people          string COMMENT '是否人工 1-是 0-否',
    is_part_time       string COMMENT '是否兼职 1-是 0-否',
    if_ai_type         string COMMENT '是否AI接量',
    alter_sop_type     STRING COMMENT 'SOP调整后类型',
    if_high_efficiency string COMMENT '是否高效 1-是 0-否'
)
    COMMENT '销售绩效分析维表'
    PARTITIONED BY (date_month STRING COMMENT '日期分区字段')
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE;

--销售维表
DROP TABLE IF EXISTS department_user_info;
CREATE TEMPORARY TABLE department_user_info AS
SELECT
      goods_name
     ,SUBSTR(TRIM(goods_name), 2, 6)               AS goods_period
     , SPLIT(department, '-')[0]              AS flag
     , SPLIT(department, '-')[1]              AS department
     , user_group
     , sales_name
     , sales_sop_type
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
GROUP BY
         goods_name
       , SUBSTR(TRIM(goods_name), 2, 6)
       , SPLIT(department, '-')[0]
       , SPLIT(department, '-')[1]
       ,user_group
       , sales_name
       ,sales_sop_type
;

--c处理过程
DROP TABLE IF EXISTS process_data;
CREATE TEMPORARY TABLE process_data AS
    select
      goods_name
     ,CONCAT(substr(goods_period,3,4), '期')                        AS goods_period
     ,CONCAT(substr(goods_period,3,4), '期',sales_name) as period_sales
     , flag
     , department
     , user_group
     , sales_name
     , sales_sop_type
     , user_num
     , cost_real
     , cac
     , CONCAT(start_date, ' ', '00:00:00') AS start_date
     , CONCAT(DATE_ADD(start_date, 3), ' ', '21:30:00') AS d4_time
     , concat(end_date,' ','00:00:00') as end_time
from (SELECT
            goods_name
           , goods_period
           , flag
           , department
           , user_group
           , sales_name
           , sales_sop_type
           , user_num
           , cost_real
           , cac
           , DATE_FORMAT(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', goods_period), 'yyyyMMdd')),
                         'yyyy-MM-dd') AS start_date
           , DATE_ADD(DATE_FORMAT(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', goods_period), 'yyyyMMdd')), 'yyyy-MM-dd'),
                      8)               AS end_date
      FROM department_user_info
      )a

;


drop table if exists result_v1;
create temporary table result_v1 as
select goods_name
     , a.goods_period
     , a.period_sales
     , a.flag
     , a.department
     , a.user_group
     , a.sales_name
     , a.sales_sop_type
     , a.user_num
     , a.cost_real
     , a.cac
     , a.start_date
     , a.d4_time
     , a.end_time
     , nvl(b.operator_name, '无') as operator_name
     --判断是否人工核算 每个月需业务提供
     , case
           when a.period_sales in (
                                   '0713期胡亚南', '0713期程思远', '0713期张俊杰', '0717期曹筱晨', '0717期张鑫',
                                   '0717期胡亚南', '0719期胡亚南', '0721期邢玉磊', '0721期张鑫', '0723期邢玉磊',
                                   '0723期张鑫','0709期贾海月'
               ) or a.flag = '人工' then 1
           else 0 end             as is_people      --是否人工核算
     --判断是否兼职 每个月需业务提供
     , case
           when a.user_group in (
                                 '二部三区6组', '二部三区7组', '二部三区8组', '二部三区5组', '兼职1组', '兼职2组',
                                 '兼职3组', '兼职4组'
               )
               then 1
           else 0 end             as is_part_time   --是否兼职
     , nvl(b.sop_type, 0)         as if_ai_type     --是否AI接量
     , nvl(b.sop_type, '无')      as alter_sop_type --sop调整后
     , if(user_num > 500, 1, 0)   as if_high_efficiency
from (select *
      from process_data
      where goods_period between '0625期' and '0723期' --当期要统计的期次
     ) a
         left join
     (select period_sales
           , periods
           , sales_name
           , operator_name
           , sop_type
      from dim.dim_sales_operations
      where date_month = '202507') b
     on a.period_sales = b.period_sales
;

--
-- drop table result_v2;
-- create temporary table result_v2 as
-- select
--              goods_name
--            , period_sales
--            , goods_period
--            , department
--            , flag
--            , user_group
--            , sales_name
--            , sales_sop_type
--            , user_num
--            , cost_real
--            , cac
--            , start_date
--            , d4_time
--            , end_time
--            , operator_name
--            , is_people
--            , is_part_time
--            , if_ai_type
--            , alter_sop_type
--            , if_high_efficiency
-- from (select
--         *
--            , row_number() over (partition by period_sales,flag order by case when flag = 'AI' then 1 when flag = '人工' then 2 end asc) as rn
--       from result_v1
--       )a
-- where rn = 1
-- ;



insert overwrite table dim.dim_sales_performance_analysis partition (date_month = '2025-07')
select
        goods_name
       ,period_sales
       ,goods_period
       ,department
      , flag
       ,user_group
       ,sales_name
       ,sales_sop_type
       ,user_num
       ,cost_real
       ,cac
       ,start_date
       ,d4_time
       ,end_time
       ,operator_name
       ,is_people
       ,is_part_time
       ,if_ai_type
       ,alter_sop_type
       ,if_high_efficiency
from result_v1
;