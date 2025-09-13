-- 续费数据统计取有效学员数和换号数
-- 退费，判断退费提交时间在加微时间之后


-- /uhadoop-164r0197qkdo/hive/warehouse/app.db/app_erzhuan_period_sale_dashboard

SET mapred.job.name = "app_erzhuan_period_sale_dashboard#${datebuf}";
USE app;

CREATE TABLE IF NOT EXISTS app.c_app_erzhuan_period_sale_dashboard
(
    d_date              date COMMENT '数据刷新日期',
    cat                 string COMMENT '品类',
    goods_start_date    date COMMENT '期次日期',
    sale_end_date       date COMMENT '期次结束日期',
    department_name     string COMMENT '部门名称',
    `vip1980_num`       decimal(6, 2) COMMENT '购买1980总学员数',
    `vip999_num`        decimal(6, 2) COMMENT '购买999总学员数',
    1980_efficient_num  decimal(6, 2) COMMENT '1980有效学员数',
    999_efficient_num   decimal(6, 2) COMMENT '999有效学员数',
    1980_change_acc_num decimal(6, 2) COMMENT '1980换号人数',
    999_change_acc_num  decimal(6, 2) COMMENT '999换号人数',
    1980_refund_num     decimal(6, 2) COMMENT '1980退费订单数',
    999_refund_num      decimal(6, 2) COMMENT '999退费订单数',
    1980_pay_num        decimal(6, 2) COMMENT '1980续费订单数',
    999_pay_num         decimal(6, 2) COMMENT '999续费订单数',
    1980_delay_num      decimal(6, 2) COMMENT '1980延期人数',
    999_delay_num       decimal(6, 2) COMMENT '999延期人数',
    1980_restart_num    decimal(6, 2) COMMENT '1980复课人数',
    999_restart_num     decimal(6, 2) COMMENT '999复课人数',
    always_delay_num    decimal(6, 2) COMMENT '持续延期人数（不区分1980/999）',

    permission          STRING COMMENT '权限用户'
)
    COMMENT '二转期次销售结果报表'
    PARTITIONED BY (dt STRING)
    STORED AS ORC;


-- 确定课程维表
DROP TABLE IF EXISTS class_id;
CREATE TEMPORARY TABLE class_id AS
SELECT a.id                             AS class_id
     , b.cat
     , a.resource_id                    AS special_id
     , a.title                          AS goods_name
     , a.type                           AS goods_type
     , b.goods_start_date
     , DATE_ADD(b.goods_start_date, 36) AS sale_end_date
     , c.order_coefficient
FROM ods.ods_xiaoe_class a
         LEFT JOIN
     dwd.dwd_xiaoe_special b
     ON a.resource_id = b.special_id
         LEFT JOIN
     ods.ods_crm_product_types c
     ON a.type = c.id
-- 筛选21天、28天筑基营
-- 太极
WHERE (c.id IN (12, 18)
    -- 八段锦
    OR c.id IN (112, 113))
  AND b.cat IN ('太极', '道门八段锦');


-- 补充department维表，防止有些部门某些期次没有有效学员数
DROP TABLE IF EXISTS tmp_department;
CREATE TEMPORARY TABLE tmp_department AS
SELECT c.department AS department_id
     , dep.name     AS department_name
FROM dwd.dwd_xiaoe_vip_member xvm
         INNER JOIN
     class_id b
     ON xvm.class_id = b.class_id
         LEFT JOIN
     dwd.dwd_place_sales c
     ON xvm.class_sales_id = c.id
         LEFT JOIN
     ods.ods_crm_department_group dep
     ON dep.id = c.department AND dep.deleted_at = 0
WHERE c.department IN (1039,
                       1040
    )
GROUP BY c.department, dep.name;


-- 续费数据统计-学员数
DROP TABLE IF EXISTS vip;
CREATE TEMPORARY TABLE vip AS
SELECT xvm.class_sales_id
     , b.goods_start_date
     , xvm.order_state
     , xvm.class_wx_created_at
     , xvm.member_id
     , b.goods_name
     , b.special_id
     , b.goods_type
FROM dwd.dwd_xiaoe_vip_member xvm
         LEFT JOIN
     class_id b
     ON xvm.class_id = b.class_id
WHERE b.goods_name IS NOT NULL;


-- 续费数据统计-换号学员（按专栏/期次 resource_id 过滤），审批通过且已关联
DROP TABLE IF EXISTS change_acc;
CREATE TEMPORARY TABLE change_acc AS
SELECT r.member_id AS member_id
     , b.goods_name
     , b.goods_type
