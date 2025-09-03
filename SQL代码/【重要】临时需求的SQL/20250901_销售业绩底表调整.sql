

---支付订单底表
CREATE TABLE IF NOT EXISTS dwd.dwd_edu_service_payment_orders_bak20250901
(
    order_period_name        STRING COMMENT '订单期次名称',
    member_id                STRING COMMENT '会员ID',
    h5_id                    STRING COMMENT 'H5 ID',
    user_id                  STRING COMMENT '用户ID',
    contact_ex_nickname      STRING COMMENT '用户昵称',
    mobile                   STRING COMMENT '手机号',
    created_at               string COMMENT '订单创建时间',
    pay_time                 string COMMENT '支付时间',
    resource_id              STRING COMMENT '资源ID',
    goods_name               STRING COMMENT '商品名称',
    link_adress              STRING COMMENT '专属链接',
    pay_way                  STRING COMMENT '支付方式',
    should_pay_price         string COMMENT '应付金额',
    price                    string COMMENT '实付金额',
    platform                 string COMMENT '渠道',
    transaction_id           STRING COMMENT '交易ID',
    out_order_id             STRING COMMENT '外部订单ID',
    xe_order_id              STRING COMMENT '系统订单ID',
    sales_name               STRING COMMENT '销售姓名',
    assistant_order_type     string COMMENT '助手订单类型',
    department               STRING COMMENT '部门',
    user_group               STRING COMMENT '用户组',
    refund_money             string COMMENT '退款金额',
    refund_created_at        string COMMENT '退款时间',
    order_status_description STRING COMMENT '订单状态描述',
    order_type               STRING COMMENT '订单类型',
    sales_name_1             STRING COMMENT '销售姓名（未清洗）',
    sales_name_2             STRING COMMENT '销售姓名（不拼接）'
)
    COMMENT '教服业绩-支付订单总表'
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE;

CREATE TEMPORARY TABLE order_data_all as
WITH department_cte AS (
         -- 获取部门信息、组别、主题信息
         SELECT ps.id,
                dept.name AS dept_name,
                grp.name  AS grp_name,
                ps.name   AS sales_name,
                corp.name AS corp_name
         FROM ods.ods_place_sales ps
                  LEFT JOIN ods.ods_crm_department_group dept ON ps.department = dept.id
                  LEFT JOIN ods.ods_crm_department_group grp ON ps.user_group = grp.id
                  LEFT JOIN ods.ods_crm_wxwork_corps corp ON ps.corpid = corp.corpid)
SELECT
    c.goods_name                                                              as order_period_name
     , d.id                                                                   as member_id
     , a.h5_id
     , a.user_id
     , d.contact_ex_nickname
     , md5(d.mobile)                                                          as mobile
     , a.created_at                                                                                                                                                --下单时间
     , a.pay_time                                                                                                                                                  --支付时间
     , a.resource_id                                                                                                                                               --商品id
     , IF(a.resource_id RLIKE '^course', '糖豆舞蹈私教课-月卡', b.goods_name) as goods_name                                                                        --商品
     , ''                                                                    as link_adress                                                                       --专属链接  新增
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
           WHEN a.pay_way = 1000 THEN '空中云汇支付'
           ELSE a.pay_way
    END                                                                       AS pay_way                                                                           --支付方式
     , ROUND(a.unit_price / 100, 2) as should_pay_price                                                                                                            --应付金额 新增
     , a.price                                                                                                                                                     --实收金额
     , h5.platform                                                                                                                                                 --渠道  新增
     , a.transaction_id                                                                                                                                            --交易id
     , a.out_order_id                                                                                                                                              --支付商单号
     , a.xe_order_id                                                                                                                                               --订单id
     , NVL(CONCAT(NVL(department_cte.dept_name,''), NVL(department_cte.grp_name,''), '_', NVL(department_cte.sales_name,''), '(',
                     a.owner_id, ')', '_',
                     REPLACE(NVL(department_cte.corp_name,''), '小糖乐学', '')), '未分配')  as sales_name                                                           --订单归属人
     , '' as assistant_order_type                                                                                                                                  --助手订单类型 新增
     , department_cte.dept_name as department
     , department_cte.grp_name  as user_group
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
    END AS order_status_description                                                                                                                        --订单状态
     ,case when a.order_type = '1' then '系统订单'  when  a.order_type = '2' then '录入订单' when a.order_type = '3' then '创建订单' else '未知' end as order_type --订单类型
     ,department_cte.sales_name as sales_name_1
     ,  REGEXP_REPLACE(department_cte.sales_name, '[a-zA-Z0-9]', '') as sales_name_2

