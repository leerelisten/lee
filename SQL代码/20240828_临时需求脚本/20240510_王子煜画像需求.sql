with tab_1 as (
select
id
--,collect_city_level
,nvl(get_json_object(extra_2, '$.address'),'未填写') address
,nvl(get_json_object(extra_2, '$.age_1'),'未填写') age_1
,nvl(get_json_object(extra_2, '$.original'),'未填写') original
from (select id,collect_city_level,
replace(
   (replace(
             extra
               , '1、您来小糖课堂学习古典舞的初衷是什么呢？', 'original'))
                   , '9、您的age区间', 'age_1')    extra_2
from da.da_course_crm_userinfo
where ifcollect=1
--and goods_name ='【20240418期】知否知否·舞蹈训练营'
and collect_form_name='古典舞训练营入学档案'
and dt=date_sub(current_date, 1)
) t1
group by id
,get_json_object(extra_2, '$.address')
--,collect_city_level
,get_json_object(extra_2, '$.age_1')
,get_json_object(extra_2, '$.original')
)

, tab_2 as (
select id,col3
,max(ifcome0) ifcome0
,max(ifok0) ifok0
from da.da_course_user_behavior
where dt=date_sub(current_date, 1)
group by id,col3
)



select
t1.d_cat,t1.d_pos
,nvl(t2.address,'未填写')
----,t2.collect_city_level
,nvl(t2.age_1,'未填写')
,nvl(t2.original,'未填写')
,t3.col3
,t3.ifcome0
,t3.ifok0
,t1.id
,t1.xe_id
--,count(distinct t1.id) cnt_1
--,count(distinct if(t3.col3=2,t1.id,null)) cnt_2
--,count(distinct if(t3.ifcome0=1,t1.id,null)) cnt_3
--,count(distinct if(t3.ifok0=1,t1.id,null)) cnt_4
from (
select d_cat,d_pos,id
from dw.tdlive_place_member_parse
where d_cat='古典舞'
and dt=date_sub(current_date, 1)
and d_goods_name IN(
'【240301期】知否知否·舞蹈训练营'
,'【240303期】知否知否·舞蹈训练营'
,'【240305期】知否知否·舞蹈训练营'
,'【240307期】知否知否·舞蹈训练营'
,'【240309期】知否知否·舞蹈训练营'
,'【240311期】知否知否·舞蹈训练营'
,'【240313期】知否知否·舞蹈训练营'
,'【240315期】知否知否·舞蹈训练营'
,'【240317期】知否知否·舞蹈训练营'
,'【240319期】知否知否·舞蹈训练营'
,'【240321期】知否知否·舞蹈训练营'
,'【240323期】知否知否·舞蹈训练营'
,'【240325期】知否知否·舞蹈训练营'
,'【240327期】知否知否·舞蹈训练营'
,'【240329期】知否知否·舞蹈训练营'
,'【240331期】知否知否·舞蹈训练营'
)
and d_pricetype NOT IN (0,6,9.9)
--and
--and d_pos='头条直播'
and d_if1yuan = 1
and (d_ifwx_alldays=1 or length(trim(mobile)) = 11)
group by d_cat,d_pos,id,xe_id

union all

select d_cat,d_pos,id
from dw.tdlive_place_member_history_parse
where d_cat='古典舞'
and dt=date_sub(current_date, 1)
and d_goods_name IN(
'【240301期】知否知否·舞蹈训练营'
,'【240303期】知否知否·舞蹈训练营'
,'【240305期】知否知否·舞蹈训练营'
,'【240307期】知否知否·舞蹈训练营'
,'【240309期】知否知否·舞蹈训练营'
,'【240311期】知否知否·舞蹈训练营'
,'【240313期】知否知否·舞蹈训练营'
,'【240315期】知否知否·舞蹈训练营'
,'【240317期】知否知否·舞蹈训练营'
,'【240319期】知否知否·舞蹈训练营'
,'【240321期】知否知否·舞蹈训练营'
,'【240323期】知否知否·舞蹈训练营'
,'【240325期】知否知否·舞蹈训练营'
,'【240327期】知否知否·舞蹈训练营'
,'【240329期】知否知否·舞蹈训练营'
,'【240331期】知否知否·舞蹈训练营'
)
and d_pricetype NOT IN (0,6,9.9)
--and d_pos='头条直播'
--and d_if1yuan = 1
--and (d_ifwx_alldays=1 or length(trim(mobile)) = 11)
group by d_cat,d_pos,id
) t1
left join tab_1 t2
on t1.id =t2.id
left join tab_2 t3
on t1.id =t3.id
group by t1.d_cat,t1.d_pos
--,t2.collect_city_level
,nvl(t2.address,'未填写')
,nvl(t2.age_1,'未填写')
,nvl(t2.original,'未填写')
,t3.col3
,t3.ifcome0
,t3.ifok0
,t1.id