FROM dwd.dwd_crm_vip_change_account_record r
         LEFT JOIN
     class_id b
     ON r.special_id = b.special_id
WHERE r.qw_sp_status = 2
  AND r.relate_member_id > 0
  AND b.goods_name IS NOT NULL
GROUP BY r.member_id, b.goods_name, b.goods_type;


-- 续费数据统计-正价课订单数
DROP TABLE IF EXISTS orders;
CREATE TEMPORARY TABLE orders AS
SELECT xo.id, b.goods_name
FROM dwd.dwd_xiaoe_order_dt xo
         LEFT JOIN
     class_id b
     ON xo.special_id = b.special_id
WHERE xo.dt = '${datebuf}'
  AND xo.order_state IN (1, 10, 11)
  AND b.goods_name IS NOT NULL;


-- 续费数据统计-使用学员当前延期状态口径：来自 xiaoe_vip_member.delay_status=1
DROP TABLE IF EXISTS delay;
CREATE TEMPORARY TABLE delay AS
SELECT v.class_sales_id
     , b.special_id
     , v.member_id
     , b.goods_name
FROM dwd.dwd_xiaoe_vip_member v
         LEFT JOIN
     class_id b
     ON v.class_id = b.class_id
WHERE v.delay_status = 1;


-- 续费数据统计-已支付订单
DROP TABLE IF EXISTS rep_paid;
CREATE TEMPORARY TABLE rep_paid AS
SELECT b.goods_name
     , o.id AS order_id
     , o.user_id
     , o.special_id
FROM dwd.dwd_xiaoe_order_dt o
         LEFT JOIN
     class_id b
     ON o.owner_class = b.special_id
WHERE o.xiaoe_order_type <> '开放API导入订单'
  AND o.price > 0
  AND o.order_state = 1;

-- 续费数据统计-部分退款但为退差价成功的订单
DROP TABLE IF EXISTS rep_partial_ok;
CREATE TEMPORARY TABLE rep_partial_ok AS
SELECT b.goods_name
     , o.id AS order_id
     , o.user_id
     , o.special_id
FROM dwd.dwd_xiaoe_order_dt o
         JOIN
     ods.ods_xiaoe_order_refund_apply ra
     ON ra.xiaoe_order_xe_id = o.xe_id
         LEFT JOIN
     class_id b
     ON o.owner_class = b.special_id
WHERE o.xiaoe_order_type <> '开放API导入订单'
  AND o.price > 0
  AND o.order_state = 11
  AND ra.refund_type = 2
  AND ra.state = 'SUCCESS';


-- 续费相关订单集合（含已支付、退差价成功）并计算归属学员
DROP TABLE IF EXISTS rep_orders;
CREATE TEMPORARY TABLE rep_orders AS
SELECT gd.goods_name
     , x.order_id
     , COALESCE(oro.rights_owner, m.id) AS right_owner_member_id
     , x.special_id
FROM (SELECT *
      FROM rep_paid
      UNION ALL
      SELECT *
      FROM rep_partial_ok) x
         LEFT JOIN
     dwd.dwd_xiaoe_member m
     ON m.user_id = x.user_id
         LEFT JOIN
     ods.ods_crm_order_rights_owner oro
     ON oro.order_id = x.order_id
         LEFT JOIN
     class_id gd
     ON x.special_id = gd.special_id
WHERE gd.goods_name IS NOT NULL
GROUP BY gd.goods_name
       , x.order_id
       , COALESCE(oro.rights_owner, m.id)
       , x.special_id;


-- 续费数据统计
DROP TABLE IF EXISTS repay_statistics;
CREATE TEMPORARY TABLE repay_statistics AS
SELECT aa.goods_name
     , aa.special_id
     , aa.goods_start_date
     , aa.goods_type
     , aa.class_sales_id
     , aa.class_sale_name
     , aa.department_id
     , aa.department_name
     , aa.group_name
     , aa.vip_num
     , aa.refund_num
     , aa.change_acc_num
     , NVL(bb.delay_num, 0)                                                    AS delay_num
     , (aa.vip_num - aa.refund_num - aa.change_acc_num - NVL(bb.delay_num, 0)) AS efficient_num
     , aa.order_num
     , aa.repay_num
