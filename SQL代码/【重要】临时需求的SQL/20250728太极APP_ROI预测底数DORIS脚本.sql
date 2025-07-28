
DROP TABLE IF EXISTS tmp.effective_order;
CREATE  TABLE tmp.effective_order AS
SELECT *
FROM wuhan_hive.ods.ods_xiaoe_order_dt
WHERE  STR_TO_DATE(pay_time, '%Y-%m-%d %H:%i:%s') <= '2025-07-28 15:00:00'
  and dt ='2025-07-27'
  AND resource_type IN (8, 100008)
  AND order_state IN (1, 10, 11)
  AND xiaoe_order_type != '开放API导入订单'
  AND price > 0
ORDER BY pay_time desc
;

DROP TABLE IF EXISTS tmp.total_buy;
CREATE  TABLE tmp.total_buy AS
SELECT od.user_id
     , od.owner_class
     , MAX(xs.conversion_stage)   AS conversion_stage
     , SUM(od.refund_money / 100) AS refund_money
     , SUM(pg.unit_pay_num)       AS pay_num
     , SUM(pg.unit_pay_sum)       AS pay_sum
FROM wuhan_hive.dw.dws_xiaoe_periods_goods_day pg
 INNER JOIN
     tmp.effective_order od
     ON od.resource_id = pg.xe_id
         LEFT JOIN
     wuhan_hive.dwd.dwd_xiaoe_special xs
     ON od.resource_id = xs.special_id
WHERE pg.xe_id IS NOT NULL
GROUP BY od.user_id
       , od.owner_class;


DROP TABLE IF EXISTS tmp.first_buy;
CREATE  TABLE tmp.first_buy AS
SELECT user_id
     , owner_class
     , pay_time                 AS first_pay_time
     , unit_pay_num             AS first_pay_num
     , unit_pay_sum             AS first_pay_sum
     , CASE order_state
           WHEN 0 THEN '未支付'
           WHEN 1 THEN '支付成功'
           WHEN 2 THEN '支付失败'
           WHEN 10 THEN '主动全部退款成功'
           WHEN 11 THEN '发起过部分退款'
           ELSE order_state END AS order_state
     , refund_money
     , refund_created_at
FROM (SELECT od.user_id
           , od.owner_class
           , od.pay_time
           , od.order_state
           , od.refund_money / 100                                                               AS refund_money
           , od.refund_created_at
           , pg.unit_pay_num
           , pg.unit_pay_sum
           , ROW_NUMBER() OVER (PARTITION BY od.user_id,od.owner_class ORDER BY od.pay_time ASC) AS rnum -- 如果同一期支付多次 只取首次支付成功时间
      FROM wuhan_hive.dw.dws_xiaoe_periods_goods_day pg
               INNER JOIN
           tmp.effective_order od
           ON od.resource_id = pg.xe_id
      WHERE pg.xe_id IS NOT NULL
        AND pg.goods_name RLIKE '正位塑形瑜伽|筑基|变美|八段锦|中医三维驻颜|舞|瑜伽') a -- 古典舞 可能会有其他名称 这里调整为匹配舞
WHERE rnum = 1;

TRUNCATE TABLE dws.dws_sale_buy_course_day;
INSERT INTO dws.dws_sale_buy_course_day
SELECT tb.user_id
     , tb.owner_class
     , tb.conversion_stage
     , tb.pay_num
     , tb.pay_sum
     , tb.refund_money
     , fb.first_pay_time
     , fb.first_pay_num
     , fb.first_pay_sum
     , fb.order_state       AS first_order_state
     , fb.refund_money      AS first_refund_money
     , fb.refund_created_at AS first_refund_created_at
FROM total_buy tb
         LEFT JOIN
     first_buy fb
     ON tb.user_id = fb.user_id
         AND tb.owner_class = fb.owner_class
order by first_pay_time desc;

-- 太极APP的消耗数据直接使用原始的账户ID
DROP TABLE if EXISTS tmp.cost_taiji_app;
CREATE TABLE tmp.cost_taiji_app AS
    (SELECT row_cost_id AS cost_id
          , ad_id    as ad_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM wuhan_hive.da.da_course_daily_cost_by_adid
     WHERE dt = '2025-07-27'
     GROUP BY row_cost_id
            , ad_id
            , d_date);


DROP TABLE IF EXISTS tmp.users_taiji_app;
CREATE  TABLE tmp.users_taiji_app AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT a.member_id
          , a.cat
          , a.ad_department
          , a.platform
          , a.platform_name
          , a.pos
          , a.cost_id
          , a.cost_id2
          , a.active_cost_id
          , a.ad_id as ad_id
          , a.sucai_id
          , a.created_at
          , a.wx_rel_status
          , a.goods_name
          , a.xe_id
          , a.trade_state
          , a.member_status
          , a.sales_id
          , a.sales_name
          , a.ifbuy
          , a.first_pay_time
          , a.pay_num
          , a.pay_sum
          , a.cac
          , a.cac_real
          , a.d_date
          , a.is_abroad
          , a.special_id

     FROM wuhan_hive.dws.dws_sale_taiji_app_camping_user_day  a
     WHERE  STR_TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2)), '%Y-%m-%d') >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       AND a.dt ='2025-07-27'
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码
    );

