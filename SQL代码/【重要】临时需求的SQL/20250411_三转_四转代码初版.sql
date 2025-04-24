------------------支付订单----------------------------------

-- 支付订单底表处理
drop TABLE order_data_all;
CREATE TEMPORARY TABLE order_data_all as
SELECT
    c.goods_name as order_period_name
     , d.id  as member_id
     , a.h5_id
     , a.user_id
     , d.contact_ex_nickname
     , d.mobile
     , a.created_at
     , a.pay_time
     , a.resource_id
     , CASE when a.resource_id RLIKE '^course' then '糖豆舞蹈私教课-月卡' else b.goods_name end as goods_name
     , CASE
           WHEN a.pay_way = 0 THEN '微信支付'
           WHEN a.pay_way = 1 THEN '支付宝支付'
           WHEN a.pay_way = 2 THEN 'IOS波币支付'
           WHEN a.pay_way = 3 THEN '安卓波币支付'
           WHEN a.pay_way = 4 THEN '线下支付'
           WHEN a.pay_way = 5 THEN '百度支付'
           WHEN a.pay_way = 6 THEN '微信收付通'
           WHEN a.pay_way = 14 THEN '支付宝-花呗分期'
           WHEN a.pay_way = 100 THEN '微信支付-豆豆直播'
           WHEN a.pay_way = 101 THEN '支付宝扫码'
           WHEN a.pay_way = 102 THEN '对公账户付款'
           WHEN a.pay_way = 103 THEN '拆单混合支付'
           WHEN a.pay_way = 203 THEN '微信h5支付'
           WHEN a.pay_way = 204 THEN '支付宝手机支付'
           WHEN a.pay_way = 205 THEN '支付宝花呗'
           WHEN a.pay_way = 206 THEN '微信公众号支付'
           WHEN a.pay_way = 207 THEN '余额支付'
           WHEN a.pay_way = 208 THEN '虚拟币支付'
           ELSE a.pay_way
    END AS pay_way
     , a.price
     , a.transaction_id
     , a.out_order_id
     , a.xe_order_id
     , REGEXP_REPLACE(e.name, '[a-zA-Z0-9]', '') as sales_name
     , dept.name as department
     ,grp.name  as user_group
     , (a.refund_money/100) as refund_money
     , a.refund_created_at
     ,  CASE a.order_state
            WHEN 0 THEN '未支付'
            WHEN 1 THEN '支付成功'
            WHEN 2 THEN '支付失败'
            WHEN 3 THEN '已退款'
            WHEN 4 THEN '预付款'
            WHEN 5 THEN '支付处理中'
            WHEN 6 THEN '过期自动取消'
            WHEN 7 THEN '用户手动取消'
            WHEN 8 THEN '主动全部退款中'
            WHEN 9 THEN '主动全部退款失败'
            WHEN 10 THEN '主动全部退款成功'
            WHEN 11 THEN '发起过部分退款'
            when 100 THEN '交易关闭'
            ELSE '未知状态'
    END AS order_status_description
     ,case when a.order_type = '1' then '系统订单'  when  a.order_type = '2' then '录入订单' when a.order_type = '3' then '创建订单' else '未知' end as order_type

