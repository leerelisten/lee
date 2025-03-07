-- 选取当前计算的期次次信息
DROP TABLE IF EXISTS temp.class_id;
CREATE TABLE temp.class_id AS
SELECT a.id, a.resource_id, a.title, b.sale_end_date, c.order_coefficient
FROM wuhan_hive.dw.tdlive_xiaoe_class a
         LEFT JOIN
     (SELECT * FROM wuhan_hive.dwd.dwd_high_lv_goods_period_end_time_dt WHERE dt = '2025-03-02') b
     ON a.title = b.goods_name
         LEFT JOIN wuhan_hive.dw.tdlive_crm_product_types c
                   ON a.type = c.id
WHERE b.sale_end_date=date_sub('2025-03-04',1);

-- 班主任清单
DROP TABLE IF EXISTS temp.erzhuan_sales;
CREATE TABLE temp.erzhuan_sales AS
SELECT c.department_leader
     , b.id    AS class_id
     , b.title AS goods_name
     , d.name  AS sales_name
     , a.class_sales_id
FROM wuhan_hive.dw.tdlive_xiaoe_vip_member a
         INNER JOIN
     temp.class_id b
     ON a.class_id = b.id
         LEFT JOIN
     (SELECT ps.id, au.name
      FROM wuhan_hive.dw.tdlive_place_sales ps
               LEFT JOIN
           wuhan_hive.dwd.dwd_admin_users au
           ON ps.email = au.row_email) d
     ON a.class_sales_id = d.id
         LEFT JOIN
     wuhan_hive.dwd.dwd_high_lv_goods_sale_department_info_dt c
     ON d.name = c.class_sale_name
WHERE a.class_sales_id != 0
GROUP BY c.department_leader
       , b.id
       , b.title
       , d.name
       , a.class_sales_id;



-- 查高价课购买，已核对，正常
DROP TABLE IF EXISTS temp.buy_user;
CREATE TABLE temp.buy_user AS
SELECT b.class_id
     , d.owner_id                AS class_sale_id
     , COUNT(d.id)               AS pay_user_num
     , SUM(pd.order_coefficient) AS pay_num
FROM (SELECT b.id AS class_id, b.resource_id, a.class_sales_id
      FROM wuhan_hive.dw.tdlive_xiaoe_vip_member a
               INNER JOIN
           temp.class_id b
           ON a.class_id = b.id
               AND a.xiaoe_order_resource_id = b.resource_id
      GROUP BY b.id, b.resource_id, a.class_sales_id) b
         LEFT JOIN
     (SELECT *
      FROM wuhan_hive.dw.tdlive_xiaoe_order
      WHERE order_state IN (1)
        AND xiaoe_order_type <> '开放API导入订单'
        AND price > '0') d
     ON b.class_sales_id = d.owner_id
         AND b.resource_id = d.owner_class
         INNER JOIN
     (SELECT * FROM wuhan_hive.dw.tdlive_xiaoe_class WHERE type IN ('13', '108', '109') AND resource_id != '') e
     ON d.resource_id = e.resource_id
         LEFT JOIN
     wuhan_hive.dw.tdlive_crm_product_types pd
     ON e.type = pd.id
GROUP BY b.class_id, d.owner_id;


-- 延期，已核对
DROP TABLE IF EXISTS temp.delay_user;
CREATE TABLE temp.delay_user AS
SELECT a.class_id, a.class_sales_id, COUNT(DISTINCT aa.member_id) AS delay_num
FROM (SELECT b.id AS class_id, b.resource_id, a.class_sales_id
      FROM wuhan_hive.dw.tdlive_xiaoe_vip_member a
               INNER JOIN
           temp.class_id b
           ON a.class_id = b.id
               AND a.xiaoe_order_resource_id = b.resource_id
      WHERE a.order_state IN (1, 11)
      GROUP BY b.id, b.resource_id, a.class_sales_id) a
         INNER JOIN
     (SELECT a.curr_class, a.curr_class_sale_id, a.member_id
      FROM wuhan_hive.dw.tdlive_crm_vip_apply_delay a
               INNER JOIN
           temp.class_id b
           ON a.curr_class = b.resource_id
      UNION
      SELECT a.curr_class, a.curr_class_sale_id, a.member_id
      FROM wuhan_hive.dw.tdlive_crm_vip_apply_delay a
               INNER JOIN
           (SELECT id
            FROM wuhan_hive.dw.tdlive_xiaoe_order
            WHERE `order_state` IN ('1', '10', '11')
              AND resource_id = 'p_676a8e1ee4b0694c951a81b2') od
           ON a.order_id = od.id
      WHERE a.curr_class = '') aa
     ON a.class_sales_id = aa.curr_class_sale_id
         AND a.resource_id = aa.curr_class
GROUP BY a.class_id, a.class_sales_id;


