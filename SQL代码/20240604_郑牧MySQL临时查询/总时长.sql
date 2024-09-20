select xe_id, alive_start_at, alive_stop_at, title
from xiaoe_live
where xe_id in (
                   SELECT resource_id
                   FROM xiaoe_relation
                   where goods_id in (
                                         SELECT xe_id
                                         FROM xiaoe_special
                                         where resource_type = 6
#                                            and goods_name like '%训练营%'
                       and (goods_name like '%筑基营%' or goods_name like '%练气营%' or goods_name like '%联报营%')
#                                          and goods_name  like '%武当秘传%'
                                         )
                   )
;


select t2.goods_name,t3.goods_name,t4.goods_name
from tdlive.xiaoe_statistics_course_snaps t1
left join xiaoe_special t2
on t1.big_special_id = t2.xe_id
left join xiaoe_special t3
on t1.special_id = t3.xe_id
left join xiaoe_special t4
on t1.resource_id = t4.xe_id
group by t2.goods_name,t3.goods_name,t4.goods_name
;

