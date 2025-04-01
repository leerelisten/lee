DROP TABLE IF EXISTS temp.result;
CREATE TABLE temp.result AS
SELECT usr.member_id
     , usr.cat
     , usr.created_at
     , usr.goods_name
     , usr.xe_id
     , usr.ad_department
     , usr.platform_name
     , usr.pos
     , usr.ifbuy
     , usr.pay_sum
     , NVL(q1.sex, q2.sex)               AS sex
     , NVL(q1.age, q2.age)               AS age
     , NVL(q1.address, q2.address)       AS address
     , NVL(q1.city_level, q2.city_level) AS city_level
     , NVL(q1.work, q2.work)             AS work
FROM (SELECT *
      FROM wuhan_hive.dw.dws_sale_camping_user_day
      WHERE dt = '2025-03-31'
        AND SUBSTR(created_at, 1, 7) IN ('2025-02', '2025-03')) usr
         LEFT JOIN
     (SELECT *
      FROM wuhan_hive.dw.dws_sale_questionnaire_day
      WHERE dt = '2025-03-31'
        AND TRIM(SUBSTRING_INDEX(xe_id, '_', 1)) = 'm') q1
     ON usr.member_id = TRIM(SUBSTRING_INDEX(q1.xe_id, '_', -1))
         AND usr.cat = q1.form_cat
         LEFT JOIN
     (SELECT *
      FROM wuhan_hive.dw.dws_sale_questionnaire_day
      WHERE dt = '2025-03-31'
        AND TRIM(SUBSTRING_INDEX(xe_id, '_', 1)) = 'u') q2
     ON usr.xe_id = q2.xe_id
         AND usr.cat = q2.form_cat
WHERE (q1.xe_id IS NOT NULL)
   OR (q2.xe_Id IS NOT NULL);


SELECT member_id
     , cat as `品类`
     , created_at as `填写表单时间`
     , goods_name as `期次`
     , xe_id as `小鹅通ID`
     , ad_department as `投放部门`
     , platform_name as `渠道`
     , pos as `版位`
     , if(ifbuy=1,'是','否') as  `是否购买`
     , pay_sum as  `下单额`
     , sex as  `问卷-性别`
     , age as  `问卷-年龄`
     , address as  `问卷-地址`
     , city_level as  `问卷-城市等级`
     , work as  `问卷-工作`
FROM temp.result