CREATE TEMPORARY TABLE feibiao_user AS
SELECT member_id
     , h5_id
     , platform_name
     , pos
     , created_at
     , ROW_NUMBER() OVER (PARTITION BY member_id ORDER BY created_at DESC) AS rn
FROM dw.dwd_xt_user
WHERE dt = DATE_SUB(CURRENT_DATE, 1)
  AND created_at < FLOOR_MONTH(CURRENT_TIMESTAMP)
  AND platform_name = '非标'
  AND member_status = 1
  AND trade_state IN ('SUCCESS', 'PREPARE')
  AND sales_id > 0;

CREATE TEMPORARY TABLE this_time AS
SELECT *
FROM feibiao_user
WHERE SUBSTR(created_at, 1, 7) = DATE_FORMAT(ADD_MONTHS(CURRENT_DATE, -1), 'yyMM')
  AND rn = 1;

CREATE TEMPORARY TABLE last_time AS
SELECT member_id, created_at
FROM feibiao_user
WHERE rn = 2;

DROP TABLE result;
CREATE TEMPORARY TABLE result AS
SELECT a.member_id
     , a.h5_id
     , a.platform_name
     , a.pos
     , a.created_at
     , b.created_at       AS created_at_before
     , IF(UNIX_TIMESTAMP(a.created_at) - UNIX_TIMESTAMP(b.created_at) <= 30 * 24 * 3600, '30天内重复',
          '30天内未重复') AS is_repeat
FROM this_time a
         LEFT JOIN last_time b
                   ON a.member_id = b.member_id;

SELECT member_id         AS `用户ID`
     , h5_id
     , platform_name     AS `渠道`
     , pos               AS `版位`
     , created_at        AS `领课时间`
     , created_at_before AS `上一次领课时间`
     , is_repeat         AS `30天内是否重复`
FROM result;