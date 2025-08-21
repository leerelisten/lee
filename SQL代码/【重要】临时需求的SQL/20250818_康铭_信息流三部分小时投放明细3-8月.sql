-- 背景：app投放消耗较为分散，目前投放只能根据新增例子成本进行放量，无法根据正价课转化进行放量。想分时查看正价课转化，
-- 2025年3月-8月太极app所有投放渠道新增例子在各时段（24小时维度）的新增例子→加微转化率，新增例子→正价课转化率。
-- 3月-8月期重复例子带来的正价课转化占比
   
-- 改用账户日CAC进行计算
create table temp.temp_20250818_taijiapp_hour_campion_user as 
with cost AS
(
    SELECT cost_id
        , d_date
        , SUM(cost)      AS cost
        , SUM(cost_real) AS cost_real
    FROM da.da_course_daily_cost_by_adid
    WHERE dt = '${datebuf}'
    GROUP BY cost_id
        , d_date
)
--抖音赔付数据
, compensation AS (
SELECT advertiser_id     AS account_id
     , start_date
     , end_date
     , compensate_amount AS compensation_amount
FROM dwd.dwd_douyin_compensate_amount
WHERE dt = '${datebuf}'
)
, users AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT a.member_id
          , a.cat
          , a.ad_department
          , a.platform
          , a.platform_name
          , a.department
          , a.user_group
          , a.h5_id
          , a.h5_owner_name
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
          , a.pay_num_D9
          , a.pay_sum_D9
          , a.pay_num_D14
          , a.pay_sum_D14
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
          , a.is_get_ticket
          , a.is_abroad
          , a.pay_num_D1
          , a.pay_sum_D1
          , a.pay_num_D2
          , a.pay_sum_D2
          , a.pay_num_D3
          , a.pay_sum_D3
          , a.pay_num_D10
          , a.pay_sum_D10
          , a.is_old_user
          , a.is_old_user_30
          , a.process_type --是否全流程
          , a.is_sales_assign_order --是否销售派单
     FROM dws.dws_sale_camping_user_day a
     WHERE a.dt = '${datebuf}'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       --这里先注释掉 背景：20250403 发现业务方有 期次包含“测试”二字 但是数据是需要的
--        AND a.goods_name NOT LIKE '%测试%'
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码
)
,
user_num AS
(
    SELECT cost_id2
        , d_date
        , COUNT(*) num
    FROM users
    WHERE dt = '${datebuf}'
    AND member_status = 1
    AND trade_state IN ('SUCCESS', 'PREPARE')
    AND sales_id > 0
    -- and to_date(created_at) >= '2024-07-01'
    GROUP BY cost_id2
        , d_date
        )
, peifu1 AS
    (
        SELECT a.account_id
          , a.start_date
          , a.end_date
          , b.d_date
          , SUM(num) OVER (PARTITION BY a.account_id,a.start_date,a.end_date) AS user_num
          , a.compensation_amount
     FROM compensation a
              LEFT JOIN user_num b
                        ON a.account_id = b.cost_id2 AND a.start_date <= b.d_date AND a.end_date >= b.d_date
)
, peifu2 AS (
SELECT account_id                          AS cost_id
     , d_date
     , SUM(compensation_amount / user_num) AS compensation_cac
FROM peifu1
GROUP BY account_id, d_date
)
, cac AS
    (
        SELECT a.cost_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2
                            AND a.d_date = b.d_date
)
,user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id
             , a.cat
             , a.ad_department
             , a.platform_name
             , a.h5_id
             , a.h5_owner_name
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
             , a.cost_id2                                                                    AS cost_id -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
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
             -- 人为定义非标等渠道的消耗
             , COALESCE(a.cac, d.cac, 0)                                                     AS cac
             , COALESCE(a.cac_real, d.cac_real, 0)                                           AS cac_real
             , COALESCE(p.compensation_cac, 0)                                               AS compensation_cac
             , a.pay_num_D4
             , a.pay_sum_D4
             , a.pay_num_D5
             , a.pay_sum_D5
             , a.pay_num_D7
             , a.pay_sum_D7
             , a.pay_num_D8
             , a.pay_sum_D8
             , a.pay_num_D9
             , a.pay_sum_D9
             , a.pay_num_D14
             , a.pay_sum_D14
             , a.is_get_ticket
             , a.is_abroad
             , a.pay_num_D1
             , a.pay_sum_D1
             , a.pay_num_D2
             , a.pay_sum_D2
             , a.pay_num_D3
             , a.pay_sum_D3
             , a.pay_num_D6
             , a.pay_sum_D6
             , a.pay_num_D10
             , a.pay_sum_D10
             , a.is_old_user
             , a.is_old_user_30
             , a.process_type --是否全流程
             , a.is_sales_assign_order --是否销售派单
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date
                 LEFT JOIN peifu2 p ON a.d_date = p.d_date AND a.cost_id2 = p.cost_id
                 )
