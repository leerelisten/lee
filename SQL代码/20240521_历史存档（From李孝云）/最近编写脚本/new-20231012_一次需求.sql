set hive.execution.engine=tez;

with tab as(
         select
		 dt
		 ,get_json_object(u_bigger_json,'$.u_h5_id')  h5_id
		 ,count(distinct if( u_event_id = 'e_dadan_course_sw' and get_json_object(u_bigger_json,'$.u_p_name')=1 
		 ,get_json_object(u_bigger_json,'$.u_platform_id'),null)) sw_v0_user --落地页曝光UV
		 
		 ,sum(if( u_event_id = 'e_dadan_course_sw' and get_json_object(u_bigger_json,'$.u_p_name')=1 
		,1,0)) sw_v0_cnt --落地页曝光PV
		 
		 ,count(distinct if(u_event_id = 'e_dadan_course_ck' and get_json_object(u_bigger_json,'$.u_p_name')=1 
		 ,get_json_object(u_bigger_json,'$.u_platform_id'),null)) ck_v1_user ---落地页点击UV
		 
		 ,sum(if( u_event_id = 'e_dadan_course_ck' and get_json_object(u_bigger_json,'$.u_p_name')=1 
		 ,1,0)) ck_v1_cnt --落地页点击PV
		 
		 ,count(distinct if(u_event_id = 'e_dadan_course_ck' and get_json_object(u_bigger_json,'$.u_p_name')=2 
		  ,get_json_object(u_bigger_json,'$.u_platform_id'),null)) ck_v2_user ---留资提交按钮点击UV
		 
		 ,sum(if( u_event_id = 'e_dadan_course_ck' and get_json_object(u_bigger_json,'$.u_p_name')=2 
		 ,1,0)) ck_v2_cnt --留资提交按钮点击PV
		 
		 ,count(distinct if(u_event_id = 'e_dadan_course_sw' and get_json_object(u_bigger_json,'$.u_p_name')=12
		 ,get_json_object(u_bigger_json,'$.u_platform_id'),null)) sw_v3_user --冷启动吊起小程序曝光UV
		 
		 ,sum(if( u_event_id = 'e_dadan_course_sw' and get_json_object(u_bigger_json,'$.u_p_name')=12 
		,1,0)) sw_v3_cnt --冷启动吊起小程序曝光PV
		 
		 ,count(distinct if(u_event_id = 'e_dadan_course_sw' and get_json_object(u_bigger_json,'$.u_p_name')=13
		  ,get_json_object(u_bigger_json,'$.u_platform_id'),null)) sw_v4_user --热启动吊起小程序曝光UV
		 
		 ,sum(if( u_event_id = 'e_dadan_course_sw' and get_json_object(u_bigger_json,'$.u_p_name')=13
		 ,1,0)) sw_v4_cnt --热启动吊起小程序曝光PV
		 
		 ,count(distinct if(u_event_id = 'e_dadan_paysuccesspage_sw' ,get_json_object(u_bigger_json,'$.u_platform_id'),null)) sw_v5_user --抢课承接页UV
		 
		 ,sum(if( u_event_id = 'e_dadan_paysuccesspage_sw' ,1,0)) sw_v5_cnt --抢课承接页PV
		 
		 ,count(distinct if(u_event_id = 'e_dadan_course_ck' and get_json_object(u_bigger_json,'$.u_p_name')=19 
		 ,get_json_object(u_bigger_json,'$.u_platform_id'),null)) ck_v6_user--抢课承接页报名按钮点击UV
		 
		 ,sum(if( u_event_id = 'e_dadan_course_ck' and get_json_object(u_bigger_json,'$.u_p_name')=19
		 ,1,0)) ck_v6_cnt --抢课承接页报名按钮点击pV
		 
		 
		 ,count(distinct if(u_event_id = 'e_dadan_course_ck' and get_json_object(u_bigger_json,'$.u_p_name')=20 
		,get_json_object(u_bigger_json,'$.u_platform_id'),null)) ck_v7_user--点击验证手机号钮点击UV
		 
		 ,sum(if( u_event_id = 'e_dadan_course_ck' and get_json_object(u_bigger_json,'$.u_p_name')=20
		 ,1,0)) ck_v7_cnt --点击验证手机号点击pV 
		 
		 ,count(distinct if(u_event_id = 'e_dadan_course_ck' and get_json_object(u_bigger_json,'$.u_p_name')=21
		  ,get_json_object(u_bigger_json,'$.u_platform_id'),null)) ck_v8_user--点击验证手机号-不允许点击UV
		 
		 ,sum(if( u_event_id = 'e_dadan_course_ck' and get_json_object(u_bigger_json,'$.u_p_name')=21
		 ,1,0)) ck_v8_cnt --点击验证手机号-不允许点击pV
		 
		 from edw.app_event_log
		 where dt>= date_sub(current_date,14) 
		 and u_event_id IN('e_dadan_paysuccesspage_sw','e_dadan_course_sw','e_dadan_course_ck')
		 and get_json_object(u_bigger_json,'$.u_h5_id') IN ('2','34')
		 group by dt,get_json_object(u_bigger_json,'$.u_h5_id')
		 )
		 
		 
		 select t1.dt
		 ,t1.h5_id
		 ,sw_v0_user
		 ,sw_v0_cnt
		 ,ck_v1_user
		 ,ck_v1_cnt
		 ,ck_v2_user
		 ,ck_v2_cnt
		 ,sw_v3_user
		 ,sw_v3_cnt
		 ,sw_v4_user
		 ,sw_v4_cnt
		 ,sw_v5_user
		 ,sw_v5_cnt
		 ,ck_v6_user
		 ,ck_v6_cnt
		 ,ck_v7_user
		 ,ck_v7_cnt
		 ,ck_v8_user
		 ,ck_v8_cnt
		 ,id_user
		 ,wx12_id_user
		 ,wx_id_user
		 ,wx12_id_cnt
		 ,wx_id_cnt
		 from tab  t1
		 
		 left join 
		 
		 
		 (select 
		  d_created_dt  dt    
		  ,h5_id 
		  ,count(distinct if(d_if1yuan_order  ='1',id,null)) id_user --支付一元用户数
		  ,count(distinct if(d_ifwx_12days  ='1',id,null)) wx12_id_user --12天内加微用户数
		  ,count(distinct if(d_ifwx_alldays ='1',id,null)) wx_id_user --当天内加微用户数
		  ,sum(if(d_ifwx_12days ='1',1,0)) wx12_id_cnt --12天内加微次数
		  ,sum(if(d_ifwx_alldays ='1',1,0)) wx_id_cnt --当天天内加微次数
		  from dw.tdlive_place_member_parse
		 where dt = date_sub(current_date,1) 
		 and d_created_dt >= date_sub(current_date,14) 
		 and h5_id  IN('2','34')
		 group by d_created_dt ,h5_id ) t2
		 
		 on t1.dt= t2.dt  and  t1.h5_id= t2.h5_id
		
		 
		 