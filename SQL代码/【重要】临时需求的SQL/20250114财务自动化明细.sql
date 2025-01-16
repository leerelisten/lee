
--财务明细营收代码处理 退款数据把支付时间改为退款时间即可
SELECT a.user_id
     , a.out_order_id
     , a.resource_id
     , CASE when a.resource_id RLIKE '^course' then '糖豆舞蹈私教课-月卡' else b.goods_name end as goods_name
     , a.transaction_id
     , a.price
     , a.order_state
     , a.pay_time
     , a.refund_money
     , a.created_at
     , CASE
           WHEN a.pay_way = 0 THEN '微信支付'
           WHEN a.pay_way = 1 THEN '支付宝支付'
           WHEN a.pay_way = 2 THEN 'IOS波币支付'
           WHEN a.pay_way = 3 THEN '安卓波币支付'
           WHEN a.pay_way = 4 THEN '线下支付'
           WHEN a.pay_way = 5 THEN '百度支付'
           WHEN a.pay_way = 6 THEN '微信收付通'
           WHEN a.pay_way = 14 THEN '支付宝-花呗分期'
           WHEN a.pay_way = 100 THEN '微信支付-豆豆直播'
           WHEN a.pay_way = 101 THEN '支付宝扫码'
           WHEN a.pay_way = 102 THEN '对公账户付款'
           WHEN a.pay_way = 103 THEN '拆单混合支付'
           WHEN a.pay_way = 203 THEN '微信h5支付'
           WHEN a.pay_way = 204 THEN '支付宝手机支付'
           WHEN a.pay_way = 205 THEN '支付宝花呗'
           WHEN a.pay_way = 206 THEN '微信公众号支付'
           WHEN a.pay_way = 207 THEN '余额支付'
           WHEN a.pay_way = 208 THEN '虚拟币支付'
           ELSE a.pay_way
    END AS pay_way
     , a.refund_created_at
     , a.department
     , a.user_group
     , a.parent_orderno
     , a.parent_price
FROM (
--          子订单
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
         FROM dw.tdlive_xiaoe_son_order a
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
                  FROM dw.tdlive_xiaoe_order
                  WHERE order_state IN (1, 10, 11) --订单成功的
                    AND xiaoe_order_type != '开放API导入订单'
--                      AND resource_type IN (8, 100008)
                    AND price > 0
                    AND pay_time >= '2024-12-01 00:00:00'
                    AND pay_time <= '2024-12-31 23:59:59'
                    AND parent_orderno = ''
                    AND transaction_id <> ''
              ) a
     ) a
         LEFT JOIN dw.tdlive_xiaoe_special b
                   ON a.resource_id = b.xe_id

;
