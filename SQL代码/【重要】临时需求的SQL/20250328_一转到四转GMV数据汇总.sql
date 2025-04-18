switch wuhan_hive;

DROP TABLE IF EXISTS temp.xiaoe_special;
CREATE TABLE temp.xiaoe_special AS
SELECT *
     , CASE
           when goods_name regexp
                '【武当秘传】28天舒气润腑・养生太极筑基营|【武当秘传】21天精选 · 养生太极筑基营' AND
                goods_name NOT RLIKE '专属'
               then 'lv1'
           WHEN goods_name REGEXP
                '【武当秘传】42天扶正固本・养生太极炼气营|【武当秘传】28天精选 •养生太极炼气营|【武当秘传】28天扶阳清邪太极养正营' AND
                goods_name NOT RLIKE '专属'
               THEN 'lv2'
           WHEN goods_name REGEXP
                '【武当秘传】守一于道・养生太极炼神营线上+线下班|【武当秘传】56天守一于道・养生太极炼神营线上班' AND
                goods_name NOT RLIKE '专属'
               THEN 'lv3'
           WHEN goods_name REGEXP '【同修共进】守一于道 ・ 小糖武当太极会员年卡' AND goods_name NOT RLIKE '专属'
               THEN 'lv4'
           WHEN goods_name REGEXP '【特殊申请通道】炼神营线下班直通车专属报名链接' AND goods_name NOT RLIKE '专属'
               THEN 'lv99'
    END AS goods_level
FROM (
         SELECT *, ROW_NUMBER() OVER (PARTITION BY xe_id ORDER BY id DESC) AS rn
         FROM dw.tdlive_xiaoe_special
     ) a
WHERE rn = 1;


-- 正价课订单：
DROP TABLE IF EXISTS temp.high_lv;
CREATE TABLE temp.high_lv AS
SELECT od.*, xs.goods_level, pt.order_amount as o1, xs2.goods_level AS owner_level, od.refund_money / 100 as refund
FROM (
         SELECT * FROM dwd.dwd_xiaoe_order_dt WHERE dt = '2025-04-17' AND order_state in (1,10,11) and price > 0
     ) od
     LEFT JOIN
     temp.xiaoe_special xs
     ON od.special_id = xs.xe_id
     LEFT JOIN
     temp.xiaoe_special xs2
     ON od.owner_class = xs2.xe_id
     LEFT JOIN dw.tdlive_xiaoe_class xc
     ON xs.xe_id = xc.resource_id
     LEFT JOIN dw.tdlive_crm_product_types pt
     ON xc.type = pt.id;



DROP TABLE IF EXISTS temp.dim_costname;
CREATE TABLE temp.dim_costname AS
SELECT *
FROM (
         SELECT *, ROW_NUMBER() OVER (PARTITION BY cost_id ORDER BY id DESC ) AS rk
         FROM dw.tdlive_dim_place_costname
     ) a
WHERE rk = 1;



DROP TABLE IF EXISTS temp.user_detail_20250328;
CREATE TABLE temp.user_detail_20250328 AS
SELECT SUBSTR(usr.created_at, 1, 7) AS enter_month
     , cn.open_agent
     , cn.operation_agent
     , cn.full_version_name
     , usr.platform_name            as platform
     , usr.pos
     , usr.ad_department
     , usr.member_id
     , usr.goods_name
     , usr.pay_sum_d8               AS lv1_pay_sum_d8
     , usr.pay_sum                  AS lv1_pay_sum
     , lv2.order_amount             AS lv2_pay_sum
     , lv3.order_amount             AS lv3_pay_sum
     , lv4.order_amount             AS lv4_pay_sum
     , lv1.price        as lv1_price
     , lv1.refund       as lv1_refund
     , lv2.price        as lv2_price
     , lv2.refund       as lv2_refund
     , lv3.price        as lv3_price
     , lv3.refund       as lv3_refund
     , lv4.price        as lv4_price
     , lv4.refund       as lv4_refund
FROM (
         SELECT *
         FROM dw.dws_sale_camping_user_day
         WHERE dt = '2025-04-17'
           AND member_status = 1
           AND trade_state IN ('SUCCESS', 'PREPARE')
           AND sales_id > 0
           AND goods_name RLIKE '武当秘传太极养生功'
           and pay_sum > 0
     ) usr
         -- 一转
     LEFT JOIN
     (
         SELECT member_id,owner_class,sum(o1) as order_amount,sum(price) as price,sum(refund) as refund
         FROM temp.high_lv
         WHERE goods_level = 'lv1'
         group by member_id, owner_class
     ) lv1
     ON usr.member_id = lv1.member_id
         and usr.special_id = lv1.owner_class
         -- 二转
     LEFT JOIN
     (
         SELECT member_id,sum(o1) as order_amount,sum(price) as price,sum(refund) as refund
         FROM temp.high_lv
         WHERE goods_level = 'lv2'
         group by member_id
     ) lv2
     ON usr.member_id = lv2.member_id
         -- AND usr.h5_id = lv2.h5_id
         -- 三转
     LEFT JOIN
     (
         SELECT member_id,sum(o1) as order_amount,sum(price) as price,sum(refund) as refund
         FROM temp.high_lv
         WHERE goods_level IN ('lv3', 'lv99') AND owner_level = 'lv2'
         group by member_id
     ) lv3
     ON usr.member_id = lv3.member_id
         -- AND usr.h5_id = lv3.h5_id
         -- 四转
     LEFT JOIN
     (
         SELECT member_id,sum(o1) as order_amount,sum(price) as price,sum(refund) as refund
         FROM temp.high_lv
         WHERE goods_level IN ('lv4', 'lv99') AND owner_level = 'lv3'
         group by member_id
     ) lv4
     ON usr.member_id = lv4.member_id
         -- AND usr.h5_id = lv4.h5_id
     LEFT JOIN temp.dim_costname cn
     ON usr.cost_id = cn.cost_id
