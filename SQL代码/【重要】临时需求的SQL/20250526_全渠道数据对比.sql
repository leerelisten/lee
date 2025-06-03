SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;
set hive.execution.engine = tez;


-- DROP TABLE IF EXISTS sale_people_info;
-- CREATE TABLE sale_people_info AS
-- SELECT a.goods_name
--      , a.sale_name
--      , a.sales_id
--      , c.special_id
-- FROM (
--          SELECT DISTINCT t1.goods_name
--                        , t2.clean_name sale_name
--                        , t2.id as      sales_id
--          FROM (
--                   SELECT *
--                   FROM temp.fenghao0516
--                   WHERE goods_name NOT IN ('所属期次', '期次')
--               ) t1
--          LEFT JOIN dwd.dwd_place_sales t2
--          ON t1.sale_id = t2.clean_name
-- --          WHERE t2.id NOT IN (
-- -- --           有些账户名会对应多个id 找相关负责人确定封号id       剔除乐学互娱账户
-- --                              1938, 1249, 845, 2600, 1943, 110, 1944, 348, 2462, 2588, 1941, 1511, 2132, 2780, 2627,
-- --                              2381, 2820, 2641, 2655, 2656, 2773, 2721, 2726, 2727, 2724, 2345, 2681, 2457, 2671, 2729,
-- --                              2624, 2756, 2720
-- --              )
--      ) a
-- LEFT JOIN
-- (
--     --取期次信息
--     SELECT goods_name
--          , CONCAT(SUBSTR(goods_name, 2, 2), SUBSTR(goods_name, 4, 2),
--                   SUBSTR(goods_name, 6, 2)) AS goods_period
--          , special_id
--     FROM dws.dws_sale_camping_user_day
--     WHERE dt >= '2025-05-01'
--       and dt <= '2025-05-28'
--       and to_date(dt) = date_add(TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
--                          SUBSTR(goods_name, 6, 2))),3)
--       AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
--                          SUBSTR(goods_name, 6, 2))) >= '2025-05-01'
--       AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
--                          SUBSTR(goods_name, 6, 2))) <= '2025-05-28'
--       AND goods_name RLIKE '5天训练营'
--       AND goods_name RLIKE '太极养生功'
--     GROUP BY goods_name, CONCAT(SUBSTR(goods_name, 2, 2), SUBSTR(goods_name, 4, 2),
--                                 SUBSTR(goods_name, 6, 2))
--            , special_id
-- ) c
-- ON a.goods_name = c.goods_period
-- union all
-- select b.goods_name
--      , c.clean_name
--      , a.takeover_sales_id
--      , a.special_id
-- from ods.ods_crm_project_inherit_record a
-- left join dwd.dwd_xiaoe_special b
-- on a.special_id = b.special_id
-- left join dwd.dwd_place_sales c
-- on a.takeover_sales_id = c.id
-- ;
--
--
-- -- SELECT *
-- -- FROM sale_people_info;
-- --训练营订单和封号数据匹配
-- DROP TABLE IF EXISTS place_order_fenghao1;
-- CREATE TABLE place_order_fenghao1 AS
-- SELECT a.special_id
--      , a.member_id
--      , a.sales_id
-- FROM (
--          SELECT *
--          FROM (
--                   select *, ROW_NUMBER() OVER (PARTITION BY member_id,special_id,sales_id ORDER BY dt ASC) AS rn
--                   from (
--                            SELECT special_id
--                                 , sales_id
--                                 , member_id
--                                 , dt
--                            FROM dw.tdlive_place_order_dt
--                            WHERE dt >= '2025-02-22'
--                              and dt <= '2025-03-10'
--                              AND TO_DATE(created_at) >= '2025-02-22'
--                              AND TO_DATE(created_at) < '2025-03-11'
--                            union all
--                            select special_id
--                                 , sales_id
--                                 , member_id
--                                 , dt
--                            from dwd.dwd_place_order_dt
--                            where dt >= '2025-03-11'
--                              and dt <= '2025-06-01'
--                              and TO_DATE(created_at) >= '2025-03-11'
--                              AND TO_DATE(created_at) < '2025-05-27'
--                        ) tmp
--               ) a
--          WHERE rn = 1
--      ) a
-- JOIN sale_people_info b
-- ON a.special_id = b.special_id
--     AND a.sales_id = b.sales_id
-- GROUP BY a.special_id, a.member_id, a.sales_id
-- ;

