DROP TABLE IF EXISTS dws.dws_erzhuan_user_info;
CREATE TABLE dws.dws_erzhuan_user_info AS
SELECT a.id
     , a.xe_id
     , a.member_id
     , a.user_id
     , a.special_type
     , a.special_id
     , a.goods_name
     , hle.sale_end_date
     , a.curr_class_sale_id
     , ps.sale_name_real
     , hls.department
     , hls.department_leader
     , a.before_delay_special_id
     , a.after_delay_special_id
     , NVL(a.delay_time, '9999-01-01 00:00:00') AS delay_time
     , a.resource_type
     , a.cou_price
     , a.channel_info
     , a.price
     , a.order_state
     , a.pay_time
     , a.refund_money
     , a.created_at
     , a.sync_time
     , a.unit_price
     , a.pay_way
     , a.xe_app_id
     , a.out_order_id
     , a.transaction_id
     , hlw.refund_commit_time
     , a.refund_created_at
     , a.order_type
     , a.parent_orderno
     , a.create_uid
     , a.parent_price
     , a.is_agreement
     , a.agree_from
     , a.sub_mchid
     , a.xiaoe_order_type
     , a.sys_version
     , a.per
     , a.owner_id
     , a.owner_class
     , a.h5_id
     , a.channel_pagestat_id
     , a.sys_shop_id
     , a.is_before_change
     , a.wx_add_time
     , IF(b.special_id IS NOT NULL, 1, 0)       AS if_buy
     , b.pay_time                               AS high_lv_pay_time
     , b.special_type                           AS high_lv_special_type
     , pt.order_coefficient                     AS high_lv_order_coefficient
     , pt.order_amount                          AS high_lv_order_amount
FROM (SELECT *
      FROM dws.dws_xiaoe_order_dt
      WHERE dt = '${datebuf}'
        AND special_type IN (12, 18)) a
-- 关联销转完成时间
         LEFT JOIN
     (SELECT* FROM dwd.dwd_high_lv_goods_period_end_time_dt WHERE dt = '${datebuf}') hle
     ON a.goods_name = hle.goods_name
         LEFT JOIN
     (SELECT * FROM dwd.dwd_place_sales_zip WHERE end_time = '9999-01-01 00:00:00') ps
     ON ps.sales_id = a.curr_class_sale_id
         -- 二转班主任关联部门、总监等信息
         LEFT JOIN
     (SELECT * FROM dwd.dwd_high_lv_goods_sale_department_info_dt WHERE dt = '${datebuf}') hls
     ON a.goods_name = hls.goods_name
         AND ps.sale_name_real = hls.class_sale_name
         -- 关联正价课购买
         LEFT JOIN
     (SELECT *
      FROM dws.dws_xiaoe_order_dt
      WHERE dt = '${datebuf}'
        -- 去掉price=0的导入订单。
        AND price > 0
        -- 分别是  3980炼气营对应1单，2580精选炼气营对应0.65单，2180养正营对应0.55单
        AND special_type IN (108, 109, 13)) b
     ON a.special_id = b.owner_class
         AND a.user_id = b.user_id
         LEFT JOIN
     dw.tdlive_crm_product_types pt
     ON b.special_type = pt.id
         -- 关联退款提交时间
         LEFT JOIN
     (SELECT goods_name, user_id, MIN(refund_commit_time) AS refund_commit_time
      FROM dwd.dwd_high_lv_wx_refund_info_dt
      WHERE dt = '${datebuf}'
        AND refund_status = '已通过'
      GROUP BY goods_name, user_id) hlw
     ON a.goods_name = hlw.goods_name
         AND a.user_id = hlw.user_id
-- 如果是多次延期用户，则去掉除首尾以及购买那次订单之外的所有订单
WHERE a.before_delay_special_id IS NULL
   OR a.after_delay_special_id IS NULL;