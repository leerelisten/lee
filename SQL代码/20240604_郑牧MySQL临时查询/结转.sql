
select goods_name, xr.resource_id
         from xiaoe_relation xr
              left join xiaoe_special xs
              on xr.goods_id = xs.xe_id
         where xs.resource_type = 6
           and xs.goods_name like '%系统课%'
           and xs.goods_name like '%期%'
;


SELECT resource_id, user_id, max_learn_progress
                   FROM xiaoe_leaning_record
                   where resource_id in (
                                            select xr.resource_id
                                            from xiaoe_relation xr
                                                 left join xiaoe_special xs
                                                 on xr.goods_id = xs.xe_id
                                            where xs.resource_type = 6
                                              and xs.goods_name like '%系统课%'
                                              and xs.goods_name like '%期%'
                                            )
;

