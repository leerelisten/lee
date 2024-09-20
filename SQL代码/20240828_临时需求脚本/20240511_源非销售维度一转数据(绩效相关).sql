with buycourse as (select b.id,sum(xe_id_1) xe_id_1, sum(a.yuan) yuan
                                from (select user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
                                           , COUNT(DISTINCT IF(price>0,xe_id,NULL)) xe_id_1
                                           , sum(price - refund_money / 100) yuan
                                      from dw.tdlive_xiaoe_order --小鹅通订单表
                                      where to_date(pay_time) <= date_sub(current_date, 1)
                                        and resource_type IN (6, 8,100008) --正价课
                                        and order_state IN (1, 11)  --支付成功和部分退款
                                      and xiaoe_order_type != '开放API导入订单'
                                      group by user_id) a
                                         join
                                     (select xe_id, id
                                      from dw.tdlive_xiaoe_member
                                      group by xe_id, id) b
                                     on a.user_id = b.xe_id
                                group by b.id)


select
t6.d_created_dt
,t6.d_sales_name
,count(distinct t6.id) cnt_3
,count(distinct if(t4.yuan=1980,t6.id,null)) cnt_4
,sum(if(t4.yuan=1980,t4.yuan,0)) sum_5
from (
select d_created_dt,id,d_sales_name
from dw.tdlive_place_member_parse
where dt=date_sub(current_date, 1)
and d_created_dt>='2024-02-18'
and d_created_dt<='2024-05-10'
and d_if1yuan_order = 1
and (d_ifwx_12days=1 or length(trim(mobile)) = 11)
and d_cat='太极'
and d_platform_big='头条'
and d_pos='头条直播'
group by d_created_dt,id,d_sales_name

union all

select  t1.d_created_dt,t1.id,t2.name d_sales_name
from
(select d_created_dt,id,sales_id
from dw.tdlive_place_member_history_parse
where dt=date_sub(current_date, 1)
and d_created_dt>='2024-02-18'
and d_created_dt<='2024-05-10'
and d_cat='太极'
and d_platform_big='头条'
and d_pos='头条直播'
group by d_created_dt,id,sales_id
)  t1
left join  dw.tdlive_place_sales t2
on t1.sales_id=t2.id
group by
t1.d_created_dt
,t2.name
,t1.id
) t6
left join  buycourse t4
on t6.id=t4.id
group by t6.d_created_dt,t6.d_sales_name