select t2.id
       , t2.xe_id
       , t2.platform
       , case t2.gender when 1 then '男性' when 2 then '女性' end as gender
       , t3.goods_name
       , t2.created_at as buytime
       , t2.updated_at
       , t1.created_at as wxtime
       , t4.collect_time as wenjuantime
from tdlive.xiaoe_member t2
     left join (select ex_unionid,max(created_at) as created_at from tdlive.place_contact group by ex_unionid) t1
     on t1.ex_unionid = t2.unionid
     left join tdlive.xiaoe_special t3
     on t2.special_id = t3.xe_id
     left join (
                   select *
                   from tdlive.xiaoe_info_collect
                   where form_name = '【武当秘传】养生太极入学登记'
                   ) t4
     on t4.user_id = t2.xe_id
where t3.goods_name in (
'【240220期】•武当秘传太极养生功训练营'
,'【240222期】•武当秘传太极养生功训练营'
,'【240224期】•武当秘传太极养生功训练营'
,'【240226期】•武当秘传太极养生功训练营'
,'【240228期】•武当秘传太极养生功训练营'
,'【240301期】•武当秘传太极养生功训练营'
,'【240303期】•武当秘传太极养生功训练营'
,'【240305期】•武当秘传太极养生功训练营'
,'【240307期】•武当秘传太极养生功训练营'
                       )
and t2.sales_id > 0
and t2.id = '612913'
;
