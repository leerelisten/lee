
--指定期次画像打标
select a.member_id
     , a.goods_name
     , pos
     , g.age
     , g.city
     , g.influence
     , g.interest
     , g.sex
from (select member_id
           , goods_name
           , pos
           , if(is_get_ticket = '2是',1,0) as is_get_ticket
            , ifcollect
      from dws.mid_sale_camping_user_eight
      where dt in ('2025-07-01','2025-07-03')
        and pos in (
                    '百度搜索', '百度信息流', '百度轻舸搜索', '百度信息流北京'
          )
        and goods_name rlike '太极养生功•5天训练营'
        and member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
      ) a
         LEFT JOIN (
    -- 新增画像数据 添加去重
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
    WHERE dt = '2025-07-10'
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
           , IF(city_level IN ('一线城市', '新一线城市', '二线城市'), 1, 0)) g
                   ON a.goods_name = g.goods_name
                       AND a.member_id = g.member_id
;



--指定版位期次画像漏斗
select a.member_id,
       a.goods_name,
       a.ad_department,
       a.biaodan,
       a.is_pay_num,
       a.is_add_wecaht,
       a.ifcome0,
       a.ifok0,
       a.ifcome1,
       a.ifok1,
       a.ifcome2,
       a.ifok2,
       a.ifcome3,
       a.ifok3,
       a.ifcome4,
       a.ifok4,
       a.is_coupon,
       a.is_buy
from (select member_id
           , goods_name
           , ad_department
           , 1                                                                as biaodan
           , if(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, 1, 0) as is_pay_num
           , IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                wx_rel_status IN (2, 3, 4), 1,
                0)                                                            as is_add_wecaht

           , iF(
            member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0,
            ifcome0,
            0)                                                                as ifcome0

           , iF(
            member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0,
            ifok0,
            0)                                                                as ifok0


           , iF(
            member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0,
            ifcome1,
            0)                                                                as ifcome1
           , iF(
            member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0,
            ifok1,
            0)                                                                as ifok1


           , iF(
            member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0,
            ifcome2,
            0)                                                                as ifcome2
           , iF(
            member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0,
            ifok2,
            0)                                                                as ifok2

           , iF(
            member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0,
            ifcome3,
            0)                                                                as ifcome3

           , iF(
            member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0,
            ifok3,
            0)                                                                as ifok3

           , iF(
            member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0,
            ifcome4,
            0)                                                                as ifcome4

           , iF(
            member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0,
            ifok4,
            0)                                                                as ifok4

           , iF(
            member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND is_get_ticket = '2是',
            1,
            0)                                                                as is_coupon
           , iF(
            member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 and pay_num > 0,
            1,
            0)                                                                as is_buy
      from dws.dws_sale_camping_user_day
      where dt = '2025-07-10'
        and substr(goods_name, 2, 6) between '250701' and '250703'
        and pos in (
                    '百度搜索', '百度信息流', '百度轻舸搜索', '百度信息流北京'
          )
        and goods_name rlike '太极养生功•5天训练营'
      )a
;


--分AI/人工 去看领劵率、领劵转化率
select
   goods_period
    ,sales_sop_type
    ,hours
    ,user_num
    ,is_get_ticket
    ,is_get_ticket_order
    ,nvl(is_get_ticket/user_num,0) as is_get_rate
    ,nvl(is_get_ticket_order/is_get_ticket,0) as is_get_rate

from (select substr(goods_name, 4, 5)  as goods_period
           , SUBSTR(created_at, 1, 13) as hours
           , if(sales_sop_type= '无','人工','AI') as sales_sop_type
           , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                    is_get_ticket = '2是', 1,
                    0))                AS is_get_ticket       -- 领劵人数
           , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                      NULL))           AS user_num            -- 例子数
           , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                    is_get_ticket = '2是', pay_num_D4,
                    0))                AS is_get_ticket_order -- 领劵购买订单数
      from dws.mid_sale_camping_user_four
      where dt  between  '2025-06-21' and '2025-07-09'
 --   and substr(goods_name,2,6) between '250621' and '250709'
        and goods_name rlike '武当秘传太极养生功•5天训练营'
      group by substr(goods_name, 4, 5)
             , SUBSTR(created_at, 1, 13)
             ,if(sales_sop_type= '无','人工','AI')
      )a

;


--按照经营模版之前错误的处理逻辑
select
     goods_period
    ,sales_sop_type
    ,hours
    ,user_num
    ,is_get_tick_d4
    , is_get_ticket_all
    ,is_get_ticket_order
    ,nvl(is_get_tick_d4/user_num,0) as is_get_rate
    ,nvl(is_get_ticket_order/is_get_ticket_all,0) as is_get_order_rate

