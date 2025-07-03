-- 差的是 tdlive mysql库
-- 什么状态都不用卡 只卡时间
-- 时间范围最好选择大一点，一些录入订单时间会和期次时间 有GAP
-- 退款和支付的同理

SELECT e.goods_name          AS `成单期次`
     , b.id                  AS `用户ID`
     , a.h5_id               AS `h5id`
     , a.user_id             AS `用户小鹅通ID`
     , b.contact_ex_nickname AS `小鹅通昵称`
     , b.mobile              AS `手机号`
     , a.created_at          AS `下单时间`
     , a.pay_time            AS `支付时间`
     , a.resource_id         AS `商品ID`
     , c.goods_name          AS `商品`
     , '否'                  AS `专属链接`   -- TODO
     , a.pay_way             AS `支付方式`
     , a.price               AS `应收金额`
     , a.price               AS `实收金额`
     , a.currency            AS `货币代码`
     , a.pay_way             AS `渠道`
     , a.transaction_id      AS `支付交易单号`
     , a.out_order_id        AS `支付商户单号`
     , a.xe_id               AS `订单号ID`
     , d.name                AS `订单归属人` -- TODO
     , dept.name             AS `部门`
     , grp.name              AS `组`
     , a.refund_money / 100  AS `退款金额`
     , a.refund_created_at   AS `退款日期`
     , a.order_state
     , a.sub_mchid           AS `服务商号`
FROM xiaoe_order a
         LEFT JOIN
     xiaoe_member b
     ON a.user_id = b.xe_id
         LEFT JOIN xiaoe_special c
                   ON a.resource_id = c.xe_id
         LEFT JOIN xiaoe_special e
                   ON a.owner_class = e.xe_id
         LEFT JOIN
     place_sales d
     ON a.owner_id = d.id
         LEFT JOIN
         (SELECT * FROM crm_department_group WHERE parentid = 0) dept
         ON a.department = dept.id
         LEFT JOIN
         (SELECT * FROM crm_department_group WHERE parentid != 0) grp
         ON a.user_group = grp.id
    where a.pay_time >= '2025-06-01 00:00:00'  -- TODO 自己调时间 退款的改一下 where 的过滤字段
UNION ALL


SELECT e.goods_name          AS `成单期次`
     , b.id                  AS `用户ID`
     , f.h5_id               AS `h5id`
     , a.user_id             AS `用户小鹅通ID`
     , b.contact_ex_nickname AS `小鹅通昵称`
     , b.mobile              AS `手机号`
     , a.created_at          AS `下单时间`
     , a.pay_time            AS `支付时间`
     , a.resource_id         AS `商品ID`
     , c.goods_name          AS `商品`
     , '否'                  AS `专属链接`
     , a.pay_way             AS `支付方式`
     , a.price               AS `应收金额`
     , a.price               AS `实收金额`
     , f.currency            AS `货币代码`
     , a.pay_way             AS `渠道`
     , a.transaction_id      AS `支付交易单号`
     , a.out_order_id        AS `支付商户单号`
     , f.xe_id               AS `订单号ID`
     , d.name                AS `订单归属人`
     , dept.name             AS `部门`
     , grp.name              AS `组`
     , a.refund_money / 100  AS `退款金额`
     , a.refund_created_at   AS `退款日期`
     , a.order_state
     , a.sub_mchid           AS `服务商号`
FROM xiaoe_son_order a
         LEFT JOIN
     xiaoe_member b
     ON a.user_id = b.xe_id
         LEFT JOIN xiaoe_special c
                   ON a.resource_id = c.xe_id
    left join xiaoe_order f
    on a.parent_orderno=f.xe_id
         LEFT JOIN xiaoe_special e
                   ON f.owner_class = e.xe_id
         LEFT JOIN
     place_sales d
     ON f.owner_id = d.id
         LEFT JOIN
         (SELECT * FROM crm_department_group WHERE parentid = 0) dept
         ON a.department = dept.id
         LEFT JOIN
         (SELECT * FROM crm_department_group WHERE parentid != 0) grp
         ON a.user_group = grp.id
    where a.pay_time >= '2025-06-01 00:00:00' -- TODO 自己调时间 退款的改一下 where 的过滤字段
