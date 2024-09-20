
set hive.execution.engine=tez;
with log as (
select dt
	,get_json_object(u_bigger_json,'$.u_platform') u_platform
	,count(distinct if(u_event_id='e_dadan_course_sw' 
	and get_json_object(u_bigger_json,'$.u_p_name')=1,get_json_object(u_bigger_json,'$.u_platform_id'),null)) pageuv
	,sum(if(u_event_id='e_dadan_course_sw' 
	and get_json_object(u_bigger_json,'$.u_p_name')=1,1,0)) pagepv

	,count(distinct if(u_event_id='e_dadan_course_ck' 
	and get_json_object(u_bigger_json,'$.u_p_name')=1,get_json_object(u_bigger_json,'$.u_platform_id'),null)) pageckuv
	,sum(if(u_event_id='e_dadan_course_ck' 
	and get_json_object(u_bigger_json,'$.u_p_name')=1,1,0)) pageckpv

	,count(distinct if(u_event_id='e_dadan_course_ck' 
	and get_json_object(u_bigger_json,'$.u_p_name')=2,get_json_object(u_bigger_json,'$.u_platform_id'),null)) pushuv
	,sum(if(u_event_id='e_dadan_course_ck' 
	and get_json_object(u_bigger_json,'$.u_p_name')=2,1,0)) pushpv

	,count(distinct if(u_event_id='e_dadan_course_sw' 
	and get_json_object(u_bigger_json,'$.u_p_name')=3,get_json_object(u_bigger_json,'$.u_platform_id'),null)) popuv
	,sum(if(u_event_id='e_dadan_course_sw' 
	and get_json_object(u_bigger_json,'$.u_p_name')=3,1,0)) poppv

	,count(distinct if(u_event_id='e_dadan_course_ck' 
	and get_json_object(u_bigger_json,'$.u_p_name')=3,get_json_object(u_bigger_json,'$.u_platform_id'),null)) popckuv
	,sum(if(u_event_id='e_dadan_course_ck' 
	and get_json_object(u_bigger_json,'$.u_p_name')=3,1,0)) popckpv 

	,count(distinct if(u_event_id='e_dadan_course_sw' 
	and get_json_object(u_bigger_json,'$.u_p_name')=4,get_json_object(u_bigger_json,'$.u_platform_id'),null)) pagepayuv
	,sum(if(u_event_id='e_dadan_course_sw' 
	and get_json_object(u_bigger_json,'$.u_p_name')=4,1,0)) pagepaypv

	-- ,count(distinct if(u_event_id='e_dadan_course_sw' 
	-- and get_json_object(u_bigger_json,'$.u_p_name')=5,get_json_object(u_bigger_json,'$.u_platform_id'),null)) pagepayokuv
	-- ,sum(if(u_event_id='e_dadan_course_sw' 
	-- and get_json_object(u_bigger_json,'$.u_p_name')=5,1,0)) pagepayokpv  --
from edw.app_event_log
-- where dt>=date_sub(current_date,30)
where dt='${datebuf}'
	and u_event_id in ('e_dadan_course_sw','e_dadan_course_ck')
group by dt
	,get_json_object(u_bigger_json,'$.u_platform')
)

, server as (
	select t1.dt,
		-- count(distinct t1.platform_id) zf1,--
		t1.platform,
		count(distinct t1.id) zf2,
		count(distinct if(t3.ex_unionid is not null,t1.id,null)) addwx
	from
	(
		select to_date(created_at) dt,platform_id,id,unionid,platform
		from dw.tdlive_place_member --课程用户表
		where to_date(created_at)='${datebuf}'-- >=date_sub(current_date,30)
			and sales_id>0
	) t1
	join 
	(
		select dt,get_json_object(u_bigger_json,'$.u_platform_id') platform_id
		from edw.app_event_log 
		where dt='${datebuf}'-->=date_sub(current_date,30)
			and u_event_id='e_dadan_course_sw'
			and get_json_object(u_bigger_json,'$.u_p_name')=4
		group by dt,get_json_object(u_bigger_json,'$.u_platform_id')
	) t2
	on t1.platform_id=t2.platform_id and t1.dt=t2.dt
	left join 
	(
		select to_date(created_at) dt,ex_unionid
		from dw.tdlive_place_contact --加v表
		where to_date(created_at)='${datebuf}'-->=date_sub(current_date,30)
		group by to_date(created_at),ex_unionid
	) t3
	on t1.unionid=t3.ex_unionid and t1.dt=t3.dt
	group by t1.dt,t1.platform
)

select t1.dt,t1.u_platform,t1.pageuv,t1.pagepv,t1.pageckuv,t1.pageckpv,
	pushuv,pushpv,popuv,poppv,
	popckuv,popckpv,pagepayuv,pagepaypv,
	-- pagepayokuv,pagepayokpv,
	-- t2.zf1,
	t2.zf2,t2.addwx
from log t1
left join server t2
on t1.dt=t2.dt and t1.u_platform=t2.platform
group by t1.dt,t1.u_platform,t1.pageuv,t1.pagepv,t1.pageckuv,t1.pageckpv,
	pushuv,pushpv,popuv,poppv,
	popckuv,popckpv,pagepayuv,pagepaypv,
	-- pagepayokuv,pagepayokpv,
	-- t2.zf1,
	t2.zf2,t2.addwx


-- 15 10 * * * cd /data/panmj/work/crontab/course_log && nohup sh run.sh > log 2>&1 &


