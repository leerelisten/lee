select vm.class_sales_id
       ,vm.xiaoe_member_id
       ,xm.xe_id
       ,vm.class_id
       ,ps.name
       ,xc.title
       ,vm.created_at
       ,order_state
        ,delay_status
from xiaoe_vip_member vm
left join place_sales ps
on ps.id = vm.class_sales_id
left join xiaoe_class xc
on xc.id = vm.class_id
left join xiaoe_member xm
on xm.id = vm.xiaoe_member_id
# where title like '%28天%'
;


select * from place_contact where id = '881050';
select * from xiaoe_special where id = '881050';


select ps.name,count(distinct vm.class_id),count(distinct vm.xiaoe_member_id)
from xiaoe_vip_member vm
left join place_sales ps
on ps.id = vm.class_sales_id
group by ps.name
;