FROM (SELECT vip.goods_name
           , vip.special_id
           , vip.goods_start_date
           , vip.goods_type
           , vip.class_sales_id
           , COALESCE(ps.name, '未分配')                          AS class_sale_name
           , dep.id                                               AS department_id
           , COALESCE(dep.name, '-')                              AS department_name
           , COALESCE(gp.name, '-')                               AS group_name
           , COUNT(vip.member_id)                                 AS vip_num
           , COUNT(DISTINCT CASE
                                WHEN vip.order_state IN (10, 11, 2, 5)
                                    THEN vip.member_id END)       AS refund_num
           , COUNT(DISTINCT change_acc.member_id)                 AS change_acc_num
           , COUNT(DISTINCT CASE
                                WHEN rep_orders.right_owner_member_id = vip.member_id
                                    THEN rep_orders.order_id END) AS order_num
           , SUM(CASE
                     WHEN rep_orders.right_owner_member_id = vip.member_id THEN COALESCE(pt.order_coefficient, 1)
                     ELSE 0 END)                                  AS repay_num
      FROM vip
               LEFT JOIN dwd.dwd_place_sales ps ON ps.id = vip.class_sales_id
               LEFT JOIN ods.ods_crm_department_group dep ON dep.id = ps.department AND dep.deleted_at = 0
               LEFT JOIN ods.ods_crm_department_group gp ON gp.id = ps.user_group AND gp.deleted_at = 0
               LEFT JOIN change_acc ON change_acc.member_id = vip.member_id AND change_acc.goods_name = vip.goods_name
               LEFT JOIN rep_orders
                         ON rep_orders.right_owner_member_id = vip.member_id AND rep_orders.goods_name = vip.goods_name
               LEFT JOIN ods.ods_xiaoe_class gc ON gc.resource_id = rep_orders.special_id
               LEFT JOIN ods.ods_crm_product_types pt ON pt.id = gc.type AND pt.deleted_at = 0
      GROUP BY vip.goods_name, vip.special_id, vip.goods_start_date, vip.goods_type, vip.class_sales_id, dep.id, ps.name
             , dep.name
             , gp.name
      ORDER BY vip.class_sales_id) aa
         LEFT JOIN
     (SELECT goods_name, special_id, class_sales_id, COUNT(DISTINCT member_id) AS delay_num
      FROM delay
      GROUP BY goods_name, special_id, class_sales_id) bb
     ON aa.class_sales_id = bb.class_sales_id
         AND aa.goods_name = bb.goods_name;


-- 填表-正价课订单
DROP TABLE IF EXISTS buy_user;
CREATE TEMPORARY TABLE buy_user AS
SELECT b.goods_name
     , b.special_id
     , b.goods_type -- 成单期次
     , c.name                       AS department_name
     , SPLIT(ps.clean_name, '_')[0] AS sales_name
     , b.class_id
     , b.class_sales_id
     , e.type
     , COUNT(d.id)                  AS pay_user_num
     , SUM(pd.order_coefficient)    AS pay_num
FROM (SELECT b.class_id, b.special_id, a.class_sales_id, b.sale_end_date, b.goods_name, b.goods_type
      FROM ods.ods_xiaoe_vip_member a
               INNER JOIN
           class_id b
           ON a.class_id = b.class_id
               AND a.xiaoe_order_resource_id = b.special_id
      GROUP BY b.class_id, b.special_id, a.class_sales_id, b.sale_end_date, b.goods_name, b.goods_type) b
         LEFT JOIN
     (SELECT *
      FROM ods.ods_xiaoe_order_dt
      WHERE dt = '${datebuf}'
        AND order_state IN (1, 10, 11)
        AND xiaoe_order_type <> '开放API导入订单') d
     ON b.class_sales_id = d.owner_id
         AND b.special_id = d.owner_class
         LEFT JOIN
     dwd.dwd_place_sales ps
     ON d.owner_id = ps.id
         LEFT JOIN
     ods.ods_crm_department_group c
     ON ps.department = c.id
         INNER JOIN
     (SELECT *
      FROM ods.ods_xiaoe_class
      -- 太极
      WHERE (type IN ('13', '108', '109')
          -- 八段锦
          OR type IN (138, 152))
        AND resource_id != '') e
     ON d.resource_id = e.resource_id
         LEFT JOIN
     ods.ods_crm_product_types pd
     ON e.type = pd.id
WHERE DATE(d.pay_time) <= b.sale_end_date
GROUP BY b.goods_name, b.special_id, b.goods_type, c.name, SPLIT(ps.clean_name, '_')[0], b.class_id, b.class_sales_id
       , e.type;