, mid AS
    ( -- 按期次+投放属性聚合用户
        SELECT TO_DATE(user_info.created_at)                                                      AS d_date
             , hour(user_info.created_at)  as hh
             , user_info.member_id
             , user_info.is_abroad
             , user_info.goods_name
             , user_info.cat
             , user_info.ad_department
             , user_info.platform_name
             , user_info.price
             , user_info.link_type_v2
             , user_info.mobile
             , user_info.pos
             , user_info.h5_id
             , user_info.h5_owner_name
             , CONCAT('id_', cost_id)                                                             AS cost_id
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, compensation_cac,
                      0))                                                                         AS compensation_cac   --赔付
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))                                                                    AS user_num           -- 例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4), member_id,
                        NULL))                                                                    AS wx_num             -- 加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4) AND wx_active = 1, member_id,
                        NULL))                                                                    AS wx_active_num      -- 主动加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1,
                        member_id,
                        NULL))                                                                    AS collect_num        -- 填问卷uv
             , COUNT(IF(
                member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1 AND
                collect_active = 1, member_id,
                NULL))                                                                            AS collect_active_num -- 主动问卷uv

              , COUNT(IF(
                member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND process_type = 1 , member_id,
                NULL))                                                                            AS ai_user_num -- AI接管例子数

             , COUNT(IF(
                member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND process_type = 1
                    and is_sales_assign_order = 1, member_id,
                NULL))                                                                            AS assign_order_num -- 销售派单例子数


              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0
                           and process_type = 1 and is_sales_assign_order = 1, pay_num,
                      0))                                                                         AS assign_sucess_num       -- 销售派单成功转化数

             , COUNT(IF(
                member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND is_get_ticket = '2是',
                member_id,
                NULL))                                                                            AS get_ticket_num     -- 领券uv

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifbuy,
                      0))                                                                         AS pay_user_num       -- 购买正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND pay_num = 0.5,
                      ifbuy,
                      0))                                                                         AS pay999_user_num    -- 购买999正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND pay_num = 1,
                      ifbuy,
                      0))                                                                         AS pay1980_user_num   -- 购买1980正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num,
                      0))                                                                         AS pay_num            -- 正价课订单数
             , SUM(IF(
                member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND is_get_ticket = '2是',
                pay_num,
                0))                                                                               AS get_ticket_pay_num -- 领券订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                      0))                                                                         AS pay_sum            -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D4,
                      0))                                                                         AS pay_num_D4         -- 正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D4,
                      0))                                                                         AS pay_sum_D4         -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D5,
                      0))                                                                         AS pay_num_D5         -- D5正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D5,
                      0))                                                                         AS pay_sum_D5         -- D5正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D7,
                      0))                                                                         AS pay_num_D7         -- D7正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D7,
                      0))                                                                         AS pay_sum_D7         -- D7正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D8,
                      0))                                                                         AS pay_num_D8         -- D8正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D8,
                      0))                                                                         AS pay_sum_D8         -- D8正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D9,
                      0))                                                                         AS pay_num_D9         -- D9正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D9,
                      0))                                                                         AS pay_sum_D9         -- D9正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D14,
                      0))                                                                         AS pay_num_D14        -- D14正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D14,
                      0))                                                                         AS pay_sum_D14        -- D14正价课GMV

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome0,
                      0))                                                                         AS ifcome0            -- 导学课到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok0,
                      0))                                                                         AS ifok0              -- 导学课完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome1,
                      0))                                                                         AS ifcome1            -- D1到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok1,
                      0))                                                                         AS ifok1              -- D1完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome2,
                      0))                                                                         AS ifcome2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok2,
                      0))                                                                         AS ifok2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome3,
                      0))                                                                         AS ifcome3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok3,
                      0))                                                                         AS ifok3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome4,
                      0))                                                                         AS ifcome4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok4,
                      0))                                                                         AS ifok4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome5,
                      0))                                                                         AS ifcome5
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok5,
                      0))                                                                         AS ifok5

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, is_old_user,
                      0))                                                                         AS olduser_num        -- 老用户例子数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, is_old_user_30,
                      0))                                                                         AS olduser_num30      -- 老用户例子数30
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D3,
                      0))                                                                         AS pay_num_D3         -- D3正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D3,
                      0))                                                                         AS pay_sum_D3         -- D3正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D6,
                      0))                                                                         AS pay_num_D6         -- D6正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D6,
                      0))                                                                         AS pay_sum_D6         -- D6正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D10,
                      0))                                                                         AS pay_num_D10        -- D10正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D10,
                      0))                                                                         AS pay_sum_D10        -- D10正价课GMV

            , NVL(g.sex, '未知')                                                                           AS sex2
            , NVL(g.age, '未知')                                                                           AS age2
        FROM user_info user_info
        left join (
                SELECT
                    *
                FROM
                    dws.dws_sale_questionnaire_dt
                WHERE
                    dt =  '${datebuf}'
            ) g ON user_info.xe_id = g.user_id
            AND user_info.cat = g.cat
        GROUP BY TO_DATE(user_info.created_at)
                , hour(user_info.created_at)
               , user_info.is_abroad
                , user_info.member_id
               , user_info.goods_name
               , user_info.cat
               , user_info.ad_department
               , user_info.platform_name
               , user_info.price
               , user_info.link_type_v2
               , user_info.mobile
               , user_info.pos
               , user_info.h5_id
               , user_info.h5_owner_name
               , CONCAT('id_', cost_id)
               , NVL(g.sex, '未知')    
               , NVL(g.age, '未知')  
)

    select 
          d_date
        , hh
        ,is_abroad
        ,goods_name
        ,cat
        ,ad_department
        ,platform_name
        ,price
        ,link_type_v2
        ,mobile
        ,pos
        ,h5_id
        ,cost_id
        ,cost
        ,cost_real
        ,submit_num
        ,payment_num
        ,user_num
        ,wx_num
        ,wx_active_num
        ,collect_num
        ,collect_active_num
        ,get_ticket_num
        ,pay_user_num
        ,pay999_user_num
        ,pay1980_user_num
        ,pay_num
        ,get_ticket_pay_num
        ,pay_sum
        ,pay_num_d4
        ,pay_sum_d4
        ,pay_num_d5
        ,pay_sum_d5
        ,pay_num_d7
        ,pay_sum_d7
        ,pay_num_d8
        ,pay_sum_d8
        ,pay_num_d9
        ,pay_sum_d9
        ,pay_num_d14
        ,pay_sum_d14
        ,ifcome0
        ,ifok0
        ,ifcome1
        ,ifok1
        ,ifcome2
        ,ifok2
        ,ifcome3
        ,ifok3
        ,ifcome4
        ,ifok4
        ,ifcome5
        ,ifok5
        ,olduser_num
        ,olduser_num30
        ,pay_num_d3
        ,pay_sum_d3
        ,pay_num_d6
        ,pay_sum_d6
        ,pay_num_d10
        ,pay_sum_d10
        ,member_id
        ,sex2
        ,age2
        from mid
        where 
         d_date between '2025-03-01' and '2025-08-17'
        and ad_department = '信息流三部'
        and platform_name = "太极APP"
        and is_abroad = '国内'
