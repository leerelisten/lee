--道门八段锦底数数据
drop table if exists base_data;
create temporary table base_data as
select a.place_order_id
     , a.member_id
     , a.cat
     , a.platform_name
     , a.pos
     , m.pos_1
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
     , a.first_pay_time
     , a.pay_num_d4
     , a.pay_num_d8
     , (a.pay_num_d5 - a.pay_num_d4) as pay_num_first_d5
     , (a.pay_num_d6 - a.pay_num_d5) as pay_num_first_d6
     , (a.pay_num_d7 - a.pay_num_d6) as pay_num_first_d7
     , (a.pay_num_d8 - a.pay_num_d7) as pay_num_first_d8
     , a.pay_sum_d4
     , a.pay_sum_d8
     , a.pay_num_d5
     , a.pay_sum_d5
     , a.pay_num_d6
     , a.pay_sum_d6
     , a.pay_num_d7
     , a.pay_sum_d7
     , (a.pay_sum_d5 - a.pay_sum_d4) as pay_sum_first_d5
     , (a.pay_sum_d6 - a.pay_sum_d5) as pay_sum_first_d6
     , (a.pay_sum_d7 - a.pay_sum_d6) as pay_sum_first_d7
     , (a.pay_sum_d8 - a.pay_sum_d7) as pay_sum_first_d8
     , nvl(a.ifcome0, 0)                                                     as ifcome0
     , nvl(a.ifok0, 0)                                                       as ifok0
     , nvl(a.ifcome1, 0)                                                     as ifcome1
     , nvl(a.ifcome2, 0)                                                     as ifcome2
     , nvl(a.ifcome3, 0)                                                     as ifcome3
     , nvl(a.ifcome4, 0)                                                     as ifcome4
     , nvl(a.ifok1, 0)                                                       as ifok1
     , nvl(a.ifok2, 0)                                                       as ifok2
     , nvl(a.ifok3, 0)                                                       as ifok3
     , nvl(a.ifok4, 0)                                                       as ifok4
     , nvl(a.d1_homework, 0)                                                 as d1_homework
     , nvl(a.d2_homework, 0)                                                 as d2_homework
     , nvl(a.d3_homework, 0)                                                 as d3_homework
     , nvl(a.d4_homework, 0)                                                 as d4_homework
     , DATE_ADD(a.period_date, -3)                                           as period_start_date
     , DATE_ADD(a.period_date, 7)                                            as period_end_date
     , concat(DATE_ADD(a.period_date, 3), ' ', '21:30:00')                   as period_day4_end_date
     , concat(DATE_ADD(a.period_date, 3), ' ', '00:00:00')                   as period_day4_start_date
     , period_date

from (select *,
             DATE_FORMAT(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', substr(goods_name, 2, 6)), 'yyyyMMdd')),
                         'yyyy-MM-dd') AS period_date
      from dws.dws_sale_camping_user_day
      where dt = '2025-09-15'
        and substr(goods_name, 2, 6) between '250619' and '250903'
        and trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
        and member_status = 1
        and goods_name rlike '道门八段锦·5天训练营') a
         left join
     (SELECT * FROM dws.dws_sale_buy_course_day_norefund WHERE dt = '2025-09-14') h
     ON a.xe_id = h.user_id
         AND a.special_id = h.owner_class
         left join (select *
                    from ods.ods_xiaoe_member) d
                   on a.member_id = d.id
 LEFT JOIN
     (
         SELECT pos
              , pos_1

         FROM ods.ods_pos_transform
         WHERE dt = DATE_SUB(CURRENT_DATE, 1)
         group by pos,pos_1
     ) m
     ON a.pos = m.pos
;



-- select
--   count(*)--86893
-- from base_data
-- where first_pay_time <> ''
--
-- ;

--当期领劵的用户
drop table if exists place_order_id_coupon;
create temporary table  place_order_id_coupon as
select place_order_id
from (select a.place_order_id
           , b.receive_at
      from base_data a
               left join
           (
               --领劵表
               SELECT user_id
                    , cou_id
                    , is_use
                    , receive_at
               FROM ods.ods_xiaoe_coupons_user) b
           on a.xe_id = b.user_id
               and substr(b.receive_at,1,10) between a.period_start_date and a.period_end_date
      )aa
where receive_at <> ''
group by place_order_id
;



--当期填写问卷的用户及问卷类型
drop table if exists collect_form_data;
create temporary table collect_form_data as
select
place_order_id, collect_form_name
from (select a.place_order_id
           , a.goods_name
           , a.period_start_date
           , a.period_end_date
           , b.collect_time
           , b.collect_form_name
      from base_data a
               left join
           (
               select
                    form_id
                    ,form_name as collect_form_name
                    ,collect_time
                    ,user_id
                from ods.ods_xiaoe_info_collect
            ) b
           on a.xe_id = b.user_id
               and substr(b.collect_time,1,10) between a.period_start_date and a.period_end_date
      )a
where collect_time <> ''
and collect_form_name in ('资穹老师长期结缘调查问卷','资穹道门八段锦学员档案')
;


-- select
--     count(*) --43957
-- from collect_form_data
-- ;

--派单数据