FROM (
         SELECT

             a.user_id
              , a.xe_order_id
              , a.out_order_id
              , a.resource_id
              , a.resource_type
              , a.transaction_id
              , a.price
              , a.order_state
              , a.pay_time
              , a.refund_money
              , a.created_at
              , a.pay_way
              , a.refund_created_at
              , a.department
              , a.user_group
              , a.parent_orderno
              , a.parent_price
--               , a.department
              , a.h5_id
              ,a.order_type
--               , a.user_group
              , a.owner_class
         FROM (
                  SELECT
                      user_id
                       , xe_id as xe_order_id
                       , out_order_id
                       , resource_id
                       , resource_type
                       , transaction_id
                       , price
                       , order_state
                       , pay_time
                       , refund_money
                       , created_at
                       , pay_way
                       , refund_created_at
                       , department
                       , user_group
                       , parent_orderno
                       , parent_price
--                        , department
                       , h5_id
                       ,order_type
--                        , user_group
                       , owner_class
                  FROM dw.tdlive_xiaoe_order
                  WHERE order_state IN (1, 10, 11) --订单成功的
                    AND xiaoe_order_type != '开放API导入订单'
                    AND price > 0
                    AND pay_time >= '2025-02-23 00:00:00'
                    AND pay_time <= '2025-03-31 23:59:59'
                    and xe_app_id = 'appcafhwq5q8671' --太极
                    AND  resource_type in ('6', '100006', '8', '100008')
              ) a
     ) a
         LEFT JOIN dw.tdlive_xiaoe_special b --购买商品
                   ON a.resource_id = b.xe_id
         left join dw.tdlive_xiaoe_special c --成单期次
                   on a.owner_class = c.xe_id
         left join dw.tdlive_xiaoe_member d --获取member_id、mobile、sales_id
                   on a.user_id = d.xe_id
         left join  dw.tdlive_xiaoe_vip_member f
                    on d.id = f.xiaoe_member_id
                        and a.owner_class = f.xiaoe_order_resource_id
    --             LEFT JOIN dw.tdlive_xiaoe_vip_member d
--                  on a.xe_order_id = d.xiaoe_order_id
--              left join dw.tdlive_place_sales e --获取销售名称 部门 组
--                    on d.class_sales_id = e.id
         left join dw.tdlive_place_sales e --获取销售名称 部门 组
                   on f.class_sales_id = e.id
         LEFT JOIN (SELECT * FROM dw.tdlive_crm_department_group WHERE parentid = 0) dept
                   ON e.department = dept.id
         LEFT JOIN (SELECT * FROM dw.tdlive_crm_department_group WHERE parentid != 0) grp
                   ON e.user_group = grp.id
;


--三转学员
drop TABLE student_data_sanzhuan;
CREATE TEMPORARY TABLE student_data_sanzhuan as
SELECT
    a.xiaoe_member_id
     ,a.xiaoe_order_resource_id
     ,d.goods_name
     ,b.title
     , c.mobile
     , c.contact_ex_nickname
     , REGEXP_REPLACE(e.name, '[a-zA-Z0-9]', '') as sales_name
     ,case when  a.class_wx_relation_status = '1' then '未添加微信'
           when  a.class_wx_relation_status = '2' then '已添加微信'
           when  a.class_wx_relation_status = '3' then '用户单删'
           when a.class_wx_relation_status = '4' then '内部单删'
           else '未知' end as class_wx_relation_raltion

FROM dw.tdlive_xiaoe_vip_member a
         join  dw.tdlive_xiaoe_class b
               on a.class_id = b.id
         left join dw.tdlive_xiaoe_member c
                   on a.xiaoe_member_id = c.id
         left join dw.tdlive_xiaoe_special d
                   on a.xiaoe_order_resource_id = d.xe_id
         left join dw.tdlive_place_sales e
                   on a.class_sales_id = e.id
where b.title like '%250124%'
  and b.title like '%42天扶正固本%'
  and a.order_state in ('1')  --订单状态成功
  and `delay_status` = '0'--延期状态正常
;

--
-- SELECT
--  DISTINCT sales_name
-- from student_data_sanzhuan


--四转学员数
drop TABLE student_data_sizhuan;
CREATE TEMPORARY TABLE student_data_sizhuan as
SELECT
    a.xiaoe_member_id
     ,a.xiaoe_order_resource_id
     ,d.goods_name
     ,b.title
     , c.mobile
     , c.contact_ex_nickname
     , REGEXP_REPLACE(e.name, '[a-zA-Z0-9]', '') as sales_name
     ,case when  a.class_wx_relation_status = '1' then '未添加微信'
           when  a.class_wx_relation_status = '2' then '已添加微信'
           when  a.class_wx_relation_status = '3' then '用户单删'
           when a.class_wx_relation_status = '4' then '内部单删'
           else '未知' end as class_wx_relation_raltion

FROM dw.tdlive_xiaoe_vip_member a
         join  dw.tdlive_xiaoe_class b
               on a.class_id = b.id
         left join dw.tdlive_xiaoe_member c
                   on a.xiaoe_member_id = c.id
         left join dw.tdlive_xiaoe_special d
                   on a.xiaoe_order_resource_id = d.xe_id
         left join dw.tdlive_place_sales e
                   on a.class_sales_id = e.id
