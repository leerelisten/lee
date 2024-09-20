SELECT a.xe_id                                                                         #课程id
        , a.title                                                                      #标题
        , unix_timestamp(alive_stop_at) - unix_timestamp(alive_start_at) as coursetime #课程时长
        , a.alive_start_at                                                             #课程开播日期
FROM tdlive.xiaoe_live a
     LEFT JOIN tdlive.xiaoe_special b
     ON a.xe_id = b.xe_id
where a.is_deleted = 0
GROUP BY a.xe_id                                                         #课程id
        , a.title                                                        #标题        , b.goods_name                                                   #课程所属DayX
        , unix_timestamp(alive_stop_at) - unix_timestamp(alive_start_at) #课程时长
        , a.alive_start_at #课程开播日期
;

select t1.goods_id, t2.goods_name, t1.resource_id, t3.goods_name, t3.label_name
from tdlive.xiaoe_relation t1
     left join tdlive.xiaoe_special t2
     on t1.goods_id = t2.xe_id
     left join tdlive.xiaoe_special t3
     on t1.resource_id = t3.xe_id
where t2.goods_name in ('【240526期】•武当秘传太极养生功训练营','【240506期】居家养生益寿训练营','【240422期】居家养生益寿训练营','【240412期】居家养生益寿训练营','【240328期】居家养生益寿训练营','【240528期】•武当秘传太极养生功训练营','【240526期】•武当秘传太极养生功训练营')
group by t1.goods_id, t2.goods_name, t1.resource_id, t3.goods_name, t3.label_name
;

