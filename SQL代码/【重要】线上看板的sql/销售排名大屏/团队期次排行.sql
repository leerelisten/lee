SELECT CONCAT(SUBSTR(goods_name, 3, 4), '期') AS goods_name_period
     , department_name
     , group_name
     , email
     , R_value_reach_rate * 100               AS conv_rate
FROM (SELECT SUBSTR(goods_name, 2, 6)                                  AS goods_name
           , department_name
           , group_name
           , MIN(email)                                                AS email
           , SUM(pay_sum_after_d4) / SUM(user_num) / AVG(goal_R_value) AS R_value_reach_rate
      FROM (SELECT dept.name                   AS department_name
                 , grp.name                    AS group_name
                 , ps.email                       email
                 , b.goods_name
                 , detail.pay_sum_after_d4
                 , a.user_num
                 , IFNULL(b.`ai_R-Squared`, 0) AS goal_R_value
            FROM (SELECT id
                       , email
                       , user_group
                       , department
                       , IF(level = 4, id, IFNULL(IFNULL(lv1, lv2), lv3)) AS leader_id
                  FROM (SELECT a.id
                             , email
                             , department
                             , user_group
                             , level
                             , IF(SUBSTRING_INDEX(privilege_level, ',', 1) = 0, NULL,
                                  SUBSTRING_INDEX(privilege_level, ',', 1)) AS                        lv1
                             , IF(SUBSTRING_INDEX(SUBSTRING_INDEX(privilege_level, ',', 2), ',', -1) = 0, NULL,
                                  SUBSTRING_INDEX(SUBSTRING_INDEX(privilege_level, ',', 2), ',', -1)) lv2
                             , IF(SUBSTRING_INDEX(privilege_level, ',', -1) = 0, NULL,
                                  SUBSTRING_INDEX(privilege_level, ',', -1))                          lv3
                        FROM tdlive.place_sales a
                                 INNER JOIN
                             tdlive.crm_projects b
                             ON a.corp_userid = b.userids
                        WHERE DATEDIFF(CURRENT_date, from_unixtime(b.created_at)) < 15) a) sl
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
                 (SELECT b.goods_name
                       , a.`ai_R-Squared`
                       , b.xe_id
                  FROM (SELECT SUBSTR(a.goods_name, 2, 6) AS good_period, goal.`ai_R-Squared`
                        FROM tdlive.xiaoe_special a
                                 LEFT JOIN tdlive.xiaoe_sale_goal_dashboard goal
                                           ON SUBSTR(a.goods_name, 2, 6) = goal.goods_name
                        WHERE a.resource_type = 6
                          AND a.goods_name LIKE '【%'
                          AND a.goods_name LIKE '%太极%'
                          AND a.goods_name RLIKE '•5天训练营$'
                          AND a.goods_name NOT RLIKE '回放|内部|测试|定金|占座|老学员'
                          AND DATEDIFF(CURRENT_TIME, a.created_at) < 90
                          AND DATEDIFF(CURRENT_TIME,
                                       CONCAT(SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                                              SUBSTR(a.goods_name, 6, 2))) > 3
                        GROUP BY SUBSTR(a.goods_name, 2, 6), goal.goal_conversion_rate
                        ORDER BY SUBSTR(a.goods_name, 2, 6) DESC
                        LIMIT 2) a
                           LEFT JOIN
                       (SELECT goods_name, xe_id, SUBSTR(goods_name, 2, 6) AS good_period
                        FROM tdlive.xiaoe_special
                        WHERE resource_type = 6
                          AND goods_name LIKE '【%'
                          AND goods_name LIKE '%太极%'
                          AND goods_name RLIKE '•5天训练营$'
                          AND goods_name NOT RLIKE '回放|内部|测试|定金|占座|老学员'
                          AND DATEDIFF(CURRENT_TIME, created_at) < 90
                          AND DATEDIFF(CURRENT_TIME,
                                       CONCAT(SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                                              SUBSTR(goods_name, 6, 2))) > 3) b
                       ON a.good_period = b.good_period) b
                 ON a.special_id = b.xe_id
                     INNER JOIN
                 (SELECT special_id, sales_id, SUM(pay_sum_after_d4) AS pay_sum_after_d4
                  FROM (SELECT a.special_id, a.sales_id, c.pay_sum_after_d4
                        FROM (SELECT member_id, special_id, sales_id, member_status, trade_state
                              FROM (SELECT *
                                    FROM tdlive.place_order
                                    WHERE special_id != ''
                                      AND sales_id > 0
                                      AND DATEDIFF(CURRENT_TIME, created_at) < 90) po
                                       INNER JOIN
                                   (SELECT id, platform, platform_section
                                    FROM tdlive.place_h5
                                    WHERE (platform != 'xiaotangsiyu'
                                        OR platform_section != '私域群活码')) h5
                                   ON po.h5_id = h5.id
                              GROUP BY member_id, special_id, sales_id, member_status, trade_state) a
                                 LEFT JOIN tdlive.xiaoe_member b
                                           ON a.member_id = b.id
                                 LEFT JOIN
                             (SELECT a.user_id
                                   , a.owner_class
                                   , SUM(IF(a.pay_time > own_info.d4_night, b.pay_sum, 0)) AS pay_sum_after_d4
                              FROM (SELECT * FROM tdlive.xiaoe_order WHERE DATEDIFF(CURRENT_TIME, created_at) < 90) a
                                       LEFT JOIN
                                   (SELECT goods_name
                                         , xe_id
                                         , SUBSTR(goods_name, 2, 6) AS good_period
                                         , CONCAT(DATE_ADD(DATE_FORMAT(STR_TO_DATE(SUBSTR(goods_name, 2, 6), '%y%m%d'),
                                                                       '%Y-%m-%d'), INTERVAL 3 DAY),
                                                  ' 21:30:00')      AS d4_night
                                    FROM tdlive.xiaoe_special
                                    WHERE resource_type = 6
                                      AND goods_name LIKE '【%'
                                      AND goods_name LIKE '%太极%'
                                      AND goods_name RLIKE '•5天训练营$'
                                      AND goods_name NOT RLIKE '回放|内部|测试|定金|占座|老学员'
                                      AND DATEDIFF(CURRENT_TIME, created_at) < 90
                                      AND DATEDIFF(CURRENT_TIME,
                                                   CONCAT(SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                                                          SUBSTR(goods_name, 6, 2))) > 3) own_info
                                   ON own_info.xe_id = a.owner_class
                                       JOIN
                                   (SELECT xe_id
                                         , CASE
                                               WHEN TRIM(goods_name) LIKE '%筑基%'
                                                   THEN IF(TRIM(goods_name) LIKE '%21天%', 999, 1980)
                                               ELSE 0 END AS pay_sum
                                    FROM tdlive.xiaoe_special
                                    WHERE goods_name NOT RLIKE '测试|定金|占座|老学员|回放'
                                      AND goods_name RLIKE '筑基|(系统课|试学课)$'
                                      AND price_high > 19900
                                      AND DATEDIFF(CURRENT_TIME, created_at) < 90
                                      AND xe_id IS NOT NULL) b
                                   ON a.resource_id = b.xe_id
                              WHERE a.resource_type IN (8, 100008)
                                AND a.order_state IN (1, 10, 11)
                                AND a.price > 0
                                AND a.xiaoe_order_type != '开放API导入订单'
                                AND a.xe_id IS NOT NULL
                                AND b.pay_sum > 0
                              GROUP BY a.user_id
                                     , a.owner_class) c
                             ON b.xe_id = c.user_id AND a.special_id = c.owner_class
                        WHERE a.member_status = 1
                          AND a.trade_state IN ('SUCCESS', 'PREPARE')) mid

                  GROUP BY special_id, sales_id) detail
                 ON a.special_id = detail.special_id AND a.sales_id = detail.sales_id
                     LEFT JOIN (SELECT * FROM tdlive.crm_department_group WHERE parentid = 0) dept
                               ON sl.department = dept.id
                     LEFT JOIN (SELECT * FROM tdlive.crm_department_group WHERE parentid > 0) grp
                               ON sl.user_group = grp.id
            WHERE sl.user_group != 0
              AND sl.user_group IS NOT NULL) result
      GROUP BY SUBSTR(goods_name, 2, 6), department_name, group_name) aaa
ORDER BY CONCAT(SUBSTR(goods_name, 3, 4), '期') DESC, R_value_reach_rate DESC;