SELECT
    *
from (
         SELECT goods_name
              , SUBSTR(created_at, 1, 13) AS hours
              , platform_name
              , pos
              , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                         NULL))           AS user_num     -- 例子数
              , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                         first_pay_time <> '', member_id,
                         NULL))           AS pay_user_num -- 例子数
              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num,
                       0))                AS pay_num      -- 正价课订单数
              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                       0))                AS pay_sum      -- 正价课GMV
         FROM dw.dws_sale_camping_user_day
         WHERE dt = '2024-12-24'
           AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                              SUBSTR(goods_name, 6, 2))) BETWEEN '2024-10-01' AND '2024-12-25'
           AND goods_name LIKE '%训练营%'
         GROUP BY goods_name
                , SUBSTR(created_at, 1, 13)
                , platform_name
                , pos
     )a
where user_num > 0  --剔除例子数为0 的数据

;