drop table if exists tmp1;
create table tmp1 AS
    (
        SELECT m.member_id
        FROM dw.tdlive_xiaoe_special_member_relation m
        LEFT JOIN dw.tdlive_xiaoe_special xs
        ON m.special_xe_id = xs.xe_id
        WHERE xs.goods_name LIKE '%训练营%'
          AND xs.goods_name NOT LIKE '%老学员%'
          -- 剔除海外
          AND goods_name RLIKE '•5天训练营$'
          AND xs.goods_name LIKE '%太极%'
--                 AND xs.goods_name NOT LIKE '%测试%'
          --  背景：20250403 发现业务方有 期次包含“测试”二字 但是数据是需要的
          AND (xs.goods_name RLIKE '武当秘传太极养生功•5天训练营' OR (xs.goods_name NOT LIKE '%测试%'))
          AND m.member_sales_id NOT IN (0, 303)
        GROUP BY m.member_id
        HAVING COUNT(1) > 1
    );
drop table if exists cost;
create table cost AS
    (
        SELECT cost_id        AS cost_id
             , d_date
             , SUM(cost)      AS cost
             , SUM(cost_real) AS cost_real
        FROM da.da_course_daily_cost_by_adid
        WHERE dt = '2025-06-01'
          AND CASE
                  WHEN pos = '头条直播付费流' AND price = '1元' THEN d_date >= '2024-07-05'
                  ELSE d_date >= '2024-05-28' END
        GROUP BY cost_id
               , d_date
    );
drop table if exists users_1;
create table users_1 AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (
        SELECT *
        FROM dws.dws_sale_camping_user_day
        WHERE dt = '2025-06-01'
          -- 剔除海外
          AND is_abroad = '国内'
          AND (platform_name != '小糖私域'
            OR pos != '私域群活码') -- 20241113 剔除私域群活码
    );
drop table if exists user_num;
create table user_num AS
    (
        SELECT cost_id2
             , d_date
             , COUNT(*) num
        FROM users_1
        WHERE member_status = 1
          AND trade_state IN ('SUCCESS', 'PREPARE')
          AND sales_id > 0
        GROUP BY cost_id2
               , d_date
    );
drop table if exists cac;
create table cac AS
    (
        SELECT a.cost_id
             , a.d_date
             , NVL(a.cost / b.num, 0)      AS cac
             , NVL(a.cost_real / b.num, 0) AS cac_real
        FROM COST a
        LEFT JOIN user_num b
        ON a.cost_id = b.cost_id2
            AND a.d_date = b.d_date
    );