FROM (
         SELECT

             a.user_id
              , a.xe_order_id
              , a.out_order_id
              , a.resource_id
              , a.resource_type
              , a.transaction_id
              , a.unit_price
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
              , owner_id
         FROM (
                  SELECT
                      user_id
                       , xe_id as xe_order_id
                       , out_order_id
                       , resource_id
                       , resource_type
                       , transaction_id
                       ,unit_price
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
                       , if(group_sales_id = 0 or group_sales_id is null ,owner_id,group_sales_id) as owner_id
                  FROM ods.ods_xiaoe_order
                  WHERE order_state IN (1, 10, 11) --订单成功的
                    AND xiaoe_order_type != '开放API导入订单'
                    AND price > 0
                    -- AND pay_time >= '2025-03-17 00:00:00'
                    -- AND pay_time <= '2025-04-30 23:59:59'
                    and xe_app_id = 'appcafhwq5q8671' --太极
                    AND  resource_type in ('6', '100006', '8', '100008')
              ) a
     ) a
         LEFT JOIN ods.ods_xiaoe_special b --购买商品
                   ON a.resource_id = b.xe_id
         left join ods.ods_xiaoe_special c --成单期次
                   on a.owner_class = c.xe_id
         left join ods.ods_xiaoe_member d --获取member_id、mobile、sales_id
                   on a.user_id = d.xe_id
--          left join  ods.ods_xiaoe_vip_member f
--                     on d.id = f.xiaoe_member_id
--                         and a.owner_class = f.xiaoe_order_resource_id
         LEFT JOIN department_cte -- 销售部门信息
                   ON department_cte.id = a.owner_id
         LEFT JOIN (select id,platform from ods.ods_place_h5) h5
                   on a.h5_id = h5.id
;
INSERT OVERWRITE TABLE dwd.dwd_edu_service_payment_orders_bak20250901
SELECT
    trim(order_period_name) as order_period_name
    ,member_id
    ,h5_id
    ,user_id
    ,contact_ex_nickname
    ,mobile
    ,created_at
    ,pay_time
    ,resource_id
    ,trim(goods_name) as goods_name
    ,link_adress
    ,pay_way
    ,should_pay_price
    ,price
    ,platform
    ,transaction_id
    ,out_order_id
    ,xe_order_id
    ,sales_name
    ,assistant_order_type
    ,department
    ,user_group
    ,refund_money
    ,refund_created_at
    ,order_status_description
    ,order_type
    ,sales_name_1
    ,sales_name_2
from order_data_all
;






--销售退款底表
CREATE TABLE IF NOT EXISTS dwd.dwd_edu_service_refund_orders_bak_20250901
(
    order_period_name        STRING COMMENT '订单期次名称',
    member_id                STRING COMMENT '会员ID',
    h5_id                    STRING COMMENT 'H5 ID',
    user_id                  STRING COMMENT '用户ID',
    contact_ex_nickname      STRING COMMENT '用户昵称',
    mobile                   STRING COMMENT '手机号',
    created_at               STRING COMMENT '订单创建时间',
    pay_time                 STRING COMMENT '支付时间',
    resource_id              STRING COMMENT '资源ID',
    goods_name               STRING COMMENT '商品名称',
    link_adress              STRING COMMENT '专属链接',
    pay_way                  STRING COMMENT '支付方式',
    should_pay_price         string COMMENT '应付金额',
    price                    string COMMENT '实付金额',
    platform                 string COMMENT '渠道',
    transaction_id           STRING COMMENT '交易ID',
    out_order_id             STRING COMMENT '外部订单ID',
    xe_order_id              STRING COMMENT '系统订单ID',
    sales_name               STRING COMMENT '销售姓名',
    assistant_order_type     string COMMENT '助手订单类型',
    department               STRING COMMENT '部门',
    user_group               STRING COMMENT '用户组',
    refund_money             string COMMENT '退款金额',
    refund_created_at        string COMMENT '退款时间',
    order_status_description STRING COMMENT '订单状态描述',
    order_type               STRING COMMENT '订单类型',
    sales_name_1             STRING COMMENT '销售姓名(未清洗）',
    sales_name_2             STRING COMMENT '销售姓名(未拼接）'
)
    COMMENT '教服业绩-退款订单总表'
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE;

