select *
from dw.dwd_xt_user
where dt = '2024-11-17'
and h5_id in (722,265)
and member_status = 1
and sales_id > 0
and trade_state in ('SUCCESS','PREPARE')
and to_date(created_at) = '2024-11-17'
;

select *
from dw.dwd_xt_user
where dt = '2024-11-17'
  and member_id in (2124406, 2100058)
;

select *
from dw.tdlive_place_order_dt
where dt = '2024-11-17'
and member_id in (2124406, 2100058)
-- and to_date(created_at) = '2024-11-17'