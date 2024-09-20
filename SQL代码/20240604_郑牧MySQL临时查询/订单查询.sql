select xo.*,xs.goods_name
from tdlive.xiaoe_order xo
left join tdlive.xiaoe_special xs
on xo.resource_id = xs.xe_id
# where xo.pay_time >= '2023-11-21 00:00:00'
# and xo.pay_time <= '2023-12-20 23:59:59'
# where xo.user_id = 'u_65d1f1ae60c8c_ecLlInpxgP'
where xo.transaction_id = '2024053022001417311452898754'
# where refund_money > 0
# where parent_orderno = '4200002154202404074105904569'
# limit 100
;


select xm.id,xm.xe_id
from tdlive.xiaoe_order xo
left join tdlive.xiaoe_special xs
on xo.resource_id = xs.xe_id
left join xiaoe_member xm
on xm.xe_id = xo.user_id
where goods_name like '%【武当秘传】28天舒气润腑%'
and order_state in (1,10,11)
# and pay_time <= '2023-12-31 23:59:59'
# limit 100
;

select *
from tdlive.xiaoe_info_collect
where resource_id <> class_id
# where goods_name like '%形韵课%'
# and price_high > 19900
# group by if(resource_id = class_id,1,0)
;