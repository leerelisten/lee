-- 20240612 15:00 place_member 换成 xiaoe_member，用xiaoe_member验数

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

--, tab_2 as (select b.id,sum(xe_id_1) xe_id_1, sum(a.yuan) yuan,sum(yuan_1) yuan_1
--                                from (select user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
--                                           , COUNT(DISTINCT IF(price>0,xe_id,NULL)) xe_id_1
--                                           , sum(price - refund_money / 100) yuan
--                                           , sum(price) yuan_1
--                                      from dw.tdlive_xiaoe_order --小鹅通订单表
--                                      where to_date(pay_time) <= date_sub(current_date, 1)
--                                        and resource_type IN (6, 8,100008) --正价课
--                                        and order_state IN (1, 11)  --支付成功和部分退款
--                                      and xiaoe_order_type != '开放API导入订单'
--                                      group by user_id) a
--                                         join
--                                     (select xe_id, id
--                                      from dw.tdlive_xiaoe_member
--                                      group by xe_id, id) b
--                                     on a.user_id = b.xe_id
--                                group by b.id)
                                
                                
                                
, tab_2 as (
        SELECT  b.id
        FROM
        (
                SELECT  user_id
                FROM dw.tdlive_xiaoe_order
                WHERE to_date(pay_time) <= date_sub(current_date, 1)
                --AND to_date(pay_time) >= to_date('2024-03-01')
                AND resource_type IN (6, 8, 100008)
                AND order_state IN (1,10,11)
                AND xiaoe_order_type != '开放API导入订单'
                AND resource_id IN ( SELECT xe_id FROM dw.tdlive_xiaoe_special WHERE goods_name LIKE '%武当%28天%' AND price_high > 19900 )
                GROUP BY  user_id
        ) a
        JOIN
        (
                SELECT  xe_id
                       ,id
                FROM dw.tdlive_xiaoe_member
                GROUP BY  xe_id
                         ,id
        ) b
        ON a.user_id = b.xe_id
        GROUP BY  b.id
)
                                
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


, tab_6 as(select
id
,goods_name
,name
,unionid
,platform
,min(created_at) created_at
from (select
t1.id
,t2.goods_name
,t3.name
,t1.unionid
,t1.created_at
,t1.platform
from
        (select id, sales_id, special_id,unionid,created_at,platform
        from dw.tdlive_xiaoe_member  -- CRM-用户管理
        where --platform in ('wx', 'wxpcad', 'wxyoulianghui')
        --and
        to_date(created_at)>='2023-01-01'        
        ) t1
left join
        (select xe_id,goods_name
        from dw.tdlive_xiaoe_special
        ) t2 on t1.special_id=t2.xe_id
left join
        (select id,name
        from dw.tdlive_place_sales
        ) t3 on t1.sales_id=t3.id
        
where t2.goods_name in (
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


union all


select
t1.id
,t3.goods_name
,t4.name
,t1.unionid
,t1.created_at
,t1.platform
from dw.tdlive_place_member t1
left join dw.tdlive_place_order t2 on t2.member_id = t1.id
left join dw.tdlive_xiaoe_special t3 on t1.special_id=t3.xe_id
left join dw.tdlive_place_sales   t4 on t1.sales_id=t4.id
where t2.trade_state = 'PREPARE'
     and t1.mobile <> ''
     --and t1.platform IN('wx', 'wxpcad', 'wxyoulianghui')
     and t3.goods_name IN(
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
) tt
group by  id,goods_name,name,unionid,platform
)

, tab_7 as(
select goods_name
,name
from tab_6
group by goods_name,name
having count(id)>40
)





select
t7.id
,t7.goods_name
,t7.name
,t6.h5_id
,t6.d_link_type_v2
,t6.d_link_type
,t6.d_platform_big
,t6.d_pos
,max(case
        when (t5.ex_unionid is not null OR t5.ex_unionid<>'') and t7.created_at >= from_unixtime(unix_timestamp(t5.wx_created_at) -300)  then 2
        when (t5.ex_unionid is not null OR t5.ex_unionid<>'') and t7.created_at < from_unixtime(unix_timestamp(t5.wx_created_at) -300)  then 1
        when t5.ex_unionid is null then 0 end ) wx_status
,t5.wx_relation_status
,t3.ifcollect
,t4.is_get_ticket
,t1.collect_sex
,t1.collect_age_level
,t1.collect_address
,t1.history
,t1.basis
,t1.pain
,t1.reason
,t1.work
,if(t2.id is not null,1,0)
,t3.ifcome0
,t3.ifok0
,t3.ifcome1
,t3.ifok1
,t3.ifcome2
,t3.ifok2
,t3.ifcome3
,t3.ifok3
,t3.ifcome4
,t3.ifok4
,t3.ifcome5
,t3.ifok5
from (
select
id
,goods_name
,name
,unionid
,created_at
,platform
from tab_6
where concat(goods_name,'_',name) IN (
select concat(goods_name,'_',name) name_1
from tab_7 )
--and platform IN('wx', 'wxpcad', 'wxyoulianghui')
) t7
left join  
(
select id,h5_id,d_link_type_v2,d_link_type,d_platform_big,d_pos
from dw.tdlive_place_member_parse
where dt=date_sub(current_date, 1)
group by id,h5_id,d_link_type_v2,d_link_type,d_platform_big,d_pos
) t6 on t7.id=t6.id

left join tab_1 t1 on t7.id = t1.id
left join tab_2 t2 on t7.id = t2.id
left join tab_3 t3 on t7.id = t3.id
left join tab_4 t4 on t7.id = t4.id
left join tab_5 t5 on t7.unionid = t5.ex_unionid
group by
t7.id
,t7.goods_name
,t7.name
,t6.h5_id
,t6.d_link_type_v2
,t6.d_link_type
,t6.d_platform_big
,t6.d_pos
,t5.wx_relation_status
,t3.ifcollect
,t4.is_get_ticket
,t1.collect_sex
,t1.collect_age_level
,t1.collect_address
,t1.history
,t1.basis
,t1.pain
,t1.reason
,t1.work
,if(t2.id is not null,1,0)
,t3.ifcome0
,t3.ifok0
,t3.ifcome1
,t3.ifok1
,t3.ifcome2
,t3.ifok2
,t3.ifcome3
,t3.ifok3
,t3.ifcome4
,t3.ifok4
,t3.ifcome5
,t3.ifok5