from (select substr(goods_name, 4, 5)                as goods_period
           , SUBSTR(created_at, 1, 13)               as hours
           , if(sales_sop_type = '无', '人工', 'AI') as sales_sop_type
           , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                    get_ticket_all = '2是', 1,
                    0))                              AS is_get_ticket_all       -- 领劵人数
            , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                    is_get_ticket = '2是', 1,
                    0))                              AS is_get_tick_d4       -- 领劵人数
           , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                      NULL))                         AS user_num            -- 例子数
           , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                    is_get_ticket = '2是', pay_num_D4,
                    0))                              AS is_get_ticket_order -- 领劵购买订单数
      from (select a.*
                 , b.is_get_ticket as get_ticket_all
            from (select *
                  from wuhan_hive.dws.mid_sale_camping_user_four
                  where dt between '2025-06-01' and '2025-07-09'
                    --   and substr(goods_name,2,6) between '250621' and '250709'
                    and goods_name rlike '武当秘传太极养生功•5天训练营') a
                     left join (select *
                                from wuhan_hive.dws.dws_sale_camping_user_day
                                where dt = '2025-07-12') b
                               on a.place_order_id = b.place_order_id) aa
      group by substr(goods_name, 4, 5)
             , SUBSTR(created_at, 1, 13)
             , if(sales_sop_type = '无', '人工', 'AI'))bb

;



--代理信息
drop TABLE IF EXISTS cost_agent;
CREATE TEMPORARY TABLE cost_agent as
SELECT
    concat('id_',cost_id)            as cost_id                                                  -- 账户id
     , operation_agent                                                          -- 开户代理
     , ad_method                                                           -- 自投/代投
     , full_version_name                                                   -- 完整名称
     , d_cat
     , d_platform
     , d_pos
     , start_date
     , end_date
FROM dim.dim_place_costname_zip
WHERE cost_id <> ''
;

drop table if exists message_data;
create temporary table message_data as
select a.d_date
     , b.d_platform
     , b.d_pos
     , c.pos_1
     , a.cost_id
     , a.ad_id
     , sum(cost_real) as cost_real
     , sum(user_num) as user_num
     , nvl(sum(cost_real)/sum(user_num),0) as cac
from (select d_date
           ,  split(cost_id,'&')[0]  as cost_id
           , ad_id
          , sum(cost_real) as cost_real
          , sum(user_num) as user_num
      from app.c_app_course_daily_dashboard_waste_adid_monitor
      where dt = '2025-07-20'
        and d_date >= '2025-07-01'
      and cost_id not rlike '太极APP'
      group by d_date,  split(cost_id,'&')[0], ad_id

      ) a

    left join  cost_agent b
    on a.cost_id = b.cost_id
    and a.d_date between b.start_date and b.end_date

         left join
     (SELECT pos
           , pos_1
      FROM ods.ods_pos_transform
      WHERE dt = DATE_SUB(CURRENT_DATE, 1)
      group by pos
             , pos_1) c
     on b.d_pos = c.pos
group by a.d_date, b.d_platform, b.d_pos, c.pos_1, a.cost_id, a.ad_id

;


------历史数据到15点全数据

-- 改用账户日CAC进行计算
drop table if exists cost;
CREATE TEMPORARY TABLE cost AS
    (SELECT cost_id
          , if(cost_id REGEXP '[\u4e00-\u9fa5]',cost_id,ad_id) as ad_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '2025-07-27'
     GROUP BY cost_id
            , if(cost_id REGEXP '[\u4e00-\u9fa5]',cost_id,ad_id)
            , d_date);


drop table if exists users;
CREATE TEMPORARY TABLE users AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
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
          , if(a.cost_id2 REGEXP '[\u4e00-\u9fa5]',a.cost_id2,a.ad_id) as ad_id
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
     FROM dws.dws_sale_camping_user_day a
     WHERE a.dt = '2025-07-27'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       --这里先注释掉 背景：20250403 发现业务方有 期次包含“测试”二字 但是数据是需要的
--        AND a.goods_name NOT LIKE '%测试%'
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码
    );


drop table if exists user_num;
CREATE TEMPORARY TABLE
    user_num AS
    (SELECT cost_id2
          , ad_id
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '2025-07-27'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
     -- and to_date(created_at) >= '2024-07-01'
     GROUP BY cost_id2
            , ad_id
            , d_date);


drop table if exists cac;
CREATE TEMPORARY TABLE cac AS
    (SELECT a.cost_id
          , a.ad_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2
                            AND a.ad_id=b.ad_id
                            AND a.d_date = b.d_date);


drop table if exists user_info;
CREATE TEMPORARY TABLE user_info AS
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
             , a.ad_id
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
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.ad_id=a.ad_id
                               AND d.d_date = a.d_date
               );




msck repair table dwd.dwd_daily_cac_plan;
msck repair table dw.dws_xt_user;

drop table if exists user_info2;
create temporary table user_info2 as
select member_id
     ,member_status
     ,trade_state
     , sales_id
     , created_at
     , goods_name
     , cat
     , ad_department
     , platform_name
     , pos
     , cost_id
     , ad_id
     , ifbuy
     , pay_num
     , pay_sum
     , cac
     , cac_real
from user_info
union all
--当天解析的0-15点的例子

select a.member_id,
       a.member_status,
       a.trade_state,
       a.sales_id,
       a.created_at,
       a.goods_name,
       a.cat,
       a.ad_department,
       a.platform_name,
       a.pos,
       a.cost_id,
       a.ad_id,
       a.ifbuy,
       a.pay_num,
       a.pay_sum,
       b.cac as cac ,
       b.cac as cac_real
