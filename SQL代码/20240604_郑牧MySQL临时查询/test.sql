select goods_name,count(distinct xsmr.member_id)
from tdlive.xiaoe_special_member_relation xsmr
     left join tdlive.xiaoe_special xs
     on xsmr.special_xe_id = xs.xe_id
left join tdlive.xiaoe_member xm
on xm.id = xsmr.member_id
where xs.goods_name like '%训练营%'
#   and xsmr.member_id in (
#                             select m.member_id
#                             from tdlive.xiaoe_special_member_relation m
#                                  left join tdlive.xiaoe_special xs
#                                  on m.special_xe_id = xs.xe_id
#                             where xs.goods_name like '%训练营%'
#                               and xs.goods_name not like '%老学员%'
#                               and xs.goods_name not like '%钢琴%'
#                               and xs.goods_name not like '%键盘%'
#                               and m.member_sales_id not in (0, 303)
#                             group by m.member_id
#                             HAVING COUNT(m.member_id) > 1
#                             )
  and xs.goods_name like '%训练营%'
  and xs.goods_name not like '%老学员%'
  and xs.goods_name not like '%钢琴%'
  and xs.goods_name not like '%键盘%'
group by goods_name;