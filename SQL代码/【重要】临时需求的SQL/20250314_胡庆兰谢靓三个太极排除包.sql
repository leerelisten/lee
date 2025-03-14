-- 过去30天购买太极训练营
SELECT MD5(b.mobile)
FROM (SELECT member_id
      FROM wuhan_hive.dw.dwd_xt_user
      WHERE dt = '2025-03-13'
        AND member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
        AND goods_name RLIKE '太极养生'
        AND created_at >= DATE_ADD('2025-03-13', -30)
      GROUP BY member_id) a
         LEFT JOIN
     mysql_tdlive.tdlive.place_member b
     ON a.member_id = b.id
WHERE b.mobile != '';

-- 过去14天购买太极训练营
SELECT MD5(b.mobile)
FROM (SELECT member_id
      FROM wuhan_hive.dw.dwd_xt_user
      WHERE dt = '2025-03-13'
        AND member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
        AND goods_name RLIKE '太极养生'
        AND created_at >= DATE_ADD('2025-03-13', -14)
      GROUP BY member_id) a
         LEFT JOIN
     mysql_tdlive.tdlive.place_member b
     ON a.member_id = b.id
WHERE b.mobile != '';


-- 历史购买两次以上训练营用户
SELECT MD5(b.mobile)
FROM (SELECT member_id
      FROM wuhan_hive.dw.dwd_xt_user
      WHERE dt = '2025-03-13'
        AND member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
        AND goods_name RLIKE '太极养生'
      GROUP BY member_id
      HAVING COUNT(1) > 1) a
         LEFT JOIN
     mysql_tdlive.tdlive.place_member b
     ON a.member_id = b.id
WHERE b.mobile != '';