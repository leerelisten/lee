SELECT SUBSTR(d_date, 1, 7)                                        AS d_month
     , platform_name
     , province_city                                               AS portrait
     , COUNT(member_id)                                            AS user_nem
     , SUM(num_999)                                                AS num_999
     , SUM(num_1980)                                               AS num_1980
     , CONCAT(NVL(round(SUM(num_999) / COUNT(member_id) * 100,2), 0), '%')  AS conv_rate_999
     , CONCAT(NVL(round(SUM(num_1980) / COUNT(member_id) * 100,2), 0), '%') AS conv_rate_1980
FROM (SELECT *
           , CASE
                 WHEN INSTR(address, '州') IN (2, 5) THEN REGEXP_EXTRACT(address, '([^市]+)(?:[市])?', 0)
                 ELSE REGEXP_EXTRACT(address, '([^市州]+)(?:[市州])?', 0) END AS province_city
           , IF(pay_num = '0.5' AND pay_sum = '999', 0.5, 0)              AS num_999
           , IF(pay_num = '1' AND pay_sum = '1980', 1, 0)                 AS num_1980

      FROM app.c_app_course_xt_user_profile
      WHERE dt = DATE_SUB(CURRENT_DATE, 1)
        AND goods_name <> ''
        AND ad_department IN ('信息流二部')
        AND platform_name IN ('腾讯', '百度')
        AND d_date >= '2025-04-01 00:00:00'
        AND cat = '太极'
     ) t
GROUP BY SUBSTR(d_date, 1, 7)
       , platform_name
       , province_city
;