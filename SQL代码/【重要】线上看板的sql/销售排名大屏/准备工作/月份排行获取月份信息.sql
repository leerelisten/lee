-- 逻辑：如果当天是这个月第一期的4天或以后，则显示这个月的，否则显示上个月的

SELECT b.goods_name, b.xe_id
FROM (SELECT MIN(SUBSTRING(goods_name, 2, 6))                                 AS min_good_period
           , STR_TO_DATE(CONCAT('20', SUBSTRING(goods_name, 2, 6)), '%Y%m%d') AS period_date
      FROM tdlive.xiaoe_special
      WHERE resource_type = 6
        AND goods_name LIKE '【%'
        AND goods_name LIKE '%太极%'
        AND goods_name LIKE '%训练营%'
        AND goods_name NOT RLIKE '回放|内部|测试|定金|占座|老学员'
        AND SUBSTR(goods_name, 2, 4) = SUBSTR(DATE_FORMAT(CURRENT_DATE(), '%Y%m'), 3, 4)) a
         LEFT JOIN
     (SELECT goods_name, xe_id
      FROM tdlive.xiaoe_special
      WHERE resource_type = 6
        AND goods_name LIKE '【%'
        AND goods_name LIKE '%太极%'
        AND goods_name LIKE '%训练营%'
        AND goods_name NOT RLIKE '回放|内部|测试|定金|占座|老学员') b
     ON 1 = 1
WHERE SUBSTR(b.goods_name, 2, 4) = IF(DATEDIFF(current_time, a.period_date) >= 4,
                                      SUBSTR(a.min_good_period, 1, 4),
                                      DATE_FORMAT(DATE_SUB(a.period_date, INTERVAL 1 MONTH), '%y%m'));