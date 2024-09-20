select
"日期"
,"h5_id"
,"p_source"
,"支付1元例子"
,"加微例子"
,"退款例子";
set hive.execution.engine=tez;
select
d_created_dt
,h5_id 
,p_source 
,count(distinct if(d_if1yuan_order=1,id,null)) cnt_1
,count(distinct if(d_ifwx=1,id,null)) cnt_2
,count(distinct if(d_if1yuan_order=1 and d_ifrefunds_order=1,id,null)) cnt_3
from dw.tdlive_place_member_parse
where dt=date_sub(current_date, 1)
and d_created_dt =date_sub(current_date, 1)
and platform ='douyin'
and report_link  like '%halfpage=1%'
group by d_created_dt,h5_id ,p_source 