-- 根据激活解析的 账户 计划 来解析账号
DROP TABLE IF EXISTS tmp.user_num_taiji_app;
CREATE  TABLE tmp.user_num_taiji_app AS
    (SELECT active_cost_id as cost_id2
          , ad_id
          , d_date
          , COUNT(*) num
     FROM tmp.users_taiji_app
     WHERE  member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
     -- and to_date(created_at) >= '2024-07-01'
     GROUP BY active_cost_id
            , ad_id
            , d_date);

DROP TABLE IF EXISTS tmp.day_parse_rate_taiji_app;
CREATE  TABLE  tmp.day_parse_rate_taiji_app  AS
SELECT d_date,
       total_num,
       parse_nums,
       parse_nums / total_num AS parse_rate
FROM (SELECT d_date
           , COUNT(*)                              total_num
           , SUM(`if`(cost_id2 ='99999', 0, 1)) AS parse_nums -- 前置已处理为 99999
      FROM tmp.users_taiji_app
      WHERE member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
      -- and to_date(created_at) >= '2024-07-01'
      GROUP BY d_date) T;


DROP TABLE IF EXISTS tmp.cac_taiji_app;
CREATE  TABLE tmp.cac_taiji_app AS
    SELECT cost_id,
           ad_id,
           t.d_date,
           cac,
           cac_real,
           cac_real * day_parse_rate.parse_rate as  cac_real_weighted -- 加权的CAC_REAL
    FROM
    (SELECT a.cost_id
          , a.ad_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM tmp.cost_taiji_app a
              LEFT JOIN tmp.user_num_taiji_app  b
                        ON a.cost_id = b.cost_id2
                            AND a.ad_id=b.ad_id
                            AND a.d_date = b.d_date

     )t
left join tmp.day_parse_rate_taiji_app day_parse_rate
on t.d_date = day_parse_rate.d_date
;




DROP TABLE IF EXISTS tmp.user_info_taiji_app;
CREATE  TABLE tmp.user_info_taiji_app AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id
             , a.cat
             , a.ad_department
             , a.platform_name
             , a.pos
             , a.created_at
             , a.wx_rel_status
             , a.goods_name
             , a.xe_id
             , a.trade_state
             , a.member_status
             , a.sales_id
             , a.cost_id2                                                                    AS cost_id -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
             , a.active_cost_id                                                              AS active_cost_id -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
             , a.ad_id
             , IF(e.user_id IS NOT NULL, 1, 0)                                               AS ifbuy
             , NVL(e.pay_num, 0)                                                             AS pay_num
             , NVL(e.pay_sum, 0)                                                             AS pay_sum

             -- 人为定义非标等渠道的消耗
             , COALESCE(a.cac, d.cac, 0)                                                     AS cac
             , COALESCE(a.cac_real, d.cac_real, 0)                                           AS cac_real
             , COALESCE( d.cac_real_weighted, 0)                                             AS cac_real_weighted
             , a.is_abroad

        FROM tmp.users_taiji_app a
                 LEFT JOIN tmp.cac_taiji_app d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.ad_id=a.ad_id
                               AND d.d_date = a.d_date
                 LEFT JOIN dws.dws_sale_buy_course_day e
                    on a.xe_id = e.user_id
                   and a.special_id = e.owner_class
            );

drop table if exists tmp.user_info2_taiji_app;
create  table tmp.user_info2_taiji_app as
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
     , active_cost_id as cost_id
     , ad_id
     , ifbuy
     , pay_num
     , pay_sum
     , cac
     , cac_real
     ,cac_real_weighted
from tmp.user_info_taiji_app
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
       a.cost_id2,
       a.ad_id2,
       a.ifbuy,
       a.pay_num,
       a.pay_sum,
       b.cac,
       b.cac as cac_real,
       b.cac_weighted as cac_real_weighted
from (select member_id
           , member_status
           , trade_state
           , sales_id
           , created_at
           , goods_name
           , cat
           , ad_department
           , platform_name
           , price
           , pos
           , cost_id2
           , ad_id2
           , 0 as ifbuy
           , 0 as pay_num
           , 0 as pay_sum
      from dws.dws_taji_app_xt_user
      where created_at >= '2025-07-28'
      ) a
left join
    (
select
    -- 使用 SUBSTRING_INDEX 函数替代 split 函数
    SUBSTRING_INDEX(SUBSTRING_INDEX(ad_id, '_', 2), '_', -1) as ad_id
    , max(cac) as cac
    , max(cac_weighted) as cac_weighted
from
    wuhan_hive.dwd.dwd_daily_taiji_app_cac_plan
where
    dt = '2025-07-28'
group by
    SUBSTRING_INDEX(SUBSTRING_INDEX(ad_id, '_', 2), '_', -1)

    )b
