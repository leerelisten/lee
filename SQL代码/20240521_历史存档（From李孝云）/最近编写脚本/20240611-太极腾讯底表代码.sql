set hive.execution.engine = tez;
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
										   , sum(price) yuan_1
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
                                     where yuan>=1
                                group by b.id)
								
,tab_3 as  (
    SELECT   id
            ,MAX(col2) ifwx
			,MAX(col3) ifcollect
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

,tab_4 as  (
  select id,max(is_get_ticket) is_get_ticket --是否领劵
  from dw.tdlive_xiaoe_member
  group by id 
)

,tab_5 as  (
select ex_unionid
                                  ,wx_relation_status
                                  ,wx_created_at
                             from (select ex_unionid,
                                          wx_relation_status,
                                          created_at   wx_created_at,
                                          row_number() OVER (PARTITION BY ex_unionid ORDER BY created_at) row_1
                                   from dw.tdlive_place_contact --加v表
                                   where
                                      ex_unionid is not null
                                     and trim(ex_unionid) <> ''
                                   group by ex_unionid,wx_relation_status,created_at
								   ) A
                             where row_1 = 1
							 )

select
 t1.id
,t1.d_goods_name
,t1.h5_id
,t1.d_sales_name
,t1.d_link_type_v2
,t1.d_link_type
,t1.d_pos
,max(case
		when (t6.ex_unionid is not null OR t6.ex_unionid<>'') and t1.created_at >= from_unixtime(unix_timestamp(t6.wx_created_at) -300)  then 2
		when (t6.ex_unionid is not null OR t6.ex_unionid<>'') and t1.created_at < from_unixtime(unix_timestamp(t6.wx_created_at) -300)  then 1
		when t6.ex_unionid is null then 0 end ) wx_status
,t6.wx_relation_status	
,t4.ifcollect
,t5.is_get_ticket
,t2.collect_sex
,t2.collect_age_level
,t2.collect_address
,t2.history
,t2.basis
,t2.pain
,t2.reason
,t2.work
,t3.yuan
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
,h5_id
,d_sales_name
,d_link_type_v2
,d_link_type
,d_pos
,unionid
,min(created_at) created_at
from dw.tdlive_place_member_parse
where dt=date_sub(current_date, 1)
and d_cat='太极'
and d_platform_big='腾讯'
and d_goods_name IN(
'【240309期】•武当秘传太极养生功训练营'
,'【240321期】•武当秘传太极养生功训练营'
,'【240404期】•武当秘传太极养生功训练营'
,'【240414期】•武当秘传太极养生功训练营'
,'【240424期】•武当秘传太极养生功训练营'
,'【240502期】•武当秘传太极养生功训练营'
,'【240504期】•武当秘传太极养生功训练营'
,'【240506期】•武当秘传太极养生功训练营'
,'【240508期】•武当秘传太极养生功训练营'
,'【240510期】•武当秘传太极养生功训练营'
,'【240512期】•武当秘传太极养生功训练营'
,'【240514期】•武当秘传太极养生功训练营'
,'【240516期】•武当秘传太极养生功训练营'
,'【240518期】•武当秘传太极养生功训练营'
,'【240520期】•武当秘传太极养生功训练营'
,'【240522期】•武当秘传太极养生功训练营'
,'【240524期】•武当秘传太极养生功训练营'
,'【240526期】•武当秘传太极养生功训练营'
,'【240528期】•武当秘传太极养生功训练营'
,'【240530期】•武当秘传太极养生功训练营'
,'【240601期】•武当秘传太极养生功训练营'
,'【240603期】•武当秘传太极养生功训练营')
and d_if1yuan_order=1
and (d_ifwx_alldays=1 or length(trim(mobile)) = 11)
group by 
 id
,d_goods_name
,h5_id
,d_sales_name
,d_link_type_v2
,d_link_type
,d_pos
,unionid




union all

select  
 id
,d_goods_name
,t1.h5_id
,t2.name d_sales_name
,t1.d_link_type_v2
,t1.d_link_type
,t1.d_pos
,t1.unionid
,min(created_at) created_at
from dw.tdlive_place_member_history_parse t1
left join  dw.tdlive_place_sales t2 --拿对应的销售名称
on t1.sales_id=t2.id
where t1.dt=date_sub(current_date, 1)
and t1.d_cat='太极'
and t1.d_platform_big='腾讯'
and t1.d_goods_name IN(
'【240309期】•武当秘传太极养生功训练营'
,'【240321期】•武当秘传太极养生功训练营'
,'【240404期】•武当秘传太极养生功训练营'
,'【240414期】•武当秘传太极养生功训练营'
,'【240424期】•武当秘传太极养生功训练营'
,'【240502期】•武当秘传太极养生功训练营'
,'【240504期】•武当秘传太极养生功训练营'
,'【240506期】•武当秘传太极养生功训练营'
,'【240508期】•武当秘传太极养生功训练营'
,'【240510期】•武当秘传太极养生功训练营'
,'【240512期】•武当秘传太极养生功训练营'
,'【240514期】•武当秘传太极养生功训练营'
,'【240516期】•武当秘传太极养生功训练营'
,'【240518期】•武当秘传太极养生功训练营'
,'【240520期】•武当秘传太极养生功训练营'
,'【240522期】•武当秘传太极养生功训练营'
,'【240524期】•武当秘传太极养生功训练营'
,'【240526期】•武当秘传太极养生功训练营'
,'【240528期】•武当秘传太极养生功训练营'
,'【240530期】•武当秘传太极养生功训练营'
,'【240601期】•武当秘传太极养生功训练营'
,'【240603期】•武当秘传太极养生功训练营')
group by 
 t1.id
,t1.d_goods_name
,t1.h5_id
,t2.name
,t1.d_link_type_v2
,t1.d_link_type
,t1.d_pos
,t1.unionid
) t1
left join tab_1 t2 on t1.id = t2.id
left join tab_2 t3 on t1.id = t3.id
left join tab_3 t4 on t1.id = t4.id 
left join tab_4 t5 on t1.id = t5.id
left join tab_5 t6 on t1.unionid=t6.ex_unionid
group by
t1.id
,t1.d_goods_name
,t1.h5_id
,t1.d_sales_name
,t1.d_link_type_v2
,t1.d_link_type
,t1.d_pos
,t6.wx_relation_status
,t4.ifcollect
,t5.is_get_ticket
,t2.collect_sex
,t2.collect_age_level
,t2.collect_address
,t2.history
,t2.basis
,t2.pain
,t2.reason
,t2.work
,t3.yuan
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

