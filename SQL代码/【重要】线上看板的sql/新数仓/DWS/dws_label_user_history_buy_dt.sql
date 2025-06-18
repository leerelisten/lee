CREATE TABLE IF NOT EXISTS dws.dws_label_user_history_buy_dt
(
    `xiaoe_order_id`      int COMMENT 'xiaoe_order_id',
    `user_id`             string COMMENT '用户id',
    `special_id`          string COMMENT '正价课ID',
    `pay_time`            string COMMENT '下单支付时间',
    `created_at`          string COMMENT '创建订单时间',
    `refund_money`        int COMMENT '退款金额',
    `refund_created_at`   string COMMENT '退款时间',
    `owner_class`         string COMMENT '来源课程ID',
    `historical_payments` decimal(18, 2) COMMENT '历史总计支付金额',
    `buy_time_cnt`        bigint COMMENT '历史总计购买次数',
    `max_stage`           string COMMENT '历史总计最高转化阶段'
) PARTITIONED BY (dt string COMMENT '')
    STORED AS ORC
;

INSERT OVERWRITE TABLE dws.dws_label_user_history_buy_dt PARTITION (dt = '${datebuf}')
SELECT od.id as xiaoe_order_id
     , od.user_id
     , od.special_id
     , od.pay_time
     , od.created_at
     , od.refund_money
     , od.refund_created_at
     , od.owner_class
     , SUM(xs.order_amount)
           OVER (PARTITION BY od.user_id ORDER BY od.id ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)   AS historical_payments
     , COUNT(1)
             OVER (PARTITION BY od.user_id ORDER BY od.id ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS buy_time_cnt
     , MAX(xs.conversion_stage)
           OVER (PARTITION BY od.user_id ORDER BY od.id ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)   AS max_stage
FROM (SELECT * FROM dwd.dwd_xiaoe_order_dt WHERE dt = '${datebuf}') od
         LEFT JOIN
     dwd.dwd_xiaoe_special xs
     ON od.special_id = xs.special_id;
