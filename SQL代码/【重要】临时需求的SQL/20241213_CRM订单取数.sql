
SELECT DISTINCT t1.*,
                t2.pay_num,
                t2.pay_sum,
                dept.name AS department_name,
                grp.name  AS group_name,
                t5.sales_id,
                t5.sale_name,
                t5.platform,
                t5.pos

FROM (
         #获取期次
         SELECT t1.*,
                goods_period
         FROM (
                  SELECT *
                  FROM tdlive.xiaoe_order
                  WHERE order_state IN (1, 10, 11) #订单成功的
                    AND xiaoe_order_type != '开放API导入订单'
                    AND resource_type IN (8, 100008)
                    AND price > 0
              ) t1
                  LEFT JOIN
              (
                  SELECT *
                  FROM (
                           SELECT *,
                                  CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                                         SUBSTR(goods_name, 6, 2)) AS goods_period
                           FROM tdlive.xiaoe_special
                           WHERE goods_name NOT LIKE '%测试%'
                             AND sale_at > '2024-11-20 00:00:00'
                       ) a
                  WHERE goods_period RLIKE '.*[0-9]$'
#                     AND goods_period IN ('2024-12-01', '2024-12-03')
                    AND goods_period = '2024-12-09'  --期次 有需要调整
              ) t2
              ON t1.owner_class = t2.xe_id
         WHERE goods_period <> ''
     ) t1
         LEFT JOIN
     (
         #获取订单金额和系数
         SELECT a.user_id
              , a.owner_class
              , SUM(pay_num)    pay_num
              , SUM(pay_sum) AS pay_sum
         FROM (SELECT * FROM tdlive.xiaoe_order WHERE DATEDIFF(CURRENT_TIME, created_at) < 90) a
                  JOIN
              (
                  SELECT t1.xe_id
                       , t1.goods_name
                       , SUBSTR(t1.goods_name, 2, 6)                                     AS goods_name_period
                       , CASE
                             WHEN TRIM(goods_name) LIKE '%筑基%' THEN '太极'
                             WHEN TRIM(goods_name) LIKE '%柔骨活血武当八段锦%' THEN '太极'
                             WHEN TRIM(goods_name) LIKE '%焕活养生%' THEN '养生'
                             WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
                             WHEN TRIM(goods_name) LIKE '%变美%' THEN '中医变美'
                             WHEN TRIM(goods_name) RLIKE '(系统课|试学课)$|形韵课' THEN '古典舞' END AS cat
                       , IFNULL(t3.order_coefficient, 0)                                 AS pay_num
                       , IFNULL(t3.order_amount, 0)                                      AS pay_sum

                  FROM (
                           SELECT *
                           FROM tdlive.xiaoe_special
                           WHERE goods_name NOT RLIKE '测试|定金|占座|老学员|回放'
                             AND goods_name RLIKE '筑基|焕活养生|瑜伽|变美|形韵课|(系统课|试学课)$'
                             AND is_deleted = 0
                             AND price_high > 19900
                       ) t1
                           LEFT JOIN
                       (
                           SELECT id
                                , xe_app_id
                                , creator_id
                                , title
                                , resource_id
                                , created_at
                                , updated_at
                                , type
                           FROM tdlive.xiaoe_class
                       ) t2
                       ON t1.xe_id = t2.resource_id
                           LEFT JOIN
                       (
                           --              商品类型表
                           SELECT id
                                , order_coefficient
                                , order_amount
                           FROM tdlive.crm_product_types
                       ) t3
                       ON t2.type = t3.id
                  WHERE t1.xe_id IS NOT NULL
              ) b
              ON a.resource_id = b.xe_id
         WHERE a.resource_type IN (8, 100008)
           AND a.order_state IN (1, 10, 11)
           AND a.price > 0
           AND a.xiaoe_order_type != '开放API导入订单'
           AND a.xe_id IS NOT NULL
           AND b.pay_num > 0
         GROUP BY a.user_id
                , a.owner_class
     ) t2
     ON t1.owner_class = t2.owner_class
         AND t1.user_id = t2.user_id
         LEFT JOIN (SELECT * FROM tdlive.crm_department_group WHERE parentid = 0) dept
                   ON t1.department = dept.id
         LEFT JOIN (SELECT * FROM tdlive.crm_department_group WHERE parentid > 0) grp
                   ON t1.user_group = grp.id
         LEFT JOIN
     (
         #获取sale_id 版位
         SELECT a.*,
                b.xe_id,
                c.platform_section AS pos,
                d.name             AS sale_name

         FROM (SELECT *
               FROM tdlive.place_order
               WHERE special_id != ''
                 AND sales_id > 0
                 AND member_status = 1
                 AND trade_state IN ('SUCCESS', 'PREPARE')
              ) a
                  JOIN
              (
                  SELECT *
                  FROM tdlive.xiaoe_member
              ) b
              ON a.member_id = b.id
                  LEFT JOIN tdlive.dim_place_h5 c
                            ON a.h5_id = c.h5_id
                  LEFT JOIN tdlive.place_sales d
                            ON a.sales_id = d.id
     ) t5
     ON t1.user_id = t5.xe_id
         AND t1.owner_class = t5.special_id
;

