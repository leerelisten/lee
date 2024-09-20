with tab_1 as (
select
id
,collect_sex
,collect_age_level
,collect_address
,get_json_object(extra_2, '$.history') history
,get_json_object(extra_2, '$.basis') basis
,get_json_object(extra_2, '$.pain') pain
,get_json_object(extra_2, '$.reason') reason
,get_json_object(extra_2, '$.work') work
from (
select id
,collect_sex
,collect_age_level
,collect_address
,replace(
    replace(
      replace(
         replace(
            replace(extra,'您之前有学过太极课程吗？', 'history')
                   ,'您之前的太极基础怎么样呢？', 'basis')
                 ,'您最希望解决的问题是【单选】','pain')
               ,'您来小糖课堂学习太极的核心原因是什么呢？','reason')
             ,'您的work','work')extra_2
from da.da_course_crm_userinfo
where ifcollect=1
--and goods_name ='【20240418期】知否知否·舞蹈训练营'
--and collect_form_name='古典舞训练营入学档案'
and dt=date_sub(current_date, 1)
) t1
group by id
,collect_sex
,collect_age_level
,collect_address
,get_json_object(extra_2, '$.history')
,get_json_object(extra_2, '$.basis')
,get_json_object(extra_2, '$.pain')
,get_json_object(extra_2, '$.reason')
,get_json_object(extra_2, '$.work')
)

, tab_2 as (select b.id,sum(xe_id_1) xe_id_1, sum(a.yuan) yuan
                                from (select user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
                                           , COUNT(DISTINCT IF(price>0,xe_id,NULL)) xe_id_1
                                           , sum(price - refund_money / 100) yuan
                                      from dw.tdlive_xiaoe_order --小鹅通订单表
                                      where to_date(pay_time) <= date_sub(current_date, 1)
                                        and resource_type IN (6, 8,100008) --正价课
                                        and order_state IN (1, 11)  --支付成功和部分退款
                                      and xiaoe_order_type != '开放API导入订单'
                                      group by user_id) a
                                         join
                                     (select xe_id, id
                                      from dw.tdlive_xiaoe_member
                                      group by xe_id, id) b
                                     on a.user_id = b.xe_id
                                     where yuan=1980
                                group by b.id)



select
t2.collect_sex
,t2.collect_age_level
,t2.collect_address
,t2.history
,t2.basis
,t2.pain
,t2.reason
,t2.work
,t1.id
,t1.daili
,count(distinct t1.id) cnt_1
,count(distinct t3.id) cnt_2
,sum(t3.yuan) yuan
from (
select
       id
       ,case when h5_id IN(348,349,350,351) then '商通'
                 when h5_id IN(308,309,328,329,330,331) then '耀晨'
                 when h5_id IN(323,332) then '乐瑜'
                 else '其他' end  daili
from dw.tdlive_place_member_parse
where dt=date_sub(current_date, 1)
and d_cat='太极'
and d_platform_big='非标'
and h5_id IN (348,349,350,351,308,309,328,329,330,331,323,332)
and d_if1yuan=1
and (d_ifwx_alldays=1 or length(trim(mobile)) = 11)
group by id,case when h5_id IN(348,349,350,351) then '商通'
                 when h5_id IN(308,309,328,329,330,331) then '耀晨'
                 when h5_id IN(323,332) then '乐瑜'
                 else '其他' end


union all

select  id,
case when h5_id IN(348,349,350,351) then '商通'
                 when h5_id IN(308,309,328,329,330,331) then '耀晨'
                 when h5_id IN(323,332) then '乐瑜'
                 else '其他' end daili
from dw.tdlive_place_member_history_parse
--left  join dw.tdlive_place_sales t2
--on t1.sales_id =t2.id
where dt=date_sub(current_date, 1)
and d_cat='太极'
and d_platform_big='非标'
and h5_id IN (348,349,350,351,308,309,328,329,330,331,323,332)
group by id,case when h5_id IN (348,349,350,351) then '商通'
                 when h5_id IN (308,309,328,329,330,331) then '耀晨'
                 when h5_id IN (323,332) then '乐瑜'
                 else '其他' end
) t1
left join tab_1 t2 on t1.id =t2.id
left join tab_2 t3 on t1.id =t3.id
group by
t2.collect_sex
,t2.collect_age_level
,t2.collect_address
,t2.history
,t2.basis
,t2.pain
,t2.reason
,t2.work
,t1.id
,t1.daili