drop table if exists mid;
create table mid AS
    (
        SELECT DISTINCT a.goods_name
                      , a.member_id
                      , a.xe_id
                      , a.ad_department
                      , a.platform_name
                      , a.pos
                      , a.price
                      , a.mobile
                      , a.link_type_v2
                      , a.h5_id
                      , a.cost_id2
                      , a.sucai_id
                      , SPLIT(REGEXP_REPLACE(TRIM(a.sales_name), '[0-9]', ''), '（')[0] AS    sales_name
                      , a.department
                      , a.sales_id
                      , a.special_id
                      , a.sales_sop_type
                      , a.user_group
                      , a.created_at
                      , is_get_ticket
                      , NVL(a.first_pay_time, '')                                            pay_time
                      , NVL(a.pay_num, 0)                                                    pay_num
                      , NVL(a.pay_sum, 0)                                                    pay_sum
                      , NVL(a.cac, c.cac)                                              AS    cac
                      , NVL(a.cac_real, c.cac_real)                                    AS    cac_real
                      , 1                                                              AS    user_num
                      , a.pay_num_D4
                      , a.pay_sum_D4
                      , a.pay_num_d7
                      , a.pay_sum_d7
                      , a.pay_num_d8
                      , a.pay_sum_d8
                      , CASE
                            WHEN a.goods_name RLIKE '八段锦' THEN '八段锦'
                            WHEN a.goods_name RLIKE '晨课' THEN '晨课'
                            WHEN a.goods_name RLIKE '5天训练营' THEN '5天体验课'
                            WHEN a.goods_name RLIKE '线上训练营' THEN '线上训练营'
                            ELSE '老体验课' END                                        AS    cat
                      , SUBSTR(a.goods_name, 2, 7)                                     AS    goods_name_period

                      , IF(a.trade_state IN ('SUCCESS', 'PREPARE') AND a.sales_id > 0, 1, 0) exp_user_status
                      , IF(a.wx_rel_status IN (2, 3, 4), 1, 0)                               wx_rel_status_new
                      , IF(
                a.wx_rel_status IN (2, 3, 4) AND
                UNIX_TIMESTAMP(a.wx_add_time) - UNIX_TIMESTAMP(a.created_at) <= 300, 1,
                0)                                                                           wx_active_new
                      , a.member_status -- 东雷20241024 23点注：重要，后面处理要用


                      , IF(a.wx_rel_status IN (2, 3), 1, 0)                                  wx_rel_status
                      , IF(
                a.wx_rel_status IN (2, 3) AND
                UNIX_TIMESTAMP(a.wx_add_time) - UNIX_TIMESTAMP(a.created_at) <= 300, 1,
                0)                                                                           wx_active
                      , a.ifcollect
                      , a.collect_active
                      , NVL(a.ifcome0, 0)                                                    ifcome0
                      , NVL(a.ifok0, 0)                                                      ifok0
                      , NVL(a.ifcome1, 0)                                                    ifcome1
                      , NVL(a.ifok1, 0)                                                      ifok1
                      , NVL(a.ifcome2, 0)                                                    ifcome2
                      , NVL(a.ifok2, 0)                                                      ifok2
                      , NVL(a.ifcome3, 0)                                                    ifcome3
                      , NVL(a.ifok3, 0)                                                      ifok3
                      , NVL(a.ifcome4, 0)                                                    ifcome4
                      , NVL(a.ifok4, 0)                                                      ifok4
                      , NVL(a.ifcome5, 0)                                                    ifcome5
                      , NVL(a.ifok5, 0)                                                      ifok5
                      , IF(e.member_id IS NULL, '新用户', '老用户')                          old_user
                      , IF(f.ex_unionid IS NOT NULL, 1, 0)                                   wx_rel_status_fix
                      , IF(f.ex_unionid IS NOT NULL AND
                           UNIX_TIMESTAMP(f.created_at) - UNIX_TIMESTAMP(a.created_at) <= 300,
                           1,
                           0)                                                                wx_active_fix
                      , NVL(g.interest, 0)                                                     interest
                      , NVL(g.influence, 0)                                                  influence
                      , NVL(g.sex, 0)                                                        sex
                      , NVL(g.age, 0)                                                        age
                      , NVL(g.city, 0)                                                       city
                      , a.d_date
                      , a.pay_user_num_d4
                      , a.pay_user_num_d8
        FROM (
                 SELECT *
                 FROM dws.dws_sale_camping_user_day
                 WHERE dt >= '2025-05-01'
      and dt <= '2025-06-01'
      and to_date(dt) = date_add(TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                         SUBSTR(goods_name, 6, 2))),3)
      AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                         SUBSTR(goods_name, 6, 2))) >= '2025-05-01'
      AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                         SUBSTR(goods_name, 6, 2))) <= '2025-05-28'
                   -- 剔除海外
                   AND is_abroad = '国内'
