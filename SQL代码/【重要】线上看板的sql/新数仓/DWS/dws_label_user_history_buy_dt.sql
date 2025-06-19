CREATE TABLE IF NOT EXISTS dws.dws_label_user_history_buy_dt
(
    `user_id`             string COMMENT '用户id',
    `owner_class`         string COMMENT '来源课程ID',
    `first_pay_time`      string COMMENT '下单支付时间',
    `pay_sum`             decimal(10, 2) COMMENT '支付金额',
    `refund_money`        decimal(10, 2) COMMENT '退款金额',
    `historical_payments` decimal(18, 2) COMMENT '历史总计支付金额',
    `buy_time_cnt`        bigint COMMENT '历史总计购买次数',
    `max_stage`           string COMMENT '历史总计最高转化阶段'
) PARTITIONED BY (dt string COMMENT '分区日期')
    STORED AS ORC
;




INSERT OVERWRITE TABLE dws.dws_label_user_history_buy_dt PARTITION (dt = '${datebuf}')
SELECT user_id
     , owner_class
     , first_pay_time
     , pay_sum
     , refund_money
     , SUM(IF(0 > (pay_sum - refund_money), 0, (pay_sum - refund_money)))
           OVER (PARTITION BY user_id ORDER BY first_pay_time ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)   AS historical_payments
     , COUNT(1)
             OVER (PARTITION BY user_id ORDER BY first_pay_time ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS buy_time_cnt
     , MAX(conversion_stage)
           OVER (PARTITION BY user_id ORDER BY first_pay_time ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)   AS max_stage
FROM (SELECT * FROM dws.dws_sale_buy_course_day WHERE dt = '${datebuf}') a;