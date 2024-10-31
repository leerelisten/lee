CREATE EXTERNAL TABLE IF NOT EXISTS dw.dws_sale_buy_course_day
(
    `user_id`     string COMMENT '用户id',
    `owner_class` string COMMENT '小鹅通id',
    `pay_num`     decimal(22, 2) COMMENT '正价课订单数',
    `pay_sum`     bigint COMMENT '正价课GMV单位'
)
    COMMENT '训练营学员购买正价课情况'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/olap/db/dws_sale_buy_course_day/';



INSERT OVERWRITE TABLE dw.dws_sale_buy_course_day PARTITION (dt = '${datebuf}')
SELECT od.user_id
     , od.owner_class
     , SUM(pg.unit_pay_num) AS pay_num
     , SUM(pg.unit_pay_sum) AS pay_sum
FROM (SELECT *
      FROM dw.tdlive_xiaoe_order_dt
      WHERE dt = '${datebuf}'
        AND TO_DATE(pay_time) <= '${datebuf}'
        AND resource_type IN (8, 100008)
        AND order_state IN (1, 10, 11)
        AND xiaoe_order_type != '开放API导入订单'
        AND price > 0 -- eg:用户A买课给用户B，用户B领课会生成0元订单，所以要限制正价课订单的支付金额>0
     ) od
         INNER JOIN
     dw.dws_xiaoe_periods_goods_day pg
     ON od.resource_id = pg.xe_id
WHERE pg.xe_id IS NOT NULL
GROUP BY od.user_id
       , od.owner_class;