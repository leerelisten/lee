select case a.message_mood
           when 'B_00' then '疑问类'
           when 'B_01' then '感受类'
           when 'B_02' then '提交作业类'
           when 'B_03' then '简单回复类'
           when 'B_04' then '销售扩需类' end as chat_type
     , a.userid
     , a.customer_exuserid
     , a.message_id
     , a.content
     , a.send_at
     , a.created_at
     , a.updated_at
     , b.remark
     , b.tags
from dw.tdlive_crm_chat_message_mood a
     left join dw.tdlive_place_contact b
     on a.customer_exuserid = b.ex_userid
         and a.userid = b.userid
where to_date(a.send_at) = '2024-11-17'
;

select a.goods_name, b.corp_userid, c.ex_userid
from dw.dwd_xt_user as a
     left join dw.tdlive_place_sales as b
     on a.sales_id = b.id
     left join dw.tdlive_place_contact c
     on b.corp_userid = c.userid
         and a.unionid = c.ex_unionid
where a.dt = '2024-11-17'
  and to_date(a.created_at) >= '2024-11-01'
  and a.sales_id > 0
  and a.member_status = 1
  and a.trade_state in ('SUCCESS', 'PREPARE')
limit 100
;