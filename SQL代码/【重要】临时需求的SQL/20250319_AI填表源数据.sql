SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;
set hive.execution.engine=tez;



select a.goods_name
     , regexp_replace(a.sales_name, '[a-zA-Z0-9]', '') as sales_name_1
     , nvl(b.type, '人工')                             as type
     , case
           when a.platform_name rlike '腾讯' then '腾讯'
           when a.platform_name rlike '抖音|头条' then '抖音'
           when a.platform_name rlike '太极APP' then '创新'
           else '其他' end                             as platform
     , sum(a.user_num)                                 as user_num
     , sum(cost_real)                                  as cost_real
     , sum(pay_sum_d4)                                 as pay_sum_d4
from app.c_app_course_period_sale_deliver_dashboard a
     left join (
                   select id
                        , name
                        , xe_app_id
                        , speical_id
                        , goods_name
                        , cat
                        , corp_userid
                        , ai_version
                        , sales_id
                        , regexp_replace(sales_name, '[a-zA-Z0-9]', '') as sales_name
                        , corp_id
                        , corp_name
                        , crm_sale_name
                        , case ai_version
                              when 1 then 'A2'
                              when 7 then 'A2'
                              when 3 then 'A1'
                              when 6 then 'B'
                              else '' end                               as type
                   from dws.dws_ai_sales_dt
                   where dt = '2025-03-18'
                     and goods_name rlike '武当秘传太极养生功•5天训练营'
                     and substr(goods_name, 2, 6) >= '250315'
               ) b
     on regexp_replace(a.sales_name, '[a-zA-Z0-9]', '') = b.sales_name
         and a.goods_name = b.goods_name
where a.dt = '2025-03-18'
  and a.grouptype rlike '9_海内外x期次x品'
  and a.goods_name rlike '武当秘传太极养生功•5天训练营'
  and substr(a.goods_name, 2, 6) >= '250315'
  and regexp_replace(a.sales_name, '[a-zA-Z0-9]', '') not rlike '汇总'
group by a.goods_name
       , regexp_replace(a.sales_name, '[a-zA-Z0-9]', '')
       , nvl(b.type, '人工')
       , case
             when a.platform_name rlike '腾讯' then '腾讯'
             when a.platform_name rlike '抖音|头条' then '抖音'
             when a.platform_name rlike '太极APP' then '创新'
             else '其他' end
             ;