drop table if exists sale_takeover_data;
create temporary table sale_takeover_data as
select special_id
     , member_id
     ,reason
     , updated_at as sale_takeover_time
from (SELECT special_id
           , member_id
           , updated_at
           ,reason
           , row_number() over (partition by special_id,member_id order by updated_at asc ) as rn
      FROM ods.ods_crm_ai_notifications
      WHERE notify_type = 'sale_takeover'
        AND deleted_at = 0
      and updated_at >= '2025-06-01'
      ) a
where rn = 1
;




--in_jwam4xxOP56UykL1	资穹道门八段锦学员档案  入学档案
--in_VIY5fOj7orkUBs8p	资穹老师长期结缘调查问卷 系统班问卷

drop table if exists result_place_order;
create temporary table result_place_order as
select a.place_order_id
     , a.member_id
     , a.cat
     , a.platform_name
     ,a.pos
     ,a.pos_1
     , a.h5_id
     , a.unionid
     , a.contact_ex_nickname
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
     , a.first_pay_time
     , a.pay_num_d4
     , a.pay_num_d8
     , if(a.first_pay_time between a.period_day4_start_date and a.period_day4_end_date, pay_num_d4,
          0)                                                                                           as pay_num_first_d4
     , a.pay_num_first_d5
     , a.pay_num_first_d6
     , a.pay_num_first_d7
     , a.pay_num_first_d8
     , a.pay_sum_d4
     , a.pay_sum_d8
     , if(a.first_pay_time between a.period_day4_start_date and a.period_day4_end_date, pay_sum_d4,
          0)                                                                                           as pay_sum_first_d4
     , a.pay_sum_first_d5
     , a.pay_sum_first_d6
     , a.pay_sum_first_d7
     , a.pay_sum_first_d8
     , a.ifcome0
     , a.ifok0
     , a.ifcome1
     , a.ifcome2
     , a.ifcome3
     , a.ifcome4
     , a.ifok1
     , a.ifok2
     , a.ifok3
     , a.ifok4
     , a.d1_homework
     , a.d2_homework
     , a.d3_homework
     , a.d4_homework
     , a.period_date
     , a.period_start_date
     , a.period_end_date
     , a.period_day4_end_date
     , a.period_day4_start_date
     , if(b.place_order_id is not null, 1, 0)                                                          as is_current_coupon
     , if(c.place_order_id is not null, 1, 0)                                                          as is_current_system_collect
     , if(d.place_order_id is not null, 1, 0)                                                          as is_current_ruxue_collect
     ,if(e.sale_takeover_time > a.first_pay_time, null, e.sale_takeover_time)                     as sale_takeover_time
     , e.reason as sale_takeover_reason
from base_data a
         left join place_order_id_coupon b
                   on a.place_order_id = b.place_order_id
         left join (
             --系统班问卷
             select
                 place_order_id
                 , collect_form_name
            from collect_form_data
            where collect_form_name = '资穹老师长期结缘调查问卷'
) c
                   on a.place_order_id = c.place_order_id
 left join (
             --入学档案
             select
                 place_order_id
                 , collect_form_name
            from collect_form_data
            where collect_form_name = '资穹道门八段锦学员档案'
) d
on a.place_order_id = d.place_order_id
left join sale_takeover_data e
on a.special_id = e.special_id
and a.member_id = e.member_id

;


drop table if exists final_result;
create temporary table final_result as
select place_order_id
     , member_id
     , contact_ex_nickname
     , cat
     , sale_takeover_time
     , concat('D', datediff(substr(sale_takeover_time, 1, 10), period_date) + 1) as sale_takeover_day
     , case
           when substr(sale_takeover_time, 12, 2) >= 00 and substr(sale_takeover_time, 12, 2) < 12 then '0～12'
           when substr(sale_takeover_time, 12, 2) >= 12 and substr(sale_takeover_time, 12, 2) < 19 then '12～19'
           when substr(sale_takeover_time, 12, 2) >= 19 and substr(sale_takeover_time, 12, 2) < 21 then '19～21'
           when substr(sale_takeover_time, 12, 2) >= 21 then '21～24'
    end                                                                          as sale_takeover_time_hour
     , first_pay_time
     , h5_id
     , platform_name
     , pos
     , pos_1
     , created_at
     , special_id
     , goods_name
     , xe_id
     , sales_id
     , sales_name
     , sales_sop_type
     , process_type
     , is_sales_assign_order
     , sale_takeover_reason
     , is_current_coupon
     , is_current_system_collect
     , is_current_ruxue_collect
     , pay_num_d4
     , pay_num_d8
     , pay_num_first_d4
     , pay_num_first_d5
     , pay_num_first_d6
     , pay_num_first_d7
     , pay_num_first_d8
     , pay_sum_d4
     , pay_sum_d8
     , pay_sum_first_d4
     , pay_sum_first_d5
     , pay_sum_first_d6
     , pay_sum_first_d7
     , pay_sum_first_d8
     , ifcome0
     , ifok0
     , ifcome1
     , ifcome2
     , ifcome3
     , ifcome4
     , ifok1
     , ifok2
     , ifok3
     , ifok4
     , d1_homework
     , d2_homework
     , d3_homework
     , d4_homework
from result_place_order
;

select
    *
from final_result
