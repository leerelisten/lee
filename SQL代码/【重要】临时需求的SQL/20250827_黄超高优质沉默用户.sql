
refresh catalog mysql_2016hd;
refresh catalog mysql_tdlive;
refresh catalog wuhan_hive;
refresh catalog beijing_hive;

-- 客户聊天信息表
drop table internal.tmp.hive_message_detail_0827;
create table internal.tmp.hive_message_detail_0827 as
select
       message_type
       ,goods_name
       ,special_id
       ,member_id
       ,messageid
       ,timestamp
from (SELECT CASE
                 WHEN a.externaluserid = a.customerexternaluserid
                     and json_extract(a.ext, '$.td_role')='"user"'
                     and a.isself<>'true'   THEN '客户发送'
                 ELSE '销售发送' END AS message_type
           , d.goods_name
           , d.special_id
           , d.member_id
           , a.messageid
           , a.timestamp_date  AS timestamp
      FROM beijing_hive.dw.lexue_message_all_platform a
               LEFT JOIN (SELECT *
                          FROM wuhan_hive.ods.ods_place_contact) b
                         ON a.botuserid = b.userid
                             AND a.customerexternaluserid = b.ex_userid
               LEFT JOIN (SELECT *
                          FROM wuhan_hive.ods.ods_place_sales) c
                         ON c.corp_userid = b.userid
               LEFT JOIN (SELECT *
                          FROM wuhan_hive.dws.dws_sale_camping_user_day
                          WHERE dt = '2025-08-26'
                            AND member_status = 1
                            AND trade_state IN ('SUCCESS', 'PREPARE')
                            AND sales_id > 0
                            AND goods_name rlike '太极' -- 只要太极
                           AND process_type = 1 -- 全流程
      ) d
                         ON b.ex_unionid = d.unionid
                             AND c.id = d.sales_id
      WHERE a.dt >= '2025-06-30'
        AND a.imbotid LIKE '1688%'
        AND a.imroomid = ''
        AND a.c_platform IN ('juzi', 'wxb', 'qiwei')
       AND d.member_id IS NOT NULL

      GROUP BY CASE
                   WHEN a.externaluserid = a.customerexternaluserid
                       and json_extract(a.ext, '$.td_role')='"user"'
                       and a.isself<>'true'   THEN '客户发送'
                   ELSE '销售发送' END
             , d.goods_name
             , d.special_id
             , d.member_id
             , a.messageid
             , a.timestamp_date
      ) t
where message_type = '客户发送'
;


-- 未派单成单
drop table if exists internal.tmp.weid_order;
create table internal.tmp.weid_order as
select member_id
     , goods_name
     , special_id
     , created_at
     , first_pay_time
     , pay_num
     , is_sales_assign_order
     , updated_at
     , score
     ,start_date
     , CONCAT(DATE_ADD(start_date, 3), ' ', '21:30:00') AS d4_time
from (select a.member_id
           , a.goods_name
           , a.special_id
           , a.created_at
           , a.first_pay_time -- 首次购买时间
           , a.pay_num -- 订单
           , a.is_sales_assign_order -- 是否销售派单
           , b.updated_at
           , b.score
           , date(DATE_FORMAT(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', goods_period), 'yyyyMMdd')),
                         'yyyy-MM-dd')) AS start_date
           , row_number() over (partition by a.special_id,a.member_id order by b.updated_at desc) as rn
      from (
          select member_id
          , goods_name
          , special_id
          , created_at
          , substr(created_at, 1, 10) as d_date
          , first_pay_time -- 首次购买时间
          , pay_num -- 订单
          , is_sales_assign_order -- 是否销售派单
          ,SUBSTR(TRIM(goods_name), 2, 6)               AS goods_period
          FROM wuhan_hive.dws.dws_sale_camping_user_day
      WHERE dt = '2025-08-26'
        AND member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
        AND goods_name rlike '太极' -- 只要太极
        AND process_type = 1        -- 全流程
        and substr(goods_name, 2, 6) between '250701' and '250824'
        and first_pay_time <> '') a
               left join (select special_id,
                                 member_id,
                                 user_level,
                                 score,
                                 updated_at,
                                 substr(updated_at, 1, 10) as d_date,
                                 rn
                          from (select special_id
                                     , member_id
                                     , user_level
                                     , (score * 100)                                                                                         as score
                                     , updated_at
                                     , row_number() over (partition by special_id,member_id,user_level,score,updated_at order by updated_at) as rn
                                from wuhan_hive.ods.ods_crm_user_level_records
                                where is_deleted = 0
                                  and substr(updated_at, 1, 10) >= '2025-06-30') a
                          where rn = 1) b on a.member_id = b.member_id
          and a.special_id = b.special_id
          -- and a.d_date = b.d_date
          and a.first_pay_time >= b.updated_at
      where a.is_sales_assign_order = 0
      ) a
where rn = 1
;