where b.title like '%250115%'
  and b.title like '%56天守一于道・养生太极炼神营线上班%'
  and a.order_state in ('1')  --订单状态成功
  and `delay_status` = '0'--延期状态正常
;



--三转没有期次的单独处理 关联学员表
drop TABLE  no_period_sanzhuan_data;
CREATE TEMPORARY TABLE no_period_sanzhuan_data as
SELECT
    case when b.xiaoe_member_id is not null then b.goods_name else null end as order_period_name
     , a.member_id
     , a.h5_id
     , a.user_id
     , a.contact_ex_nickname
     , a.mobile
     , a.created_at
     , a.pay_time
     , a.resource_id
     , a.goods_name
     , a.pay_way
     , a.price
     , a.transaction_id
     , a.out_order_id
     , a.xe_order_id
     , a.sales_name
     , a.department
     , a.user_group
     , a.refund_money
     , a.refund_created_at
     , a.order_status_description
     , a.order_type
from dwd.dwd_edu_service_payment_orders a
         left join student_data_sanzhuan b ON a.member_id = b.xiaoe_member_id
where a.dt = '2025-03'
  and a.goods_name like '%炼神%'
  and substr(a.pay_time,1,10) BETWEEN  '2025-03-01' and '2025-03-31'
  and (trim(a.order_period_name) = '' or a.order_period_name is null)
;



--处理三转支付订单数据
drop TABLE sanzhuan_pay_order_list;
CREATE TEMPORARY table  sanzhuan_pay_order_list as
SELECT
    order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , case when substr(pay_time,1,10) between '2025-03-01'  and '2025-03-14' then '当期' else '转化期外' end as is_current_period
     , case when price in (6580,15000) then 1 when price = '21580' then 2  end as order_cnt
     , case when price = '21580' then 2*6580 when price in (6580,15000) then 6580 end as order_amount
from   dwd.dwd_edu_service_payment_orders
where  dt = '2025-03'
  and goods_name like '%炼神%'
  and pay_time BETWEEN  '2025-03-01 00:00:00' and '2025-03-31 23:59:59'
  and order_period_name = '【250124期】【武当秘传】42天扶正固本・养生太极炼气营'

UNION  all
--能匹配上学员表并且只有一个成单期次信息的

SELECT
    order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , case when substr(pay_time,1,10) between '2025-03-01'  and '2025-03-14' then '当期' else '转化期外' end as is_current_period
     , case when price in (6580,15000) then 1 when price = '21580' then 2  end as order_cnt
     , case when price = '21580' then 2*6580 when price in (6580,15000) then 6580 end as order_amount
from (
         SELECT *
              , COUNT(order_period_name) OVER (PARTITION BY member_id) AS cnt
         FROM no_period_sanzhuan_data
         WHERE order_period_name <> ''
           AND order_period_name IS NOT NULL
     )a
where cnt = 1  --只要匹配上一个期次的
;




--三转 成单期次匹配学员信息依旧为空 和 一个学员有多个成单期次的单拿出来
drop TABLE raise_empty_period_sanzhuan_data;
CREATE TEMPORARY TABLE raise_empty_period_sanzhuan_data as
SELECT
    order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , case when substr(pay_time,1,10) between '2025-03-01'  and '2025-03-14' then '当期' else '转化期外' end as is_current_period
     , case when price in (6580,15000) then 1 when price = '21580' then 2  end as order_cnt
     , case when price = '21580' then 2*6580 when price in (6580,15000) then 6580 end as order_amount
from (
         SELECT *
              , COUNT(order_period_name) OVER (PARTITION BY member_id) AS cnt
         FROM no_period_sanzhuan_data
     )a
where (cnt > 1  or trim(order_period_name) = '' or order_period_name is null )
;
















--四转没有期次的单独处理 关联学员表
drop TABLE  no_period_sizhuan_data;
CREATE TEMPORARY TABLE no_period_sizhuan_data as
SELECT
    case when b.xiaoe_member_id is not null then b.goods_name else null end as order_period_name
     , a.member_id
     , a.h5_id
     , a.user_id
     , a.contact_ex_nickname
     , a.mobile
     , a.created_at
     , a.pay_time
     , a.resource_id
     , a.goods_name
     , a.pay_way
     , a.price
     , a.transaction_id
     , a.out_order_id
     , a.xe_order_id
     , a.sales_name
     , a.department
     , a.user_group
     , a.refund_money
     , a.refund_created_at
     , a.order_status_description
     , a.order_type