-- 延期, 延期申请人和班主任不是一人，只能对应到部门上
DROP TABLE IF EXISTS delay_nums;
CREATE TEMPORARY TABLE delay_nums AS
SELECT a.curr_class                                       AS special_id
     , cur_class.goods_type
     , a.create_uid                                       AS delay_sale_id
     , ps.name                                            AS delay_sale_name
     , ps.department                                      AS department_id
     , ps.user_group
     , SUM(IF(a.curr_class = cur_class.special_id, 1, 0)) AS delay_num
FROM dwd.dwd_crm_vip_apply_delay a
         LEFT JOIN
     ods.ods_xiaoe_order od
     ON a.order_Id = od.id
         LEFT JOIN
     class_id cur_class
     ON a.curr_class = cur_class.special_id
         LEFT JOIN
     ods.ods_place_sales ps
     ON a.create_uid = ps.id
WHERE od.order_state = 1
GROUP BY a.curr_class
       , cur_class.goods_type
       , a.create_uid
       , ps.name
       , ps.department
       , ps.user_group;


-- 复课, 复课申请人和班主任不是一人，只能对应到部门上
DROP TABLE IF EXISTS restart_nums;
CREATE TEMPORARY TABLE restart_nums AS
SELECT a.new_class                                       AS special_id
     , new_class.goods_type
     , a.new_class_sale_id                               AS restart_sale_id
     , ps.name                                           AS restart_sale_name
     , ps.department                                     AS department_id
     , ps.user_group
     , SUM(IF(a.new_class = new_class.special_id, 1, 0)) AS restart_num
FROM dwd.dwd_crm_vip_apply_delay a
         LEFT JOIN
     ods.ods_xiaoe_order od
     ON a.order_Id = od.id
         LEFT JOIN
     class_id new_class
     ON a.new_class = new_class.special_id
         LEFT JOIN
     ods.ods_place_sales ps
     ON a.new_class_sale_id = ps.id
WHERE od.order_state = 1
GROUP BY a.new_class
       , new_class.goods_type
       , a.new_class_sale_id
       , ps.name
       , ps.department
       , ps.user_group;


-- 持续延期指标,笛卡尔积，每一条延期记录与所有期次进行比对，如果延期记录中发起延期时间小于当前比对的期次，并且延期记录中new_class开始日期大于当前比对期次开始日期，则记为持续延期
DROP TABLE IF EXISTS always_delay;
CREATE TEMPORARY TABLE always_delay AS
SELECT new_class.cat
     , b.goods_start_date
     , a.create_uid  AS delay_sale_id
     , ps.name       AS delay_sale_name
     , ps.department AS department_id
     , ps.user_group
     , SUM(IF(a.created_at <= b.sale_end_date AND b.sale_end_date <= new_class.goods_start_date, 1,
              0))    AS always_delay_num
FROM dwd.dwd_crm_vip_apply_delay a
         LEFT JOIN
     ods.ods_xiaoe_order od
     ON a.order_Id = od.id
         LEFT JOIN
     class_id new_class
     ON a.new_class = new_class.special_id
         LEFT JOIN
     (SELECT goods_start_date, sale_end_date FROM class_id GROUP BY goods_start_date, sale_end_date) b
     ON 1 = 1
         LEFT JOIN
     ods.ods_place_sales ps
     ON a.create_uid = ps.id
WHERE od.order_state = 1
GROUP BY new_class.cat
       , b.goods_start_date
       , a.create_uid
       , ps.name
       , ps.department
       , ps.user_group;


-- 退款指标
DROP TABLE IF EXISTS refund_nums;
CREATE TEMPORARY TABLE refund_nums AS
SELECT special_id
     , goods_type
     , class_sales_id
     , SUM(IF(DATE(refund_created_at) > 0 AND DATE(class_wx_created_at) > 0 AND
              UNIX_TIMESTAMP(refund_created_at) >= UNIX_TIMESTAMP(class_wx_created_at), 1, 0)) AS refund_user_num
     , SUM(IF(DATE(refund_created_at) > 0 AND DATE(class_wx_created_at) > 0 AND
              UNIX_TIMESTAMP(refund_created_at) >= UNIX_TIMESTAMP(class_wx_created_at), 1, 0) *
           order_coefficient)                                                                  AS refund_num
