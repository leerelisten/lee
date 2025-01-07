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


--一转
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



-----------------------三转------------------


--三转
-- 班级信息加日期打标
DROP TABLE xiaoe_class;
CREATE TEMPORARY TABLE xiaoe_class AS
select title
     , id
     , resource_id                                                 -- 期次id
     , substr(title, 2, 6)                     AS goods_name_period
     , date_format(date_add(from_unixtime(unix_timestamp(concat('20', substr(title, 2, 6)), 'yyyyMMdd')), 43),
                   'yyyy-MM-dd')               AS end_date-- 结课时间
     , date_format(date_add(from_unixtime(unix_timestamp(concat('20', substr(title, 2, 6)), 'yyyyMMdd')), 30),
                   'yyyy-MM-dd')               AS start_date-- 销转开始时间
     , substr(date_format(date_add(from_unixtime(unix_timestamp(concat('20', substr(title, 2, 6)), 'yyyyMMdd')), 43),
                          'yyyy-MM-dd'), 1, 7) AS attributed_month-- 归属月份
     , date_format(
        add_months(date_add(from_unixtime(unix_timestamp(concat('20', substr(title, 2, 6)), 'yyyyMMdd')), 43), 1),
        'yyyy-MM-01')                          AS caculate_end_date-- 追单到月末时间
from dw.tdlive_xiaoe_class
where type = 13 -- 42天炼气
  and title not like '%测试%';


-- 学员信息
DROP TABLE vip_member;
CREATE TEMPORARY TABLE vip_member AS
select
    class_sales_id  -- 班主任id
     , xiaoe_member_id -- 用户id
     , xiaoe_order_resource_id
     , xiaoe_order_id
     , class_id        -- 班级id
from dw.tdlive_xiaoe_vip_member
where order_state <> 10 --剔除全额退款 -- 订单状态成功 1成功 11部分退款 10全部退款 5审批中 2审批失败
  and delay_status = 0; --延期选正常


-- 订单信息
DROP TABLE xiaoe_order;
CREATE TEMPORARY TABLE xiaoe_order AS
select a.*, c.goods_name
from dw.tdlive_xiaoe_order_dt a
         left join dw.tdlive_xiaoe_special c
                   on a.resource_id = c.xe_id
where a.dt = '2025-01-01'
  and a.resource_type in ( '8', '100008')
  and a.order_state in (1,11)
  and a.xiaoe_order_type <> '开放API导入订单'
  and a.price > '0'
  and a.xe_app_id = 'appcafhwq5q8671'
  and c.goods_name rlike '线上班|线上\\+线下|特殊申请通道';





--例子信息
drop TABLE IF EXISTS user_member_data_v2;
create TEMPORARY TABLE  user_member_data_v2 as
SELECT
    t1.class_sales_id  -- 班主任id
     ,t1.xiaoe_member_id -- 用户id
     ,t1.xiaoe_order_resource_id
     ,t1.class_id        -- 班级id
     ,t1.owner_class
     ,t2.platform_name
     ,t2.pos
from
    (
        SELECT a.class_sales_id  -- 班主任id
             , a.xiaoe_member_id -- 用户id
             , a.xiaoe_order_resource_id
             , a.class_id        -- 班级id
             , b.owner_class
        FROM vip_member a
                 LEFT JOIN xiaoe_order b --关联xiaoe order 获取owner_class
                           ON a.xiaoe_order_resource_id = b.resource_id
                               AND a.xiaoe_order_id = b.xe_id
        GROUP BY a.class_sales_id  -- 班主任id
               , a.xiaoe_member_id -- 用户id
               , a.xiaoe_order_resource_id
               , a.class_id        -- 班级id
               , b.owner_class
    )t1
        left join
    erzhuan_order t2 --关联二转信息数据获取渠道版位
    on t1.owner_class = t2.resource_id
        and t1.xiaoe_member_id = t2.member_id
where t2.pos <> ''
GROUP BY
    t1.class_sales_id  -- 班主任id
       ,t1.xiaoe_member_id -- 用户id
       ,t1.xiaoe_order_resource_id
       ,t1.class_id        -- 班级id
       ,t1.owner_class
       ,t2.platform_name,t2.pos
;


--打通一转~二转关联情况
DROP TABLE IF EXISTS platform_info2;
CREATE TEMPORARY TABLE platform_info2 AS
SELECT b.resource_id
     , b.owner_class
     , b.user_id
     , c.platform_name
     , c.pos
FROM (
         SELECT *
         FROM dw.tdlive_xiaoe_order_dt
         WHERE dt = '2025-01-01'
     ) b
         LEFT JOIN
     (
         SELECT a.*,
                b.xe_id,
                c.platform         AS platform_name,
                c.platform_section AS pos

         FROM (SELECT *
               FROM dw.tdlive_place_order_dt
               WHERE dt = '2025-01-01'
                 AND special_id != ''
                 AND sales_id > 0
                 AND member_status = 1
                 AND trade_state IN ('SUCCESS', 'PREPARE')
              ) a
                  JOIN
              (
                  SELECT *
                  FROM dw.tdlive_xiaoe_member
              ) b
              ON a.member_id = b.id
                  LEFT JOIN dw.tdlive_dim_place_h5 c
                            ON a.h5_id = c.h5_id
     ) c
     ON b.user_id = c.xe_id
         AND b.owner_class = c.special_id
;

--订单关联渠道
DROP TABLE order_all_v2;
CREATE TEMPORARY TABLE order_all_v2 AS
SELECT
    DISTINCT b.owner_id,
             b.price,
             b.goods_name,
             b.pay_time,
             a.title,
             a.resource_id,
             CASE
                 WHEN c.platform_name = 'douyin' THEN '抖音'
                 WHEN c.platform_name = 'feibiao' THEN '非标'
                 WHEN c.platform_name = 'baidu' THEN '百度'
                 WHEN c.platform_name = 'wx' THEN '微信'
                 WHEN c.platform_name = 'kuaishou' THEN '快手'
                 ELSE c.platform_name END AS platform_name,
             c.pos,
             a.end_date,
             a.start_date,
             CASE WHEN a.end_date < TO_DATE(b.pay_time) THEN '补单' ELSE TO_DATE(b.pay_time) END AS pay_date
FROM xiaoe_class a
         LEFT JOIN xiaoe_order b
                   ON a.resource_id = b.owner_class AND a.start_date <= TO_DATE(b.pay_time)
         LEFT JOIN platform_info2 c
                   on b.owner_class = c.resource_id
                       and b.user_id = c.user_id

;


---经发现三转数据没有对应指定渠道，版位信息数据
DROP TABLE users;
CREATE TEMPORARY TABLE users AS
SELECT a.title
     , b.class_sales_id
     , c.nickname AS name
     , b.platform_name
     , b.pos
     , COUNT(1)   AS user_num
FROM xiaoe_class a
         LEFT JOIN user_member_data_v2 b
                   ON a.id = b.class_id
         LEFT JOIN dw.tdlive_place_sales c
                   ON b.class_sales_id = c.id
GROUP BY a.title
       , b.platform_name
       , b.pos
       , b.class_sales_id, c.nickname;