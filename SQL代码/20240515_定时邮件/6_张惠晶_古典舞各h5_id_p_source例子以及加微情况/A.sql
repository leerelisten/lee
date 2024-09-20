select
"日期"
,"h5_id"
,"p_source"
,'渠道'
,"训练营期次"
,"购买正价课期次"
,"购买正价课金额"
,"例子数"
,"加微人数"
;
set hive.execution.engine = tez;

select
t1.dt,t1.h5_id,t1.p_source,t1.platform,t1.d_goods_name,t2.goods_name
,sum(t2.yuan)
,count(distinct if((length(trim(t1.mobile)) = 11 OR t1.d_ifwx_12days=1) ,t1.id ,null))cnt_1
,count(distinct if(t1.d_ifwx_12days=1,t1.id ,null))cnt_2
from 
(select
d_created_dt  dt,h5_id,p_source,mobile,d_ifwx_12days,id,d_goods_name,platform
from dw.tdlive_place_member_parse
where dt=date_sub(current_date, 1)
and d_created_dt>= '2024-01-01'

and d_cat='古典舞'
and d_if1yuan_order=1
--and (length(trim(mobile)) = 11
--OR d_ifwx_12days=1)
group by d_created_dt,h5_id,p_source,mobile,d_ifwx_12days,id,d_goods_name,platform

union all

select  d_created_dt dt,h5_id,p_source,mobile,1 d_ifwx_12days,id,d_goods_name,platform
from dw.tdlive_place_member_history_parse
where dt=date_sub(current_date, 1)
and d_created_dt>= '2024-01-01'
and d_cat='古典舞'
group by d_created_dt,h5_id,p_source,mobile,id,d_goods_name,platform
) t1
left  join  
(select  c.id,tab.goods_name,sum(yuan) yuan 
from (select a.user_id,b.goods_name,sum(a.yuan) yuan
                                from 
								(select user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
								           , resource_id
										   , sum(price - refund_money / 100) yuan
                                      from dw.tdlive_xiaoe_order --小鹅通订单表
                                      where to_date(pay_time) <= date_sub('${datebuf}', -11)
	and to_date(pay_time) >= '${datebuf}'
                                        and resource_type IN (6, 8,100008) --正价课
                                        and order_state IN (1, 11)  --支付成功和部分退款
                                      and xiaoe_order_type != '开放API导入订单'
									  AND price>0
                                      group by user_id,resource_id) a
									  left join dw.tdlive_xiaoe_special b 
									  on a.resource_id=b.xe_id
									  where yuan>0
									  group by a.user_id,b.goods_name
									  ) tab
									  join
                                     (select xe_id, id
                                      from dw.tdlive_xiaoe_member
                                      group by xe_id, id
									  )c
                                     on tab.user_id = c.xe_id
                                group by c.id,tab.goods_name
								) t2
				  on t1.id =t2.id 
				  group by t1.dt,t1.h5_id,t1.p_source,t1.platform,t1.d_goods_name,t2.goods_name
				  
				 