drop TABLE refund_order_data_all;
CREATE TEMPORARY TABLE refund_order_data_all as
WITH department_cte AS (
         -- 获取部门信息、组别、主题信息
         SELECT ps.id,
                dept.name AS dept_name,
                grp.name  AS grp_name,
                ps.name   AS sales_name,
                corp.name AS corp_name
         FROM ods.ods_place_sales ps
                  LEFT JOIN ods.ods_crm_department_group dept ON ps.department = dept.id
                  LEFT JOIN ods.ods_crm_department_group grp ON ps.user_group = grp.id
                  LEFT JOIN ods.ods_crm_wxwork_corps corp ON ps.corpid = corp.corpid)
SELECT
    c.goods_name as order_period_name
     , d.id  as member_id
     , a.h5_id
     , a.user_id
     , d.contact_ex_nickname
     , md5(d.mobile) as mobile
     , a.created_at  --下单时间
     , a.pay_time  --支付时间
     , a.resource_id  --商品id
     , CASE when a.resource_id RLIKE '^course' then '糖豆舞蹈私教课-月卡' else b.goods_name end as goods_name  --商品
     ,'' as link_adress   --专属链接  新增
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
           WHEN a.pay_way = 1000 THEN '空中云汇支付'
           ELSE a.pay_way
    END AS pay_way   --支付方式
     , ROUND(a.unit_price / 100, 2) as should_pay_price  --应付金额 新增
     , a.price   --实收金额
     , h5.platform  --渠道  新增
     , a.transaction_id  --交易id
     , a.out_order_id   --支付商单号
     , a.xe_order_id    --订单id
     , NVL(CONCAT(NVL(department_cte.dept_name,''), NVL(department_cte.grp_name,''), '_', NVL(department_cte.sales_name,''), '(',
                     a.owner_id, ')', '_',
                     REPLACE(NVL(department_cte.corp_name,''), '小糖乐学', '')), '未分配')  as sales_name
     , '' as assistant_order_type  --助手订单类型 新增
     , department_cte.dept_name as department
     , department_cte.grp_name  as user_group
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
     END AS order_status_description  --订单状态
     ,case when a.order_type = '1' then '系统订单'  when  a.order_type = '2' then '录入订单' when a.order_type = '3' then '创建订单' else '未知' end as order_type --订单类型
     ,department_cte.sales_name as sales_name_1
     ,  REGEXP_REPLACE(department_cte.sales_name, '[a-zA-Z0-9]', '') as sales_name_2
FROM (
         SELECT

             a.user_id
              , a.xe_order_id
              , a.out_order_id
              , a.resource_id
              , a.resource_type
              , a.transaction_id
              , a.unit_price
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
              , a.owner_id
         FROM (
                  SELECT
                      user_id
                       , xe_id as xe_order_id
                       , out_order_id
                       , resource_id
                       , resource_type
                       , transaction_id
                       ,unit_price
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
                       , if(group_sales_id = 0 or group_sales_id is null ,owner_id,group_sales_id) as owner_id
                  FROM ods.ods_xiaoe_order
                  WHERE
--                           refund_created_at >= '2025-03-17 00:00:00'
--                     AND refund_created_at <= '2025-04-30 23:59:59'
                        xe_app_id = 'appcafhwq5q8671' --太极
                    AND  resource_type in ('6', '100006', '8', '100008', '41')
              ) a
     ) a
         LEFT JOIN ods.ods_xiaoe_special b --购买商品
                   ON a.resource_id = b.xe_id
         left join ods.ods_xiaoe_special c --成单期次
                   on a.owner_class = c.xe_id
         left join ods.ods_xiaoe_member d --获取member_id、mobile、sales_id
                   on a.user_id = d.xe_id
--          left join  ods.ods_xiaoe_vip_member f
--                     on d.id = f.xiaoe_member_id
--                         and a.owner_class = f.xiaoe_order_resource_id
         LEFT JOIN department_cte -- 销售部门信息
                   ON department_cte.id = a.owner_id
         LEFT JOIN (select id,platform from ods.ods_place_h5) h5
                   on a.h5_id = h5.id
;
INSERT OVERWRITE TABLE dwd.dwd_edu_service_refund_orders_bak_20250901
SELECT
    trim(order_period_name) as order_period_name
     ,member_id
     ,h5_id
     ,user_id
     ,contact_ex_nickname
     ,mobile
     ,created_at
     ,pay_time
     ,resource_id
     ,trim(goods_name) as goods_name
     ,link_adress
     ,pay_way
     ,should_pay_price
     ,price
     ,platform
     ,transaction_id
     ,out_order_id
     ,xe_order_id
     ,sales_name
     ,assistant_order_type
     ,department
     ,user_group
     ,refund_money
     ,refund_created_at
     ,order_status_description
     ,order_type
     ,sales_name_1
     ,sales_name_2
from refund_order_data_all
where order_status_description <> '交易关闭'
;



