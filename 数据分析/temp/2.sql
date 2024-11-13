select vm.*,xc.title,xm.xe_id
from dw.tdlive_xiaoe_vip_member vm
left join dw.tdlive_xiaoe_class xc
on vm.class_id = xc.id
left join dw.tdlive_xiaoe_member xm
on xm.id = vm.xiaoe_member_id
where xc.title rlike '2409|2410'
and xc.title rlike '筑基'
;
drop table temp1_zm;
create temporary table temp1_zm as
select t1.*,t2.title
from app.c_app_course_xt_user_profile t1
join (
    select vm.*,xc.title
    from dw.tdlive_xiaoe_vip_member vm
    left join dw.tdlive_xiaoe_class xc
    on vm.class_id = xc.id
    where xc.title rlike '2409|2410'
    and xc.title rlike '筑基'
) t2
on t1.member_id = t2.xiaoe_member_id
where t1.dt = '2024-11-11'
;

select *
from temp1_zm