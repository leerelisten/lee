

-- 用账户日CAC进行计算
drop TABLE IF EXISTS cost;
CREATE TEMPORARY TABLE  cost as
SELECT cost_id
     , d_date
     , SUM(cost)      AS cost
     , SUM(cost_real) AS cost_real
FROM da.da_course_daily_cost_by_adid
WHERE dt = '2025-06-19'
GROUP BY cost_id
       , d_date
;

drop TABLE IF EXISTS users;
CREATE TEMPORARY TABLE users as
    -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT a.member_id
          , a.cat
          , a.platform
          , a.platform_name
          , a.department
          , a.user_group
          , a.h5_id
          , a.pos
          , a.price
          , a.mobile
          , a.link_type_v1
          , a.link_type_v2
          , a.cost_id
          , a.cost_id2
          , a.ad_id
          , a.sucai_id
          , a.created_at
          , a.wx_rel_status
          , a.goods_name
          , a.xe_id
          , a.ifcollect
          , a.trade_state
          , a.member_status
          , a.sales_id
          , a.sales_name
          , a.sales_sop_type
          , a.ifbuy
          , a.first_pay_time
          , a.pay_num
          , a.pay_sum
          , a.pay_num_D4
          , a.pay_sum_D4
          , a.pay_num_D4_24h
          , a.pay_sum_D4_24h
          , a.pay_num_D5
          , a.pay_sum_D5
          , a.pay_num_D6
          , a.pay_sum_D6
          , a.pay_num_D7
          , a.pay_sum_D7
          , a.pay_num_D8
          , a.pay_sum_D8
          , a.pay_num_D14
          , a.pay_sum_D14
          , a.pay_user_num_d4
          , a.ifcome0
          , a.ifok0
          , a.ifcome1
          , a.ifok1
          , a.ifcome2
          , a.ifok2
          , a.ifcome3
          , a.ifok3
          , a.ifcome4
          , a.ifok4
          , a.ifcome5
          , a.ifok5
          , a.wx_active
          , a.collect_active
          , a.cac
          , a.cac_real
          , a.d_date
          , a.dt
          , a.is_abroad
          , a.ad_department
          , a.is_old_user
          , a.is_old_user_30
          , a.is_get_ticket

--           , a.interest
--           , a.influence
--           , a.sex
--           , a.age
--           , a.city
          , a.D4_all_homework
          , a.D7_all_homework
          , a.app_name
          , a.pay_num_norefund
     FROM dws.dws_sale_camping_user_day a
     WHERE a.dt = '2025-06-19'
       AND is_abroad = '国内'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       --这里先注释掉 背景：20250403 发现业务方有 期次包含“测试”二字 但是数据是需要的
--        AND a.goods_name NOT LIKE '%测试%'
       --11.13日新增剔除小糖私域-私域群活码链路
       AND (platform_name != '小糖私域' OR pos != '私域群活码'))
;


drop TABLE IF EXISTS user_num;
CREATE TEMPORARY TABLE  user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '2025-06-19'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
       -- and to_date(created_at) >= '2024-07-01'
     GROUP BY cost_id2
            , d_date)
;

DROP TABLE IF EXISTS cac;
CREATE TEMPORARY TABLE cac AS
    (SELECT a.cost_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2
                            AND a.d_date = b.d_date)
;