from   dwd.dwd_edu_service_payment_orders a

           left join student_data_sizhuan b ON a.member_id = b.xiaoe_member_id
where  a.dt = '2025-03'
  and  a.goods_name RLIKE '同修共进|炼神营线下班直通车'
  and (trim(a.order_period_name) = '' or a.order_period_name is null)
;



--四转支付订单
drop TABLE sizhuan_pay_order_list;
CREATE TEMPORARY table  sizhuan_pay_order_list as
SELECT
    order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , case
           when substr(pay_time,1,10) between '2025-02-27'  and '2025-03-14' and goods_name rlike '同修共进' then '当期'
           when substr(pay_time,1,10) between '2025-02-23'  and '2025-03-14' and goods_name rlike '炼神营线下班直通车' then '当期'
           else '转化期外' end as is_current_period
     , 1 as  order_cnt
     , case when goods_name rlike '同修共进' then 1980 when goods_name rlike '炼神营线下班直通车' then 6580  end as order_amount
from dwd.dwd_edu_service_payment_orders
where  goods_name RLIKE '同修共进|炼神营线下班直通车'
  and  order_period_name  in ( '【250115期】【武当秘传】守一于道・养生太极炼神营线上+线下班','【250115期】【武当秘传】56天守一于道・养生太极炼神营线上班')

UNION  ALL
--能匹配上学员表并且只有一个成单期次信息的
SELECT
    order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , case
           when substr(pay_time,1,10) between '2025-02-27'  and '2025-03-14' and goods_name rlike '同修共进' then '当期'
           when substr(pay_time,1,10) between '2025-02-23'  and '2025-03-14' and goods_name rlike '炼神营线下班直通车' then '当期'
           else '转化期外' end as is_current_period
     , 1 as  order_cnt
     , case when goods_name rlike '同修共进' then 1980 when goods_name rlike '炼神营线下班直通车' then 6580  end as order_amount
from (
         SELECT *
              , COUNT(DISTINCT substr(order_period_name,2,6)) OVER (PARTITION BY member_id) AS cnt
         FROM no_period_sizhuan_data
         WHERE order_period_name <> ''
           AND order_period_name IS NOT NULL
     )a
where cnt = 1  --只要匹配上一个期次的
;






--四转 成单期次匹配学员信息依旧为空 和 一个学员有多个成单期次的单拿出来
drop TABLE raise_empty_period_sizhuan_data;
CREATE TEMPORARY TABLE raise_empty_period_sizhuan_data as
SELECT
    order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , case
           when substr(pay_time,1,10) between '2025-02-27'  and '2025-03-14' and goods_name rlike '同修共进' then '当期'
           when substr(pay_time,1,10) between '2025-02-23'  and '2025-03-14' and goods_name rlike '炼神营线下班直通车' then '当期'
           else '转化期外' end as is_current_period
     , 1 as  order_cnt
     , case when goods_name rlike '同修共进' then 1980 when goods_name rlike '炼神营线下班直通车' then 6580  end as order_amount
from (
         SELECT *
              , COUNT(DISTINCT substr(order_period_name,2,6)) OVER (PARTITION BY member_id) AS cnt
         FROM no_period_sizhuan_data
     )a
where (cnt > 1  or trim(order_period_name) = '' or order_period_name is null )
;





--三转转会员支付订单明细
drop TABLE sanzhuan_to_member_data;
CREATE TEMPORARY TABLE sanzhuan_to_member_data as
select
    order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , 1 as  order_cnt
from dwd.dwd_edu_service_payment_orders
where dt = '2025-03'
  and goods_name rlike '炼气同修|养正同修'
  and   substr(pay_time,1,10) between '2025-03-01'  and '2025-03-31'
;



--会员转其他
drop TABLE member_to_other_data;
CREATE TEMPORARY TABLE member_to_other_data as
SELECT
    order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , 1 as  order_cnt
     , case when price in (15000) then 6580 else price end as order_amont