--维表

truncate table dim.sales_performance_analysis_temp_0901;
msck repair table dim.sales_performance_analysis_temp_0901;


CREATE TABLE IF NOT EXISTS dim.sales_performance_analysis_temp_0901
(

    period_sales       STRING COMMENT '销售期次名称',
    goods_period       STRING COMMENT '商品期次',
    goods_name         STRING COMMENT '商品名称',
    group_sales_name   string comment '集团账号',
    sales_name         string comment '销售账号+id',
    sales_name1        string comment '销售账号',
    sales_sop_type     STRING COMMENT '销售SOP类型',
    cost_real          string COMMENT '实际成本',
    user_num           string COMMENT '用户数量',
    sales_name2        string comment '销售账号(清洗后)',
    operator_name      STRING COMMENT '运营人员姓名',
    group_department   STRING COMMENT '集团账号部门',
    is_part_time       string COMMENT '是否兼职 1-是 0-否',
    is_people          string COMMENT '是否人工 1-是 0-否',
    if_high_efficiency string COMMENT '是否高效 1-是 0-否'
)
    COMMENT '销售绩效分析维表-临时'
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE;




drop table if exists dim.mid_sale_period_sales_result_dashboard;
create table dim.mid_sale_period_sales_result_dashboard as
select distinct goods_name
              , period_sales
              , ai_type_flag
              , goods_period
              , department
              , sales_name1 as sales_name
              , sales_name2
              , CONCAT(start_date, ' ', '00:00:00')              AS start_date
              , CONCAT(DATE_ADD(start_date, 3), ' ', '21:30:00') AS d4_time
              , concat(end_date, ' ', '00:00:00')                as end_date
              , operator_name
              , alter_sop_type
from (select goods_name
           , period_sales
           , if(sales_sop_type = '人工', '人工', 'AI')         as ai_type_flag
           , goods_period
           , ''                                              as department
           , sales_name1
           , sales_name2
           , operator_name
           , if(sales_sop_type = '人工', '无', sales_sop_type) as alter_sop_type
           , DATE_FORMAT(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', SUBSTR(TRIM(goods_name), 2, 6)), 'yyyyMMdd')),
                         'yyyy-MM-dd')                         AS start_date
           , DATE_ADD(
            DATE_FORMAT(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', SUBSTR(TRIM(goods_name), 2, 6)), 'yyyyMMdd')),
                        'yyyy-MM-dd'),
            8)                                                 AS end_date
      from dim.sales_performance_analysis_temp_0901) a
;




--高人效
drop table if exists sales_dim;
create temporary table sales_dim as
select

sales_name2 as sales_name
,group_department
,goods_period
,is_part_time
,sum(user_num) as user_num

from dim.sales_performance_analysis_temp_0901
where if_high_efficiency = 1
group by sales_name2, group_department, goods_period, is_part_time
;



select a.sales_name
     ,  '' as  department
     , a.group_department
     , a.goods_period
     , a.is_part_time
     , a.user_num
     , b.pay_current_gmv
     , b.pay_period_gmv
     , c.refund_current_gmv
     , c.refund_period_gmv
     , b.zhuanjiehshao_pay_gmv
     , c.zhuanjiehshao_refund_gmv
from sales_dim a
         left join pay_order b
                   on a.sales_name = b.sales_name_2
                       and a.goods_period = b.order_period
         left join refund_order c
                   on a.sales_name = c.sales_name_2
                       and a.goods_period = c.order_period;

;

--测试





--兼职
drop table if exists sales_dim;
create temporary table sales_dim as
select

sales_name2 as sales_name
,group_department as user_group
,goods_period
,is_part_time
,sum(user_num) as user_num

from dim.sales_performance_analysis_temp_0901
where is_part_time = 1
group by sales_name2, group_department, goods_period, is_part_time
;

--策略

drop table if exists sales_dim;
create temporary table sales_dim as
select

sales_name2 as sales_name
,concat(goods_period,sales_name2) as period_sales
,goods_period
,operator_name
,sales_sop_type as if_ai_type
,sum(user_num) as user_num

from dim.sales_performance_analysis_temp_0901
where sales_sop_type <> '人工'
group by sales_name2, goods_period, sales_name2, goods_period, operator_name,sales_sop_type
;



SELECT sales_name2  as sales_name
     , goods_period
     , is_part_time
     , sum(user_num) as user_num
from dim.sales_performance_analysis_temp_0901
  where  is_part_time <> 1    --非兼职
  and if_high_efficiency = 0 --非高人效
group by sales_name2, goods_period, is_part_time