FROM (SELECT vip.class_sales_id
           , a.special_id
           , vip.goods_type
           , a.owner_class
           , a.user_id
           , a.refund_created_at
           , xm.id AS member_id
           , vip.class_wx_created_at
           , pt.order_coefficient
      FROM (SELECT resource_id AS special_id
                 , owner_class
                 , user_id
                 , refund_created_at
            FROM ods.ods_xiaoe_order_dt
            WHERE dt = '${datebuf}'
              AND order_state IN (10, 11)
              AND xiaoe_order_type <> '开放API导入订单') a
               LEFT JOIN
           dwd.dwd_xiaoe_member xm
           ON a.user_id = xm.user_id
               LEFT JOIN
           vip
           ON xm.id = vip.member_id
               AND a.special_id = vip.special_id
               LEFT JOIN ods.ods_xiaoe_class gc ON gc.resource_id = a.special_id
               LEFT JOIN ods.ods_crm_product_types pt ON pt.id = gc.type AND pt.deleted_at = 0) a
GROUP BY special_id, goods_type, class_sales_id;



DROP TABLE IF EXISTS result;
CREATE TEMPORARY TABLE result AS
SELECT a.goods_name                                   -- 期次
     , rs.goods_start_date
     , a.goods_type
     , a.special_id
     , rs.department_id
     , rs.department_name                             -- 部门
     , a.class_sales_id                               -- 班主任
     , a.sales_name                                   -- 班主任姓名
     , rs.vip_num                                     -- 学员数
     , rs.efficient_num                               -- 有效学员数
     , rs.change_acc_num                              -- 换号数
     , NVL(rnm.refund_user_num, 0) AS refund_user_num -- 退款人数
     , NVL(rnm.refund_num, 0)      AS refund_num      -- 退款数
     , a.pay_num                                      -- 订单数
     , a.pay_user_num                                 -- 订单用户数
FROM repay_statistics rs
         LEFT JOIN
     -- 有效学员数
         (SELECT goods_name
               , goods_type
               , special_id
               , class_sales_id
               , sales_name
               , SUM(pay_num)      AS pay_num
               , SUM(pay_user_num) AS pay_user_num
          FROM buy_user
          GROUP BY goods_name, goods_type, special_id, class_sales_id, sales_name) a
     ON a.class_sales_id = rs.class_sales_id
         AND a.goods_name = rs.goods_name
         AND a.goods_type = rs.goods_type
         AND a.special_id = rs.special_id
         -- 退费
         LEFT JOIN
     refund_nums rnm
     ON a.class_sales_id = rnm.class_sales_id
         AND a.special_id = rnm.special_id
         AND a.goods_type = rnm.goods_type;



INSERT OVERWRITE TABLE app.c_app_erzhuan_period_sale_dashboard PARTITION (dt = '${datebuf}')
SELECT '${datebuf}'
     , aaa.cat
     , aaa.goods_start_date
     , aaa.sale_end_date
     , aaa.department_name
     , aaa.1980_vip_num
     , aaa.999_vip_num
     , aaa.1980_efficient_num
     , aaa.999_efficient_num
     , aaa.1980_change_acc_num
     , aaa.999_change_acc_num
     , aaa.1980_refund_num
     , aaa.999_refund_num
     , aaa.1980_pay_num
     , aaa.999_pay_num
     , aaa.1980_delay_num
     , aaa.999_delay_num
     , aaa.1980_restart_num
     , aaa.999_restart_num
     , aaa.always_delay_num
     , CONCAT_WS(',', COLLECT_SET(pm.emails)) AS permission