from dwd.dwd_edu_service_payment_orders
where dt = '2025-03'
  and order_period_name rlike '会员年卡'
  and goods_name not rlike '会员'
  and    substr(pay_time,1,10) between '2025-03-01'  and '2025-03-31'
;


--太极服支付订单

DROP TABLE pay_order_taijifu;
CREATE TEMPORARY TABLE pay_order_taijifu AS
SELECT order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , 1 AS order_cnt
FROM dwd.dwd_edu_service_payment_orders
WHERE dt = '2025-03'
  AND goods_name RLIKE '太极服'
  AND SUBSTR(pay_time, 1, 10) BETWEEN '2025-03-01' AND '2025-03-31'
;


--三转补单支付明细
--口径：成单期次在本次统计的周期之前，且购买商品中包含“炼神”关键字
DROP TABLE sanzhuan_supplementary_pay_order;
CREATE TEMPORARY TABLE sanzhuan_supplementary_pay_order AS
SELECT order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , CASE
           WHEN price IN (6580, 15000) THEN 1
           WHEN price = 21580 AND refund_money = 0 THEN 2
           WHEN price - refund_money IN (6580, 15000) THEN 1 END AS order_cnt
     , CASE WHEN price IN (15000) THEN 6580 ELSE price END       AS order_amont
FROM dwd.dwd_edu_service_payment_orders
WHERE dt = '2025-03'
  AND goods_name LIKE '%炼神%'
  AND SUBSTR(pay_time, 1, 10) BETWEEN '2025-03-01' AND '2025-03-31'
  AND SUBSTR(order_period_name, 2, 6) < '250124'
  AND order_period_name <> ''
;


--四转补单支付明细
--口径：成单期次在本次统计的周期之前，且购买商品中包含“同修共进”和“炼神营线下班直通车”
-- 注意：如果商品中包含“炼神营”线下班直通车的，还需要看成单期次需包含“炼神”关键字，因为炼气营也能转此商品
DROP TABLE sizhuan_supplementary_pay_order;
CREATE TEMPORARY TABLE sizhuan_supplementary_pay_order AS
SELECT order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , 1                                                   AS order_cnt
     , CASE WHEN price IN (15000) THEN 6580 ELSE price END AS order_amont
FROM dwd.dwd_edu_service_payment_orders
WHERE dt = '2025-03'
  AND goods_name RLIKE '同修共进|炼神营线下班直通车'
  AND SUBSTR(pay_time, 1, 10) BETWEEN '2025-03-01' AND '2025-03-31'
  AND SUBSTR(order_period_name, 2, 6) < '250115' --当前期次
  AND order_period_name <> ''
  AND order_period_name RLIKE '炼神'
;



------------------------退款订单---------------------------------------

