select *
from dw.dwd_xt_user
where dt = '2024-11-17'
and goods_name rlike '241111期.*太极'
and pos = '腾讯视频号直播付费流'
and member_status = 1
and trade_state in ('SUCCESS','PREPARE')
and sales_id > 0