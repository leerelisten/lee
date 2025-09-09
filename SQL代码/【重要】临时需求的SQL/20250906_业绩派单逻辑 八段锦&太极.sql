

-----------------------------------------道门八段锦----------------------------------------------
-- 国内AI派单
select if(process_type = 1, 'AI', '人工')                                                          as ai_type
     , goods_name
     , substr(goods_name, 4, 5)                                                                    as goods_period
     , sales_name
     , count(case when process_type = 1 then member_id else null end)                              as ai_zong_liuycheng_num
     , sum(pay_num_final)                                                                          as pay_num
     , sum(case when process_type = 1 then pay_num_final else 0 end)                               as pai_dan_pay_num2
     , sum(case when process_type = 1 and is_sales_assign_order = 1 then pay_num_final else 0 end) as pai_dan_pay_num

from (select a.member_id
           , a.cat
           , a.platform_name
           , a.h5_id
           , a.unionid
           , d.contact_ex_nickname
           , a.created_at
           , a.special_id
           , a.goods_name
           , a.xe_id
           , a.sales_id
           , a.sales_name
           , a.sales_sop_type
           , a.pay_num
           , a.pay_sum
           , a.process_type
           , a.is_sales_assign_order
           , h.pay_num_allrefund
           , (nvl(a.pay_num, 0) - nvl(h.pay_num_allrefund, 0)) as pay_num_final

      from (select *
            from wuhan_hive.dws.dws_sale_camping_user_day
            where dt = '2025-08-31'
              and substr(goods_name, 2, 6) between '250725' and '250824'
              and trade_state IN ('SUCCESS', 'PREPARE')
              AND sales_id > 0
              and member_status = 1
              and goods_name rlike '道门八段锦·5天训练营') a
               left join
           (SELECT * FROM wuhan_hive.dws.dws_sale_buy_course_day_norefund WHERE dt = '2025-08-31') h
           ON a.xe_id = h.user_id
               AND a.special_id = h.owner_class
               left join (select *
                          from wuhan_hive.ods.ods_xiaoe_member) d
                         on a.member_id = d.id) aa
group by if(process_type = 1, 'AI', '人工')
       , goods_name
       , substr(goods_name, 4, 5)
       , sales_name

;


------------------------------------------------太极----------------------------------------------




-- 当期成单、退费
select  goods_name
     , substr(goods_name, 4, 5)                                                                    as goods_period
     , group_sales_account
     , count( member_id) as current_paidan_num
     , sum(current_paidan_pay_order_cnt) as current_paidan_pay_order_cnt  -- 当期派单成单
     , sum(current_paidan_refund_order_cnt) as current_paidan_refund_order_cnt  -- 当期派单退单
from (select a.member_id
           , a.cat
           , a.platform_name
           , a.h5_id
           , a.pos
           , a.unionid
           , d.contact_ex_nickname
           , a.created_at
           , a.special_id
           , a.goods_name
           , a.xe_id
           , a.sales_id
           , a.sales_name
           ,a.user_group
           , a.group_sales_id
           , regexp_replace(a.group_sales_account, '[a-zA-Z0-9]', '') as group_sales_account -- 集团账号为空的话取接量销售
           , a.group_sales_user_group
           , a.sales_sop_type
           , a.first_pay_time
           -- , a.pay_num_d8
           -- , a.pay_sum
           , a.process_type
           , a.is_sales_assign_order
           , f.refund_created_at
           -- , h.pay_num_allrefund
           , nvl(e.order_cnt,0) as current_paidan_pay_order_cnt
           , nvl(f.order_cnt,0) as current_paidan_refund_order_cnt
      from (select *, if(group_sales_id = 0 and user_group rlike '兼职' ,1,0) as is_tichu  -- 是否需要剔除
            from wuhan_hive.dws.dws_sale_camping_user_day
            where dt = '2025-09-02'
              and substr(goods_name, 2, 6) between '250818' and '250824'
              and trade_state IN ('SUCCESS', 'PREPARE')
              AND sales_id > 0
              and member_status = 1
              and goods_name rlike '太极养生功•5天训练营|太极养生功•5天专属训练营'
              and process_type = 1 -- 全流程
              and is_sales_assign_order = 1 -- 派单
          ) a
               left join
           (SELECT * FROM wuhan_hive.dws.dws_sale_buy_course_day_norefund WHERE dt = '2025-09-02') h
           ON a.xe_id = h.user_id
               AND a.special_id = h.owner_class
               left join (select *
                          from wuhan_hive.ods.ods_xiaoe_member) d
                         on a.member_id = d.id
               left join (
-- 当期成单
          select order_period_name
               , user_id
               , order_cnt
          from wuhan_hive.dwd.dwd_fact_sales_order_payment
          where date_month = '2025-08'
            and goods_jiedian in ('D4后', 'D4前') -- 当期
            and substr(order_period_name, 2, 6) between '250818' and '250824') e
                         on a.goods_name = e.order_period_name
                             and a.xe_id = e.user_id
       left join
           (
-- 当期退费
          select order_period_name
               , user_id
               ,refund_created_at
               , order_cnt
          from wuhan_hive.dwd.dwd_fact_sales_order_refund
          where date_month = '2025-08'
            and goods_jiedian in ('D4后', 'D4前') -- 当期
            and substr(order_period_name, 2, 6) between '250818' and '250824') f
      on a.goods_name = f.order_period_name
      and a.xe_id = f.user_id
      where a.is_tichu = 0

      )a