GROUP BY SUBSTR(usr.created_at, 1, 7)
       , cn.open_agent
       , cn.operation_agent
       , cn.full_version_name
       , usr.platform_name
       , usr.pos
       , usr.ad_department
       , usr.member_id
       , usr.goods_name
       , usr.pay_sum_d8
       , usr.pay_sum
       , lv2.order_amount
       , lv3.order_amount
       , lv4.order_amount
       , lv1.price
       , lv1.refund
       , lv2.price
       , lv2.refund
       , lv3.price
       , lv3.refund
       , lv4.price
       , lv4.refund;



DROP TABLE temp.cost_by_monthly;
CREATE TABLE temp.cost_by_monthly AS
SELECT goods_name
     , ad_department
     , platform_name  as platform
     , pos
     , sum(user_num)  as user_num
     , SUM(cost)      AS cost
     , SUM(cost_real) AS cost_eral
FROM wuhan_hive.app.c_app_course_period_ad_dashboard
WHERE dt = '2025-04-17'
  and grouptype = '3_海内外x期次x品类x投放部门x渠道x版位'
  and cat = '太极'
GROUP BY goods_name
       , ad_department
       , platform_name
       , pos;



DROP TABLE temp.one_tranform_four_data;
CREATE TABLE temp.one_tranform_four_data AS
SELECT t1.goods_name
     , t1.ad_department
     , t1.platform
     , t1.pos
     , sum(t1.user_num)                             as user_num
     , SUM(cost)                                    AS cost
     , SUM(cost_eral)                               AS cost_eral
     , SUM(lv1_pay_sum_d8)                          AS lv1_pay_sum_d8
     , NVL(SUM(lv1_pay_sum_d8) / SUM(cost_eral), 0) AS lv1_roi_D8
     , SUM(lv1_pay_sum)                             AS lv1_pay_sum
     , NVL(SUM(lv1_pay_sum) / SUM(cost_eral), 0)    AS lv1_roi
     , SUM(lv2_pay_sum)                             AS lv2_pay_sum
     , NVL(SUM(lv2_pay_sum) / SUM(cost_eral), 0)    AS lv2_roi
     , SUM(lv3_pay_sum)                             AS lv3_pay_sum
     , NVL(SUM(lv3_pay_sum) / SUM(cost_eral), 0)    AS lv3_roi
     , SUM(lv4_pay_sum)                             AS lv4_pay_sum
     , NVL(SUM(lv4_pay_sum) / SUM(cost_eral), 0)    AS lv4_roi
     , sum(lv1_price)                               as lv1_price
     , sum(lv1_refund)                              as lv1_refund
     , sum(lv2_price)                               as lv2_price
     , sum(lv2_refund)                              as lv2_refund
     , sum(lv3_price)                               as lv3_price
     , sum(lv3_refund)                              as lv3_refund
     , sum(lv4_price)                               as lv4_price
     , sum(lv4_refund)                              as lv4_refund
FROM (
         SELECT goods_name
              , ad_department
              , platform
              , pos
              , user_num
              , cost
              , cost_eral
         FROM temp.cost_by_monthly
     ) t1 full JOIN
     (SELECT goods_name
    ,platform,pos,ad_department
           , SUM(lv1_pay_sum_d8) AS lv1_pay_sum_d8
           , SUM(lv1_pay_sum)    AS lv1_pay_sum
           , SUM(lv2_pay_sum)    AS lv2_pay_sum
           , SUM(lv3_pay_sum)    AS lv3_pay_sum
           , SUM(lv4_pay_sum)    AS lv4_pay_sum
     ,sum(lv1_price) as lv1_price
     ,sum(lv1_refund)  as lv1_refund
     ,sum(lv2_price) as lv2_price
     ,sum(lv2_refund)  as lv2_refund
     ,sum(lv3_price) as lv3_price
     ,sum(lv3_refund)  as lv3_refund
     ,sum(lv4_price) as lv4_price
     ,sum(lv4_refund)  as lv4_refund

      FROM temp.user_detail_20250328
      GROUP BY goods_name,ad_department
    ,platform,pos) t2
     ON t1.goods_name = t2.goods_name
and t1.ad_department = t2.ad_department
     and t1.platform = t2.platform
     and t1.pos = t2.pos
GROUP BY t1.goods_name
     , t1.ad_department
     , t1.platform
     , t1.pos;


select *
from temp.one_tranform_four_data

