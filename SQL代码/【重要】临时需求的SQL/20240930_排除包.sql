select md5(mobile)
from dw.tdlive_xiaoe_member
where id in (
    select a.member_id
    from dw.tdlive_xiaoe_special_member_relation a
    left join dw.tdlive_xiaoe_special b
    on a.special_xe_id = b.xe_id
    where b.goods_name rlike '瑜伽'
)
;