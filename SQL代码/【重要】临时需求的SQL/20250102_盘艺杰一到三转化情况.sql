--二转
DROP TABLE IF EXISTS user_info;
CREATE TEMPORARY TABLE user_info AS
SELECT a.member_id
     , a.cat
     , a.platform
     , a.platform_name
     , a.pos
     , a.created_at
     , a.special_id
     , a.goods_name
     , a.xe_id
     , a.pay_num
     , a.pay_sum
     , a.cac
     , a.cac_real
     , a.d_date
     , a.dt
FROM dw.dws_sale_camping_user_day a
WHERE a.dt = '2025-01-01'
  AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                     SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
  AND a.created_at >= '2024-05-01'
  AND a.goods_name NOT LIKE '%测试%'
  AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码
  AND ((platform_name = '抖音' AND pos IN ('头条直播付费流', '头条信息流')) OR
       (platform_name = '腾讯' AND pos IN ('腾讯视频号信息流', '腾讯视频号直播付费流', '腾讯视频号直播免费流'))
    OR (platform_name = '非标' AND pos IN ('花螺直播', 'KOL直播', '达人koc')))
;


-- 例子1
-- 正常+延期+正常换号:vip_member里不会生成新纪录
DROP TABLE IF EXISTS normal_member_before;
CREATE TEMPORARY TABLE normal_member_before AS
SELECT normal_user.user_id
     , normal_user.resource_id                       AS special_id
     , normal_user.owner_class --对应一转期次
     , normal_user.member_id
     , NVL(dl2.new_class_sale_id, vm.class_sales_id) AS class_sales_id
     , normal_user.created_at
     , normal_user.refund_created_at
     , normal_user.refund_money
     , normal_user.order_state
     , normal_user.is_delay
FROM (SELECT od.user_id
           , xm.id AS                       member_id
           , od.resource_id
           , od.owner_class
           , od.created_at
           , od.refund_created_at
           , od.refund_money
           , od.order_state
           , IF(dl.member_id IS NULL, 0, 1) is_delay
           -- 先关联delay表，获取学院是否延期信息。
      FROM (SELECT *
            FROM dw.tdlive_xiaoe_order_dt
            WHERE dt = '2025-01-01'
              AND resource_type IN (8, 100008)
              AND order_state IN (1, 10, 11)
              AND xiaoe_order_type != '开放API导入订单'
              AND price > 0) od
               LEFT JOIN dw.tdlive_xiaoe_member xm
                         ON od.user_id = xm.xe_id
          -- 关联出延期前订单
               LEFT JOIN
           dw.tdlive_crm_vip_apply_delay dl
           ON od.resource_id = dl.curr_class
               AND xm.id = dl.member_id
         -- 需要计算延期率，故原本那条要保留
--       WHERE dl.member_id IS NULL
     ) normal_user
         -- 再关联一次delay表，如果od表的resource_id是被延期之后的，则以delay表的延期班主任信息为主。
         LEFT JOIN
     dw.tdlive_crm_vip_apply_delay dl2
     ON normal_user.resource_id = dl2.new_class
         AND normal_user.member_id = dl2.member_id
         -- 正常订单关联vip_member，获取班主任信息。
         LEFT JOIN dw.tdlive_xiaoe_vip_member vm
                   ON normal_user.member_id = vm.xiaoe_member_id AND
                      normal_user.resource_id = vm.xiaoe_order_resource_id;


--关联例子获取渠道

DROP TABLE IF EXISTS normal_member;
CREATE TEMPORARY TABLE normal_member AS
SELECT a.user_id
     , a.special_id
     , a.owner_class --对应一转期次
     , a.member_id
     , a.class_sales_id
     , a.created_at
     , a.refund_created_at
     , a.refund_money
     , a.order_state
     , a.is_delay
     , b.platform_name
     , b.pos
FROM normal_member_before a
         LEFT JOIN user_info b
                   ON a.owner_class = b.special_id
                       AND a.member_id = b.member_id
;


-- 例子关联购买，获得二转用户表
DROP TABLE IF EXISTS erzhuan_order;
CREATE TEMPORARY TABLE erzhuan_order AS
SELECT xc.type
     , xc.resource_id                    AS special_id
     , xc.title                          AS goods_name
     , nm.member_id
     , nm.user_id
     , nm.platform_name
     , nm.pos
     , nm.is_delay
     , nm.class_sales_id
     , ps.name                           AS sale_name
     , dept.name                         AS department
     , grp.name                          AS user_group
     , nm.created_at
     , nm.order_state
     , IF(od.pay_time IS NOT NULL, 1, 0) AS ifbuy
     , od.pay_time
     , od.price
     , od.resource_id
     , od.refund_created_at
     , od.refund_money
