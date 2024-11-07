--期数
with t1 as(
select c.title, s.goods_name as phase_name, ss.goods_name, l.alive_start_at ,c.resource_id,c.id,c.type
from dw.tdlive_xiaoe_class as c 
left join dw.tdlive_xiaoe_relation as r 
on r.goods_id = c.resource_id 
left join dw.tdlive_xiaoe_relation as rr 
on rr.goods_id = r.resource_id 
left join dw.tdlive_xiaoe_special as s 
on s.xe_id = rr.goods_id 
left join dw.tdlive_xiaoe_special as ss 
on ss.xe_id = rr.resource_id 
left join dw.tdlive_xiaoe_live as l 
on l.xe_id = ss.xe_id 
where c.type in ('12', '18', '13','15','16') 
and case when c.type='12' then s.goods_name like '%第三周%' and ss.goods_name like '%第7节%'
		 when c.type='18' then s.goods_name like '%第三周%' and ss.goods_name like '%第6节%'
		 when c.type='13' then s.goods_name like '%阶段四%' and ss.goods_name like '%第7节%'
         when c.type in ('15','16') then s.goods_name like '%阶段四%' and ss.goods_name like '%结营典礼%'  end
)
-- 12 28天筑基 18 21天筑基 13 42天炼气
-- 13          13          15 16 17
-- 续费订单数据
,t2 as(
select a.pay_time, a.user_id, a.resource_id,a.owner_class
from dw.tdlive_xiaoe_order a
left join dw.tdlive_xiaoe_class b
on a.owner_class=b.resource_id
left join dw.tdlive_xiaoe_class c
on a.resource_id=c.resource_id 
where a.order_state = '1' 
and a.xiaoe_order_type <> '开放API导入订单' 
and a.price > '0' 
and  ((b.type = 12 AND c.type IN ('13')) OR
        (b.type = 18 AND c.type IN ('13')) OR
        (b.type = 13 AND c.type IN ('15', '16', '17'))
)
)

,t21 as (
select t1.title,t1.type
	  ,count(t2.user_id) pay_num
	  ,case when t1.type in ('12','18') then sum(if(t2.pay_time<to_date(t1.alive_start_at)+INTERVAL 12 DAYS,1,0))
			when t1.type in ('13') then sum(if(t2.pay_time<to_date(t1.alive_start_at)+INTERVAL 15 DAYS,1,0))
		    else 0 end 	  pay_num_pro
	  ,case when t1.type in ('12','18') then sum(if(t2.pay_time<to_date(t1.alive_start_at)+INTERVAL 22 DAYS,1,0))
			when t1.type in ('13') then sum(if(t2.pay_time<to_date(t1.alive_start_at)+INTERVAL 25 DAYS,1,0))
		    else 0 end 	  pay_num_10
	  ,case when t1.type in ('12','18') then sum(if(t2.pay_time<to_date(t1.alive_start_at)+INTERVAL 27 DAYS,1,0))
			when t1.type in ('13') then sum(if(t2.pay_time<to_date(t1.alive_start_at)+INTERVAL 30 DAYS,1,0))
		    else 0 end 	  pay_num_15
from t2
left join t1
on t1.resource_id=t2.owner_class
group by t1.title,t1.type
)
-- 有效学员数
,t3 as(
select class_id,count(xiaoe_member_id) user_num
from dw.tdlive_xiaoe_vip_member 
where order_state=1 and delay_status=0
group by class_id
)

-- 会员订单数据
,t4 as(
select pay_time, user_id, resource_id,owner_class
from dw.tdlive_xiaoe_order 
where order_state = '1' 
--and owner_class = 'p_66ebe4bee4b023c07625e39a' 
and xiaoe_order_type <> '开放API导入订单' 
and price > '0' 
and exists (select * from dw.tdlive_xiaoe_class where tdlive_xiaoe_class.resource_id = tdlive_xiaoe_order.resource_id and type in ('42') and resource_id != '')
)
,t41 as(
select t1.title,t1.type
	  ,count(t4.user_id) pay_vip_num
	  ,case when t1.type in ('12','18') then sum(if(t4.pay_time<to_date(t1.alive_start_at)+INTERVAL 12 DAYS,1,0))
			when t1.type in ('13','15','16') then sum(if(t4.pay_time<to_date(t1.alive_start_at)+INTERVAL 15 DAYS,1,0))
		    else 0 end 	  pay_vip_num_pro
	  ,case when t1.type in ('12','18') then sum(if(t4.pay_time<to_date(t1.alive_start_at)+INTERVAL 27 DAYS,1,0))
			when t1.type in ('13','15','16') then sum(if(t4.pay_time<to_date(t1.alive_start_at)+INTERVAL 30 DAYS,1,0))
		    else 0 end 	  pay_vip_num_15
	  ,case when t1.type in ('12','18') then sum(if(t4.pay_time<to_date(t1.alive_start_at)+INTERVAL 42 DAYS,1,0))
			when t1.type in ('13','15','16') then sum(if(t4.pay_time<to_date(t1.alive_start_at)+INTERVAL 45 DAYS,1,0))
		    else 0 end 	  pay_vip_num_30
from t4
left join t1
on t1.resource_id=t4.owner_class
group by t1.title,t1.type
)

select t1.title -- 期次
,t3.user_num -- 有效用户数
,t21.pay_num -- 总续费数
,t21.pay_num_pro -- 续费完成数（结课前）
,t21.pay_num_10 -- 续费完成数（结课10天内）
,t21.pay_num_15 -- 续费完成率（结课15天内）
,t41.pay_vip_num -- 会员总转化数
,t41.pay_vip_num_pro -- 会员转化数（结课前）
,t41.pay_vip_num_15 -- 会员转化数（结课15天内）
,t41.pay_vip_num_30 -- 会员转化数（结课30天内）
from t1
left join t21
on t1.title=t21.title
left join t3
on t1.id=t3.class_id
left join t41
on t1.title=t41.title