-- 复课
DROP TABLE IF EXISTS temp.resume_user;
CREATE TABLE temp.resume_user AS
SELECT aa.class_id, aa.new_class_sale_id AS lass_sale_id, COUNT(DISTINCT aa.member_id) AS resume_num
FROM (SELECT a.xiaoe_member_id
      FROM wuhan_hive.dw.tdlive_xiaoe_vip_member a
      WHERE a.order_state = 1
      GROUP BY a.xiaoe_member_id) a
         INNER JOIN
     (SELECT a.new_class, b.id AS class_id, a.new_class_sale_id, a.member_id
      FROM wuhan_hive.dw.tdlive_crm_vip_apply_delay a
               INNER JOIN
           temp.class_id b
           ON a.new_class = b.resource_id
      UNION
      SELECT a.new_class, od.id AS class_id, a.new_class_sale_id, a.member_id
      FROM wuhan_hive.dw.tdlive_crm_vip_apply_delay a
               INNER JOIN
           (SELECT a.id, b.id AS class_id
            FROM wuhan_hive.dw.tdlive_xiaoe_order a
                     INNER JOIN
                 temp.class_id b
                 ON a.resource_id = b.resource_id
            WHERE a.`order_state` IN ('1', '10', '11')) od
           ON a.order_id = od.id
      WHERE a.new_class = '') aa
     ON a.xiaoe_member_id = aa.member_id
GROUP BY aa.class_id, aa.new_class_sale_id;

-- 学员总数+换号+退费，已核对
DROP TABLE IF EXISTS temp.erzhuan_user;
CREATE TABLE IF NOT EXISTS temp.erzhuan_user AS
SELECT aa.class_id
     , aa.class_sales_id
     , COUNT(aa.xiaoe_member_id)                 AS user_num
     , COUNT(bb.xiaoe_member_id)                 AS change_count_num
     , SUM(IF(aa.order_state IN (10, 11), 1, 0)) AS refund_num

FROM (SELECT a.class_sales_id, a.class_id, a.xiaoe_order_resource_id, a.order_state, a.delay_status, a.xiaoe_member_id
      FROM wuhan_hive.dw.tdlive_xiaoe_vip_member a
               INNER JOIN
           temp.class_id b
           ON a.class_id = b.id) aa
         LEFT JOIN
     -- 换号
         (SELECT a.xiaoe_member_id
          FROM wuhan_hive.ods.ods_crm_vip_change_account_record a
                   INNER JOIN
               temp.class_id b
               ON special_id = b.resource_id
          WHERE a.qw_sp_status = '2'
            AND a.relate_member_id > '0') bb
     ON aa.xiaoe_member_id = bb.xiaoe_member_id
GROUP BY aa.class_id, aa.class_sales_id;


-- 二转退费单独计算：
DROP TABLE IF EXISTS temp.refund_user;
CREATE TABLE IF NOT EXISTS temp.refund_user AS
SELECT class_id
     , class_sales_id
     , SUM(IF(wx_add_time != '' AND wx_add_time IS NOT NULL AND refund_commit_time IS NOT NULL
                  AND refund_commit_time > wx_add_time
                  AND DATE(refund_commit_time) <= sale_end_date,
              order_coefficient, 0)) AS refund_num
FROM (SELECT a.class_sales_id
           , a.class_id
           , a.xiaoe_order_resource_id
           , a.order_state
           , a.delay_status
           , a.xiaoe_member_id
           , a.class_wx_created_at AS wx_add_time
           , ri.refund_commit_time
           , b.sale_end_date
           , b.order_coefficient
      FROM (SELECT * FROM wuhan_hive.dw.tdlive_xiaoe_vip_member WHERE order_state IN (10, 11)) a
               INNER JOIN
           temp.class_id b
           ON a.class_id = b.id
               LEFT JOIN
           wuhan_hive.dw.tdlive_xiaoe_member xm
           ON a.xiaoe_member_id = xm.id
               LEFT JOIN
           (SELECT * FROM wuhan_hive.dwd.dwd_high_lv_wx_refund_info_dt WHERE dt = '2025-03-02') ri
           ON b.title = ri.goods_name AND xm.xe_id = ri.user_id) aa
GROUP BY class_id
       , class_sales_Id;


-- 归总
SELECT sales.department_leader
     , sales.class_id
     , sales.goods_name
     , sales.sales_name
     , sales.class_sales_id

     , NVL(eu.user_num, 0)                                       AS `学员数`
     , NVL(eu.user_num - eu.refund_num - eu.change_count_num, 0) AS `有效学员数(去重)`
     , NVL(eu.change_count_num, 0)                               AS `换号学员数`
     , NVL(eu.refund_num, 0)                                     AS `crm退费学员数`

     , NVL(du.delay_num, 0)                                      AS `延期学员数`
     , NVL(rsu.resume_num, 0)                                    AS `复课学员数`

     , NVL(ru.refund_num, 0)                                     AS `退费学员数`
     , NVL(bu.pay_user_num, 0)                                   AS `购买高价课人数`
     , NVL(bu.pay_num, 0)                                        AS `购买高价课单数`
FROM temp.erzhuan_sales sales
         LEFT JOIN
     -- 正常学员
         temp.erzhuan_user eu
     ON sales.class_sales_id = eu.class_sales_id
         AND sales.class_id = eu.class_id
         LEFT JOIN
     -- 延期学员
         temp.delay_user du
     ON sales.class_sales_id = du.class_sales_id
         AND sales.class_id = du.class_id
         LEFT JOIN
     -- 复课学员
         temp.resume_user rsu
     ON sales.class_sales_id = rsu.lass_sale_id
         AND sales.class_id = rsu.class_id
         LEFT JOIN
     -- 退费学员
         temp.refund_user ru
     ON sales.class_id = ru.class_id
         AND sales.class_sales_id = ru.class_sales_id
         LEFT JOIN
     -- 正价课购买
         temp.buy_user bu
     ON sales.class_id = bu.class_id
         AND sales.class_sales_id = bu.class_sale_id;