-- 1 取二筑基999-18 和1980-12例子
FROM (SELECT *
      FROM dw.tdlive_xiaoe_class
      WHERE type IN (12, 18)
        AND title NOT RLIKE '测试|定金|占座|老学员|回放|已下架') xc
         LEFT JOIN
     normal_member nm
     ON xc.resource_id = nm.special_id
         LEFT JOIN
     dw.tdlive_place_sales ps
     ON ps.id = nm.class_sales_id
         LEFT JOIN (SELECT * FROM dw.tdlive_crm_department_group WHERE parentid = 0) dept
                   ON ps.department = dept.id
         LEFT JOIN (SELECT * FROM dw.tdlive_crm_department_group WHERE parentid != 0) grp
                   ON ps.user_group = grp.id
    -- 2 购买炼气学员
         LEFT JOIN
     (SELECT *
      FROM dw.tdlive_xiaoe_order_dt
      WHERE dt = '2025-01-01'
        AND resource_type IN (8, 100008)
        AND order_state IN (1, 10, 11)
        AND xiaoe_order_type != '开放API导入订单'
        AND price > 0) od
     ON nm.special_id = od.owner_class
         AND nm.user_id = od.user_id
WHERE nm.user_id IS NOT NULL;


-- 汇总出报表   lv1-筑基   lv2-炼气
DROP TABLE IF EXISTS result;
CREATE TEMPORARY TABLE result AS
SELECT goods_name
     , platform_name
     , pos
     , COUNT(user_id)                                                          AS lv1_all_user_num
     , SUM(IF(type = 12, 1, 0.5))                                              AS lv1_order_num
     , SUM(is_delay)                                                           AS lv1_delay_user_num
     , SUM(IF(order_state IN (10, 11), 1, 0))                                  AS lv1_refund_user_num
     , ROUND(SUM(IF(order_state IN (10, 11), 1, 0)) / COUNT(user_id), 4) * 100 AS lv1_refund_rate
     , COUNT(user_id) - SUM(is_delay) -
       SUM(IF(order_state IN (10, 11), 1, 0))                                  AS lv1_normal_user_num

     -- 二转订单
     , SUM(ifbuy)                                                              AS lv2_pay_num
     , SUM(ifbuy) * 3980                                                       AS lv2_pay_sum

-- 二转退款 ,把优惠券退款剔除
     , SUM(IF(refund_money > 0 AND (price != 8980 OR refund_money != 500000), 1,
              0))                                                              AS lv2_refund_num
     , SUM(IF(refund_money > 0 AND (price != 8980 OR refund_money != 500000), refund_money / 100,
              0))                                                              AS lv2_refund_sum

FROM erzhuan_order
GROUP BY goods_name
       , platform_name
       , pos
;


DROP TABLE IF EXISTS erzhuan_result_out;
CREATE TEMPORARY TABLE erzhuan_result_out AS
SELECT goods_name
     , CASE
           WHEN pos = '头条直播付费流' AND platform_name = '抖音' THEN '头条直播'
           WHEN pos = '头条信息流' AND platform_name = '抖音' THEN '信息流'
           WHEN pos = '腾讯视频号信息流' AND platform_name = '腾讯' THEN '信息流'
           WHEN pos IN ('腾讯视频号直播付费流', '腾讯视频号直播免费流') AND platform_name = '腾讯' THEN '腾讯视频号直播'
           WHEN platform_name = '非标' THEN '非标' END                          AS message_type
     , platform_name
     , pos
     , '二转'                                                                 AS type
     , lv1_normal_user_num                                                               --二转例子数
     , ROUND((lv2_pay_num - lv2_refund_num) / lv1_normal_user_num, 4) * 100 AS conv_rate --二转转化率
     , ''                                                                   AS roi
FROM result
WHERE TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                     SUBSTR(goods_name, 6, 2))) BETWEEN '2024-08-01' AND '2024-11-30'
  AND pos <> ''
;



DROP TABLE IF EXISTS one_zhuan;
CREATE TEMPORARY TABLE one_zhuan AS
SELECT goods_name
     , CASE
           WHEN pos = '头条直播付费流' AND platform_name = '抖音' THEN '头条直播'
           WHEN pos = '头条信息流' AND platform_name = '抖音' THEN '信息流'
           WHEN pos = '腾讯视频号信息流' AND platform_name = '腾讯' THEN '信息流'
           WHEN pos IN ('腾讯视频号直播付费流', '腾讯视频号直播免费流') AND platform_name = '腾讯' THEN '腾讯视频号直播'
           WHEN platform_name = '非标' THEN '非标' END AS message_type
     , platform_name
     , pos
     ,'一转'  as type
     , user_num
     , conv_rate
     , roi
FROM app.c_app_course_period_ad_dashboard
WHERE dt = '2025-01-01'
  AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                     SUBSTR(goods_name, 6, 2))) BETWEEN '2024-09-01' AND '2024-12-31'
  AND grouptype = '3_期次x品类x渠道x版位'
  AND ((platform_name = '抖音' AND pos IN ('头条直播付费流', '头条信息流')) OR
       (platform_name = '腾讯' AND pos IN ('腾讯视频号信息流', '腾讯视频号直播付费流', '腾讯视频号直播免费流'))
    OR (platform_name = '非标' AND pos IN ('花螺直播', 'KOL直播', '达人koc')))
;

