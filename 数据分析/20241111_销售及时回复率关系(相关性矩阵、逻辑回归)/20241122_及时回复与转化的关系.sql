set hive.execution.engine = tez;
drop table if exists talk1;
create temporary table talk1 as --全部聊天记录
SELECT c.userid
     , c.ex_userid
     , c.ex_unionid
     , m.td_imbotid
     , m.td_imcontactid
     , m.payload
     , CONCAT(m.td_imbotid, '-', m.td_imcontactid) AS chatid -- 新增字段：chatid，由 td_imbotid 和 td_imcontactid 组成，表示同一个私聊
     , m.td_role
     , m.td_usercontactname
     , m.datetime
     , m.dt
FROM dw.tdlive_place_contact AS c
     LEFT JOIN dw.lexue_message AS m
     ON m.td_botuserid = c.userid AND m.td_externaluserid = c.ex_userid
WHERE m.sourcetype = 'juzi'        -- 条件1：消息来源为 juzi
  AND m.imroomid = ''              -- 条件2：群聊 ID 为空，即为私聊
  AND m.td_imbotid LIKE '1688%'    -- 销售微信ID以 '1688' 开头
  AND m.td_imcontactid LIKE '788%' -- 客户微信ID以 '788' 开头
-- AND m.td_botuserid IN ('xiaotang7996') --限制有效销售企微账户
  AND m.dt >= '2024-10-01'
  AND m.dt <= '2024-11-19' --限制聊天时间范围
;

drop table if exists user1_1;
create temporary table user1_1 as --用户信息
select a.member_id
     , a.xe_id
     , a.unionid
     , a.special_id
     , a.goods_name
     , a.corp_userid
     , a.sales_name
     , a.department
     , a.user_group
     , coalesce(b.pay_num, 0) as pay_num
from (
         select a.member_id
              , a.xe_id
              , a.unionid
              , a.special_id
              , a.goods_name
              , b.corp_userid
              , a.sales_name
              , a.department
              , a.user_group
         from dw.dwd_xt_user a
              left join dw.tdlive_place_sales b
              on a.sales_id = b.id
         where a.dt = '2024-11-19'
           and member_status = 1
           and trade_state IN ('SUCCESS', 'PREPARE')
           and sales_id > 0
           and substr(a.goods_name, 2, 6) >= '241001'
     ) a
     left join (
                   select *
                   from dw.dws_sale_buy_course_day
                   where dt = '2024-11-19'
               ) b
     on b.user_id = a.xe_id
         and b.owner_class = a.special_id
;

