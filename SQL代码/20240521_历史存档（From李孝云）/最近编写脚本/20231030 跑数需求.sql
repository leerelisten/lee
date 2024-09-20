set hive.execution.engine=tez;
select
t1.dt
,count(distinct if(u_event_id='e_dadan_course_sw' and p_name='1',t2.platform_id,null)) user_1
,count(distinct if(u_event_id='e_dadan_course_ck' and p_name='1',t2.platform_id,null)) user_2
,count(distinct if(u_event_id='e_dadan_course_ck' and p_name='2',t2.platform_id,null)) user_3
,count(distinct if(d_if1yuan_order=1 ,id,null)) user_4
,count(distinct if(u_event_id='e_dadan_course_sw'and p_name='12',t2.platform_id,null)) user_5
,count(distinct t3.platform_id) user_6
,count(distinct if(u_event_id='e_dadan_course_ck' and p_name='19',t2.platform_id,null)) user_7
,count(distinct if(u_event_id='e_dadan_course_ck'and p_name='9',t2.platform_id,null)) user_8
,count(distinct if(d_ifwx_12days =1 ,id,null)) user_9
from (
select
d_created_dt   dt
,h5_id
,id
,d_if1yuan_order 
,d_ifwx_12days
from dw.tdlive_place_member_parse t1
where dt = date_sub(current_date,1)
and d_created_dt between '2023-10-01' and '2023-10-26'
and d_pos ='头条直播'
) t1
left join 
(
select 
dt
,h5_id
,u_event_id
,p_name
,platform_id
from edw.app_event_log_course
where dt between '2023-10-01' and '2023-10-26'
and u_event_id IN('e_dadan_course_sw','e_dadan_course_ck')
) t2
on t1.dt=t2.dt and t1.h5_id=t2.h5_id
left join
 (
 select
dt
,get_json_object(u_bigger_json,'$.u_h5_id') h5_id
,get_json_object(u_bigger_json,'$.u_platform_id') platform_id
from edw.app_event_log
where dt between '2023-10-01' and '2023-10-26'
and u_event_id ='e_dadan_paysuccesspage_sw'
) t3
on t1.dt=t3.dt and t1.h5_id=t3.h5_id
group by t1.dt