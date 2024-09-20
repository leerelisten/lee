select
"日期"
,"h5_id"
,"p_source"
,'渠道'
,"训练营期次"
,"购买正价课期次"
,"购买正价课金额"
,"例子数"
,"加微人数"
;
set hive.execution.engine = tez;

select t1.dt, t1.h5_id, t1.p_source, t1.platform, t1.d_goods_name, t2.goods_name
		,sum(t2.yuan) yuan 
		-- 限制 例子在期次前3天开始产生，正价课金额按照业务逻辑一定在期次当天后产生。eg：240510期 例子从240507开始，正价课从240510开始
		,count(distinct if((length(trim(t1.mobile)) = 11 OR t1.d_ifwx_12days=1) and 
							to_date(t1.dt)>=date_sub(to_date(concat('20', substring(regexp_replace(d_goods_name,'【', ''),1,2), '-', substring(regexp_replace(d_goods_name,'【', ''),3,2), '-', substring(regexp_replace(d_goods_name,'【', ''),5,2))),3)
							,t1.id ,null)) cnt_1
		,count(distinct if(t1.d_ifwx_12days=1 and 
							to_date(t1.dt)>=date_sub(to_date(concat('20', substring(regexp_replace(d_goods_name,'【', ''),1,2), '-', substring(regexp_replace(d_goods_name,'【', ''),3,2), '-', substring(regexp_replace(d_goods_name,'【', ''),5,2))),3)
							,t1.id ,null)) cnt_2
from 
	(-- h5_id 
	select d_created_dt dt, h5_id, p_source, mobile, d_ifwx_12days, id, regexp_replace(trim(d_goods_name),'【2024','【24') as d_goods_name
			, platform
	from dw.tdlive_place_member_parse  -- 用户全量表
	where dt=date_sub(current_date, 1)
	and d_created_dt>= '2024-01-01'
	and d_cat='古典舞'
	and d_if1yuan_order=1  -- 20240513跟惠晶确认：都是有付费的，0514期开始全部打6元例子
	--and (length(trim(mobile)) = 11
	--OR d_ifwx_12days=1)
	group by d_created_dt, h5_id, p_source, mobile, d_ifwx_12days, id, regexp_replace(trim(d_goods_name),'【2024','【24'), platform

	union all

	select d_created_dt dt, h5_id, p_source, mobile, 1 d_ifwx_12days, id, regexp_replace(trim(d_goods_name),'【2024','【24') as d_goods_name, platform 
	from dw.tdlive_place_member_history_parse -- 老用户表
	where dt=date_sub(current_date, 1)
	and d_created_dt>= '2024-01-01'
	and d_cat='古典舞'
	group by d_created_dt, h5_id, p_source, mobile, id, regexp_replace(trim(d_goods_name),'【2024','【24'), platform
	) t1
left join  
	(
	select c.id, tab.goods_name, sum(yuan) yuan 
	from 
		(select a.user_id, b.goods_name, sum(a.yuan) yuan
		from 
			(select user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
					,resource_id
					,sum(price - refund_money / 100) yuan
			from dw.tdlive_xiaoe_order --小鹅通订单表
			where to_date(pay_time) <= date_sub(current_date, 1)
			and to_date(pay_time) >= '2024-01-01'
			and resource_type IN (6, 8,100008) --正价课
			and order_state IN (1, 11)  --支付成功和部分退款
			and xiaoe_order_type != '开放API导入订单'
			and price>0
			group by user_id, resource_id
			) a
		left join dw.tdlive_xiaoe_special b on a.resource_id=b.xe_id
		where yuan>=99
		group by a.user_id,b.goods_name
		) tab
		join
		(select xe_id, id
		from dw.tdlive_xiaoe_member --小鹅通用户表（全量用户表的子集）
		group by xe_id, id
		) c on tab.user_id = c.xe_id
	group by c.id,tab.goods_name
	) t2 on t1.id =t2.id 
where t1.d_goods_name is not null 
group by t1.dt, t1.h5_id, t1.p_source, t1.platform, t1.d_goods_name, t2.goods_name
having cnt_1>0
;




