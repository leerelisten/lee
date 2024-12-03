SELECT CONCAT(SUBSTR(goods_name_period, 1, 2), '年', SUBSTR(goods_name_period, 3, 2), '月') AS goods_name_period
     , department_name
     , group_name
     , email
     , conv_rate
FROM (SELECT SUBSTR(goods_name, 2, 4)                                                                     AS goods_name_period
           , department_name
           , group_name
           , email
           , SUM(IFNULL(pay_num, 0)) / SUM(IFNULL(user_num, 0) * IFNULL(goal_conversion_rate, 0)) * 10000 AS conv_rate
      FROM (SELECT dept.name AS department_name
                 , grp.name  AS group_name
                 , ps.email  AS email
                 , b.goods_name
                 , detail.pay_num
                 , a.user_num
                 , b.goal_conversion_rate
            FROM (SELECT id
                       , email
                       , user_group
                       , department
                       , IF(level = 4, id, IFNULL(IFNULL(lv1, lv2), lv3)) AS leader_id
                  FROM (SELECT *
                             , IF(SUBSTRING_INDEX(privilege_level, ',', 1) = 0, NULL,
                                  SUBSTRING_INDEX(privilege_level, ',', 1)) AS                        lv1
                             , IF(SUBSTRING_INDEX(SUBSTRING_INDEX(privilege_level, ',', 2), ',', -1) = 0, NULL,
                                  SUBSTRING_INDEX(SUBSTRING_INDEX(privilege_level, ',', 2), ',', -1)) lv2
                             , IF(SUBSTRING_INDEX(privilege_level, ',', -1) = 0, NULL,
                                  SUBSTRING_INDEX(privilege_level, ',', -1))                          lv3
                        FROM tdlive.place_sales) a) sl
                     LEFT JOIN
                 (SELECT id, email
                  FROM tdlive.place_sales
                  WHERE email != '') ps
                 ON sl.leader_id = ps.id
                     LEFT JOIN
                 (SELECT po.special_id, po.sales_id, COUNT(1) AS user_num
                  FROM (SELECT special_id, sales_id, h5_id
                        FROM tdlive.place_order
                        WHERE special_id != ''
                          AND member_status = 1
                          AND trade_state IN ('SUCCESS', 'PREPARE')
                          AND sales_id > 0
                          AND DATEDIFF(CURRENT_TIME, created_at) < 90) po
                           INNER JOIN (SELECT id, platform, platform_section
                                       FROM tdlive.place_h5
                                       WHERE (platform != 'xiaotangsiyu'
                                           OR platform_section != '私域群活码')) h5
                                      ON po.h5_id = h5.id
                  GROUP BY po.special_id, po.sales_id) a
                 ON sl.id = a.sales_id
                     JOIN
                 (SELECT b.goods_name, b.xe_id, b.goal_conversion_rate
                  FROM (SELECT MIN(SUBSTRING(goods_name, 2, 6))                                      AS min_good_period
                             , STR_TO_DATE(CONCAT('20', MIN(SUBSTRING(goods_name, 2, 6))), '%Y%m%d') AS period_date
                        FROM tdlive.xiaoe_special
                        WHERE resource_type = 6
                          AND goods_name LIKE '【%'
                          AND goods_name LIKE '%太极%'
                          AND goods_name LIKE '%训练营%'
                          AND goods_name NOT RLIKE '回放|内部|测试|定金|占座|老学员'
                          AND SUBSTR(goods_name, 2, 4) = SUBSTR(DATE_FORMAT(CURRENT_DATE(), '%Y%m'), 3, 4)
                        GROUP BY 1 = 1) a
                           LEFT JOIN
                       (SELECT a.goods_name, a.xe_id, goal.goal_conversion_rate
                        FROM tdlive.xiaoe_special a
                                 LEFT JOIN tdlive.xiaoe_sale_goal_dashboard goal
                                           ON SUBSTR(a.goods_name, 2, 6) = goal.goods_name
                        WHERE a.resource_type = 6
                          AND a.goods_name LIKE '【%'
                          AND a.goods_name LIKE '%太极%'
                          AND a.goods_name LIKE '%训练营%'
                          AND a.goods_name NOT RLIKE '回放|内部|测试|定金|占座|老学员') b
                       ON 1 = 1
                  WHERE SUBSTR(b.goods_name, 2, 4) = IF(DATEDIFF(CURRENT_TIME, a.period_date) >= 4,
                                                        SUBSTR(a.min_good_period, 1, 4),
                                                        DATE_FORMAT(DATE_SUB(a.period_date, INTERVAL 1 MONTH), '%y%m'))) b
                 ON a.special_id = b.xe_id
                     INNER JOIN
                 (SELECT special_id, sales_id, SUM(pay_num) AS pay_num
                  FROM (SELECT a.member_id, a.special_id, a.sales_id, c.pay_num
                        FROM (SELECT member_id, special_id, sales_id, member_status, trade_state
                              FROM (SELECT *
                                    FROM tdlive.place_order
                                    WHERE special_id != ''
                                      AND sales_id > 0
                                      AND DATEDIFF(CURRENT_TIME, pay_time) < 90) po
                                       INNER JOIN
                                   (SELECT id, platform, platform_section
                                    FROM tdlive.place_h5
                                    WHERE (platform != 'xiaotangsiyu'
                                        OR platform_section != '私域群活码')) h5
                                   ON po.h5_id = h5.id
                              GROUP BY member_id, special_id, sales_id, member_status, trade_state) a
                                 LEFT JOIN tdlive.xiaoe_member b
                                           ON a.member_id = b.id
                                 INNER JOIN
                             (SELECT a.user_id
                                   , a.owner_class
                                   , SUM(pay_num) pay_num
                              FROM (SELECT * FROM tdlive.xiaoe_order WHERE DATEDIFF(CURRENT_TIME, created_at) < 90) a
                                       JOIN
                                   (SELECT xe_id
                                         , CASE
                                               WHEN TRIM(goods_name) LIKE '%筑基%'
                                                   THEN IF(TRIM(goods_name) LIKE '%21天%', 0.5, 1.0)
                                               WHEN TRIM(goods_name) LIKE '%焕活养生%' THEN 1.0
                                               WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN 1.0
                                               WHEN TRIM(goods_name) RLIKE '系统课$|形韵课' THEN 1.0
                                               WHEN TRIM(goods_name) RLIKE '试学课$' THEN 0.25
                                               ELSE 0.0 END AS pay_num
                                    FROM tdlive.xiaoe_special
                                    WHERE goods_name NOT RLIKE '测试|定金|占座|老学员|回放'
                                      AND goods_name RLIKE '筑基|焕活养生|瑜伽|形韵课|(系统课|试学课)$'
                                      AND price_high > 19900
                                      AND DATEDIFF(CURRENT_TIME, created_at) < 90
                                      AND xe_id IS NOT NULL) b
                                   ON a.resource_id = b.xe_id
                              WHERE resource_type IN (8, 100008)
                                AND order_state IN (1, 10, 11)
                                AND price > 0
                                AND xiaoe_order_type != '开放API导入订单'
                              GROUP BY a.user_id
                                     , a.owner_class) c
                             ON b.xe_id = c.user_id AND a.special_id = c.owner_class
                        WHERE a.member_status = 1
                          AND a.trade_state IN ('SUCCESS', 'PREPARE')) mid
                  GROUP BY special_id, sales_id) detail
                 ON a.special_id = detail.special_id AND a.sales_id = detail.sales_id
                     INNER JOIN (SELECT *
                                 FROM tdlive.crm_department_group
                                 WHERE parentid = 0
                                   AND id IN (400, 500, 800)) dept
                                ON sl.department = dept.id
                     LEFT JOIN (SELECT * FROM tdlive.crm_department_group WHERE parentid > 0) grp
                               ON sl.user_group = grp.id
            WHERE sl.email NOT IN (
                                   'heyongchao@tangdou.com',
                                   'caoxiaochen@tangdou.com',
                                   'heyujia@tangdou.com'
                )
              AND dept.name NOT IN ('销售X部', '私域部门')
              AND sl.user_group != 0
              AND sl.user_group IS NOT NULL) bbb
      GROUP BY SUBSTR(goods_name, 2, 4), department_name, group_name, email) aaa
ORDER BY conv_rate
        DESC
LIMIT 3;