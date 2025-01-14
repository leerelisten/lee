--财务明细营收代码处理
SELECT a.user_id
     , a.out_order_id
     , a.resource_id
     , b.goods_name
     , a.transaction_id
     , a.price
     , a.order_state
     , a.pay_time
     , a.refund_money
     , a.created_at
     , CASE WHEN a.pay_way = 0 THEN '微信' WHEN a.pay_way = 1 THEN '支付宝' ELSE a.pay_way END AS pay_way
     , a.refund_created_at
     , a.department
     , a.user_group
     , a.parent_orderno
     , a.parent_price
FROM (
         #子订单
         SELECT a.user_id
              , a.out_order_id
              , a.resource_id
              , a.transaction_id
              , a.price
              , a.order_state
              , a.pay_time
              , a.refund_money
              , a.created_at
              , a.pay_way
              , a.refund_created_at
              , a.department
              , a.user_group
              , a.parent_orderno
              , a.parent_price
         FROM tdlive.xiaoe_son_order a
         WHERE a.pay_time >= '2024-12-01 00:00:00'
           AND a.pay_time <= '2024-12-31 23:59:59'
         UNION ALL
         SELECT a.user_id
              , a.out_order_id
              , a.resource_id
              , a.transaction_id
              , a.price
              , a.order_state
              , a.pay_time
              , a.refund_money
              , a.created_at
              , a.pay_way
              , a.refund_created_at
              , a.department
              , a.user_group
              , a.parent_orderno
              , a.parent_price
         FROM (
                  SELECT user_id
                       , out_order_id
                       , resource_id
                       , resource_type
                       , transaction_id
                       , price
                       , order_state
                       , pay_time
                       , refund_money
                       , created_at
                       , pay_way
                       , refund_created_at
                       , department
                       , user_group
                       , parent_orderno
                       , parent_price
                  FROM tdlive.xiaoe_order
                  WHERE order_state IN (1, 10, 11) #订单成功的
                    AND xiaoe_order_type != '开放API导入订单'
#                     AND resource_type IN (8, 100008)
                    AND price > 0
                    AND pay_time >= '2024-12-01 00:00:00'
                    AND pay_time <= '2024-12-31 23:59:59'
                    AND parent_orderno = ''        #排除有子订单的数据
                    AND transaction_id <> '' #交易ID不为空
              ) a
     ) a
         LEFT JOIN tdlive.xiaoe_special b
                   ON a.resource_id = b.xe_id
WHERE goods_name LIKE '%瑜伽%'
;

