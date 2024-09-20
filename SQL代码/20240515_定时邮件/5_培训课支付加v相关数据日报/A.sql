select
"日期"
,"渠道"
,"品类"
,"价格"
,"p_source"
,"h5_id"
,"支付人数"
,"加微人数"
,"退款人数"
,"问卷人数"
,"D1完课人数"
,"购买正价课人数"
,"购买正价课金额"
;
set hive.execution.engine = tez;

with buycourse as (

                                select dt_1,b.id,sum(xe_id_1) xe_id_1, sum(a.yuan) yuan
                                from (select 
								to_date(pay_time) dt_1
								,user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
                                           , COUNT(DISTINCT IF(price>0,xe_id,NULL)) xe_id_1
										   , sum(price - refund_money / 100) yuan
                                      from dw.tdlive_xiaoe_order --小鹅通订单表
                                      where to_date(pay_time) <= date_sub(current_date, 1)
                                        and resource_type IN (6,8,100008) --正价课
                                        and order_state IN (1, 11)  --支付成功和部分退款
                                      and xiaoe_order_type != '开放API导入订单'
                                      group by to_date(pay_time),user_id) a
                                         join
                                     (select xe_id, id
                                      from dw.tdlive_xiaoe_member
                                      group by xe_id, id) b
                                     on a.user_id = b.xe_id
									 where yuan>=1
                                group by dt_1,b.id


)

select
d_created_dt ,d_platform_big ,d_cat ,d_pricetype ,p_source ,h5_id 
,count(distinct if(d_if1yuan=1,A.id,null)) cnt_1
,count(distinct if(d_ifwx_alldays=1,A.id,null)) cnt_2
,count(distinct if(d_ifrefunds_order=1,A.id,null)) cnt_3
,count(distinct if(ifcollect=1,A.id,null)) cnt_4
,count(distinct if(ifok1=1,A.id,null)) cnt_5
,count(distinct if(d_if1yuan_order=1 and yuan > 0,A.id,null)) cnt_6
,sum(if(d_if1yuan_order = 1,yuan,0))   sum_1
from 
(select
d_created_dt,d_platform_big,d_cat,d_pricetype,p_source,h5_id 
,d_if1yuan
,d_ifwx_alldays
,d_ifrefunds_order
,d_if1yuan_order
,id
from 
dw.tdlive_place_member_parse 
where dt=date_sub(current_date, 1)
and d_created_dt<=date_sub(current_date, 1)


union all 
select
d_created_dt
,d_platform_big
,d_cat
,d_pricetype 
,p_source 
,h5_id 
,1 d_if1yuan 
,1 d_ifwx_alldays 
,0 d_ifrefunds_order
,1 d_if1yuan_order 
,id
from dw.tdlive_place_member_history_parse
where dt=date_sub(current_date, 1)
and d_created_dt<=date_sub(current_date, 1)
) A
left join buycourse B
ON A.id =B.id 
and B.dt_1<=date_sub(A.d_created_dt, -11)
left join 
(select id,max(ifcollect) ifcollect
from  da.da_course_crm_userinfo
where dt=date_sub(current_date, 1)
group by id 
) C
on A.id =C.id
left join
(select id,max(ifok1) ifok1
from da.da_course_user_behavior
where dt=date_sub(current_date, 1)
group by id
) D
on A.id=D.id
group by d_created_dt,d_platform_big,d_cat,d_pricetype,p_source,h5_id 







