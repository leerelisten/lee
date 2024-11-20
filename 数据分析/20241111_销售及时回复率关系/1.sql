set hive.execution.engine = tez;
drop table if exists talk1;
create temporary table talk1 as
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
  AND m.dt >= '2024-11-01'
  AND m.dt <= '2024-11-19' --限制聊天时间范围
;

drop table if exists user1_1;
create temporary table user1_1 as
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

drop table if exists summary_zm_v1;
create temporary table summary_zm_v1 as
select a.*
     , b.member_id
     , b.xe_id
     , b.goods_name
     , b.sales_name
     , b.department
     , b.user_group
     , b.pay_num
     , lead(a.datetime, 1, '') over (partition by a.userid,a.ex_userid order by a.datetime) as next_datetime
     , lead(a.td_role, 1, '') over (partition by a.userid,a.ex_userid order by a.datetime)  as next_td_role
from talk1 a
     left join user1_1 b
     on b.unionid = a.ex_unionid
         and b.corp_userid = a.userid
-- where b.goods_name = '【241109期】•武当秘传太极养生功•5天训练营'
;

drop table if exists summary_zm_v2;
create temporary table summary_zm_v2 as
select goods_name
     , department
     , user_group
     , sales_name
     , member_id
     , sum(if(unix_timestamp(next_datetime)-unix_timestamp(datetime)<= 10, 1, 0)) as 10s_repeat_num
     , sum(if(unix_timestamp(next_datetime)-unix_timestamp(datetime)<= 30, 1, 0)) as 30s_repeat_num
     , sum(if(unix_timestamp(next_datetime)-unix_timestamp(datetime)<= 60, 1, 0)) as 60s_repeat_num
     , sum(if(unix_timestamp(next_datetime)-unix_timestamp(datetime)<= 600, 1, 0)) as 10m_repeat_num
     , sum(if(unix_timestamp(next_datetime)-unix_timestamp(datetime)<= 900, 1, 0)) as 15m_repeat_num
     , sum(1) as repeat_num
     , max(pay_num)                                              as pay_num
from summary_zm_v1
where td_role = 'user'
  and next_td_role = 'boter'
group by goods_name
     , department
     , user_group
     , sales_name
     , member_id
;

select *
from summary_zm_v2
where substr(goods_name,2,6) >= '241103'
and department rlike '销售'