CREATE TABLE IF NOT EXISTS dwd.dwd_fact_sales_order_refund
(
    order_period_name STRING COMMENT '订单期次名称',
    member_id STRING COMMENT '会员ID',
    h5_id STRING COMMENT 'H5 ID',
    user_id STRING COMMENT '用户ID',
    contact_ex_nickname STRING COMMENT '用户昵称',
    mobile STRING COMMENT '手机号',
    created_at STRING COMMENT '订单创建时间',
    pay_time STRING COMMENT '支付时间',
    resource_id STRING COMMENT '资源ID',
    goods_name STRING COMMENT '商品名称',
    link_adress STRING COMMENT '链接地址',
    pay_way STRING COMMENT '支付方式',
    should_pay_price DECIMAL(18, 2) COMMENT '应付金额',
    price            DECIMAL(18, 2) COMMENT '实际支付金额',
    platform STRING COMMENT '平台',
    transaction_id STRING COMMENT '交易ID',
    out_order_id STRING COMMENT '外部订单ID',
    xe_order_id STRING COMMENT '小鹅订单ID',
    sales_name STRING COMMENT '销售名称',
    assistant_order_type STRING COMMENT '助教订单类型',
    department STRING COMMENT '部门',
    user_group STRING COMMENT '用户组',
    refund_money     DECIMAL(18, 2) COMMENT '退款金额',
    refund_created_at STRING COMMENT '退款创建时间',
    order_status_description STRING COMMENT '订单状态描述',
    order_type STRING COMMENT '订单类型',
    order_period STRING COMMENT '订单期次',
    sales_name_2 STRING COMMENT '销售名称2',
    pay_date STRING COMMENT '支付日期',
    ai_type STRING COMMENT 'AI类型',
    owner_department STRING COMMENT '归属部门',
    goods_jiedian STRING COMMENT '商品阶段(D4前/D4后/D8后)',
    if_overdue_time  INT COMMENT '是否超时转人工(0否/1是)',
    order_cnt        DECIMAL(10, 2) COMMENT '订单计数(1/0.5/0.25)',
    order_amount     DECIMAL(18, 2) COMMENT '订单金额',
    refund_created_at_2 STRING COMMENT '退款创建时间',
    is_sales_relations STRING COMMENT '是否分销售有关',
    refud_owner_period2 STRING COMMENT '退款所属期次',
    pos STRING COMMENT '版位'
)
    COMMENT '销售订单退款标签数据' PARTITIONED BY (date_month STRING COMMENT '月份')
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE;


DROP TABLE IF EXISTS base_data;
CREATE TEMPORARY TABLE base_data AS
SELECT order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , CONCAT_WS(
        '-',
        CONCAT('20', SUBSTR(goods_name, 2, 2)),
        SUBSTR(goods_name, 4, 2),
        SUBSTR(goods_name, 6, 2))                                                        AS goods_date
     , SUBSTR(order_period_name, 2, 6)                                                   AS order_period_start_date
     , link_adress
     , pay_way
     , should_pay_price
     , CASE WHEN price = '3999.0' THEN 999 ELSE price END                                AS price
     , platform
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , assistant_order_type
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , SUBSTR(order_period_name, 4, 5)                                                   AS order_period
     , REGEXP_REPLACE(sales_name_2, '（新）', '')                                          AS sales_name_2
     , SUBSTR(pay_time, 1, 10)                                                           AS pay_date
     , CONCAT(SUBSTR(order_period_name, 4, 5), REGEXP_REPLACE(sales_name_2, '（新）', '')) AS period_sales_name
     , (price - refund_money)                                                            AS gap
FROM dwd.dwd_edu_service_refund_orders
WHERE SUBSTR(refund_created_at, 1, 10) BETWEEN '2025-06-25' AND '2025-07-30'
  AND goods_name RLIKE '筑基'
  AND goods_name NOT RLIKE '测试|同修|精修|海外共修|定金'
  AND (order_period_name RLIKE '武当秘传太极养生功•5天训练营' OR order_period_name IS NULL OR order_period_name = '')
;