from (select
           cast(member_id as int) as member_id
           , member_status
           , trade_state
           , cast(sales_id as int)sales_id
           , cast(created_at  as string) as created_at
           , goods_name
           , cat
           , ad_department
           , platform_name
           , price
           , pos
           , cost_id
           , ad_id
           , 0 as ifbuy
           , 0 as pay_num
           , 0 as pay_sum
      from dw.dws_xt_user
      where dt = '2025-07-28'
      ) a
left join
    (
select split(ad_id, '_')[1] as ad_id
      , max(cac)             as cac
 from dwd.dwd_daily_cac_plan
 where dt = '2025-07-28'
 group by split(ad_id, '_')[1]

    )b
on a.ad_id = b.ad_id

;


drop table if exists mid;
CREATE TEMPORARY TABLE mid AS
    ( -- 按期次+投放属性聚合用户
        SELECT TO_DATE(created_at)                                                      AS d_date
             , goods_name
             , cat
             , ad_department
             , platform_name
             , pos
             , CONCAT('id_', cost_id)                                                             AS cost_id
             , CONCAT('id_', ad_id)                                                               AS ad_id
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))                                                                    AS user_num           -- 例子数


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

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                      0))                                                                         AS pay_sum            -- 正价课GMV

        FROM user_info2
        GROUP BY TO_DATE(created_at)
               , goods_name
               , cat
               , ad_department
               , platform_name
               , pos
               , CONCAT('id_', cost_id)
               , CONCAT('id_', ad_id));



drop table if exists temp.c_app_course_period_adid_dashboard_temp_0728;
CREATE TABLE temp.c_app_course_period_adid_dashboard_temp_0728          AS
    (SELECT '2025-07-28'                                                AS d_date
          , goods_name
          , NVL(cat, 'ALL-汇总')                                        AS cat               --20241125新增品类
          , NVL(ad_department, 'ALL-汇总')                              AS ad_department
          , NVL(platform_name, 'ALL-汇总')                              AS platform_name
          , NVL(pos, 'ALL-汇总')                                        AS pos
          , NVL(cost_id, 'ALL-汇总')                                    AS cost_id
          , NVL(ad_id, 'ALL-汇总')                                      AS ad_id
          , SUM(COST)                                                   AS COST
          , SUM(cost_real)                                              AS cost_real
          , SUM(submit_num)                                             AS submit_num
          , SUM(payment_num)                                            AS payment_num
          , SUM(user_num)                                               AS user_num

          , SUM(pay_user_num)                                           AS pay_user_num
          , SUM(pay999_user_num)                                        AS pay999_user_num
          , SUM(pay1980_user_num)                                       AS pay1980_user_num
          , SUM(pay_num)                                                AS pay_num
          , SUM(pay_sum)                                                AS pay_sum
          , NVL(SUM(pay_sum) / SUM(cost_real), 0)                       AS roi
          , NVL(SUM(pay_num) / SUM(user_num) * 100, 0)                  AS conv_rate
          , NVL(SUM(cost_real) / SUM(user_num), 0)                      AS cac
     FROM mid
     GROUP BY  goods_name
            , cat
            , ad_department
            , platform_name
            , pos
            , cost_id
            , ad_id
                                                     -- 00000000000
         );


select
       goods_name
     , cat
     , ad_department
     , platform_name
     , pos
     , split(cost_id, '_')[1]           AS  `账号ID`
     , split(ad_id, '_')[1]             AS  `计划ID`
     , cost
     , cost_real
     , cost_real                        AS  `实际消耗_太极APP加权`
     , user_num                         AS  `例子数`
     , pay_user_num
     , pay999_user_num
     , pay1980_user_num
     , pay_num                          AS `一转订单数`
     , pay_sum                          AS `GMV`
     , roi
     , roi AS roi_weighted
     , conv_rate
     , nvl(pay_user_num / user_num*100, 0) as conv_rate_2
     , cac
     , cac                              AS `CAC_太极APP加权`
     , '信息流' AS flag
from temp.c_app_course_period_adid_dashboard_temp_0728
where  goods_name in (
     '【250707期】•武当秘传太极养生功•5天训练营'
    ,'【250709期】•武当秘传太极养生功•5天训练营'
    ,'【250711期】•武当秘传太极养生功•5天训练营'
    ,'【250713期】•武当秘传太极养生功•5天训练营'
    ,'【250715期】•武当秘传太极养生功•5天训练营'
    ,'【250717期】•武当秘传太极养生功•5天训练营'
    ,'【250719期】•武当秘传太极养生功•5天训练营'
    ,'【250721期】•武当秘传太极养生功•5天训练营'
    ,'【250723期】•武当秘传太极养生功•5天训练营'
    ,'【250725期】•武当秘传太极养生功•5天训练营'
    ,'【250727期】•武当秘传太极养生功•5天训练营'
    ,'【250729期】•武当秘传太极养生功•5天训练营'
    )
  and cat = '太极'
  and platform_name <> '太极APP'
