select sn.*, s1.goods_name, s2.goods_name
from tdlive.xiaoe_statistics_course_snaps sn
     left join tdlive.xiaoe_special s1
     on s1.xe_id = sn.big_special_id
     left join tdlive.xiaoe_special s2
     on s2.xe_id = sn.special_id
# where s1.goods_name = '【230925期】迪迪老师·零基础·古典舞系统课'
where sn.day = '2024-03-31'
;


select s1.goods_name, ps.name, xvm.xiaoe_member_id, xvm.finish_course_num, xvm.home_work_num, xvm.teacher_comment_num,
       xvm.explain_num, xvm.alive_num, xvm.practise_num, xvm.big_course_status, xvm.delay_status
from xiaoe_vip_member xvm
     left join tdlive.xiaoe_special s1
     on s1.xe_id = xvm.xiaoe_order_resource_id
     left join place_sales ps
     on ps.id = xvm.class_sales_id;

select t1.*, xl.alive_start_at, if(xl.alive_start_at < now(), 1, 0)
from (
         select t2.goods_name level1, t2.xe_id id1, t3.goods_name level2, t3.xe_id id2, t4.goods_name level3, t4.xe_id id3,t1.*
         from tdlive.xiaoe_statistics_course_snaps t1
              left join xiaoe_special t2
              on t1.big_special_id = t2.xe_id
              left join xiaoe_special t3
              on t1.special_id = t3.xe_id
              left join xiaoe_special t4
              on t1.resource_id = t4.xe_id
         group by t2.goods_name, t2.xe_id, t3.goods_name, t3.xe_id, t4.goods_name, t4.xe_id
         ) t1
     left join xiaoe_live xl
     on t1.id3 = xl.xe_id
where level1 like '%【240318期】【武当秘传】%'
;