-- 销售维表
DROP TABLE IF EXISTS goal_data;
CREATE TEMPORARY TABLE goal_data AS
SELECT goods_name
     , period_sales
     , ai_type_flag
     , goods_period
     , department
     , sales_name
     , start_date
     , d4_time       -- D4 23:30
     , end_time      -- D90点
     , operator_name -- 运营
     , alter_sop_type
FROM (SELECT *
           , ROW_NUMBER() OVER (PARTITION BY period_sales ORDER BY CASE WHEN ai_type_flag = 'AI' THEN 1 WHEN ai_type_flag = '人工' THEN 2 END ASC) AS rn
      FROM (SELECT DISTINCT goods_name
                          , period_sales
                          , ai_type_flag
                          , goods_period
                          , department
                          , sales_name
                          , start_date
                          , d4_time       -- D4 23:30
                          , end_time      -- D90点
                          , operator_name -- 运营
                          , alter_sop_type
            FROM dim.dim_sales_performance_analysis -- 销售维表
            WHERE date_month = '2025-07' -- 每个月需调整
           ) a) aa
WHERE rn = 1
;


DROP TABLE IF EXISTS result_v1;
CREATE TEMPORARY TABLE result_v1 AS
SELECT DISTINCT t1.order_period_name
              , t1.member_id
              , t1.h5_id
              , t1.user_id
              , t1.contact_ex_nickname
              , t1.mobile
              , t1.created_at
              , t1.pay_time
              , t1.resource_id
              , t1.goods_name
              , t1.link_adress
              , t1.pay_way
              , t1.should_pay_price
              , t1.price
              , t1.platform
              , t1.transaction_id
              , t1.out_order_id
              , t1.xe_order_id
              , t1.sales_name
              , t1.assistant_order_type
              , t1.department
              , t1.user_group
              , t1.refund_money
              , t1.refund_created_at
              , t1.order_status_description
              , t1.order_type
              , t1.order_period
              , t1.sales_name_2
              , t1.pay_time                                                      AS pay_date
              , t1.ai_type
              , t1.owner_department
              , CONCAT(DATE_ADD(start_date, 3), ' ', '21:30:00')                 AS d4_time
              , CONCAT(end_date, ' ', '00:00:00')                                AS end_time
--                , t1.goods_jiedian
--                , IF(t1.goods_jiedian = 'D4前', t1.order_period, NULL)            AS owner_period
              , IF(t3.goods_name IS NOT NULL AND t3.member_id IS NOT NULL, 1, 0) AS if_overdue_time   -- 是否超时转人工
              , CASE
                    WHEN t1.goods_name RLIKE '28天' AND t1.goods_name RLIKE '筑基' THEN 1
                    WHEN t1.goods_name RLIKE '21天' AND t1.goods_name RLIKE '筑基' THEN 0.5
    END                                                                          AS order_cnt
              , t1.refund_money                                                  AS order_amount
              , t1.refund_created_at                                             AS refund_created_dt -- 退款时间2                                                                       -- 退款日期
              , IF(DATEDIFF(refund_dt, goods_date) < 7, '销售有关', '销售无关')  AS is_sales_relations

--                , IF(t1.refund_created_at < t1.d8_time, t1.order_period, IF(t1.refund_created_at >= t1.d8_time, IF(
--          t4.sales_name IS NOT NULL ,
--          t4.goods_period, NULL), NULL))                                       AS refud_owner_period
              , NVL(t4.goods_period, '空')                                       AS refud_owner_period2

              , h5.platform_section                                              AS pos