-- 退款订单底表处理
drop TABLE refund_order_data_all;
CREATE TEMPORARY TABLE refund_order_data_all as
SELECT
    c.goods_name as order_period_name
     , d.id  as member_id
     , a.h5_id
     , a.user_id
     , d.contact_ex_nickname
     , d.mobile
     , a.created_at
     , a.pay_time
     , a.resource_id
     , CASE when a.resource_id RLIKE '^course' then '糖豆舞蹈私教课-月卡' else b.goods_name end as goods_name
     , CASE
           WHEN a.pay_way = 0 THEN '微信支付'
           WHEN a.pay_way = 1 THEN '支付宝支付'
           WHEN a.pay_way = 2 THEN 'IOS波币支付'
           WHEN a.pay_way = 3 THEN '安卓波币支付'
           WHEN a.pay_way = 4 THEN '线下支付'
           WHEN a.pay_way = 5 THEN '百度支付'
           WHEN a.pay_way = 6 THEN '微信收付通'
           WHEN a.pay_way = 14 THEN '支付宝-花呗分期'
           WHEN a.pay_way = 100 THEN '微信支付-豆豆直播'
           WHEN a.pay_way = 101 THEN '支付宝扫码'
           WHEN a.pay_way = 102 THEN '对公账户付款'
           WHEN a.pay_way = 103 THEN '拆单混合支付'
           WHEN a.pay_way = 203 THEN '微信h5支付'
           WHEN a.pay_way = 204 THEN '支付宝手机支付'
           WHEN a.pay_way = 205 THEN '支付宝花呗'
           WHEN a.pay_way = 206 THEN '微信公众号支付'
           WHEN a.pay_way = 207 THEN '余额支付'
           WHEN a.pay_way = 208 THEN '虚拟币支付'
           ELSE a.pay_way
    END AS pay_way
     , a.price
     , a.transaction_id
     , a.out_order_id
     , a.xe_order_id
     , REGEXP_REPLACE(e.name, '[a-zA-Z0-9]', '') as sales_name
     , dept.name as department
     ,grp.name  as user_group
     ,  (a.refund_money/100) as refund_money
     , a.refund_created_at
     ,  CASE a.order_state
            WHEN 0 THEN '未支付'
            WHEN 1 THEN '支付成功'
            WHEN 2 THEN '支付失败'
            WHEN 3 THEN '已退款'
            WHEN 4 THEN '预付款'
            WHEN 5 THEN '支付处理中'
            WHEN 6 THEN '过期自动取消'
            WHEN 7 THEN '用户手动取消'
            WHEN 8 THEN '主动全部退款中'
            WHEN 9 THEN '主动全部退款失败'
            WHEN 10 THEN '主动全部退款成功'
            WHEN 11 THEN '发起过部分退款'
            when 100 THEN '交易关闭'
            ELSE '未知状态'
    END AS order_status_description
     ,case when a.order_type = '1' then '系统订单'  when  a.order_type = '2' then '录入订单' when a.order_type = '3' then '创建订单' else '未知' end as order_type

FROM (
         SELECT

             a.user_id
              , a.xe_order_id
              , a.out_order_id
              , a.resource_id
              , a.resource_type
              , a.transaction_id
              , a.price
              , a.order_state
              , a.pay_time
              , a.refund_money
              , a.created_at
              , a.pay_way
              , a.refund_created_at
              , a.department
              , a.user_group
              , a.parent_orderno
              , a.parent_price
--               , a.department
              , a.h5_id
              ,a.order_type
--               , a.user_group
              , a.owner_class
         FROM (
                  SELECT
                      user_id
                       , xe_id as xe_order_id
                       , out_order_id
                       , resource_id
                       , resource_type
                       , transaction_id
                       , price
                       , order_state
                       , pay_time
                       , refund_money
                       , created_at
                       , pay_way
                       , refund_created_at
                       , department
                       , user_group
                       , parent_orderno
                       , parent_price
--                        , department
                       , h5_id
                       ,order_type
--                        , user_group
                       , owner_class
                  FROM dw.tdlive_xiaoe_order
                  WHERE
                          refund_created_at >= '2025-02-23 00:00:00'
                    AND refund_created_at <= '2025-03-31 23:59:59'
                    and xe_app_id = 'appcafhwq5q8671' --太极
                    AND  resource_type in ('6', '100006', '8', '100008', '41')
              ) a
     ) a
         LEFT JOIN dw.tdlive_xiaoe_special b --购买商品
                   ON a.resource_id = b.xe_id
         left join dw.tdlive_xiaoe_special c --成单期次
                   on a.owner_class = c.xe_id
         left join dw.tdlive_xiaoe_member d --获取member_id、mobile、sales_id
                   on a.user_id = d.xe_id
         left join  dw.tdlive_xiaoe_vip_member f
                    on d.id = f.xiaoe_member_id
                        and a.owner_class = f.xiaoe_order_resource_id
    --             LEFT JOIN dw.tdlive_xiaoe_vip_member d
--                  on a.xe_order_id = d.xiaoe_order_id
--              left join dw.tdlive_place_sales e --获取销售名称 部门 组
--                    on d.class_sales_id = e.id
         left join dw.tdlive_place_sales e --获取销售名称 部门 组
                   on f.class_sales_id = e.id
         LEFT JOIN (SELECT * FROM dw.tdlive_crm_department_group WHERE parentid = 0) dept
                   ON e.department = dept.id
         LEFT JOIN (SELECT * FROM dw.tdlive_crm_department_group WHERE parentid != 0) grp
                   ON e.user_group = grp.id
