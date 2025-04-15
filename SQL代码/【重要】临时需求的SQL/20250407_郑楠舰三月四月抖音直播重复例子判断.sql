-- 需求：抖音直播的3月、2月分别整月即可，历史重复、当月跨直播间重复、当月同直播间重复，数量、占比、D4 ROI、D8 ROI

-- 在一个月内，用户张三
-- 第1次进入 直播间A
-- 第2次进入 直播间A
-- 第3次进入 直播间B
-- 第4次进入 直播间A
-- 第5次进入 直播间C

-- 像这种情况，当月跨直播间重复我算第3次，第5次
-- 当月同直播间重复，我算第2次，第4次

-- 2-3月抖音直播消耗
DROP TABLE IF EXISTS douyin_live_consume;
CREATE TEMPORARY TABLE douyin_live_consume AS
SELECT SUBSTR(d_date, 1, 7) AS consume_month
     , SUM(cost)            AS cost
     , SUM(cost_real)       AS cost_real
FROM da.da_course_daily_cost_by_adid
WHERE dt = DATE_SUB(CURRENT_DATE, 1)
  AND cat = '太极'
  AND pos IN (
              '头条直播付费流', '本地推直播', '头条直播免费流'
    )
  AND SUBSTR(d_date, 1, 7) BETWEEN '2025-02' AND '2025-03'
GROUP BY SUBSTR(d_date, 1, 7);


-- 2-3月抖音直播例子
DROP TABLE IF EXISTS camping_user;
CREATE TEMPORARY TABLE camping_user AS
SELECT a.*
     , SUBSTR(TO_DATE(created_at), 1, 7) AS goods_month
     , b.host_name                       AS zhubo
     , b.group_name
FROM (SELECT *
      FROM dw.dws_sale_camping_user_day
      WHERE dt = DATE_SUB(CURRENT_DATE, 1)
        AND cat = '太极'
        AND is_abroad = '国内'
        AND goods_name RLIKE '5天训练营'
        AND pos IN (
                    '头条直播付费流', '本地推直播', '头条直播免费流'
          )
        AND member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
        AND SUBSTR(TO_DATE(created_at), 1, 7) BETWEEN '2025-02' AND '2025-03') a
         LEFT JOIN
     (SELECT *
      FROM ods.ods_douyin_live_h5
      WHERE dt = DATE_SUB(CURRENT_DATE, 1)) b
     ON a.h5_id = b.h5_id;

-- 历史用户
DROP TABLE IF EXISTS camping_user_his;
CREATE TEMPORARY TABLE camping_user_his AS
SELECT a.*
     , SUBSTR(goods_name, 2, 4) AS goods_month
     , b.group_name
     , b.host_name              AS zhubo
FROM (SELECT *
      FROM dw.dws_sale_camping_user_day
      WHERE dt = DATE_SUB(CURRENT_DATE, 1)
        AND cat = '太极'
        AND is_abroad = '国内'
        AND goods_name RLIKE '5天训练营'
        AND member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0) a
         LEFT JOIN
     (SELECT *
      FROM ods.ods_douyin_live_h5
      WHERE dt = DATE_SUB(CURRENT_DATE, 1)) b
     ON a.h5_id = b.h5_id;


-- 历史重复
DROP TABLE IF EXISTS history_user_repeat;
CREATE TEMPORARY TABLE history_user_repeat AS
SELECT member_id AS oldid
     , goods_name
FROM (SELECT member_id
           , goods_name
           , created_at
           , cat
           , UNIX_TIMESTAMP(created_at) -
             UNIX_TIMESTAMP(LAG(created_at)
                                OVER (PARTITION BY member_id,cat ORDER BY created_at ASC)) AS timediff
      FROM camping_user) t
WHERE timediff > 0
GROUP BY member_id, goods_name;

-- 当月同直播间重复
DROP TABLE IF EXISTS same_live_room_repeat;
CREATE TEMPORARY TABLE same_live_room_repeat AS
SELECT member_id AS oldid
     , goods_name
FROM (SELECT member_id
           , goods_month
           , goods_name
           , UNIX_TIMESTAMP(created_at) -
             UNIX_TIMESTAMP(LAG(created_at)
                                OVER (PARTITION BY goods_month,member_id,zhubo ORDER BY created_at ASC)) AS timediff
      FROM camping_user) t
WHERE timediff > 0
GROUP BY member_id, goods_name;

-- 跨直播间重复
DROP TABLE IF EXISTS diff_live_room_repeat;
CREATE TEMPORARY TABLE diff_live_room_repeat AS
SELECT goods_month
     , member_id
     , zhubo
FROM (SELECT member_id
           , goods_month
           , zhubo
           , UNIX_TIMESTAMP(created_at) -
             UNIX_TIMESTAMP(LAG(created_at)
                                OVER (PARTITION BY goods_month,member_id ORDER BY created_at ASC)) AS timediff
      FROM (SELECT goods_month
                 , member_id
                 , zhubo
                 , created_at
                 , ROW_NUMBER() OVER (PARTITION BY goods_month,member_id,zhubo ORDER BY created_at ASC) AS rn
            FROM camping_user) a
      WHERE rn = 1) t