drop TABLE IF EXISTS user_info;
CREATE TEMPORARY TABLE user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id
             , a.cat
             , a.ad_department
             , a.platform_name
             , a.h5_id
             , a.pos
             , a.mobile
             , a.price
             , CASE WHEN a.link_type_v2 = '新一键' THEN '新一键授权' ELSE a.link_type_v2 END AS link_type_v2
             , a.created_at
             , a.wx_rel_status
             , a.goods_name
             , a.xe_id
             , a.ifcollect
             , a.trade_state
             , a.member_status
             , a.sales_id
             , a.department
             , a.user_group
             , SPLIT(REGEXP_REPLACE(TRIM(a.sales_name), '[0-9]号|[0-9]', ''), '（')[0] AS sales_name
             , a.sales_sop_type
             , a.cost_id2                                                            AS cost_id -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
             , a.ifbuy
             , a.pay_num
             , a.pay_sum
             , a.ifcome0
             , a.ifok0
             , a.ifcome1
             , a.ifok1
             , a.ifcome2
             , a.ifok2
             , a.ifcome3
             , a.ifok3
             , a.ifcome4
             , a.ifok4
             , a.ifcome5
             , a.ifok5
             , a.wx_active
             , a.collect_active
             , COALESCE(a.cac, d.cac, 0)                                             AS cac
             , COALESCE(a.cac_real, d.cac_real, 0)                                   AS cac_real
             , a.pay_num_D4
             , a.pay_sum_D4
             -- 24.09.25汪娇需求新增截止到D4，24点的数据
             , a.pay_num_D4_24h
             , a.pay_sum_D4_24h
             , a.pay_num_D5
             , a.pay_sum_D5
             , a.pay_num_D6
             , a.pay_sum_D6
             , a.pay_num_D7
             , a.pay_sum_D7
             , a.pay_num_D8
             , a.pay_sum_D8
             , a.pay_num_D14
             , a.pay_sum_D14
             , a.pay_user_num_d4
             , a.is_abroad
             , a.is_old_user
             , a.is_old_user_30
             , a.is_get_ticket
             , NVL(g.interest, 0)                                                     interest
             , NVL(g.influence, 0)                                                  influence
             , NVL(g.sex, 0)                                                        sex
             , NVL(g.age, 0)                                                        age
             , NVL(g.city, 0)                                                       city
             , a.D4_all_homework
             , a.D7_all_homework
             , a.app_name
             , if(pay_num_norefund = 0.5,999,if(pay_num_norefund= 1,1980,pay_num_norefund)) as pay_num_type
             , if(pay_num_norefund>0,'一转用户','未转化') as is_transform
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date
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
            WHERE dt = '2025-06-19'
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
        WHERE a.goods_name rlike '武当秘传太极养生功•5天训练营'
    )
;

