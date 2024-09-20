select xo.user_id,
       xs.goods_name,
       case xo.order_state
           when 1 then '成功'
           when 11 then '部分退款'
           when 10 then '退款成功'
           end               as oder_status,
       xo.price              as effect,
       xo.refund_money / 100 as refund,
       xo.refund_created_at  as refund_time,
       order_type,
       parent_orderno,
       case
           when goods_name like '%迪迪老师%' then '系统课'
           when goods_name like '%试学课%' then '试学课'
           when goods_name like '%第3阶段～第7阶段%' then '试学课续系统课'
           when goods_name like '%高徒班%' then '高徒班'
           when goods_name like '%形韵课%' then '形韵课'
           when goods_name like '%气韵课%' then '气韵课'
           when goods_name like '%28天%' then '28天'
           when goods_name like '%42天%' then '42天'
           when goods_name like '%守一%' then '56天'
           end               as goods_type
from xiaoe_order xo
     left join xiaoe_special xs
     on xo.resource_id = xs.xe_id
where xo.order_state in (1, 11, 10)
  and (goods_name like '%武当秘传%' or goods_name like '%迪迪老师%' or goods_name like '%第3阶段～第7阶段%' or
       goods_name like '%试学课%' or goods_name like '%高徒班%' or goods_name like '%形韵课%' or
       goods_name like '%气韵课%')
  and xo.pay_time < '2024-04-01 00:00:00'
  and price > 199
  and goods_name not like '%测试%'
  and goods_name not like '%定金%'
  and goods_name not like '%正式课回放%';

select * from xiaoe_order
where user_id = 'u_6534af8d7bd09_gzifCsmCme'