FROM (SELECT DISTINCT a.order_period_name
                    , a.member_id
                    , a.h5_id
                    , a.user_id
                    , a.contact_ex_nickname
                    , a.mobile
                    , a.created_at
                    , a.pay_time
                    , a.resource_id
                    , a.goods_name
                    , a.goods_date
                    , a.link_adress
                    , a.pay_way
                    , a.should_pay_price
                    , a.price
                    , a.platform
                    , a.transaction_id
                    , a.out_order_id
                    , a.xe_order_id
                    , a.sales_name
                    , a.assistant_order_type
                    , a.department
                    , a.user_group
                    , a.refund_money
                    , a.refund_created_at
                    , a.order_status_description
                    , a.order_type
                    , a.order_period
                    , a.sales_name_2
                    , a.pay_time                                                                        AS pay_date
--                        , IF(b.period_sales IS NOT NULL, b.ai_type_flag, NULL) AS ai_type
                    , IF(b.period_sales IS NULL, '关联不上', IF(b.alter_sop_type = '无', '人工', 'AI')) AS ai_type
                    , IF(b.period_sales IS NOT NULL, CONCAT(b.ai_type_flag, '-', b.department),
                         NULL)                                                                          AS owner_department
                    , DATE_FORMAT(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', order_period_start_date), 'yyyyMMdd')),
                                  'yyyy-MM-dd')                                                         AS start_date
                    , DATE_ADD(
            DATE_FORMAT(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', order_period_start_date), 'yyyyMMdd')), 'yyyy-MM-dd'),
            8)                                                                                          AS end_date

                    , SUBSTR(a.refund_created_at, 1, 10)                                                AS refund_dt -- 退款日期
      FROM base_data a
               LEFT JOIN goal_data b -- 匹配期次销售
                         ON a.period_sales_name = b.period_sales
               LEFT JOIN goal_data c -- 只匹配期次
                         ON a.order_period = c.goods_period
      WHERE a.gap NOT IN (1980, 999, 499)) t1
         LEFT JOIN
     (
         -- 判断是否超时转人工
         SELECT TRIM(b.goods_name) AS goods_name
              , a.member_id
         FROM (SELECT special_id
                    , member_id
               FROM ods.ods_crm_ai_notifications
               WHERE notify_type = 'pending_order'
               GROUP BY special_id
                      , member_id) a
                  LEFT JOIN dwd.dwd_xiaoe_special b -- 成单期次
                            ON a.special_id = b.special_id) t3
     ON t1.order_period_name = t3.goods_name
         AND t1.member_id = t3.member_id
         -- 用来判断D4 和 D8之间
         LEFT JOIN (SELECT goods_period
                         , sales_name
                         , d4_time
                         , end_time
                    FROM goal_data
                    GROUP BY goods_period
                           , sales_name
                           , d4_time
                           , end_time) t4
                   ON t1.sales_name_2 = t4.sales_name
                       AND t1.refund_created_at >= t4.d4_time AND t1.refund_created_at < t4.end_time
         LEFT JOIN dim.place_h5 h5
                   ON t1.h5_id = h5.id
;


DROP TABLE result_v2;
CREATE TEMPORARY TABLE result_v2 AS
SELECT order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , link_adress
     , pay_way
     , should_pay_price
     , price
     , platform
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , assistant_order_type
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , order_period
     , sales_name_2
     , pay_date
     , ai_type
     , owner_department
     , IF(pay_time < d4_time, 'D4前',
          IF(pay_time < end_time, 'D4后', IF(pay_time >= end_time, 'D8后', NULL))) AS goods_jiedian
     , if_overdue_time
     , order_cnt
     , order_amount
     , refund_created_dt
     , is_sales_relations
     , refud_owner_period2
     , pos
FROM (SELECT *
           , ROW_NUMBER() OVER (PARTITION BY order_period,member_id ORDER BY refud_owner_period2 DESC ) AS rn -- 这里会有重复 原因 会匹配到多个退费i期次
      FROM result_v1) a
WHERE rn = 1
;


INSERT overwrite TABLE dwd.dwd_fact_sales_order_refund PARTITION (date_month = '2025-07')
SELECT order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , link_adress
     , pay_way
     , should_pay_price
     , price
     , platform
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , assistant_order_type
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , order_period
     , sales_name_2
     , pay_date
     , ai_type
     , owner_department
--         ,goods_jiedian
     , IF(if_overdue_time = 1 AND goods_jiedian = 'D4前', 'D4后', goods_jiedian) AS goods_jiedian
     , if_overdue_time
     , order_cnt
     , order_amount
     , refund_created_dt
     , is_sales_relations
     , refud_owner_period2
     , pos
FROM result_v2