on a.ad_id2 = b.ad_id

;

DROP TABLE IF EXISTS tmp.mid_taiji_app;
CREATE  TABLE tmp.mid_taiji_app AS
    ( -- 按期次+投放属性聚合用户
        SELECT STR_TO_DATE(user_info.created_at, '%Y-%m-%d') AS d_date
             , user_info.goods_name
             , user_info.cat
             , user_info.ad_department
             , user_info.platform_name
             , user_info.pos
             , CONCAT('id_', nvl(cost_id,'99999'))                                                AS cost_id
             , CONCAT('id_', ad_id)                                                             AS ad_id
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
            , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real_weighted,
                      0))                                                                         AS cost_real_weighted
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, 1,
                        0))                                                                    AS user_num           -- 例子数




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

        FROM tmp.user_info2_taiji_app user_info
        GROUP BY STR_TO_DATE(user_info.created_at, '%Y-%m-%d')
               , user_info.goods_name
               , user_info.cat
               , user_info.ad_department
               , user_info.platform_name

               , user_info.pos
               , user_info.cost_id
               , CONCAT('id_', ad_id));


DROP TABLE IF EXISTS tmp.c_app_course_period_taiji_app_adid_dashboard_250728;
CREATE TABLE tmp.c_app_course_period_taiji_app_adid_dashboard_250728 AS
    (SELECT '2025-07-28'                                                AS d_date
          , goods_name                                                  AS goods_name
          , NVL(cat, '未知')                                             AS h5_cat               -- 20241125新增品类
          , NVL(ad_department, '未知')                                   AS h5_ad_department
          , NVL(platform_name, '未知')                                   AS h5_platform_name
          , NVL(pos, '未知')                                             AS h5_pos
          , NVL(cost_id, '未知')                                         AS cost_id
          , NVL(ad_id, '未知')                                           AS ad_id
          , SUM(COST)                                                   AS COST
          , SUM(cost_real)                                              AS cost_real
          , SUM(cost_real_weighted)                                     AS cost_real_weghted
          , SUM(submit_num)                                             AS submit_num
          , SUM(payment_num)                                            AS payment_num
          , SUM(user_num)                                               AS user_num
          , SUM(pay_user_num)                                           AS pay_user_num
          , SUM(pay999_user_num)                                        AS pay999_user_num
          , SUM(pay1980_user_num)                                       AS pay1980_user_num
          , SUM(pay_num)                                                AS pay_num
          , SUM(pay_sum)                                                AS pay_sum
          , NVL(SUM(pay_sum) / SUM(cost_real), 0)                       AS roi
          , NVL(SUM(pay_sum) / SUM(cost_real_weighted), 0)              AS roi_weighted
          , NVL(SUM(pay_num) / SUM(user_num) * 100, 0)                  AS conv_rate
          , NVL(SUM(cost_real) / SUM(user_num), 0)                      AS cac
          , NVL(SUM(cost_real_weighted) / SUM(user_num), 0)             AS cac_weighted

     FROM tmp.mid_taiji_app mid
     GROUP BY  goods_name
            , cat
            , ad_department
            , platform_name
            , pos
            , cost_id
            , ad_id
      );
select d_date,
       goods_name,
       h5_cat,
       h5_ad_department,
       h5_platform_name,
       h5_pos,
       cost_id,
       ad_id,
       COST,
       cost_real,
       cost_real_weghted,
       submit_num,
       payment_num,
       user_num,
       pay_user_num,
       pay999_user_num,
       pay1980_user_num,
       pay_num,
       pay_sum,
       roi,
       roi_weighted,
       conv_rate,
       cac,
       cac_weighted
FROM
tmp.c_app_course_period_taiji_app_adid_dashboard_250728
where  h5_cat = '太极'
and goods_name in (
      '【250707期】•武当秘传太极养生功•5天训练营'
    , '【250709期】•武当秘传太极养生功•5天训练营'
    , '【250711期】•武当秘传太极养生功•5天训练营'
    , '【250713期】•武当秘传太极养生功•5天训练营'
    , '【250715期】•武当秘传太极养生功•5天训练营'
    , '【250717期】•武当秘传太极养生功•5天训练营'
    , '【250719期】•武当秘传太极养生功•5天训练营'
    , '【250721期】•武当秘传太极养生功•5天训练营'
    , '【250723期】•武当秘传太极养生功•5天训练营'
    , '【250725期】•武当秘传太极养生功•5天训练营'
    , '【250727期】•武当秘传太极养生功•5天训练营'
    , '【250729期】•武当秘传太极养生功•5天训练营'
    )
and h5_ad_department IN ('信息流三部','信息流四部')
and cost_id not in ('id_99999','id_');

