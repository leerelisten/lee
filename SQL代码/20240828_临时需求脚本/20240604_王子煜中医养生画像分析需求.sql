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
t1.id
,t1.d_ifwx_alldays
,t2.ifcome0
,t2.ifok0
,t2.ifok1
,t2.ifok2
,t2.ifok3
,t2.ifok4
,t2.ifok5
,sum(t3.yuan) yuan
from (select id,d_ifwx_alldays
from dw.tdlive_place_member_parse
where dt=date_sub(current_date, 1)
and d_goods_name IN('【240328期】居家养生益寿训练营'
,'【240412期】居家养生益寿训练营'
,'【240422期】居家养生益寿训练营'
,'【240506期】居家养生益寿训练营'
,'【240526期】居家养生益寿训练营')
and d_if1yuan=1
and (d_ifwx_alldays=1 or length(trim(mobile)) = 11)
group by id,d_ifwx_alldays


union all

select id,1 d_ifwx_alldays
from dw.tdlive_place_member_history_parse
where dt=date_sub(current_date, 1)
and d_goods_name IN('【240328期】居家养生益寿训练营'
,'【240412期】居家养生益寿训练营'
,'【240422期】居家养生益寿训练营'
,'【240506期】居家养生益寿训练营'
,'【240526期】居家养生益寿训练营')
group by id
) t1

left join

(select id
,max(ifcome0) ifcome0
,max(ifok0) ifok0
,max(ifok1) ifok1
,max(ifok2) ifok2
,max(ifok3) ifok3
,max(ifok4) ifok4
,max(ifok5) ifok5
from da.da_course_user_behavior
where dt=date_sub(current_date, 1)
group by id
) t2
on t1.id=t2.id
left join buycourse t3
on t1.id =t3.id
group by
t1.id
,t1.d_ifwx_alldays
,t2.ifcome0
,t2.ifok0
,t2.ifok1
,t2.ifok2
,t2.ifok3
,t2.ifok4
,t2.ifok5
