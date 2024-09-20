select xm.id, xm.gender
# select xm.id,xs.goods_name,xm.platform
from tdlive.xiaoe_member xm
     left join tdlive.xiaoe_special xs
     on xm.special_id = xs.xe_id
where goods_name like '%武当秘传太极%'
and goods_name >= '【240522期】'
# and h5_id in ('43','69','70','71','72')
;

SELECT t.*
        FROM tdlive.place_contact t
;

SELECT t.*
        FROM tdlive.place_sales t
# where t.corp_userid = 'XiaoTang989806'
where id = '803' or t.corp_userid = 'XiaoTang989806'