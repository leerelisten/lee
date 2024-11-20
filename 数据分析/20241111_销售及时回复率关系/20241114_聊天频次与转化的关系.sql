set hive.execution.engine = tez;
drop table if exists talk1;
create temporary table talk1 as
SELECT c.userid
     , c.ex_userid
     , c.ex_unionid
     , m.td_imbotid
     , m.td_imcontactid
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

drop table if exists talk1_1;
create temporary table talk1_1 as
select userid, ex_unionid, chatid, td_role,dt, count(1) as num
from talk1
group by userid
       , ex_unionid
       , chatid
       , td_role
        ,dt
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
         where a.dt = '2024-11-11'
           and member_status = 1
           and trade_state IN ('SUCCESS', 'PREPARE')
           and sales_id > 0
           and substr(a.goods_name, 2, 6) >= '241001'
     ) a
     left join (
                   select *
                   from dw.dws_sale_buy_course_day
                   where dt = '2024-11-11'
               ) b
     on b.user_id = a.xe_id
         and b.owner_class = a.special_id
;

drop table if exists summary_v1_zm;
create temporary table summary_v1_zm as
select a.member_id
     , xe_id
     , unionid
     , special_id
     , goods_name
     , corp_userid
     , sales_name
     , department
     , user_group
     , pay_num
     , sum(`if`(b.td_role = 'boter', b.num, 0)) boter_chat_num
     , sum(`if`(b.td_role = 'user', b.num, 0))  user_chat_num
from user1_1 a
     left join talk1_1 b
     on a.unionid = b.ex_unionid
         and a.corp_userid = b.userid
         and b.dt <=  date_add(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2))),5)
group by a.member_id
       , xe_id
       , unionid
       , special_id
       , goods_name
       , corp_userid
       , sales_name
       , department
       , user_group
       , pay_num
;

select *
from summary_v1_zm
;