FROM (SELECT aa.cat
           , aa.goods_start_date
           , aa.sale_end_date
           , aa.department_name
           , aa.1980_vip_num
           , aa.999_vip_num
           , aa.1980_efficient_num
           , aa.999_efficient_num
           , aa.1980_change_acc_num
           , aa.999_change_acc_num
           , aa.1980_refund_num
           , aa.999_refund_num
           , aa.1980_pay_num
           , aa.999_pay_num
           , aa.1980_delay_num
           , aa.999_delay_num
           , aa.1980_restart_num
           , aa.999_restart_num
           , aly_dl.always_delay_num
      FROM (SELECT a.cat
                 , a.goods_start_date
                 , a.sale_end_date
                 , dpt.department_id
                 , dpt.department_name
                 , SUM(IF(a.goods_type IN (12, 113), b.vip_num, 0))        AS 1980_vip_num
                 , SUM(IF(a.goods_type IN (18, 112), b.vip_num, 0))        AS 999_vip_num
                 , SUM(IF(a.goods_type IN (12, 113), b.efficient_num, 0))  AS 1980_efficient_num
                 , SUM(IF(a.goods_type IN (18, 112), b.efficient_num, 0))  AS 999_efficient_num
                 , SUM(IF(a.goods_type IN (12, 113), b.change_acc_num, 0)) AS 1980_change_acc_num
                 , SUM(IF(a.goods_type IN (18, 112), b.change_acc_num, 0)) AS 999_change_acc_num
                 , SUM(IF(a.goods_type IN (12, 113), b.refund_num, 0))     AS 1980_refund_num
                 , SUM(IF(a.goods_type IN (18, 112), b.refund_num, 0))     AS 999_refund_num
                 , SUM(IF(a.goods_type IN (12, 113), b.pay_num, 0))        AS 1980_pay_num
                 , SUM(IF(a.goods_type IN (18, 112), b.pay_num, 0))        AS 999_pay_num
                 , SUM(IF(a.goods_type IN (12, 113), dns.delay_num, 0))    AS 1980_delay_num
                 , SUM(IF(a.goods_type IN (18, 112), dns.delay_num, 0))    AS 999_delay_num
                 , SUM(IF(a.goods_type IN (12, 113), rns.restart_num, 0))  AS 1980_restart_num
                 , SUM(IF(a.goods_type IN (18, 112), rns.restart_num, 0))  AS 999_restart_num
            FROM class_id a
                     LEFT JOIN tmp_department dpt
                               ON 1 = 1
                     LEFT JOIN
                 (SELECT special_id
                       , department_id
                       , department_name
                       , SUM(vip_num)                AS vip_num
                       , SUM(NVL(efficient_num, 0))  AS efficient_num
                       , SUM(NVL(change_acc_num, 0)) AS change_acc_num
                       , SUM(NVL(pay_num, 0))        AS pay_num
                       , SUM(NVL(pay_user_num, 0))   AS pay_user_num
                       , SUM(NVL(refund_num, 0))     AS refund_num
                  FROM result
                  GROUP BY special_id, department_id, department_name) b
                 ON a.special_id = b.special_id
                     AND b.department_id = dpt.department_id
                     LEFT JOIN
                 (SELECT special_id, department_id, SUM(delay_num) AS delay_num
                  FROM delay_nums
                  GROUP BY special_id, department_id) dns
                 ON a.special_id = dns.special_id
                     AND dpt.department_id = dns.department_id
                     LEFT JOIN
                 (SELECT special_id, department_id, SUM(restart_num) AS restart_num
                  FROM restart_nums
                  GROUP BY special_id, department_id) rns
                 ON a.special_id = rns.special_id
                     AND dpt.department_id = rns.department_id
            GROUP BY a.cat
                   , a.goods_start_date
                   , a.sale_end_date
                   , dpt.department_id
                   , dpt.department_name) aa
               LEFT JOIN
           (SELECT cat
                 , goods_start_date
                 , department_id
                 , SUM(always_delay_num) AS always_delay_num
            FROM always_delay
            GROUP BY cat
                   , goods_start_date
                   , department_id) aly_dl
           ON aa.goods_start_date = aly_dl.goods_start_date
               AND aa.department_id = aly_dl.department_id
               AND aa.cat = aly_dl.cat
      -- 筛选有效，避免乱七八糟的数字出现
      WHERE aa.goods_start_date >= '2024-05-01'
        AND aa.cat IN ('太极', '道门八段锦')
        AND aa.goods_start_date IS NOT NULL) aaa
         LEFT JOIN
     (SELECT is_abroad
           , cat
           , platform_name
           , pos
           , ad_department
           , sale_department
           , sop_type
           , emails
      FROM dws.dws_report_permission_day
      WHERE dt = '${datebuf}'
        AND report_id = '1435') pm
     ON (pm.sale_department = '全部' OR aaa.department_name = pm.sale_department)
         AND (pm.cat = '全部' OR aaa.cat = pm.cat)
GROUP BY aaa.cat
       , aaa.goods_start_date
       , aaa.sale_end_date
       , aaa.department_name
       , aaa.1980_vip_num
       , aaa.999_vip_num
       , aaa.1980_efficient_num
       , aaa.999_efficient_num
       , aaa.1980_change_acc_num
       , aaa.999_change_acc_num
       , aaa.1980_refund_num
       , aaa.999_refund_num
       , aaa.1980_pay_num
       , aaa.999_pay_num
       , aaa.1980_delay_num
       , aaa.999_delay_num
       , aaa.1980_restart_num
       , aaa.999_restart_num
       , aaa.always_delay_num
;