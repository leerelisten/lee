switch wuhan_hive;

DROP TABLE IF EXISTS temp.xiaoe_special;
CREATE TABLE temp.xiaoe_special AS
SELECT *
     , CASE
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
FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY xe_id ORDER BY id DESC) AS rn
      FROM dw.tdlive_xiaoe_special) a
WHERE rn = 1;


-- 正价课订单：
DROP TABLE IF EXISTS temp.high_lv;
CREATE TABLE temp.high_lv AS
SELECT od.*, xs.goods_level, pt.order_amount, xs2.goods_level AS owner_level
FROM (SELECT * FROM dwd.dwd_xiaoe_order_dt WHERE dt = '2025-03-27' AND order_state <> '10') od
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
FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY cost_id ORDER BY id DESC ) AS rk
      FROM dw.tdlive_dim_place_costname) a
WHERE rk = 1;



DROP TABLE IF EXISTS temp.user_detail_20250328;
CREATE TABLE temp.user_detail_20250328 AS
SELECT SUBSTR(usr.created_at, 1, 7) AS enter_month
     , usr.cost_id
     , usr.cost_id2
     , cn.open_agent
     , cn.operation_agent
     , cn.full_version_name
     , usr.platform_name
     , usr.pos
     , usr.ad_department
     , usr.member_id
     , usr.goods_name
     , usr.pay_sum_d8               AS lv1_pay_sum_d8
     , usr.pay_sum                  AS lv1_pay_sum
     , lv2.order_amount             AS lv2_pay_sum
     , lv3.order_amount             AS lv3_pay_sum
     , lv4.order_amount             AS lv4_pay_sum
FROM (SELECT *
      FROM dw.dws_sale_camping_user_day
      WHERE dt = '2025-03-27'
        AND member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
        AND goods_name RLIKE '武当秘传太极养生功•5天训练营$') usr
         -- 二转
         LEFT JOIN
         (SELECT * FROM temp.high_lv WHERE goods_level = 'lv2') lv2
         ON usr.member_id = lv2.member_id
             AND usr.h5_id = lv2.h5_id
         -- 三转
         LEFT JOIN
     (SELECT * FROM temp.high_lv WHERE goods_level IN ('lv3', 'lv99') AND owner_level = 'lv2') lv3
     ON usr.member_id = lv3.member_id
         AND usr.h5_id = lv3.h5_id
         -- 四转
         LEFT JOIN
     (SELECT * FROM temp.high_lv WHERE goods_level IN ('lv4', 'lv99') AND owner_level = 'lv3') lv4
     ON usr.member_id = lv4.member_id
         AND usr.h5_id = lv4.h5_id
         LEFT JOIN temp.dim_costname cn
                   ON usr.cost_id = cn.cost_id
GROUP BY SUBSTR(usr.created_at, 1, 7)
       , usr.cost_id
       , usr.cost_id2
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
       , lv4.order_amount;



DROP TABLE temp.cost_by_monthly;
CREATE TABLE temp.cost_by_monthly AS
SELECT SUBSTR(d_date, 1, 7) AS cost_month
     , cost_id              AS cost_id
     , platform
     , pos
     , MAX(advertiser_name) AS advertiser_name
     , MAX(agent)           AS agent
     , SUM(cost)            AS cost
     , SUM(cost_real)       AS cost_eral
FROM wuhan_hive.da.da_course_daily_cost_by_adid
WHERE dt = '2025-03-27'
GROUP BY SUBSTR(d_date, 1, 7), cost_id, platform
       , pos;


DROP TABLE IF EXISTS temp.cost_by_monthly3;
CREATE TABLE temp.cost_by_monthly3 AS
SELECT SUBSTR(d_date, 1, 7) AS cost_month
     , cost_id              AS cost_id

     , MAX(advertiser_name) AS advertiser_name
     , MAX(agent)           AS agent
     , SUM(cost)            AS cost
     , SUM(cost_real)       AS cost_eral
FROM wuhan_hive.da.da_course_daily_cost_by_adid
WHERE dt = '2025-03-27'
GROUP BY SUBSTR(d_date, 1, 7), cost_id;

select sum(cost) from wuhan_hive.da.da_course_daily_cost_by_adid
WHERE dt = '2025-03-27' and d_date like '2025-02%'


DROP TABLE temp.one_tranform_four_data;
CREATE TABLE temp.one_tranform_four_data AS
SELECT t1.cost_month
     , t1.cost_id
     , t1.platform
     , t1.pos
     , t1.advertiser_name
     , t1.agent
     , SUBSTRING_INDEX(t1.agent, '-', 1)            AS open_agent
     , SUBSTRING_INDEX(t1.agent, '-', 2)            AS operation_agent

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
FROM (SELECT cost_month
           , cost_id
           , advertiser_name
           , agent
           , platform
           , pos
           , cost
           , cost_eral
      FROM temp.cost_by_monthly) t1
         LEFT JOIN
     (SELECT enter_month
           , cost_id2
           , SUM(lv1_pay_sum_d8) AS lv1_pay_sum_d8
           , SUM(lv1_pay_sum)    AS lv1_pay_sum
           , SUM(lv2_pay_sum)    AS lv2_pay_sum
           , SUM(lv3_pay_sum)    AS lv3_pay_sum
           , SUM(lv4_pay_sum)    AS lv4_pay_sum

      FROM temp.user_detail_20250328
      GROUP BY enter_month, cost_id2) t2
     ON t1.cost_month = t2.enter_month
         AND t1.cost_id = t2.cost_id2
GROUP BY t1.cost_month
       , t1.cost_id
       , t1.platform
       , t1.pos
       , t1.advertiser_name
       , t1.agent;