;






--------------------------------------doris sql----------------------------------------------------------

-- 改用账户日CAC进行计算
drop table if exists tmp.cost_xiansuo;
CREATE  TABLE tmp.cost_xiansuo AS
    (SELECT cost_id
          , ad_id as ad_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM wuhan_hive.da.da_course_daily_cost_by_adid
     WHERE dt = '2025-07-27'
     GROUP BY cost_id
            , ad_id
            , d_date);




drop table if exists tmp.users_xiansuo;
CREATE  TABLE tmp.users_xiansuo AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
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
        --  , if(a.cost_id2 REGEXP '[\u4e00-\u9fa5]',a.cost_id2,a.ad_id) as ad_id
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
     FROM wuhan_hive.dws.dws_sale_camping_user_day a
     WHERE a.dt = '2025-07-27'
       AND  STR_TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2)), '%Y-%m-%d') >= '2024-05-01'

       AND a.created_at >= '2024-05-01'
       -- 这里先注释掉 背景：20250403 发现业务方有 期次包含“测试”二字 但是数据是需要的
--        AND a.goods_name NOT LIKE '%测试%'
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码
    );


drop table if exists tmp.user_num_xiansuo;
CREATE  TABLE tmp.user_num_xiansuo AS
    (SELECT cost_id2
          , ad_id
          , d_date
          , COUNT(*) num
     FROM tmp.users_xiansuo
     WHERE dt = '2025-07-27'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
     -- and to_date(created_at) >= '2024-07-01'
     GROUP BY cost_id2
            , ad_id
            , d_date);


drop table if exists tmp.cac_xiansuo;
CREATE  TABLE tmp.cac_xiansuo AS
    (SELECT a.cost_id
          , a.ad_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM tmp.cost_xiansuo a
              LEFT JOIN tmp.user_num_xiansuo b
                        ON a.cost_id = b.cost_id2
                            AND a.ad_id=b.ad_id
                            AND a.d_date = b.d_date);


drop table if exists tmp.user_info_xiansuo;
CREATE  TABLE tmp.user_info_xiansuo AS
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
             , a.ad_id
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
        FROM tmp.users_xiansuo a
                 LEFT JOIN tmp.cac_xiansuo d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.ad_id=a.ad_id
                               AND d.d_date = a.d_date
               );






drop table if exists tmp.user_info2_xiansuo;
create  table tmp.user_info2_xiansuo as
select member_id
     ,member_status
     ,trade_state
     , sales_id
     , created_at
     , goods_name
     , cat
     , ad_department
     , platform_name
     , pos
     , cost_id
     , ad_id
     , ifbuy
     , pay_num
     , pay_sum
     , cac
     , cac_real
from tmp.user_info_xiansuo
union all
-- 当天解析的0-15点的例子

select a.member_id,
       a.member_status,
       a.trade_state,
       a.sales_id,
       a.created_at,
       a.goods_name,
       a.cat,
       a.ad_department,
       a.platform_name,
       a.pos,
       a.cost_id,
       a.ad_id,
       a.ifbuy,
       a.pay_num,
       a.pay_sum,
       b.cac as cac ,
       b.cac as cac_real
from (select
           cast(member_id as int) as member_id
           , member_status
           , trade_state
           , cast(sales_id as int)sales_id
           , cast(created_at  as string) as created_at
           , goods_name
           , cat
           , ad_department
           , platform_name
           , price
           , pos
           , cost_id
           , ad_id
           , 0 as ifbuy
           , 0 as pay_num
           , 0 as pay_sum
      from wuhan_hive.dw.dws_xt_user
      where dt = '2025-07-28'
      ) a
left join
    (
select SUBSTRING(ad_id,4)as ad_id
      , max(cac)             as cac
 from wuhan_hive.dwd.dwd_daily_cac_plan
 where dt = '2025-07-28'
 group by SUBSTRING(ad_id,4)

    )b
on a.ad_id = b.ad_id

;


drop table if exists tmp.mid_xiansuo;
CREATE  TABLE tmp.mid_xiansuo AS
    ( -- 按期次+投放属性聚合用户
        SELECT STR_TO_DATE(created_at, '%Y-%m-%d') AS d_date

             , goods_name
             , cat
             , ad_department
             , platform_name
             , pos
             , CONCAT('id_', cost_id)                                                             AS cost_id
             , CONCAT('id_', ad_id)                                                               AS ad_id
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))                                                                    AS user_num           -- 例子数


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

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                      0))                                                                         AS pay_sum            -- 正价课GMV

        FROM tmp.user_info2_xiansuo
        GROUP BY STR_TO_DATE(created_at, '%Y-%m-%d')
               , goods_name
               , cat
               , ad_department
               , platform_name
               , pos
               , CONCAT('id_', cost_id)
               , CONCAT('id_', ad_id));



