select vm.class_sales_id
       ,vm.xiaoe_member_id
       ,xm.xe_id
       ,vm.class_id
       ,ps.name
     ,xc.resource_id
       ,xc.title
       ,vm.created_at
       ,order_state
        ,delay_status
,class_wx_created_at
from dw.tdlive_xiaoe_vip_member vm
left join dw.tdlive_place_sales ps
on ps.id = vm.class_sales_id
left join dw.tdlive_xiaoe_class xc
on xc.id = vm.class_id
left join dw.tdlive_xiaoe_member xm
on xm.id = vm.xiaoe_member_id
where xc.title like '%筑基营%'
and xc.title rlike '【241010期】|【241020期】|【241031期】|【241113期】|【241128期】|【241213期】|【241218期】|【241228期】'
;