WHERE timediff > 0
GROUP BY goods_month, member_id, zhubo;


-- 按月汇总统计
DROP TABLE IF EXISTS result;
CREATE TEMPORARY TABLE result AS
SELECT usr.goods_month
     , csm.cost
     , csm.cost_real
     , usr.user_num
     , usr.history_user_repeat
     , usr.same_live_room_repeat
     , usr.diff_live_room_repeat
     , usr.pay_sum_d4
     , usr.pay_sum_d8
FROM (SELECT goods_month
           , COUNT(1)                   AS user_num
           , SUM(history_user_repeat)   AS history_user_repeat
           , SUM(same_live_room_repeat) AS same_live_room_repeat
           , SUM(diff_live_room_repeat) AS diff_live_room_repeat
           , SUM(pay_sum_d4)            AS pay_sum_d4
           , SUM(pay_sum_d8)            AS pay_sum_d8
      FROM (SELECT a.member_id
                 , a.goods_month
                 , a.goods_name
                 , a.pay_sum_d4
                 , a.pay_sum_d8
                 , IF(b.oldid IS NOT NULL, 1, 0)     AS history_user_repeat
                 , IF(c.oldid IS NOT NULL, 1, 0)     AS same_live_room_repeat
                 , IF(d.member_id IS NOT NULL, 1, 0) AS diff_live_room_repeat
            FROM camping_user a
                     LEFT JOIN
                 history_user_repeat b
                 ON a.member_id = b.oldid
                     AND a.goods_name = b.goods_name
                     LEFT JOIN
                 same_live_room_repeat c
                 ON a.member_id = c.oldid
                     AND a.goods_name = c.goods_name
                     LEFT JOIN
                 diff_live_room_repeat d
                 ON a.goods_month = d.goods_month
                     AND a.member_id = d.member_id
                     AND a.zhubo = d.zhubo) a
      GROUP BY goods_month) usr
         LEFT JOIN
     douyin_live_consume csm
     ON usr.goods_month = csm.consume_month;

SELECT goods_month           AS `投放月份`
     , cost                  AS `消耗`
     , cost_real             AS `真实消耗`
     , user_num              AS `例子数`
     , history_user_repeat   AS `历史重复例子数`
     , same_live_room_repeat AS `当月同直播间重复例子数`
     , diff_live_room_repeat AS `当月跨直播间重复例子数`
     , pay_sum_d4            AS `D4 GMV`
     , pay_sum_d8            AS `D8 GMV`
FROM result;


-- 按组和主播统计
DROP TABLE IF EXISTS result_2;
CREATE TEMPORARY TABLE result_2 AS
SELECT usr.goods_month
     , usr.group_name
     , usr.zhubo
     , csm.cost
     , csm.cost_real
     , usr.user_num
     , usr.history_user_repeat
     , usr.same_live_room_repeat
     , usr.diff_live_room_repeat
     , usr.pay_sum_d4
     , usr.pay_sum_d8
FROM (SELECT goods_month
           , group_name
           , zhubo
           , COUNT(1)                   AS user_num
           , SUM(history_user_repeat)   AS history_user_repeat
           , SUM(same_live_room_repeat) AS same_live_room_repeat
           , SUM(diff_live_room_repeat) AS diff_live_room_repeat
           , SUM(pay_sum_d4)            AS pay_sum_d4
           , SUM(pay_sum_d8)            AS pay_sum_d8
      FROM (SELECT a.member_id
                 , a.goods_month
                 , a.goods_name
                 , a.group_name
                 , a.zhubo
                 , a.pay_sum_d4
                 , a.pay_sum_d8
                 , IF(b.oldid IS NOT NULL, 1, 0)     AS history_user_repeat
                 , IF(c.oldid IS NOT NULL, 1, 0)     AS same_live_room_repeat
                 , IF(d.member_id IS NOT NULL, 1, 0) AS diff_live_room_repeat
            FROM camping_user a
                     LEFT JOIN
                 history_user_repeat b
                 ON a.member_id = b.oldid
                     AND a.goods_name = b.goods_name
                     LEFT JOIN
                 same_live_room_repeat c
                 ON a.member_id = c.oldid
                     AND a.goods_name = c.goods_name
                     LEFT JOIN
                 diff_live_room_repeat d
                 ON a.goods_month = d.goods_month
                     AND a.member_id = d.member_id
                     AND a.zhubo = d.zhubo) a
      GROUP BY goods_month, group_name, zhubo) usr
         LEFT JOIN
     douyin_live_consume csm
     ON usr.goods_month = csm.consume_month;

SELECT goods_month           AS `投放月份`
     , group_name            AS `组别`
     , zhubo                 AS `主播名`
     , cost                  AS `消耗`
     , cost_real             AS `真实消耗`
     , user_num              AS `例子数`
     , history_user_repeat   AS `历史重复例子数`
     , same_live_room_repeat AS `当月同直播间重复例子数`
     , diff_live_room_repeat AS `当月跨直播间重复例子数`
     , pay_sum_d4            AS `D4 GMV`
     , pay_sum_d8            AS `D8 GMV`
FROM result_2;
