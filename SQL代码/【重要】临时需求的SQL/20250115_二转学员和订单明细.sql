set hive.execution.engine=tez;
drop table if exists member_info;
create temporary table member_info as
select b.xe_id
     , a.xiaoe_member_id
     , a.class_wx_created_at
     , a.order_state
     , d.goods_name as order_goods_name
     , c.price
     , c.refund_created_at
     , c.refund_money
     , e.name
from dw.tdlive_xiaoe_vip_member a
     left join dw.tdlive_xiaoe_member b
     on a.xiaoe_member_id = b.id
     left join dw.tdlive_xiaoe_order c
     on a.xiaoe_order_id = c.xe_id
     left join dw.tdlive_xiaoe_special d
     on c.resource_id = d.xe_id
     left join dw.tdlive_place_sales e
     on a.class_sales_id = e.id
-- where d.goods_name rlike '28天舒气润腑|21天精选'
-- and d.goods_name not rlike '测试|海内外'
where d.goods_name = '【241218期】【武当秘传】28天舒气润腑・养生太极筑基营'
;

select * from member_info;


select *
from da.da_course_daily_cost_by_adid
where cost_id = '55751201'
and dt = '2025-01-15'
;