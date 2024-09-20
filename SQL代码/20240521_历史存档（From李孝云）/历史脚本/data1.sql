
set hive.execution.engine=tez;
 
with wx as (
	select t1.dt,t1.platform,t1.h5_id,t1.id,t1.openid,t1.unionid,t2.ex_unionid
		,t3.member_id,t1.p_source
	from
	(
		select platform,h5_id,id,openid,unionid
			,to_date(created_at) dt,p_source
		from dw.tdlive_place_member
		where to_date(created_at)=date_sub(current_date,1)-->='2023-07-28'
			and sales_id>0
	) t1
	left join 
	(
		select to_date(created_at) dt,ex_unionid
		from dw.tdlive_place_contact --加v表
		where to_date(created_at)=date_sub(current_date,1)-->='2023-07-28'
			and ex_unionid is not null
			and trim(ex_unionid)<>''
		group by to_date(created_at),ex_unionid
	) t2
	on t1.unionid=t2.ex_unionid and t1.dt=t2.dt
	left join 
	(
		select member_id,to_date(updated_at) dt
		from dw.tdlive_place_order
		where to_date(updated_at)=date_sub(current_date,1)-->='2023-07-28'
			and refunds=1
			and member_id>0
		group by member_id,to_date(updated_at)
	) t3
	on t1.id=t3.member_id and t1.dt=t3.dt
	group by t1.dt,t1.platform,t1.h5_id,t1.id,t1.openid,t1.unionid,t2.ex_unionid
	,t3.member_id,t1.p_source
)

select t1.dt,t1.platform,t2.cat,t2.price,t1.p_source,t1.h5_id
	,payuv,wxuv,refundsuv
from
(
	select dt,platform,p_source,h5_id
		,count(distinct id) payuv
		,count(distinct ex_unionid) wxuv
		,count(distinct member_id) refundsuv
	from wx
	group by dt,platform,p_source,h5_id
) t1
left join
(
	-- 品类、价格
	select id,case when bussiness_line='appkphtrc9e6132' then '舞蹈'
		when bussiness_line='appgxppmvex5184' then '钢琴'
		else bussiness_line
		end cat
		,if(price=0,0,1) price -- =0为0元链接，<>0为1元链接
	from dw.tdlive_place_h5 --落地页表
	group by id,case when bussiness_line='appkphtrc9e6132' then '舞蹈'
		when bussiness_line='appgxppmvex5184' then '钢琴'
		else bussiness_line
		end,if(price=0,0,1)
) t2
on t1.h5_id=t2.id
group by t1.dt,t1.platform,t2.cat,t2.price,t1.p_source,t1.h5_id
	,payuv,wxuv,refundsuv