drop TABLE IF EXISTS mid ;
CREATE TEMPORARY TABLE mid AS
    ( -- 按期次+投放属性聚合用户
        SELECT TO_DATE(created_at)       AS d_date
             , goods_name
--              , h5_id
--              , app_name
--              , cat
--              , SPLIT(department, '-')[0] AS ai_type
--              , ad_department
--              , platform_name
--              , pos
--              , sales_name
--              , sales_sop_type
             , pay_num_type
             , is_transform
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                AS cost_real
             , COUNT(member_id)          AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))           AS payment_num         --支付成功例子数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, interest,
                      0))                AS interest_num        --太极兴趣度例子数

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, influence,
                      0))                AS influence_num       --太极紧迫度例子数

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, sex,
                      0))                AS sex_num             --太极女性度例子数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, age,
                      0))                AS age_num             --太极45岁以上例子数

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, city,
                      0))                AS city_num            --二线及城市以上数量


             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))           AS user_num            -- 例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4), member_id,
                        NULL))           AS wx_num              -- 加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4) AND wx_active = 1, member_id,
                        NULL))           AS wx_active_num       -- 主动加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1,
                        member_id,
                        NULL))           AS collect_num         -- 填问卷uv
             , COUNT(IF(
                        member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1 AND
                        collect_active = 1, member_id,
                        NULL))               AS collect_active_num  -- 主动问卷uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifbuy,
                      0))                AS pay_user_num        -- 购买正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num,
                      0))                AS pay_num             -- 正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                      0))                AS pay_sum             -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D4,
                      0))                AS pay_num_D4          -- 正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_user_num_d4,
                      0))                AS pay_user_num_d4          -- D4转化订单人数


             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D4,
                      0))                AS pay_sum_D4          -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D4_24h,
                      0))                AS pay_num_D4_24h      -- 截止到D4的24点点正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D4_24h,
                      0))                AS pay_sum_D4_24h      -- 截止到D4的24点点正价课GMV


             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D5,
                      0))                AS pay_num_D5          -- D5正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D5,
                      0))                AS pay_sum_D5          -- D5正价课GMV

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D6,
                      0))                AS pay_num_D6          -- D6正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D6,
                      0))                AS pay_sum_D6          -- D6正价课GMV


             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D7,
                      0))                AS pay_num_D7          -- D7正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D7,
                      0))                AS pay_sum_D7          -- D7正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D8,
                      0))                AS pay_num_D8          -- D8正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D8,
                      0))                AS pay_sum_D8          -- D8正价课GMV

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D14,
                      0))                AS pay_num_D14         -- D14正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D14,
                      0))                AS pay_sum_D14         -- D14正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, is_old_user,
                      0))                AS olduser_num         -- 老用户例子数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, is_old_user_30,
                      0))                AS olduser_num30       -- 老用户例子数30

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome0,
                      0))                AS ifcome0             -- 导学课到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok0,
                      0))                AS ifok0               -- 导学课完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome1,
                      0))                AS ifcome1             -- D1到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok1,
                      0))                AS ifok1               -- D1完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome2,
                      0))                AS ifcome2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok2,
                      0))                AS ifok2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome3,
                      0))                AS ifcome3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok3,
                      0))                AS ifok3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome4,
                      0))                AS ifcome4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok4,
                      0))                AS ifok4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome5,
                      0))                AS ifcome5
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok5,
                      0))                AS ifok5

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                      is_get_ticket = '2是', 1,
                      0))                AS is_get_ticket       --领劵人数

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                      is_get_ticket = '2是', pay_user_num_d4,
                      0))                AS is_get_ticket_order --领劵购买订单数


             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, D4_all_homework,
                      0))                AS D4_all_homework     --D4作业数

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, D7_all_homework,
                      0))                AS D7_all_homework     --D7作业数

        FROM user_info
        GROUP BY TO_DATE(created_at)
--                , app_name
--                , h5_id
               , goods_name
--                , cat
--                , ad_department
--                , SPLIT(department, '-')[0]
--                , platform_name
--                , pos
--                , sales_name
--                , sales_sop_type
               ,pay_num_type
               ,is_transform
    )
;