--              AND (goods_name NOT LIKE '%测试%')
                   AND (platform_name != '小糖私域' OR pos != '私域群活码')
             ) a
        LEFT JOIN cac c -- 消耗数据
        ON c.cost_id = a.cost_id2 AND c.d_date = a.d_date
        LEFT JOIN (
                      SELECT member_id
                           , special_id
                      FROM (
                               SELECT m.special_xe_id                                                     AS special_id
                                    , m.member_id
                                    , ROW_NUMBER() OVER (PARTITION BY m.member_id ORDER BY m.addtime ASC) AS rnum
                               FROM dw.tdlive_xiaoe_special_member_relation m -- 学员和专栏关系
                               LEFT JOIN dw.tdlive_xiaoe_special xs
                               ON m.special_xe_id = xs.xe_id
                               WHERE xs.goods_name LIKE '%训练营%'
                                 AND xs.goods_name NOT LIKE '%老学员%'
                                 AND xs.goods_name LIKE '%太极%'
--                                  AND xs.goods_name NOT LIKE '%测试%'
                                 --  背景：20250403 发现业务方有 期次包含“测试”二字 但是数据是需要的
                                 AND (xs.goods_name RLIKE '武当秘传太极养生功•5天训练营' OR (xs.goods_name NOT LIKE '%测试%'))
                                 AND m.member_sales_id NOT IN (0, 303)
                                 AND m.member_id IN (
                                                        SELECT *
                                                        FROM tmp1
                                                    )
                           ) t
                      WHERE rnum > 1
                  ) e -- 判断是否重复
        ON e.member_id = a.member_id
            AND e.special_id = a.special_id
        LEFT JOIN (
                      SELECT a.ex_unionid
                           , MIN(a.created_at) AS created_at -- 取用户微信的首次加微时间(旧逻辑)
                      FROM dw.tdlive_place_contact a
                      LEFT JOIN dw.tdlive_place_sales b
                      ON a.userid = b.corp_userid
                      WHERE a.ex_unionid IS NOT NULL
                        AND a.ex_unionid <> ''
                      GROUP BY a.ex_unionid
                  ) f
        ON a.unionid = f.ex_unionid
        LEFT JOIN (
                      SELECT member_id
                           , goods_name
                           , IF(
                              taiji_interest IN ('曾经线上或线下学习过太极，计划提高',
                                                 '知道太极养生对健康的帮助，想学习太极'), 1,
                              0)                                                                                       interest
                           , IF(taiji_influence IN ('有时影响生活，需要调理改善', '影响不大，或已经找到改善方式'), 1, 0) influence
                           , IF(sex = '女', 1, 0)                                                                      sex
                           , IF(age_level IN
                                ('46-50岁', '56-60岁', '66-70岁', '71岁及以上', '51-55岁', '61-65岁'),
                                1, 0)                                                                                  age
                           , IF(city_level IN ('一线城市', '新一线城市', '二线城市'), 1, 0)                            city
                      FROM app.c_app_course_xt_user_profile
                      WHERE dt = '2025-06-01'
                      GROUP BY member_id
                             , goods_name
                             , IF(
                              taiji_interest IN
                              ('曾经线上或线下学习过太极，计划提高',
                               '知道太极养生对健康的帮助，想学习太极'), 1,
                              0)
                             , IF(taiji_influence IN ('有时影响生活，需要调理改善', '影响不大，或已经找到改善方式'), 1, 0)
                             , IF(sex = '女', 1, 0)
                             , IF(age_level IN
                                  ('46-50岁', '56-60岁', '66-70岁', '71岁及以上', '51-55岁', '61-65岁'),
                                  1, 0)
                             , IF(city_level IN ('一线城市', '新一线城市', '二线城市'), 1, 0)
                  ) g --问卷
        ON a.member_id = g.member_id
            AND a.goods_name = g.goods_name
--         WHERE a.dt = '2025-06-01'
--           -- AND a.member_status = 1
--           AND
          where a.trade_state IN ('SUCCESS', 'PREPARE')
          AND a.sales_id > 0
--           AND SUBSTR(a.goods_name, 2, 6) >= '250501'
--           AND SUBSTR(a.goods_name, 2, 6) <= '250514'
          AND a.goods_name RLIKE '太极'
    );
drop table if exists old_user_30;
create table old_user_30 AS
    (
        SELECT member_id AS oldid
             , goods_name
        FROM (
                 SELECT member_id
                      , goods_name
                      , created_at
                      , cat
                      , UNIX_TIMESTAMP(created_at) -
                        UNIX_TIMESTAMP(LAG(created_at)
                                           OVER (PARTITION BY member_id,cat ORDER BY created_at ASC)) AS timediff
                 FROM dw.dwd_xt_user
                 WHERE dt = '2025-06-01'
                   AND TO_DATE(created_at) <= '2025-06-01'
                   AND member_status = 1
                   AND trade_state IN ('SUCCESS', 'PREPARE')
                   AND sales_id > 0
             ) t
        WHERE timediff <= 30 * 24 * 3600
        GROUP BY member_id, goods_name
    );