drop table if exists tmp.c_app_course_period_adid_dashboard_temp_0728;
CREATE TABLE tmp.c_app_course_period_adid_dashboard_temp_0728          AS
    (SELECT '2025-07-28'                                                AS d_date
          , goods_name
          , NVL(cat, 'ALL-汇总')                                        AS cat               -- 20241125新增品类
          , NVL(ad_department, 'ALL-汇总')                              AS ad_department
          , NVL(platform_name, 'ALL-汇总')                              AS platform_name
          , NVL(pos, 'ALL-汇总')                                        AS pos
          , NVL(cost_id, 'ALL-汇总')                                    AS cost_id
          , NVL(ad_id, 'ALL-汇总')                                      AS ad_id
          , SUM(COST)                                                   AS COST
          , SUM(cost_real)                                              AS cost_real
          , SUM(submit_num)                                             AS submit_num
          , SUM(payment_num)                                            AS payment_num
          , SUM(user_num)                                               AS user_num

          , SUM(pay_user_num)                                           AS pay_user_num
          , SUM(pay999_user_num)                                        AS pay999_user_num
          , SUM(pay1980_user_num)                                       AS pay1980_user_num
          , SUM(pay_num)                                                AS pay_num
          , SUM(pay_sum)                                                AS pay_sum
          , NVL(SUM(pay_sum) / SUM(cost_real), 0)                       AS roi
          , NVL(SUM(pay_num) / SUM(user_num) * 100, 0)                  AS conv_rate
          , NVL(SUM(cost_real) / SUM(user_num), 0)                      AS cac
     FROM tmp.mid_xiansuo
     GROUP BY  goods_name
            , cat
            , ad_department
            , platform_name
            , pos
            , cost_id
            , ad_id
                                                     -- 00000000000
         );



select
    *
from (select goods_name
           , cat
           , ad_department
           , platform_name
           , pos
           , SUBSTRING(cost_id, 4)                 AS `账号ID`
           , SUBSTRING(ad_id, 4)                   AS `计划ID`
           , cost
           , cost_real
           , cost_real                             AS `实际消耗_太极APP加权`
           , user_num                              AS `例子数`
           , pay_user_num
           , pay999_user_num
           , pay1980_user_num
           , pay_num                               AS `一转订单数`
           , pay_sum                               AS `GMV`
           , roi
           , roi                                   AS roi_weighted
           , conv_rate
           , nvl(pay_user_num / user_num * 100, 0) as conv_rate_2
           , cac
           , cac                                   AS `CAC_太极APP加权`
           , '信息流'                              AS flag
      from tmp.c_app_course_period_adid_dashboard_temp_0728
      where goods_name in (
                           '【250707期】•武当秘传太极养生功•5天训练营', '【250709期】•武当秘传太极养生功•5天训练营',
                           '【250711期】•武当秘传太极养生功•5天训练营', '【250713期】•武当秘传太极养生功•5天训练营',
                           '【250715期】•武当秘传太极养生功•5天训练营', '【250717期】•武当秘传太极养生功•5天训练营',
                           '【250719期】•武当秘传太极养生功•5天训练营', '【250721期】•武当秘传太极养生功•5天训练营',
                           '【250723期】•武当秘传太极养生功•5天训练营', '【250725期】•武当秘传太极养生功•5天训练营',
                           '【250727期】•武当秘传太极养生功•5天训练营', '【250729期】•武当秘传太极养生功•5天训练营'
          )
        and cat = '太极'
        and platform_name <> '太极APP'
      )a
;



------------

-- 业绩道门八段锦 派单
select goods_name
     , sales_name
     , count(case when process_type = 1 then member_id else null end)                              as ai_user_num
     , sum(pay_num_final)                                                                          as pay_num
     , sum(case when process_type = 1 and is_sales_assign_order = 1 then pay_num_final else 0 end) as pai_dan_pay_num
from (select a.member_id
           , a.cat
           , a.ad_department
           , a.platform_name
           , a.department
           , a.user_group
           , a.h5_id
           , a.cost_id2
           , a.ad_id
           , a.pos
           , a.price
           , a.mobile
           , a.link_type_v2
           , a.unionid
           , a.created_at
           , a.wx_add_time
           , a.wx_rel_status
           , a.special_id
           , a.goods_name
           , a.xe_id
           , a.trade_state
           , a.member_status
           , a.sales_id
           , a.sales_name
           , a.sales_sop_type
           , a.pay_num
           , a.pay_sum
           , a.is_abroad
           , a.process_type
           , a.is_sales_assign_order
           , nvl(h.pay_num_allrefund,0)                    as pay_num_allrefund
           , (nvl(a.pay_num,0) - nvl(h.pay_num_allrefund,0)) as pay_num_final
      from (select *
            from wuhan_hive.dws.dws_sale_camping_user_day
            where dt = '2025-08-03'
              and substr(goods_name, 2, 6) between '250625' and '250723'
              and trade_state IN ('SUCCESS', 'PREPARE')
              AND sales_id > 0
              and member_status = 1
              and goods_name rlike '道门八段锦'
              and process_type = 1) a
               left join
           (SELECT * FROM wuhan_hive.dws.dws_sale_buy_course_day_norefund WHERE dt = '2025-08-03') h
           ON a.xe_id = h.user_id
               AND a.special_id = h.owner_class) aa

