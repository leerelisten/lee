select *
from dw.tdlive_xiaoe_vip_member vm
left join dw.tdlive_xiaoe_class xc
on vm.class_id = xc.id
where xc.title rlike '2409|2410'
and xc.title rlike '筑基'