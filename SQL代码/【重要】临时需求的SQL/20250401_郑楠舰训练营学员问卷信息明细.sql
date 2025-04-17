-- 25.04.17 新增问卷 的部分字段
SELECT member_id
     , cat                       AS `品类`
     , created_at                AS `填写表单时间`
     , goods_name                AS `期次`
     , xe_id                     AS `小鹅通ID`
     , ad_department             AS `投放部门`
     , platform_name             AS `渠道`
     , pos                       AS `版位`
     , IF(ifbuy = 1, '是', '否') AS `是否购买`
     , pay_sum                   AS `下单额`
     , sex                       AS `问卷-性别`
     , age                       AS `问卷-年龄`
     , address                   AS `问卷-地址`
     , city_level                AS `问卷-城市等级`
     , work                      AS `问卷-工作`
     , taiji_exp                 AS `问卷-报名历史`
     , taiji_basic               AS `问卷-学习基础`
     , taiji_hope                AS `问卷-核心问题`
     , taiji_cause               AS `问卷-学习原因`
     , taiji_interest            AS `问卷-兴趣度`
     , taiji_influence           AS `问卷-紧迫度`
FROM (SELECT usr.member_id
           , usr.cat
           , usr.created_at
           , usr.goods_name
           , usr.xe_id
           , usr.ad_department
           , usr.platform_name
           , usr.pos
           , usr.ifbuy
           , usr.pay_sum
           , NVL(q1.sex, q2.sex)                         AS sex
           , NVL(q1.age, q2.age)                         AS age
           , NVL(q1.address, q2.address)                 AS address
           , NVL(q1.work, q2.work)                       AS work
           , NVL(q1.city_level, q2.city_level)           AS city_level
           , NVL(q1.taiji_exp, q2.taiji_exp)             AS taiji_exp
           , NVL(q1.taiji_basic, q2.taiji_basic)         AS taiji_basic
           , NVL(q1.taiji_hope, q2.taiji_hope)           AS taiji_hope
           , NVL(q1.taiji_cause, q2.taiji_cause)         AS taiji_cause
           , NVL(q1.taiji_interest, q2.taiji_interest)   AS taiji_interest
           , NVL(q1.taiji_influence, q2.taiji_influence) AS taiji_influence
      FROM (SELECT *
            FROM wuhan_hive.dw.dws_sale_camping_user_day
            WHERE dt = '2025-04-16'
              AND SUBSTR(created_at, 1, 7) IN ('2025-02', '2025-03')) usr
               LEFT JOIN
           (SELECT *
            FROM wuhan_hive.dw.dws_sale_questionnaire_day
            WHERE dt = '2025-04-16'
              AND TRIM(SUBSTRING_INDEX(xe_id, '_', 1)) = 'm') q1
           ON usr.member_id = TRIM(SUBSTRING_INDEX(q1.xe_id, '_', -1))
               AND usr.cat = q1.form_cat
               LEFT JOIN
           (SELECT *
            FROM wuhan_hive.dw.dws_sale_questionnaire_day
            WHERE dt = '2025-04-16'
              AND TRIM(SUBSTRING_INDEX(xe_id, '_', 1)) = 'u') q2
           ON usr.xe_id = q2.xe_id
               AND usr.cat = q2.form_cat
      WHERE (q1.xe_id IS NOT NULL)
         OR (q2.xe_Id IS NOT NULL)) aa