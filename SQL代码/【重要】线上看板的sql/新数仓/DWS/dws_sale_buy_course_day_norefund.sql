CREATE TABLE IF NOT EXISTS dws.dws_sale_buy_course_day_norefund
(
    `user_id`               string COMMENT '用户id',
    `owner_class`           string COMMENT '小鹅通id',
    `pay_num_norefund`      decimal(22, 2) COMMENT '正价课订单总数(不含全部退款)',
    `pay_sum_norefund`      decimal(22, 2) COMMENT '正价课总GMV(不含全部退款)',
    `pay_num_refund`      decimal(22, 2) COMMENT '正价课全部退款订单总数',
    `pay_sum_refund`      decimal(22, 2) COMMENT '正价课全部退款总GMV'
)
    COMMENT '训练营学员购买正价课情况(不含全部退款)'
    PARTITIONED BY (dt STRING)
    STORED AS ORC;


CREATE TEMPORARY TABLE effective_order AS
SELECT *
FROM ods.ods_xiaoe_order_dt
WHERE dt = '${datebuf}'
  AND TO_DATE(pay_time) <= '${datebuf}'
  AND resource_type IN (8, 100008)
  AND order_state IN (1, 11) -- 不含全部退款
  AND xiaoe_order_type != '开放API导入订单'
  AND price > 0;

CREATE TEMPORARY TABLE effective_order_refund AS
SELECT *
FROM ods.ods_xiaoe_order_dt
WHERE dt = '${datebuf}'
  AND TO_DATE(pay_time) <= '${datebuf}'
  AND resource_type IN (8, 100008)
  AND order_state IN (10) -- 全部退款
  AND xiaoe_order_type != '开放API导入订单'
  AND price > 0;


CREATE TEMPORARY TABLE total_buy AS
SELECT od.user_id
     , od.owner_class
     , SUM(pg.unit_pay_num) AS pay_num
     , SUM(pg.unit_pay_sum) AS pay_sum
FROM dw.dws_xiaoe_periods_goods_day pg
         INNER JOIN
     effective_order od
     ON od.resource_id = pg.xe_id
WHERE pg.xe_id IS NOT NULL
GROUP BY od.user_id
       , od.owner_class;

CREATE TEMPORARY TABLE total_refund AS
SELECT od.user_id
     , od.owner_class
     , SUM(pg.unit_pay_num) AS pay_num_refund
     , SUM(pg.unit_pay_sum) AS pay_sum_refund
FROM dw.dws_xiaoe_periods_goods_day pg
         INNER JOIN
     effective_order_refund od
     ON od.resource_id = pg.xe_id
WHERE pg.xe_id IS NOT NULL
GROUP BY od.user_id
       , od.owner_class;



INSERT OVERWRITE TABLE dws.dws_sale_buy_course_day_norefund PARTITION (dt = '${datebuf}')
SELECT coalesce(tb.user_id,tr.user_id)
     , coalesce(tb.owner_class,tr.owner_class)
     , tb.pay_num
     , tb.pay_sum
     , tr.pay_num_refund
     , tr.pay_sum_refund
FROM total_buy tb
full join total_refund tr
ON tb.user_id=tr.user_id and tb.owner_class=tr.owner_class;





