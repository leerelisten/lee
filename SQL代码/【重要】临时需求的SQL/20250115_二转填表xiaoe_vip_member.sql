SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;
set hive.execution.engine = tez;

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
and xc.title rlike '【250424期】'
;