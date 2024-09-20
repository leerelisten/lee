select DATE_FORMAT(FROM_UNIXTIME(updatetime/1000), '%Y-%m-%d')
       ,count(1),count(distinct homework_id)
       ,count(distinct seller_id)
from tdlive.homework_comment_standard hc
left join tdlive.place_sales ps
on hc.seller_id = ps.id
group by DATE_FORMAT(FROM_UNIXTIME(updatetime/1000), '%Y-%m-%d')
;

select date_format(comment_at,'%Y-%m-%d'),count(distinct ps.name),count(1)
from tdlive.xiaoe_exercise_answer hc
join (select vm.class_sales_id
       ,vm.xiaoe_member_id
       ,ps.name
from tdlive.xiaoe_vip_member vm
left join tdlive.place_sales ps
on ps.id = vm.class_sales_id) ps
on hc.member_id = ps.xiaoe_member_id
group by date_format(comment_at,'%Y-%m-%d')
# where seller_id = 345;