group by goods_name, sales_name
;


--添加昵称

select goods_name
     , sales_name

     , count(case when department rlike 'AI' then member_id else null end)                         as ai_all_num
     , count(case when process_type = 1 then member_id else null end)                              as ai_zong_liuycheng_num
     , sum(pay_num_final)                                                                          as pay_num
     -- , sum(if(department rlike 'AI',pay_num_final,0) )      as ai_pay_num                                                                    as pay_num
     , sum(case when process_type = 1 and is_sales_assign_order = 1 then pay_num_final else 0 end) as pai_dan_pay_num
     , sum(case when is_sales_assign_order = 1 then pay_num_final else 0 end)                      as pai_dan_pay_num2
    , sum(if(department rlike 'AI',pay_num_final,0) )      as ai_pay_num
from (select a.member_id
           , a.cat
           , a.ad_department
           , a.platform_name
           , a.department
           , a.user_group
           , a.h5_id
           , a.cost_id2
           , a.ad_id
           , a.pos
           , a.price
           , a.mobile
           , a.link_type_v2
           , a.unionid
           , a.created_at
           , a.wx_add_time
           , a.wx_rel_status
           , a.special_id
           , a.goods_name
           , a.xe_id
           , a.trade_state
           , a.member_status
           , a.sales_id
           , a.sales_name
           , a.sales_sop_type
           , a.pay_num
           , a.pay_sum
           , a.is_abroad
           , a.process_type
           , a.is_sales_assign_order
           , nvl(h.pay_num_allrefund, 0)                       as pay_num_allrefund
           , (nvl(a.pay_num, 0) - nvl(h.pay_num_allrefund, 0)) as pay_num_final
           , d.contact_ex_nickname
      from (select *
            from wuhan_hive.dws.dws_sale_camping_user_day
            where dt = '2025-08-04'
              and substr(goods_name, 2, 6) between '250625' and '250723'
              and trade_state IN ('SUCCESS', 'PREPARE')
              AND sales_id > 0
              and member_status = 1
              and goods_name rlike '道门八段锦'
           ) a
               left join
           (SELECT * FROM wuhan_hive.dws.dws_sale_buy_course_day_norefund WHERE dt = '2025-08-04') h
           ON a.xe_id = h.user_id
               AND a.special_id = h.owner_class
               left join (select *
                          from wuhan_hive.ods.ods_xiaoe_member) d
                         on a.member_id = d.id) aa
group by goods_name
       , sales_name
;



-- 例子明细取数
select *
from (select member_id
           , cat
           , ad_department
           , platform_name
           , department
           , user_group
           , h5_id
           , h5_owner_name
           , pos
           , price
           , link_type_v2
           , cost_id2
           , created_at
           , special_id
           , goods_name
           , sales_id
           , member_status
           , trade_state
           , pay_num
           , pay_sum
           , IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, regexp_replace(price, '元', ''), 0) as pay_price
           , if(h5_id in (1428, 1597, 1431, 1454), '均分', '非均分')                                        as if_fenpei_falg
           , if(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, 1, 0)                               as is_pay_user
           , if(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 and member_status = 1, 1,
                0)                                                                                          as is_vaild_user
      FROM dws.dws_sale_camping_user_day
      WHERE dt = '2025-08-07'
        and substr(created_at, 1, 10) between '2025-07-01' and '2025-07-18'
        and h5_id in
            (
             2461, 1997, 2436, 2440, 2000, 2300, 2001, 2468, 2016, 2179, 2016, 2464, 2001, 1995, 2437, 2019, 2295, 2006,
             2017, 2014, 2430, 2435, 2441, 1993, 2442, 2294, 2460, 2462, 2463, 2469, 2211, 2013, 2131, 2018, 2018, 2010,
             2010, 2446, 2446, 2465, 2432, 2433, 2453, 2466, 2168, 2169, 2757, 2726, 2937, 2938, 2569, 2567, 2293, 2454,
             2212, 2630, 2629, 2621, 2622, 2629, 2909, 2910, 2620, 3026, 3024, 3025,1428, 1597, 1431, 1454
                )) a
;

-- 消耗数据
select d_date
     , cat
     , platform
     , price
     , mobile
     , link_type_v1
     , link_type_v2
     , pos
     , ad_department
     , name
     , advertiser_name
     , cost_id
     , row_cost_id
     , agent
     , ad_id
     , type
     , cost
     , cost_real
