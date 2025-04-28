SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;
set hive.execution.engine=tez;

drop table if exists order1;
create temporary table if not exists order1 as
select xo.*, row_number() over (partition by member_id,pt.conversion_stage order by xo.pay_time asc) as rnum
from dwd.dwd_xiaoe_order_dt xo
     left join dw.tdlive_xiaoe_class xc
     on xc.resource_id = xo.special_id
     left join dim.dim_crm_product_types pt
     on xc.type = pt.id
where xo.dt = '2025-04-26'
  and pt.business = 'appcafhwq5q8671'
  and xo.conversion_stage in ('二转', '三转', '四转') -- 直接用处理后的订单表中的转化阶段，太极课无问题
;

drop table if exists order2;
create temporary table if not exists order2 as
select member_id
     , sum(if(conversion_stage = '二转', order_coefficient, 0)) as lv2_pay_num
     , sum(if(conversion_stage = '三转', order_coefficient, 0)) as lv3_pay_num
     , sum(if(conversion_stage = '四转', 1, 0))                 as lv4_pay_num --处理后的订单表中，四转课的订单系数为0，手动设为1
from order1
where rnum = 1 -- 只取二三四转的第一笔订单
group by member_id
;


drop table if exists user_mark1;
create temporary table if not exists user_mark1 as
select *, row_number() over (partition by member_id order by created_at asc) as rnum -- 用来判断第一笔一转订单对应的期次
from dw.dws_sale_camping_user_day
where dt = '2025-04-26'
  and member_status = 1
  and sales_id > 0
  and trade_state in ('SUCCESS', 'PREPARE')
  and goods_name rlike '武当秘传太极'
  and pay_num > 0
;

drop table if exists user_mark2;
create temporary table if not exists user_mark2 as
select a.*, nvl(b.rnum, 0) as mark
from dw.dws_sale_camping_user_day a
     left join user_mark1 b
     on a.member_id = b.member_id
         and a.goods_name = b.goods_name
where a.dt = '2025-04-26'
  and a.member_status = 1
  and a.sales_id > 0
  and a.trade_state in ('SUCCESS', 'PREPARE')
  and a.goods_name rlike '武当秘传太极'
;

select a.goods_name
     , a.ad_department
     , a.platform_name
     , a.pos
     , count(1)                                                                                  as user_num
     , sum(if(a.mark = 1 and a.pay_num > 0, a.pay_num, 0))                                       as lv1_pay_num
     , sum(if(a.mark = 1 and b.lv2_pay_num > 0 and b.lv2_pay_num is not null, b.lv2_pay_num, 0)) as lv2_pay_num
     , sum(if(a.mark = 1 and b.lv3_pay_num > 0 and b.lv3_pay_num is not null, b.lv3_pay_num, 0)) as lv3_pay_num
     , sum(if(a.mark = 1 and b.lv4_pay_num > 0 and b.lv4_pay_num is not null, b.lv4_pay_num, 0)) as lv4_pay_num
from user_mark2 a
     left join order2 b
     on a.member_id = b.member_id
group by a.goods_name
       , a.ad_department
       , a.platform_name
       , a.pos
;