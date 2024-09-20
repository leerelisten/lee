with buycourse as (select b.id,sum(xe_id_1) xe_id_1, sum(a.yuan) yuan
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
t1.d_goods_name
,t1.name
,t1.d_link_type_v2
,t1.d_link_type
,count(distinct t1.id) cnt_1
,count(distinct t3.id) cnt_2
,sum(t3.yuan) yuan
from (
select d_goods_name
       ,d_sales_name name
       ,d_link_type_v2
       ,d_link_type
       ,id
from dw.tdlive_place_member_parse
where dt=date_sub(current_date, 1)
and d_created_dt>='2024-03-30'
and d_created_dt<='2024-05-31'
and d_cat='太极'
and d_platform_big='非标'
and d_if1yuan=1
and (d_ifwx_alldays=1 or length(trim(mobile)) = 11)
group by id,d_sales_name,d_goods_name,d_link_type_v2,d_link_type


union all

select  t1.d_goods_name
        ,t2.name
        ,t1.d_link_type_v2
        ,t1.d_link_type
        ,t1.id
from dw.tdlive_place_member_history_parse t1
left  join dw.tdlive_place_sales t2
on t1.sales_id =t2.id
where t1.dt=date_sub(current_date, 1)
and t1.d_created_dt>='2024-03-30'
and t1.d_created_dt<='2024-05-31'
and t1.d_cat='太极'
and t1.d_platform_big='腾讯'
and t1.d_goods_name like '%太极养生功训练营%'
group by t1.d_goods_name,t2.name,t1.id,t1.d_link_type_v2,d_link_type
) t1

left join buycourse t3
on t1.id =t3.id
group by
t1.d_goods_name
,t1.name
,t1.d_link_type_v2
,t1.d_link_type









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
where ifcollect=1--已填写问卷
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
                                
,tab_3 as  (
    SELECT   id
            ,MAX(ifcollect) ifcollect
            ,MAX(ifcome0) ifcome0
            ,MAX(ifok0) ifok0
            ,MAX(ifcome1) ifcome1
            ,MAX(ifok1) ifok1
            ,MAX(ifwork1) ifwork1
            ,MAX(ifcome2) ifcome2
            ,MAX(ifok2) ifok2
            ,MAX(ifwork2) ifwork2
            ,MAX(ifcome3) ifcome3
            ,MAX(ifok3) ifok3
            ,MAX(ifwork3) ifwork3
            ,MAX(ifcome4) ifcome4
            ,MAX(ifok4) ifok4
            ,MAX(ifwork4) ifwork4
            ,MAX(ifcome5) ifcome5
            ,MAX(ifok5) ifok5
            ,MAX(ifwork5) ifwork5
            ,MAX(ifcome6) ifcome6
            ,MAX(ifok6) ifok6
            ,MAX(ifwork6) ifwork6
            ,MAX(ifcome7) ifcome7
            ,MAX(ifok7) ifok7
            ,MAX(ifwork7) ifwork7
            ,MAX(ifbuy) ifbuy
            ,MAX(buy_total_price) buy_total_price
    FROM da.da_course_user_behavior
    WHERE dt = date_sub(current_date, 1)
    GROUP BY  id
)                            



select
,t1.id
,t1.d_goods_name
,t1.d_if1yuan
,t1.d_ifwx_alldays
,t1.d_user_group
,t1.mobile
,t2.collect_sex
,t2.collect_age_level
,t2.collect_address
,t2.history
,t2.basis
,t2.pain
,t2.reason
,t2.work
,t3.yuan
,t4.ifcollect
,t4.ifcome0
,t4.ifok0
,t4.ifcome1
,t4.ifok1
,t4.ifwork1
,t4.ifcome2
,t4.ifok2
,t4.ifwork2
,t4.ifcome3
,t4.ifok3
,t4.ifwork3
,t4.ifcome4
,t4.ifok4
,t4.ifwork4
,t4.ifcome5
,t4.ifok5
,t4.ifwork5
from (
select
       id
      ,d_goods_name
      ,d_if1yuan
,d_ifwx_alldays
,mobile
      ,if(d_user_group='邹娣AA组','邹娣AA组','其他') d_user_group
from dw.tdlive_place_member_parse
where dt=date_sub(current_date, 1)
and d_cat='太极'
and d_platform_big='腾讯'
and d_goods_name IN('【240404期】•武当秘传太极养生功训练营'
,'【240414期】•武当秘传太极养生功训练营'
,'【240424期】•武当秘传太极养生功训练营'
,'【240601期】•武当秘传太极养生功训练营')
--and d_if1yuan=1
--and (d_ifwx_alldays=1 or length(trim(mobile)) = 11)
group by id
,d_goods_name
,d_if1yuan
,d_ifwx_alldays
,mobile



union all

select  id
,d_goods_name
,1 d_if1yuan
,1 d_ifwx_alldays
,mobile
,case when department = 432 then '邹娣AA组' else '其他' end  d_user_group
from dw.tdlive_place_member_history_parse t1
left join  dw.tdlive_place_sales t2 --拿对应的销售名称
on t1.sales_id=t2.id
where t1.dt=date_sub(current_date, 1)
and t1.d_cat='太极'
and t1.d_platform_big='腾讯'
and t1.d_goods_name IN('【240404期】•武当秘传太极养生功训练营'
,'【240414期】•武当秘传太极养生功训练营'
,'【240424期】•武当秘传太极养生功训练营'
,'【240601期】•武当秘传太极养生功训练营')
group by t1.id
,t1.d_goods_name
,mobile
,case when department = 432 then '邹娣AA组' else '其他' end
) t1
left join tab_1 t2 on t1.id =t2.id
left join tab_2 t3 on t1.id =t3.id
left join tab_3 t4 on t1.id =t4.id
group by
t1.id
,t1.d_goods_name
,t1.d_if1yuan
,t1.d_ifwx_alldays
,t1.d_user_group
,t1.mobile
,t2.collect_sex
,t2.collect_age_level
,t2.collect_address
,t2.history
,t2.basis
,t2.pain
,t2.reason
,t2.work
,t3.yuan
,t4.ifcollect
,t4.ifcome0
,t4.ifok0
,t4.ifcome1
,t4.ifok1
,t4.ifwork1
,t4.ifcome2
,t4.ifok2
,t4.ifwork2
,t4.ifcome3
,t4.ifok3
,t4.ifwork3
,t4.ifcome4
,t4.ifok4
,t4.ifwork4
,t4.ifcome5
,t4.ifok5
,t4.ifwork5