group by goods_name, goods_name, group_sales_account
;








-- 往期派单成单数
select
    group_sales_account
    ,sum(order_cnt) as period_order_cnt
from (select a.order_period_name,
             -- a.sales_name,
             regexp_replace(b.group_sales_account, '[a-zA-Z0-9]', '') as group_sales_account ,
             a.user_id,
             a.order_cnt,
             a.goods_jiedian,
             a.pay_time,
             b.process_type,
             b.is_sales_assign_order,
             b.group_sales_user_group,
             b.is_tichu
      from (
-- 往期成单数
               select order_period_name
                    , sales_name_2 as sales_name
                    , user_id
                    , order_cnt
                    , goods_jiedian
                    , pay_time
               from wuhan_hive.dwd.dwd_fact_sales_order_payment
               where date_month = '2025-08'
                 and goods_jiedian in ('D8后') -- 往期
                 and substr(pay_time, 1, 10) between '2025-08-01' and '2025-08-31') a
               inner join
           (
-- 必须派单
               select *,if(group_sales_id = 0 and user_group rlike '兼职' ,1,0) as is_tichu  -- 是否需要剔除
               from wuhan_hive.dws.dws_sale_camping_user_day
               where dt = '2025-09-02'
                 and substr(goods_name, 2, 6) >= '250701'
                 and trade_state IN ('SUCCESS', 'PREPARE')
                 AND sales_id > 0
                 and member_status = 1
                 and goods_name rlike '太极养生功•5天训练营|太极养生功•5天专属训练营'
                 and process_type = 1 -- 全流程
                 and is_sales_assign_order = 1 -- 派单
           ) b
           on a.user_id = b.xe_id
               and a.order_period_name = b.goods_name
      )a
where is_tichu = 0
group by group_sales_account
;




-- 往期派单退费单数
select
    group_sales_account
    ,sum(order_cnt) as period_order_cnt
from (select a.order_period_name,
             regexp_replace(b.group_sales_account, '[a-zA-Z0-9]', '') as group_sales_account ,
             a.user_id,
             a.order_cnt,
             a.goods_jiedian,
             a.refund_created_at,
             b.process_type,
             b.is_sales_assign_order,
             b.group_sales_user_group,
             b.is_tichu
      from (
-- 往期退费单数
               select order_period_name
                , sales_name_2 as sales_name
               , user_id
               ,goods_jiedian
               ,refund_created_at
               , order_cnt
               from wuhan_hive.dwd.dwd_fact_sales_order_refund
               where date_month = '2025-08'
                 and goods_jiedian in ('D8后') -- 往期
                 and substr(refund_created_at, 1, 10) between '2025-08-01' and '2025-08-31') a
               inner join
           (
-- 必须派单
               select *,if(group_sales_id = 0 and user_group rlike '兼职' ,1,0) as is_tichu  -- 是否需要剔除
               from wuhan_hive.dws.dws_sale_camping_user_day
               where dt = '2025-09-02'
                 and substr(goods_name, 2, 6) >= '250701'
                 and trade_state IN ('SUCCESS', 'PREPARE')
                 AND sales_id > 0
                 and member_status = 1
                 and goods_name rlike '太极养生功•5天训练营|太极养生功•5天专属训练营'
                 and process_type = 1 -- 全流程
                 and is_sales_assign_order = 1 -- 派单
           ) b
           on a.user_id = b.xe_id
               and a.order_period_name = b.goods_name
      )a
where is_tichu = 0
group by group_sales_account
;