drop TABLE IF EXISTS r1;
CREATE TEMPORARY TABLE r1 AS
    (SELECT '2025-06-19'                                           AS d_date
          , substr(goods_name,2,7) as goods_name
          , CASE
                WHEN GROUPING__ID = 3 THEN '期次'
                WHEN GROUPING__ID = 1 THEN '期次x是否转化'
                WHEN GROUPING__ID = 0 THEN '期次x是否转化x课类型'
            END                                                    AS grouptype
          -- ,GROUPING__ID
--           , NVL(cat, 'ALL-汇总')                                     AS cat                    --20241125新增品类
--           , NVL(ad_department, 'ALL-汇总')                           AS ad_department
--           , NVL(platform_name, 'ALL-汇总')                           AS platform_name
--           , NVL(pos, 'ALL-汇总')                                     AS pos
--           , NVL(h5_id, 'ALL-汇总')                                   AS h5_id
--           , NVL(app_name, 'ALL-汇总')                                AS app_name
--           , NVL(ai_type, 'ALL-汇总')                                 AS ai_type
--           , NVL(sales_sop_type, 'ALL-汇总')                          AS sales_sop_type
          , NVL(pay_num_type,'汇总') as pay_num_type
          , NVL(is_transform,'汇总') as is_transform
          , SUM(cost_real)                                         AS cost_real
          , SUM(user_num)                                          AS user_num
          , NVL(SUM(cost_real) / SUM(user_num), 0)               AS cac
          , NVL(SUM(pay_sum_D4) / SUM(cost_real), 0)               AS roi_D4
          , NVL(SUM(pay_user_num_d4) / SUM(user_num) * 100, 0)             AS conv_rate
          , NVL(SUM(wx_num) / SUM(payment_num) * 100, 0)           AS wx_rate
          , NVL(SUM(wx_active_num) / SUM(payment_num) * 100, 0)    AS wx_active_rate
          , NVL(SUM(collect_num) / SUM(user_num) * 100, 0)         AS collect_rate
          , NVL(SUM(collect_active_num) / SUM(user_num) * 100, 0)  AS collect_active_rate
          , NVL(SUM(is_get_ticket) / SUM(user_num) * 100, 0)       AS is_get_ticket_rate
          , NVL(SUM(is_get_ticket_order) / SUM(is_get_ticket) * 100, 0) AS is_get_ticket_cov_rate --领劵转化率
          , NVL(SUM(olduser_num) / SUM(user_num) * 100, 0)         AS m_olduv_rate-- 老用户例子占比
          , NVL(SUM(olduser_num30) / SUM(user_num) * 100, 0)       AS m_olduv_rate30-- 老用户例子占比30
          , NVL(SUM(ifcome0) / SUM(user_num) * 100, 0)             AS ifcome0_rate
          , NVL(SUM(ifok0) / SUM(user_num) * 100, 0)               AS ifok0_rate
          , NVL(SUM(ifcome1) / SUM(user_num) * 100, 0)             AS ifcome1_rate
          , NVL(SUM(ifok1) / SUM(user_num) * 100, 0)               AS ifok1_rate
          , NVL(SUM(ifcome2) / SUM(user_num) * 100, 0)             AS ifcome2_rate
          , NVL(SUM(ifok2) / SUM(user_num) * 100, 0)               AS ifok2_rate
          , NVL(SUM(ifcome3) / SUM(user_num) * 100, 0)             AS ifcome3_rate
          , NVL(SUM(ifok3) / SUM(user_num) * 100, 0)               AS ifok3_rate
          , NVL(SUM(ifcome4) / SUM(user_num) * 100, 0)             AS ifcome4_rate
          , NVL(SUM(ifok4) / SUM(user_num) * 100, 0)               AS ifok4_rate
          , NVL(SUM(interest_num) / SUM(collect_num) * 100, 0)     AS interest_rate          --太极兴趣度例子数
          , NVL(SUM(influence_num) / SUM(collect_num) * 100, 0)    AS influence_rate         --太极紧迫度例子数
          , NVL(SUM(sex_num) / SUM(collect_num) * 100, 0)          AS sex_rate               --太极女性例子数
          , NVL(SUM(age_num) / SUM(collect_num) * 100, 0)          AS age_rate               --太极45岁以上例子数
          , NVL(SUM(city_num) / SUM(collect_num) * 100, 0)         AS city_rate              --太极二线及以上城市例子数


     FROM mid
     GROUP BY substr(goods_name,2,7)
            ,is_transform
            ,pay_num_type
         GROUPING SETS (
            (substr(goods_name,2,7))  --011
            ,(substr(goods_name,2,7),is_transform)  --001
            ,(substr(goods_name,2,7),is_transform,pay_num_type)  --000

         )
    )
;


SELECT
    *
from  r1
where   goods_name >= '250601期'
  and grouptype = '期次'
  and is_transform = '一转用户'
;

SELECT
    *
from user_info
where pay_num = 0
  and substr(goods_name,2,6) > '250601'
;



SELECT
    *
from dws.dws_sale_camping_user_day
where dt ='2025-06-19'
  and age > 0
limit 100
;

-- SELECT
-- *
-- FROM app.c_app_course_xt_user_profile
-- WHERE dt = '2025-06-01'
-- and  goods_name rlike '250601'