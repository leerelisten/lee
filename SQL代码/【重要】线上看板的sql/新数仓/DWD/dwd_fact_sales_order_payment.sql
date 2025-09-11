
CREATE TABLE IF NOT EXISTS dwd.dwd_fact_sales_order_payment
(
    order_period_name        STRING         COMMENT '订单期次名称',
    member_id                STRING         COMMENT '会员ID',
    h5_id                    STRING         COMMENT 'H5 ID',
    user_id                  STRING         COMMENT '用户ID',
    contact_ex_nickname      STRING         COMMENT '用户昵称',
    mobile                   STRING         COMMENT '手机号',
    created_at               STRING         COMMENT '订单创建时间',
    pay_time                 STRING         COMMENT '支付时间',
    resource_id              STRING         COMMENT '资源ID',
    goods_name               STRING         COMMENT '商品名称',
    link_adress              STRING         COMMENT '链接地址',
    pay_way                  STRING         COMMENT '支付方式',
    should_pay_price         DECIMAL(18, 2) COMMENT '应付金额',
    price                    DECIMAL(18, 2) COMMENT '实际支付金额',
    platform                 STRING         COMMENT '平台',
    transaction_id           STRING         COMMENT '交易ID',
    out_order_id             STRING         COMMENT '外部订单ID',
    xe_order_id              STRING         COMMENT '小鹅订单ID',
    sales_name               STRING         COMMENT '销售名称',
    assistant_order_type     STRING         COMMENT '助教订单类型',
    department               STRING         COMMENT '部门',
    user_group               STRING         COMMENT '用户组',
    refund_money             DECIMAL(18, 2) COMMENT '退款金额',
    refund_created_at        string      COMMENT '退款创建时间',
    order_status_description STRING         COMMENT '订单状态描述',
    order_type               STRING         COMMENT '订单类型',
    order_period             STRING         COMMENT '订单期次',
    sales_name_2             STRING         COMMENT '销售名称2',
    pay_date                 string         COMMENT '支付日期',
    alter_sop_type           string         COMMENT 'sop类型',
    ai_type                  STRING         COMMENT 'AI类型',
    owner_department         STRING         COMMENT '归属部门',
    operator_name            STRING         COMMENT '运营',
    goods_jiedian            STRING         COMMENT '商品阶段(D4前/D4后/D8后)',
    if_overdue_time          INT            COMMENT '是否超时转人工(0否/1是)',
    user_num                 INT            COMMENT '用户数',
    order_cnt                DECIMAL(10, 2) COMMENT '订单计数(1/0.5/0.25)',
    order_amount             DECIMAL(18, 2) COMMENT '订单金额',
    pos                      STRING         COMMENT '版位'
)
    COMMENT '销售订单支付标签数据'
    PARTITIONED BY (date_month string COMMENT '月份')
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE;
drop TABLE IF EXISTS base_data;
CREATE TEMPORARY TABLE base_data as
SELECT
    order_period_name
     ,member_id
     ,h5_id
     ,user_id
     ,contact_ex_nickname
     ,mobile
     ,created_at
     ,pay_time
     ,resource_id
     ,goods_name
     ,link_adress
     ,pay_way
     ,should_pay_price
     , case when (price-refund_money) = 999 then 999
         when (price-refund_money) = 1980 then 1980
          when price = '5980.0' then 1980 else price end as    price2
     ,price
     ,platform
     ,transaction_id
     ,out_order_id
     ,xe_order_id
     ,sales_name
     ,assistant_order_type
     ,department
     ,user_group
     ,refund_money
     ,refund_created_at
     ,order_status_description
     ,order_type
     , substr(order_period_name,4,5) as order_period
     ,REGEXP_REPLACE(sales_name_2,'（新）','') as sales_name_2
     ,substr(pay_time,1,10) as pay_date
     , concat(substr(order_period_name,4,5),REGEXP_REPLACE(sales_name_2,'（新）','')) as period_sales_name
from  dwd.dwd_edu_service_payment_orders
where   substr(pay_time,1,10) between '2025-06-25'  and '2025-07-30'
  and goods_name rlike '筑基'
  and goods_name not rlike '测试|同修|精修|海外共修|定金'
  and (order_period_name rlike '武当秘传太极养生功•5天训练营' or order_period_name is null  or order_period_name='')
;





-- 销售维表
drop TABLE IF EXISTS goal_data;
CREATE TEMPORARY TABLE goal_data as
select goods_name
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
from (select *
           , row_number() over (partition by period_sales order by case when ai_type_flag = 'AI' then 1 when ai_type_flag = '人工' then 2 end asc) as rn
      from (SELECT distinct goods_name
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
            from dim.dim_sales_performance_analysis -- 销售维表
            where date_month = '2025-07' -- 每个月需调整
           ) a) aa