drop table if exists old_user;
create table old_user AS
    (
        SELECT member_id AS oldid
             , goods_name
        FROM (
                 SELECT member_id
                      , goods_name
                      , created_at
                      , cat
                      , UNIX_TIMESTAMP(created_at) -
                        UNIX_TIMESTAMP(LAG(created_at)
                                           OVER (PARTITION BY member_id,cat ORDER BY created_at ASC)) AS timediff
                 FROM dw.dwd_xt_user
                 WHERE dt = '2025-06-01'
                   AND TO_DATE(created_at) <= '2025-06-01'
                   AND member_status = 1
                   AND trade_state IN ('SUCCESS', 'PREPARE')
                   AND sales_id > 0
             ) t
        WHERE timediff > 0
        GROUP BY member_id, goods_name
    );

-- 按h5/cost_id统计头条直播付费流1元

drop table if exists temp.auto_result;
create table temp.auto_result as
SELECT cat
     , goods_name_period
     , ad_department
     , platform_name
     , pos
     , price
     , h5_id
     , cost_id2
     , department
     , sales_sop_type
--      , case when sex = 1 then '女' else '男' end                                 as sex_1
     , SUM(CASE WHEN member_status = 1 THEN NVL(cac, 0) ELSE 0 END)              AS cost
     , SUM(CASE WHEN member_status = 1 THEN NVL(cac_real, 0) ELSE 0 END)         AS cost_real
     , NVL(SUM(CASE WHEN member_status = 1 THEN NVL(cac_real, 0) ELSE 0 END) /
           SUM(CASE WHEN member_status = 1 THEN NVL(user_num, 0) ELSE 0 END), 0) AS cac_real
     , SUM(CASE WHEN member_status = 1 THEN NVL(user_num, 0) ELSE 0 END)         AS user_num
     , SUM(CASE WHEN member_status = 1 THEN NVL(pay_num_D4, 0) ELSE 0 END)       AS pay_num_D4
     , NVL(SUM(CASE WHEN member_status = 1 THEN NVL(pay_num_D4, 0) ELSE 0 END) /
           SUM(CASE WHEN member_status = 1 THEN NVL(user_num, 0) ELSE 0 END), 0) AS conv_D4
     , SUM(CASE WHEN member_status = 1 THEN NVL(pay_sum_D4, 0) ELSE 0 END)       AS pay_sum_D4
     , NVL(SUM(CASE WHEN member_status = 1 THEN pay_sum_D4 ELSE 0 END) /
           SUM(CASE WHEN member_status = 1 THEN NVL(cac_real, 0) ELSE 0 END), 0) AS roi_D4
     , SUM(CASE WHEN member_status = 1 THEN NVL(pay_num_D7, 0) ELSE 0 END)       AS pay_num_D7
     , NVL(SUM(CASE WHEN member_status = 1 THEN NVL(pay_num_D7, 0) ELSE 0 END) /
           SUM(CASE WHEN member_status = 1 THEN NVL(user_num, 0) ELSE 0 END), 0) AS conv_D7
     , SUM(CASE WHEN member_status = 1 THEN NVL(pay_sum_D7, 0) ELSE 0 END)       AS pay_sum_D7
     , NVL(SUM(CASE WHEN member_status = 1 THEN pay_sum_D7 ELSE 0 END) /
           SUM(CASE WHEN member_status = 1 THEN NVL(cac_real, 0) ELSE 0 END), 0) AS roi_D7
     , SUM(CASE WHEN member_status = 1 THEN NVL(pay_num_D8, 0) ELSE 0 END)       AS pay_num_D8
     , SUM(CASE WHEN member_status = 1 THEN NVL(pay_sum_D8, 0) ELSE 0 END)       AS pay_sum_D8
     , SUM(CASE WHEN member_status = 1 THEN pay_num ELSE 0 END)                  AS pay_num
     , NVL(SUM(CASE WHEN member_status = 1 THEN pay_num ELSE 0 END) /
           SUM(CASE WHEN member_status = 1 THEN user_num ELSE 0 END), 0)         AS conv
     , SUM(CASE WHEN member_status = 1 THEN pay_sum ELSE 0 END)                  AS pay_sum
     , NVL(SUM(CASE WHEN member_status = 1 THEN pay_sum ELSE 0 END) /
           SUM(CASE WHEN member_status = 1 THEN NVL(cac_real, 0) ELSE 0 END), 0) AS roi
     , SUM(CASE WHEN member_status = 1 THEN wx_rel_status ELSE 0 END)            AS wx_num            -- 老加微
     , SUM(CASE WHEN member_status = 1 THEN wx_active ELSE 0 END)                AS wx_active         -- 老主动加微
     , SUM(CASE WHEN member_status = 1 THEN ifcollect ELSE 0 END)                AS ifcollect
     , SUM(CASE WHEN member_status = 1 THEN collect_active ELSE 0 END)           AS collect_active
     , SUM(CASE WHEN member_status = 1 THEN interest ELSE 0 END)                 AS interest
     , SUM(CASE WHEN member_status = 1 THEN influence ELSE 0 END)                AS influence
     , SUM(CASE WHEN member_status = 1 THEN sex ELSE 0 END)                      AS sex
     , SUM(CASE WHEN member_status = 1 THEN age ELSE 0 END)                      AS age
     , SUM(CASE WHEN member_status = 1 THEN city ELSE 0 END)                     AS city
     , SUM(CASE WHEN member_status = 1 THEN wx_rel_status_new ELSE 0 END)        AS wx_rel_status_new -- 新加微
     , SUM(CASE WHEN member_status = 1 THEN wx_active_new ELSE 0 END)            AS wx_active_new     -- 新主动加微
     , SUM(exp_user_status)                                                      AS exp_user_num      -- 支付成功
     , SUM(IF(b.oldid IS NOT NULL, 1, 0))                                        AS old_user
     , SUM(IF(c.oldid IS NOT NULL, 1, 0))                                        AS old_user_30
     , SUM(CASE WHEN member_status = 1 THEN ifcome0 ELSE 0 END)                  AS ifcome0
     , SUM(CASE WHEN member_status = 1 THEN ifok0 ELSE 0 END)                    AS ifok0
     , SUM(CASE WHEN member_status = 1 THEN ifcome1 ELSE 0 END)                  AS ifcome1
     , SUM(CASE WHEN member_status = 1 THEN ifok1 ELSE 0 END)                    AS ifok1
     , SUM(CASE WHEN member_status = 1 THEN ifcome2 ELSE 0 END)                  AS ifcome2
     , SUM(CASE WHEN member_status = 1 THEN ifok2 ELSE 0 END)                    AS ifok2
     , SUM(CASE WHEN member_status = 1 THEN ifcome3 ELSE 0 END)                  AS ifcome3
     , SUM(CASE WHEN member_status = 1 THEN ifok3 ELSE 0 END)                    AS ifok3
     , SUM(CASE WHEN member_status = 1 THEN ifcome4 ELSE 0 END)                  AS ifcome4
     , SUM(CASE WHEN member_status = 1 THEN ifok4 ELSE 0 END)                    AS ifok4
     , SUM(CASE WHEN member_status = 1 THEN NVL(pay_user_num_d4, 0) ELSE 0 END)  AS pay_user_num_d4
     , SUM(CASE WHEN member_status = 1 THEN NVL(pay_user_num_d8, 0) ELSE 0 END)  AS pay_user_num_d8
     , SUM(CASE WHEN member_status = 1 THEN if(a.is_get_ticket = '2是',1,0) ELSE 0 END)        AS is_get_ticket
     , SUM(CASE WHEN member_status = 1 THEN if(a.is_get_ticket = '2是',pay_user_num_d4,0) ELSE 0 END)        AS is_get_ticket_rate
FROM mid a
LEFT JOIN old_user b
ON a.member_id = b.oldid
    AND a.goods_name = b.goods_name
LEFT JOIN old_user_30 c
ON a.member_id = c.oldid
    AND a.goods_name = c.goods_name
-- left join place_order_fenghao1 d
-- on d.member_id = a.member_id
--     and d.special_id = a.special_id
--     and d.sales_id = a.sales_id
-- WHERE SUBSTR(goods_name_period, 1, 6) >= '250501'
    where SUBSTR(goods_name_period, 1, 6) >= '250514'
        and SUBSTR(goods_name_period, 1, 6) <= '250528'
--   AND SUBSTR(goods_name_period, 1, 6) NOT IN ('240624', '240710')
-- and d.member_id is null
--   and a.sex = 1
--   AND pos IN ('头条直播付费流', '本地推直播', '头条直播免费流')
--   AND price = '5元'
GROUP BY cat
       , goods_name_period
       , ad_department
       , platform_name
       , pos
       , price
       , h5_id
       , cost_id2
       , department
       , sales_sop_type
--        , case when sex = 1 then '女' else '男' end
;

select *
from temp.auto_result;

select * from mid