drop  table if exists internal.tmp.result_v1_250827;
create table internal.tmp.result_v1_250827 as
    select member_id,
           goods_name,
           special_id,
           created_at,
           first_pay_time,
           pay_num,
           is_sales_assign_order,
           updated_at,
           score,
           d4_time,
           time_date,
           day,
           message_cnt,
           if(trim(time_date)='' or time_date is null,"沉默用户","非沉默用户") as flag_type
    from (select a.member_id,
                 a.goods_name,
                 a.special_id,
                 a.created_at,
                 a.first_pay_time,
                 a.pay_num,
                 a.is_sales_assign_order,
                 a.updated_at,
                 a.score,
                 a.d4_time,
                 substr(b.timestamp, 1, 10)                                          as time_date,
                 concat('D', datediff(substr(b.timestamp, 1, 10), a.start_date) + 1) as day,
                 count(messageid)                                                    as message_cnt
          from internal.tmp.weid_order a
                   left join internal.tmp.hive_message_detail_0827 b
                             on a.member_id = b.member_id
                                 and a.special_id = b.special_id
                                 and b.timestamp <= a.first_pay_time
                                 and b.timestamp >= a.d4_time
          group by a.member_id,
                   a.goods_name,
                   a.special_id,
                   a.created_at,
                   a.first_pay_time,
                   a.pay_num,
                   a.is_sales_assign_order,
                   a.updated_at,
                   a.score,
                   a.d4_time,
                   a.start_date,
                   substr(b.timestamp, 1, 10),
                   concat('D', datediff(substr(b.timestamp, 1, 10), a.start_date) + 1))a
;







--已派单
drop table if exists major_data1;
create temporary table major_data1 AS
  select member_id
          , goods_name
          , special_id
          , created_at
          , substr(created_at, 1, 10) as d_date
          , first_pay_time -- 首次购买时间
          , pay_num -- 订单
          , is_sales_assign_order -- 是否销售派单
          ,SUBSTR(TRIM(goods_name), 2, 6)               AS goods_period
          FROM dws.dws_sale_camping_user_day
      WHERE dt = '2025-08-26'
        AND member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
        AND goods_name rlike '太极' -- 只要太极
        AND process_type = 1        -- 全流程
        and substr(goods_name, 2, 6) between '250701' and '250824'
        and is_sales_assign_order = 1  --派单
    ;

--派单首次时间对应的分值
  --是否销售派单

drop table if exists sale_takeover_data;
create temporary table sale_takeover_data as
select special_id
     , member_id
     , updated_at
from (SELECT special_id
           , member_id
           , updated_at
           , row_number() over (partition by special_id,member_id order by updated_at) as rn
      FROM ods.ods_crm_ai_notifications
      WHERE notify_type = 'sale_takeover'
        AND deleted_at = 0
      and updated_at >= '2025-06-30'
      ) a
where rn = 1
;


drop table if exists score_result;
create temporary table score_result as
select special_id,
       member_id,
       user_level,
       score,
       updated_at,
       substr(updated_at,1,10) as d_date,
       rn
from (select special_id
           , member_id
           , user_level
           , (score * 100)                                                                                         as score
           , updated_at
           , row_number() over (partition by special_id,member_id,user_level,score,updated_at order by updated_at) as rn
      from ods.ods_crm_user_level_records
      where is_deleted = 0
        and substr(updated_at, 1, 10) >= '2025-06-30'
      )a where rn = 1
;


drop table if exists result_v1;
create temporary table  result_v1 as
select
        special_id
       ,member_id
       ,sale_takeover_time
       ,score
       ,score_time

from (select a.special_id
           , a.member_id
           , a.updated_at as sale_takeover_time
           , b.score
           , b.updated_at as score_time
           , row_number() over (partition by a.special_id,a.member_id order by b.updated_at desc) as rn
      from sale_takeover_data a
               left join score_result b on a.member_id = b.member_id
          and a.special_id = b.special_id
          and a.updated_at >= b.updated_at
      )t where rn = 1;


select member_id,
       goods_name,
       special_id,
       created_at,
       first_pay_time,
       pay_num,
       is_sales_assign_order,
       score,
       is_order,
       concat('D', datediff(substr(first_pay_time, 1, 10), start_date) + 1,'成单') as day,
       if(member_num= 1 ,'非重复例子','重复例子') as is_repeat
from (select a.member_id,
             a.goods_name,
             a.special_id,
             a.created_at,
             a.d_date,
             a.first_pay_time,
             a.pay_num,
             a.is_sales_assign_order,
             a.goods_period,
              DATE_FORMAT(FROM_UNIXTIME(UNIX_TIMESTAMP(CONCAT('20', goods_period), 'yyyyMMdd')),
                         'yyyy-MM-dd') AS start_date,
             b.score,
             if(a.first_pay_time <> '', '成单', '未成单')                  as is_order,
             count(distinct a.special_id) over ( partition by a.member_id) as member_num
      from major_data1 a
               left join result_v1 b on a.member_id = b.member_id
          and a.special_id = b.special_id
      )t
;

