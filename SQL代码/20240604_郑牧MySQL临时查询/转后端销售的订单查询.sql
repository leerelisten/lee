select s.department, s.user_group, s.name, s.level,o.*
from xiaoe_order as o
     left join xiaoe_member as m
     on m.xe_id = o.user_id
     left join place_sales as s
     on s.id = m.sales_id
     left join xiaoe_class c
     on c.resource_id = o.resource_id
where order_state >= 1
  and pay_time >= '2024-03-28'
  and pay_time < '2024-04-07'
  and s.name = '茹敏'
;


select *
from xiaoe_special
where xe_id = 'p_66179d72e4b092c14f85e235';

select left(s.name,if(GREATEST(instr(s.name,'('),instr(s.name,'（'),instr(s.name,2),instr(s.name,3))=0,10,GREATEST(instr(s.name,'('),instr(s.name,'（'),instr(s.name,2),instr(s.name,3))-1)) as name ,
       sp.goods_name,
       count(distinct m.id)                                                      as user_num,
       count(distinct if(o.user_id is not null, o.out_order_id, null))                                    as pay_num
#        count(if(o.user_id is not null, 1, 0))/count(distinct m.id)  as rate
# m.*,o.*
from place_member m
     left join place_sales s
     on m.sales_id = s.id
     left join xiaoe_special sp
     on sp.xe_id = m.special_id
     left join (
                   select o.*,sp.goods_name
                   from xiaoe_order o
                        join xiaoe_special sp
                        on sp.xe_id = o.resource_id
                   where order_state in (1, 11, 10)
                     and sp.goods_name like '%28天舒气润腑%'
                   and price in (1980,5980)
#                    and order_type in (1,2)
                   ) o
     on o.user_id = m.xe_id
where sp.goods_name like '%武当秘传太极养生功训练营%'
and substr(sp.goods_name,2,6) >= 240220
and s.name not like '%测试%'
and (m.mobile <> '' or m.unionid <> '')
# and s.name like '%丁世豪%'
# and m.id not in (select id from place_order where refunds = 1)
group by left(s.name,if(GREATEST(instr(s.name,'('),instr(s.name,'（'),instr(s.name,2),instr(s.name,3))=0,10,GREATEST(instr(s.name,'('),instr(s.name,'（'),instr(s.name,2),instr(s.name,3))-1)),
         sp.goods_name
having count(distinct m.id)>10;

select *
                   from xiaoe_order o
                        join xiaoe_special sp
                        on sp.xe_id = o.resource_id
                   where order_state in (1, 11, 10)
                     and sp.goods_name like '%28天舒气润腑%'
                   and price in (1980,5980)
and user_id in (
    select m.xe_id from place_member m
        join xiaoe_special sp
                 on m.special_id = sp.xe_id
                 where substr(sp.goods_name,2,6) = 240226
                 and sales_id = 526
                       );

select * from place_sales where name = '娄慧丽';



