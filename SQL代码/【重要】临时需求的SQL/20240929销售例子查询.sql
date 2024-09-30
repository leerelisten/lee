with users as
         (select *
          from dw.dwd_xt_user
          where dt = '2024-09-28'
            and member_status = 1
            and trade_state in ('SUCCESS', 'PREPARE')
            and sales_id > 0
            and substr(goods_name,2,6) >= '240827'
            and substr(goods_name,2,6) <= '240922'
          )
select goods_name
     ,department
     ,user_group
     ,split(regexp_replace(trim(sales_name),'[0-9号]|[0-9]',''),'（')[0] as sales_name
     ,count(*) as user_num
from users
group by goods_name
       ,department
       ,user_group
       ,split(regexp_replace(trim(sales_name),'[0-9号]|[0-9]',''),'（')[0]
having  count(*) >= 40
;