CREATE TABLE IF NOT EXISTS dws.dws_sale_buy_course_day
(
    `user_id`               string COMMENT '用户id',
    `owner_class`           string COMMENT '小鹅通id',
    `conversion_stage`      string COMMENT '转化阶段',
    `pay_num`               decimal(22, 2) COMMENT '正价课订单总数',
    `pay_sum`               decimal(22, 2) COMMENT '正价课总GMV',
    `refund_money`          decimal(22, 2) COMMENT '正价课总退款',
    `first_pay_time`        timestamp COMMENT '首次付款时间',
    `first_pay_num`         decimal(10, 2) COMMENT '首次下单订单数',
    `first_pay_sum`         decimal(22, 2) COMMENT '首次下单GMV',
    first_order_state       string COMMENT '首次下单状态',
    first_refund_money      decimal(10, 2) COMMENT '首次退款金额',
    first_refund_created_at timestamp COMMENT '首次退款时间'
)
    COMMENT '训练营学员购买正价课情况'
    PARTITIONED BY (dt STRING)
    STORED AS ORC;



DROP TABLE IF EXISTS effective_order;
CREATE TEMPORARY TABLE effective_order AS
SELECT a.*
      ,b.type  --获取订单类型
FROM ods.ods_xiaoe_order_dt a
LEFT JOIN ods.ods_xiaoe_class b
ON a.resource_id = b.resource_id
WHERE a.dt = '${datebuf}'
  AND TO_DATE(a.pay_time) <= '${datebuf}'
  AND a.resource_type IN (8, 100008)
  AND a.order_state IN (1, 10, 11)
  AND a.xiaoe_order_type != '开放API导入订单'
  AND a.price > 0;


DROP TABLE IF EXISTS total_buy;
CREATE TEMPORARY TABLE total_buy AS
SELECT od.user_id
     , od.owner_class
     , MAX(xs.conversion_stage)   AS conversion_stage
     , SUM(od.refund_money / 100) AS refund_money
     , SUM(pg.unit_pay_num)       AS pay_num
     , if(od.type in (106,107),od.price,SUM(pg.unit_pay_sum))       AS pay_sum --250821如果是海外北美筑基课，取实付金额，其他取系数
FROM dw.dws_xiaoe_periods_goods_day pg
         INNER JOIN
     effective_order od
     ON od.resource_id = pg.xe_id
         LEFT JOIN
     dwd.dwd_xiaoe_special xs
     ON od.resource_id = xs.special_id
WHERE pg.xe_id IS NOT NULL
GROUP BY od.user_id
       , od.owner_class;


DROP TABLE IF EXISTS first_buy;
CREATE TEMPORARY TABLE first_buy AS
SELECT user_id
     , owner_class
     , pay_time                 AS first_pay_time
     , unit_pay_num             AS first_pay_num
     , if(a.type in (106,107),a.price,SUM(unit_pay_sum))       AS first_pay_sum
     , CASE order_state
           WHEN 0 THEN '未支付'
           WHEN 1 THEN '支付成功'
           WHEN 2 THEN '支付失败'
           WHEN 10 THEN '主动全部退款成功'
           WHEN 11 THEN '发起过部分退款'
           ELSE order_state END AS order_state
     , refund_money
     , refund_created_at
FROM (SELECT od.user_id
           , od.owner_class
           , od.pay_time
           , od.order_state
           , od.refund_money / 100                                                               AS refund_money
           , od.refund_created_at
           , pg.unit_pay_num
           , pg.unit_pay_sum
           , od.type
           , od.price
           , ROW_NUMBER() OVER (PARTITION BY od.user_id,od.owner_class ORDER BY od.pay_time ASC) AS rnum -- 如果同一期支付多次 只取首次支付成功时间
      FROM dw.dws_xiaoe_periods_goods_day pg
               INNER JOIN
           effective_order od
           ON od.resource_id = pg.xe_id
      WHERE pg.xe_id IS NOT NULL
        AND pg.goods_name RLIKE '正位塑形瑜伽|筑基|变美|八段锦|中医三维驻颜|舞|瑜伽') a --古典舞 可能会有其他名称 这里调整为匹配舞
WHERE rnum = 1;


INSERT OVERWRITE TABLE dws.dws_sale_buy_course_day PARTITION (dt = '${datebuf}')
SELECT tb.user_id
     , tb.owner_class
     , tb.conversion_stage
     , tb.pay_num
     , tb.pay_sum
     , tb.refund_money
     , fb.first_pay_time
     , fb.first_pay_num
     , fb.first_pay_sum
     , fb.order_state       AS first_order_state
     , fb.refund_money      AS first_refund_money
     , fb.refund_created_at AS first_refund_created_at
FROM total_buy tb
         LEFT JOIN
     first_buy fb
     ON tb.user_id = fb.user_id
         AND tb.owner_class = fb.owner_class;