;



--三转学员
drop TABLE student_data_sanzhuan;
CREATE TEMPORARY TABLE student_data_sanzhuan as
SELECT
    a.xiaoe_member_id
     ,a.xiaoe_order_resource_id
     ,d.goods_name
     ,b.title
     , c.mobile
     , c.contact_ex_nickname
     , REGEXP_REPLACE(e.name, '[a-zA-Z0-9]', '') as sales_name
     ,case when  a.class_wx_relation_status = '1' then '未添加微信'
           when  a.class_wx_relation_status = '2' then '已添加微信'
           when  a.class_wx_relation_status = '3' then '用户单删'
           when a.class_wx_relation_status = '4' then '内部单删'
           else '未知' end as class_wx_relation_raltion

FROM dw.tdlive_xiaoe_vip_member a
         join  dw.tdlive_xiaoe_class b
               on a.class_id = b.id
         left join dw.tdlive_xiaoe_member c
                   on a.xiaoe_member_id = c.id
         left join dw.tdlive_xiaoe_special d
                   on a.xiaoe_order_resource_id = d.xe_id
         left join dw.tdlive_place_sales e
                   on a.class_sales_id = e.id
where b.title like '%250124%'
  and b.title like '%42天扶正固本%'
  and a.order_state in ('1')  --订单状态成功
  and `delay_status` = '0'--延期状态正常
;


--三转退款订单处理

drop table refund_period_order_sanzhuan;
CREATE TEMPORARY TABLE refund_period_order_sanzhuan as
SELECT
    order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , 1 as  order_cnt
from (
         SELECT *
              , CASE WHEN (price - refund_money) IN (6580, 15000) THEN 1 ELSE 0 END is_real_flag
         FROM dwd.dwd_edu_service_refund_orders
         WHERE dt = '2025-03'
           and goods_name RLIKE '炼神'
           AND order_period_name IN (
             '【250124期】【武当秘传】42天扶正固本・养生太极炼气营'
             )
           and order_status_description <> '交易关闭'
     )a
where is_real_flag = 0
;




--退款三转订单 期次信息为空的数据
drop TABLE empty_operiod_sanzhuan_data;
CREATE TEMPORARY TABLE empty_operiod_sanzhuan_data as
SELECT
    order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , 1 as  order_cnt
from (
         SELECT *
              , CASE WHEN (price - refund_money) IN (6580, 15000) THEN 1 ELSE 0 END is_real_flag
         FROM dwd.dwd_edu_service_refund_orders
         WHERE dt = '2025-03'
           and goods_name RLIKE '炼神'
           AND (order_period_name = '' OR order_period_name IS NULL)
           AND order_status_description <> '交易关闭'
     )a
where is_real_flag = 0
;



---四转退款订单
drop table refund_period_order_sizhuan;
CREATE TEMPORARY TABLE refund_period_order_sizhuan as
SELECT
    order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
from (
         SELECT *
              , CASE WHEN (price - refund_money) IN (6580, 15000) THEN 1 ELSE 0 END is_real_flag
         FROM dwd.dwd_edu_service_refund_orders
         WHERE dt = '2025-03'
           and goods_name RLIKE '同修共进|炼神营线下班直通车'
           AND order_period_name IN ('【250115期】【武当秘传】守一于道・养生太极炼神营线上+线下班', '【250115期】【武当秘传】56天守一于道・养生太极炼神营线上班')
           AND order_status_description <> '交易关闭'
     )a
where is_real_flag = 0
;




--退款四转订单 期次信息为空的数据
drop TABLE empty_operiod_sizhuan_data;
CREATE TEMPORARY TABLE empty_operiod_sizhuan_data as
SELECT
    order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
from (
         SELECT *
              , CASE WHEN (price - refund_money) IN (6580, 15000) THEN 1 ELSE 0 END is_real_flag
         FROM dwd.dwd_edu_service_refund_orders
         WHERE dt = '2025-03'
           and goods_name RLIKE '同修共进|炼神营线下班直通车'
           AND order_period_name IN ('【250115期】【武当秘传】守一于道・养生太极炼神营线上+线下班', '【250115期】【武当秘传】56天守一于道・养生太极炼神营线上班')
           AND (order_period_name = '' OR order_period_name IS NULL)
           AND order_status_description <> '交易关闭'
     )a