;


-- 整体年龄与性别的分布与转化
-- 整体年龄段分布转化率，
-- 30岁以下
-- 31-35
-- 36-40
-- 41-45
-- 46-50、
-- 51-55、
-- 56-59、
-- 60+、
-- 整体性别占比和转化率

select
    nvl(sex,"ALL") as sex,
    NVL(age,"ALL") as age,
    NVL(older_type,"ALL") as older_type,
    count(distinct member_id) as user_num,
    sum(wx_num) as wx_num,
    sum(payment_num) as payment_num,
    sum(pay_num) as pay_num
from
(
        select
            member_id,
            case
                when sex2 = "女" then "女"
                when sex2 = "男" then "男"
                else "未知"
            end as sex,
            case
                when age2 > 0
                 and age2 <= 30 then '30岁以下'
                when age2 >= 31
                 and age2 <= 35 then '31-35'
                when age2 >= 36
                 and age2 <= 40 then '36-40'
                when age2 >= 41
                 and age2 <= 45 then '41-45'
                when age2 >= 46
                 and age2 <= 50 then '46-50'
                when age2 >= 51
                 and age2 <= 55 then '51-55'
                when age2 >= 56
                 and age2 <= 59 then '56-59'
                when age2 >= 60 then '60+'
                else "未知"
            end as age,
            case when olduser_num=0 then '新增例子' else '重复例子' end as older_type,
            wx_num,
            payment_num,
            pay_num
        from temp.temp_20250818_taijiapp_hour_campion_user2

    ) a
group by
    age,
    sex,
    older_type
 GROUPING SETS (
        (
         age,sex
        ),
        (
         age,sex,older_type
        )
    )