-- drop table if exists summary_zm_v1;
-- create temporary table summary_zm_v1 as --用户+聊天记录，求出下一条信息的时间
-- select a.*
--      , b.member_id
--      , b.xe_id
--      , b.goods_name
--      , b.sales_name
--      , b.department
--      , b.user_group
--      , b.pay_num
--      , lead(a.datetime, 1, '') over (partition by a.userid,a.ex_userid order by a.datetime) as next_datetime
--      , lead(a.td_role, 1, '') over (partition by a.userid,a.ex_userid order by a.datetime)  as next_td_role
--      , lead(a.payload, 1, '') over (partition by a.userid,a.ex_userid order by a.datetime)  as next_payload
--      , lag(a.payload, 1, '') over (partition by a.userid,a.ex_userid order by a.datetime)  as last_payload
-- --      , row_number() over (partition by a.userid,a.ex_userid order by a.datetime) as rnum
-- from talk1 a
--      left join user1_1 b
--      on b.unionid = a.ex_unionid
--          and b.corp_userid = a.userid
--          and a.dt <=  date_add(to_date(concat_ws('-',concat('20',substr(b.goods_name,2,2)),substr(b.goods_name,4,2),substr(b.goods_name,6,2))),5)
-- -- where b.goods_name = '【241109期】•武当秘传太极养生功•5天训练营'
-- where substr(b.goods_name,2,6) >= '241002'
--   and substr(b.goods_name,2,6) <= '241103'
-- and b.department rlike '销售'
-- and hour(a.datetime)>= 21
-- and hour(a.datetime)<= 23
-- ;
--
-- drop table if exists summary_zm_tmp;
-- create temporary table summary_zm_tmp as
-- select *,row_number() over (partition by chatid order by datetime) as rnum
-- from summary_zm_v1
-- where td_role = 'boter'
-- and next_td_role = 'user'
-- and get_json_object(payload,'$.text') is not null
-- ;
-- -- select * from summary_zm_tmp where rnum = 2;
--
--
-- drop table if exists summary_zm_v2;
-- create temporary table summary_zm_v2 as --汇总，计算用户和销售之间发消息的条数
-- select a.goods_name
--      , a.department
--      , a.user_group
--      , a.sales_name
--      , a.member_id
--      , a.last_payload
--      , a.payload
--      , a.next_payload
--      , a.datetime
--      , a.next_datetime
--      , if(a.pay_num > 0, 1,0) as ifbuy
--      , unix_timestamp(a.next_datetime)-unix_timestamp(a.datetime) as reply_time
-- --      , sum(if(unix_timestamp(next_datetime)-unix_timestamp(datetime)<= 10, 1, 0)) as 10s_repeat_num
-- --      , sum(if(unix_timestamp(next_datetime)-unix_timestamp(datetime)<= 30, 1, 0)) as 30s_repeat_num
-- --      , sum(if(unix_timestamp(next_datetime)-unix_timestamp(datetime)<= 60, 1, 0)) as 60s_repeat_num
-- --      , sum(if(unix_timestamp(next_datetime)-unix_timestamp(datetime)<= 600, 1, 0)) as 10m_repeat_num
-- --      , sum(if(unix_timestamp(next_datetime)-unix_timestamp(datetime)<= 900, 1, 0)) as 15m_repeat_num
-- --      , sum(1) as repeat_num
-- from summary_zm_v1 a
-- left join summary_zm_tmp szt on a.member_id = szt.member_id
-- and a.chatid = szt.chatid
-- and a.payload = szt.payload
-- where a.td_role = 'boter'
--   and a.next_td_role = 'user'
-- and szt.rnum = 2
-- -- group by goods_name
-- --      , department
-- --      , user_group
-- --      , sales_name
-- --      , member_id
-- --      , if(pay_num > 0, 1,0)
-- ;
--
-- select *
-- from summary_zm_v2
-- ;

drop table if exists summary_zm_v3;
create temporary table summary_zm_v3 as
select a.*
     , b.member_id
     , b.xe_id
     , b.goods_name
     , b.sales_name
     , b.department
     , b.user_group
     , b.pay_num
     , row_number() over (partition by chatid,td_role order by datetime) as rnum
from talk1 a
     left join user1_1 b
     on b.unionid = a.ex_unionid
         and b.corp_userid = a.userid
         and a.dt <= date_add(
                 to_date(concat_ws('-', concat('20', substr(b.goods_name, 2, 2)), substr(b.goods_name, 4, 2),
                                   substr(b.goods_name, 6, 2))), 5)
where substr(b.goods_name, 2, 6) >= '241002'
  and substr(b.goods_name, 2, 6) <= '241103'
  and b.department rlike '销售'
  and get_json_object(payload, '$.text') <> ''
;

drop table if exists summary_zm_v4;
create temporary table summary_zm_v4 as
select a.member_id
     , a.xe_id
     , a.goods_name
     , a.sales_name
     , a.department
     , a.user_group
     , a.payload
     , a.chatid
     , a.td_role
     , a.datetime
     , a.pay_num
     , min(b.datetime) as next_datetime
from summary_zm_v3 a
     left join summary_zm_v3 b
     on a.userid = b.userid
         and a.ex_userid = b.ex_userid
         and a.chatid = b.chatid
         and b.datetime > a.datetime
         and a.td_role <> b.td_role
where a.rnum = 2
group by a.member_id
     , a.xe_id
     , a.goods_name
     , a.sales_name
     , a.department
     , a.user_group
     , a.payload
     , a.chatid
     , a.td_role
     , a.datetime
     , a.pay_num
;
select *
from summary_zm_v4
;