where rn =1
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
              , t1.pay_date
              , t1.alter_sop_type
              , t1.ai_type
              , t1.owner_department
              , t1.operator_name
              , t1.goods_jiedian
              , IF(t3.goods_name IS NOT NULL AND t3.member_id IS NOT NULL, 1, 0) AS if_overdue_time -- 是否超时转人工
              , 1                                                                AS user_num
              , CASE
                  -- 额外处理逻辑
                   WHEN t1.goods_name RLIKE '21天' AND t1.goods_name RLIKE '筑基'  and (t1.price2/1980)>= 0.8 then 1
                   when (t1.price2/1980) = 1 then 1
                    when (t1.price2/999) = 1 then 0.5
                    WHEN t1.goods_name RLIKE '28天' AND t1.goods_name RLIKE '筑基' THEN 1
                    WHEN t1.goods_name RLIKE '21天' AND t1.goods_name RLIKE '筑基' THEN 0.5

                    END                AS order_cnt
              , t1.price2                                                            AS order_amount
              , platform_section as pos -- 版位
FROM (
         SELECT DISTINCT a.order_period_name
                       , a.member_id
                       , a.h5_id
                       , a.user_id
                       , a.contact_ex_nickname
                       , a.mobile
                       , a.created_at
                       , a.pay_time
                       , a.resource_id
                       , a.goods_name
                       , a.link_adress
                       , a.pay_way
                       , a.should_pay_price
                       , a.price
                       , a.price2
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
                       , a.pay_time as pay_date
                       , nvl(b.alter_sop_type,0) as alter_sop_type
                       , if(b.period_sales is null,'关联不上',if(b.alter_sop_type = '无','人工','AI')) as ai_type
--                         , IF(b.period_sales IS NOT NULL, b.ai_type_flag, NULL) AS ai_type
                       , IF(b.period_sales IS NOT NULL, CONCAT(b.ai_type_flag, '-', b.department),
                            NULL)                                          AS owner_department
                       , nvl(b.operator_name,'无') as operator_name -- 运营操作人
                       , IF(pay_time < IF(c.goods_period IS NOT NULL, c.d4_time, '0000-01-01'), 'D4前',
                            IF(pay_time < IF(c.goods_period IS NOT NULL, c.end_time, '0000-01-01'), 'D4后',
                               IF(pay_time >= IF(c.goods_period IS NOT NULL, c.end_time, '9999-01-01'), 'D8后',
                                  NULL)))                                  AS goods_jiedian
                       , IF(c.goods_period IS NOT NULL, c.d4_time, NULL)   AS d4_time
                       , IF(c.goods_period IS NOT NULL, c.end_time, NULL)  AS d8_time
         FROM base_data a
                  LEFT JOIN goal_data b -- 匹配期次销售
                            ON a.period_sales_name = b.period_sales
                  LEFT JOIN goal_data c -- 只匹配期次
                            ON a.order_period = c.goods_period
     ) t1

         LEFT JOIN
     (
         -- 判断是否超时转人工
         SELECT TRIM(b.goods_name) AS goods_name
              , a.member_id
         FROM (
                  SELECT special_id
                       , member_id
                  FROM ods.ods_crm_ai_notifications
                  WHERE notify_type = 'pending_order'
                  GROUP BY special_id
                         , member_id
              ) a
                  LEFT JOIN dwd.dwd_xiaoe_special b -- 成单期次
                            ON a.special_id = b.special_id
     ) t3
     ON t1.order_period_name = t3.goods_name
         AND t1.member_id = t3.member_id
left join dim.place_h5 h5
on t1.h5_id = h5.id
--  where t1.owner_department <> ''
;


INSERT OVERWRITE TABLE dwd.dwd_fact_sales_order_payment PARTITION (date_month = '2025-07')
select
     order_period_name
    ,member_id
    ,h5_id
    ,user_id
    ,contact_ex_nickname
    ,mobile
    ,created_at
    ,pay_time
    ,resource_id
    ,goods_name
    ,link_adress
    ,pay_way
    ,should_pay_price
    ,price
    ,platform
    ,transaction_id
    ,out_order_id
    ,xe_order_id
    ,sales_name
    ,assistant_order_type
    ,department
    ,user_group
    ,refund_money
    ,refund_created_at
    ,order_status_description
    ,order_type
    ,order_period
    ,sales_name_2
    ,pay_date
    ,alter_sop_type
    ,ai_type
    ,owner_department
    ,operator_name
    , if(if_overdue_time= 1 and goods_jiedian= 'D4前','D4后',goods_jiedian) as goods_jiedian
    ,if_overdue_time
    ,user_num
    ,order_cnt
    ,order_amount
    ,pos
    from (SELECT *
               , row_number() over (partition by order_period,member_id order by pay_time desc ) as rn
          from result_v1
          )a
where rn = 1

;

