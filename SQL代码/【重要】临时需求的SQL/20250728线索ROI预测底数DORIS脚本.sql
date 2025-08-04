
-- 改用账户日CAC进行计算
drop table if exists tmp.cost_xiansuo;
CREATE  TABLE tmp.cost_xiansuo AS
    (SELECT cost_id
          , ad_id as ad_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM wuhan_hive.da.da_course_daily_cost_by_adid
     WHERE dt = '2025-08-03'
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
          , a.special_id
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
          , a.wx_active
          , a.collect_active
          , a.cac
          , a.cac_real
          , a.d_date
          , a.dt
          , a.is_get_ticket
          , a.is_abroad

     FROM wuhan_hive.dws.dws_sale_camping_user_day a
     WHERE a.dt = '2025-08-03'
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
     WHERE dt = '2025-08-03'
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
             , IF( e.user_id IS NOT NULL, 1, 0)                                               AS ifbuy
             , NVL(e.pay_num, 0)                                                             AS pay_num
             , NVL(e.pay_sum, 0)                                                             AS pay_sum

             , a.wx_active
             , a.collect_active
             -- 人为定义非标等渠道的消耗
             , COALESCE(a.cac, d.cac, 0)                                                     AS cac
             , COALESCE(a.cac_real, d.cac_real, 0)                                           AS cac_real
        FROM tmp.users_xiansuo a
                 LEFT JOIN tmp.cac_xiansuo d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.ad_id=a.ad_id
                               AND d.d_date = a.d_date
         LEFT JOIN dws.dws_sale_buy_course_day e
                    on a.xe_id = e.user_id
                   and a.special_id = e.owner_class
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
      where dt = '2025-08-04'
      ) a
left join
    (
select SUBSTRING(ad_id,4)as ad_id
      , max(cac)             as cac
 from wuhan_hive.dwd.dwd_daily_cac_plan
 where dt = '2025-08-04'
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
    (SELECT '2025-08-04'                                                AS d_date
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