from da.da_course_daily_cost_by_adid
where dt = '2025-08-07'
  and d_date between '2025-07-01' and '2025-07-18'
  and row_cost_id in
      (
       '1835868017054729', '1833420357436745', '1834437789201610', '1835868016561355', '1837612413988932',
       '1836595353998552', '1835064562937098', '1835868017617994', '1836595351020548', '1836595353302088',
       '1835064561391627', '1835868015562890', '1835064560842123', '1834437787159817', '1834003095053641',
       '1826912751326747', '1828378881232075', '1828918260427785', '1822004339751241', '1828378882266122',
       '1832801175379079', '1834058461163850', '1834797029486601', '1826912750738633', '1834797030038601',
       '1828378883398156', '1834797027570699', '1832801177384324', '1834797032019081', '1834797028043849',
       '1665969342585595776', '1000575820', '617539cf8ab48e3f749e', '1833420355507673', '1834003029343433',
       '1831893509915658', '1837701497173450', '1831893508992203', '1837701496554954', '1837701498556425',
       '1834003027879049', '1834003028362250', '1834003029854346', '1838337648980171', '70359630', '70359629',
       '67205965', '69026971', '70356551', '70356550', '69026969', '69026972', '67700864', '69026970', '67043405',
       '1834003028857482', '1836595352476679', '1835064562445641', '1837612414815555', '1836595351760899',
       '1832801178158215', '1832801178837192', '1834797030480907', '1838337647857675', '1838418276279562',
       '1834797027068425'
          )
;

select is_abroad
     , substr(goods_name, 4, 5)                         as period
     , grouptype
     , cost_cat
     , cost_ad_department
     , cost_platform_name
     , cost_pos
     , cost_id
     , ad_id
     , sum(cost)                                        as cost
     , sum(cost_real)                                   as cost_real
     , sum(cost_real_weghted)                           as cost_real_weghted
     , sum(pay_sum_d8)                                  as pay_sum_d8
     , nvl(sum(pay_sum_d8) / sum(cost_real_weghted), 0) as roi_d8_weighted
     , nvl(sum(pay_sum_d8) / sum(cost_real), 0)         as roi_d8
from app.app_course_taiji_app_period_adid
where dt = '2025-08-07'
  and grouptype = '1_海内外x期次x品类x投放部门x渠道x版位x价格x新链路x手机号x激活账户x激活计划'
  and substr(goods_name, 2, 6) between '250721' and '250731'
--    and h5_cat = '太极'
  and cost_real > 0
group by is_abroad, substr(goods_name, 4, 5), grouptype, cost_cat, cost_ad_department, cost_platform_name, cost_pos,
         cost_id, ad_id
;


-- 例子明细取数
select *
from (select member_id
           , cat
           , ad_department
           , platform_name
           , department
           , user_group
           , h5_id
           , h5_owner_name
           , pos
           , price
           , link_type_v2
           , cost_id2
           , created_at
           , special_id
           , goods_name
           , sales_id
           , member_status
           , trade_state
           , pay_num
           , pay_sum
           , IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, regexp_replace(price, '元', ''), 0) as pay_price
           , if(h5_id in (1428, 1597, 1431, 1454), '均分', '非均分')                                        as if_fenpei_falg
           , if(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, 1, 0)                               as is_pay_user
           , if(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 and member_status = 1, 1,
                0)                                                                                          as is_vaild_user
      FROM dws.dws_sale_camping_user_day
      WHERE dt = '2025-08-07'
        and substr(created_at, 1, 10) between '2025-07-19' and '2025-07-31'
        and ad_department = '信息流三部'
        and cat  in ('中国舞','道门八段锦','古典舞')
        and h5_id in
            (
             2630, 2629, 2621, 2622, 2629, 2909, 2910, 2620, 3026, 3024, 3025, 1428, 1597, 1431, 1454
                )) a
;



-- 消耗数据 非太极品类
select d_date
     , cat
     , platform
     , price
     , mobile
     , link_type_v1
     , link_type_v2
     , pos
     , ad_department
     , name
     , advertiser_name
     , cost_id
     , row_cost_id
     , agent
     , ad_id
     , type
     , cost
     , cost_real
from da.da_course_daily_cost_by_adid
where dt = '2025-08-07'
  and d_date between '2025-07-19' and '2025-07-31'
  and row_cost_id in
      (
'1834003028857482'
,'1836595352476679'
,'1835064562445641'
,'1837612414815555'
,'1836595351760899'
,'1832801178158215'
,'1832801178837192'
,'1834797030480907'
,'1838337647857675'
,'1838418276279562'
,'1834797027068425'
          )
;




-- 国内AI派单
select if(process_type = 1, 'AI', '人工')                                                          as ai_type
     , goods_name
     , substr(goods_name, 4, 5)                                                                    as goods_period
     , sales_name
     , count(case when process_type = 1 then member_id else null end)                              as ai_zong_liuycheng_num
     , sum(pay_num_final)                                                                          as pay_num
     , sum(case when process_type = 1 then pay_num_final else 0 end)                               as pai_dan_pay_num2
     , sum(case when process_type = 1 and is_sales_assign_order = 1 then pay_num_final else 0 end) as pai_dan_pay_num

