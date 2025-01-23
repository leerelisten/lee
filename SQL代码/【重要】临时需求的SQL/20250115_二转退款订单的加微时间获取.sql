SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;
set hive.execution.engine=tez;
drop table if exists tmp_delay_user;
create temporary table tmp_delay_user as
select t1.member_id, t1.new_class_sale_id, t1.goods_name, ps.name
from (
         select a.*, xs.goods_name, row_number() over (partition by a.member_id order by a.created_at desc) as rnum
         from dw.tdlive_crm_vip_apply_delay a
              left join dw.tdlive_xiaoe_special xs
              on a.new_class = xs.xe_id
         where xs.goods_name rlike '筑基'
         and xs.goods_name rlike '【241010期】|【241020期】|【241031期】|【241113期】|【241128期】|【241213期】|【241218期】|【241228期】'
     ) t1
     left join dw.tdlive_place_sales ps
     on ps.id = t1.new_class_sale_id
where rnum = 1
;
drop table if exists class_user;
create temporary table class_user as
select vm.class_sales_id
       ,vm.xiaoe_member_id
       ,xm.xe_id
       ,vm.class_id
       ,ps.name
     ,xc.resource_id
       ,xc.title
       ,vm.created_at
       ,order_state
        ,delay_status
,class_wx_created_at
from dw.tdlive_xiaoe_vip_member vm
left join dw.tdlive_place_sales ps
on ps.id = vm.class_sales_id
left join dw.tdlive_xiaoe_class xc
on xc.id = vm.class_id
left join dw.tdlive_xiaoe_member xm
on xm.id = vm.xiaoe_member_id
where xc.title like '%筑基营%'
and xc.title rlike '【241010期】|【241020期】|【241031期】|【241113期】|【241128期】|【241213期】|【241218期】|【241228期】'
;
drop table if exists member_info;
create temporary table member_info as
select xo.xe_id as order_id
     , xo.resource_id
     , xs.goods_name
     , xo.user_id as xe_id
     , coalesce(a.new_class_sale_id,cu.class_sales_id) as class_sale_id
     , coalesce(a.name,cu.name) as class_sale_name
     , nvl(pm.unionid,'-') as unionid
from dw.tdlive_xiaoe_order xo
     left join dw.tdlive_xiaoe_special xs
     on xo.resource_id = xs.xe_id
     left join dw.tdlive_xiaoe_member xm
     on xm.xe_id = xo.user_id
     left join dw.tdlive_place_member pm
     on pm.id = xm.id
     left join tmp_delay_user a
     on a.member_id = xm.id
     left join class_user cu
     on cu.xe_id = xo.user_id
     and cu.resource_id = xo.resource_id
where xs.goods_name rlike '筑基'
and xs.goods_name rlike '【241010期】|【241020期】|【241031期】|【241113期】|【241128期】|【241213期】|【241218期】|【241228期】'
and xo.order_state in (10,11)
and xo.price > 100
;

drop table if exists summary1;
create temporary table summary1 as
select m.*,nvl(pc.created_at,'') as created_at
from member_info m
left join dw.tdlive_place_sales ps
on m.class_sale_id = ps.id
left join dw.tdlive_place_contact pc
on m.unionid = pc.ex_unionid
and ps.corp_userid = pc.userid
;

select *
from summary1;