where is_real_flag = 0
;


--三转转会员退款订单明细
DROP TABLE refund_sanzhuan_to_member_data;
CREATE TEMPORARY TABLE refund_sanzhuan_to_member_data AS
SELECT order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , 1 AS order_cnt
FROM dwd.dwd_edu_service_refund_orders
WHERE dt = '2025-03'
  AND goods_name RLIKE '炼气同修|养正同修'
  AND SUBSTR(refund_created_at, 1, 10) BETWEEN '2025-03-01' AND '2025-03-31'
  AND order_status_description <> '交易关闭'
;


--退款会员转其他
DROP TABLE refund_member_to_other_data;
CREATE TEMPORARY TABLE refund_member_to_other_data AS
SELECT order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , 1     AS order_cnt
     , price AS order_amount
FROM dwd.dwd_edu_service_refund_orders
WHERE dt = '2025-03'
  AND order_period_name RLIKE '会员年卡'
  AND goods_name NOT RLIKE '会员'
  AND SUBSTR(refund_created_at, 1, 10) BETWEEN '2025-03-01' AND '2025-03-31'
;


--太极服退款订单
DROP TABLE refund_order_taijifu;
CREATE TEMPORARY TABLE refund_order_taijifu AS
SELECT order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , 1 AS order_cnt
FROM dwd.dwd_edu_service_refund_orders
WHERE dt = '2025-03'
  AND goods_name RLIKE '太极服'
  AND SUBSTR(refund_created_at, 1, 10) BETWEEN '2025-03-01' AND '2025-03-31' --当月周期
;


--三转补单退款明细数据
DROP TABLE sanzhuan_supplementary_refund_order;
CREATE TEMPORARY TABLE sanzhuan_supplementary_refund_order AS
SELECT order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , CASE
           WHEN price IN (6580, 15000) THEN 1
           WHEN price = '21580' AND refund_money = '0' THEN 2
           WHEN price - refund_money IN (6580, 15000) THEN 1 END AS order_cnt
     , CASE WHEN price IN (15000) THEN 6580 ELSE price END       AS order_amont
FROM dwd.dwd_edu_service_refund_orders
WHERE dt = '2025-03'
  AND goods_name LIKE '%炼神%'
  AND SUBSTR(refund_created_at, 1, 10) BETWEEN '2025-03-01' AND '2025-03-31'
  AND SUBSTR(order_period_name, 2, 6) < '250124'
  AND order_period_name <> ''
  AND order_status_description <> '交易关闭'
  AND order_period_name RLIKE '42天扶正固本'
  AND (price - refund_money) NOT IN (6580, 15000) --价格减退款金额= 6580 15000 不算退单
;



--四转补单退款明细数据
--  注意：三转四转补单，需剔除成单期次为空的数据，因为成单期次为空的那部分订单数据，已经在算三转、四转业绩的时候，单独放到“成单期次待确认“的表里了
DROP TABLE sizhuan_supplementary_pay_order;
CREATE TEMPORARY TABLE sizhuan_supplementary_pay_order AS
SELECT order_period_name
     , member_id
     , h5_id
     , user_id
     , contact_ex_nickname
     , mobile
     , created_at
     , pay_time
     , resource_id
     , goods_name
     , pay_way
     , price
     , transaction_id
     , out_order_id
     , xe_order_id
     , sales_name
     , department
     , user_group
     , refund_money
     , refund_created_at
     , order_status_description
     , order_type
     , 1                                                   AS order_cnt
     , CASE WHEN price IN (15000) THEN 6580 ELSE price END AS order_amont
FROM dwd.dwd_edu_service_refund_orders
WHERE dt = '2025-03'
  AND goods_name RLIKE '同修共进|炼神营线下班直通车'
  AND SUBSTR(refund_created_at, 1, 10) BETWEEN '2025-03-01' AND '2025-03-31'
  AND SUBSTR(order_period_name, 2, 6) < '250115' --当前期次
  AND order_period_name <> ''
  AND order_period_name RLIKE '炼神'
  AND order_status_description <> '交易关闭'
;