from (select a.member_id
           , a.cat
           , a.platform_name
           , a.h5_id
           , a.unionid
           , d.contact_ex_nickname
           , a.created_at
           , a.special_id
           , a.goods_name
           , a.xe_id
           , a.sales_id
           , a.sales_name
           , a.sales_sop_type
           , a.pay_num
           , a.pay_sum
           , a.process_type
           , a.is_sales_assign_order
           , h.pay_num_allrefund
           , (nvl(a.pay_num, 0) - nvl(h.pay_num_allrefund, 0)) as pay_num_final

      from (select *
            from wuhan_hive.dws.dws_sale_camping_user_day
            where dt = '2025-08-31'
              and substr(goods_name, 2, 6) between '250725' and '250824'
              and trade_state IN ('SUCCESS', 'PREPARE')
              AND sales_id > 0
              and member_status = 1
              and goods_name rlike '道门八段锦·5天训练营$') a
               left join
           (SELECT * FROM wuhan_hive.dws.dws_sale_buy_course_day_norefund WHERE dt = '2025-08-31') h
           ON a.xe_id = h.user_id
               AND a.special_id = h.owner_class
               left join (select *
                          from wuhan_hive.ods.ods_xiaoe_member) d
                         on a.member_id = d.id) aa
group by if(process_type = 1, 'AI', '人工')
       , goods_name
       , substr(goods_name, 4, 5)
       , sales_name

;




-- 海外AI派单
select if(process_type = 1, 'AI', '人工')                                                          as ai_type
     , goods_name
     , substr(goods_name, 4, 5)                                                                    as goods_period
     , sales_name
     , count(case when process_type = 1 then member_id else null end)                              as ai_zong_liuycheng_num
     , sum(pay_num_final)                                                                          as pay_num
     , sum(case when process_type = 1 then pay_num_final else 0 end)                               as pai_dan_pay_num2
     , sum(case when process_type = 1 and is_sales_assign_order = 1 then pay_num_final else 0 end) as pai_dan_pay_num

from (select a.member_id
           , a.cat
           , a.platform_name
           , a.h5_id
           , a.unionid
           , d.contact_ex_nickname
           , a.created_at
           , a.special_id
           , a.goods_name
           , a.xe_id
           , a.sales_id
           , a.sales_name
           , a.sales_sop_type
           , a.pay_num
           , a.pay_sum
           , a.process_type
           , a.is_sales_assign_order
           , h.pay_num_allrefund
           , (nvl(a.pay_num, 0) - nvl(h.pay_num_allrefund, 0)) as pay_num_final

      from (select *
            from wuhan_hive.dws.dws_sale_camping_user_day
            where dt = '2025-08-31'
              and substr(goods_name, 2, 6) between '250725' and '250824'
              and trade_state IN ('SUCCESS', 'PREPARE')
              AND sales_id > 0
              and member_status = 1
              and goods_name rlike '道门八段锦·5天精修训练营') a
               left join
           (SELECT * FROM wuhan_hive.dws.dws_sale_buy_course_day_norefund WHERE dt = '2025-08-31') h
           ON a.xe_id = h.user_id
               AND a.special_id = h.owner_class
               left join (select *
                          from wuhan_hive.ods.ods_xiaoe_member) d
                         on a.member_id = d.id) aa
group by if(process_type = 1, 'AI', '人工')
       , goods_name
       , substr(goods_name, 4, 5)
       , sales_name


;



---太极派单

select if(process_type = 1, 'AI', '人工')                                                          as ai_type
     , goods_name
     , substr(goods_name, 4, 5)                                                                    as goods_period
     , sales_name
     , count(case when process_type = 1 then member_id else null end)                              as ai_zong_liuycheng_num
     , count(case when process_type = 1 and is_sales_assign_order = 1 then member_id else null end) as paidan_num

     , sum(case when process_type = 1 then pay_num else 0 end)                               as pai_dan_pay_num2
     , sum(case when process_type = 1 and is_sales_assign_order = 1 then pay_num else 0 end) as pai_dan_pay_num
     , sum(case when process_type = 1 and is_sales_assign_order = 1 then pay_num_allrefund else 0 end) as pay_num_allrefund

from (select a.member_id
           , a.cat
           , a.platform_name
           , a.h5_id
           , a.unionid
           , d.contact_ex_nickname
           , a.created_at
           , a.special_id
           , a.goods_name
           , a.xe_id
           , a.sales_id
           , a.sales_name
           , a.sales_sop_type
           , a.first_pay_time
           , a.pay_num
           , a.pay_sum
           , a.process_type
           , a.is_sales_assign_order
           , h.pay_num_allrefund
      from (select *
              ,DATE_FORMAT(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', SUBSTR(goods_name, 2, 6)), '%Y%m%d')), '%Y-%m-%d') as period_date
            from wuhan_hive.dws.dws_sale_camping_user_day
            where dt = '2025-09-01'
              and substr(goods_name, 2, 6) between '250818' and '250824'
              and trade_state IN ('SUCCESS', 'PREPARE')
              AND sales_id > 0
              and member_status = 1
              and goods_name rlike '太极养生功•5天训练营|太极养生功•5天专属训练营') a
               left join
           (SELECT * FROM wuhan_hive.dws.dws_sale_buy_course_day_norefund WHERE dt = '2025-08-31') h
           ON a.xe_id = h.user_id
               AND a.special_id = h.owner_class
               left join (select *
                          from wuhan_hive.ods.ods_xiaoe_member) d
                         on a.member_id = d.id) aa
group by if(process_type = 1, 'AI', '人工')
       , goods_name
       , substr(goods_name, 4, 5)
       , sales_name


;
