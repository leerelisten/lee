set mapred.job.name="c_app_course_teacher_new#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_teacher_new
(
    d_date            string comment '日期',
    d_cat             string comment '品类',
    goods_name        string comment '专栏',
    goods_name_period string comment '期次',
    d_name            string comment '老师名称',
    cnt_1             int comment '支付成功人数',
    cnt_2             float comment '成功支付金额',
    cnt_3             int comment '退款人数',
    cnt_4             float comment '退款金额',
    cnt_5             int comment '延期人数',
    cnt_6             int comment '延期流出人数',
    cnt_7             int comment '延期流入人数',
    cnt_8             int comment '太极续费人数',
    cnt_9             float comment '太极续费金额',
    cnt_10            int comment '古典舞续费人数',
    cnt_11            float comment '古典舞续费金额'
)
    COMMENT '培训主题数仓-app层-用户画像(含未填写)'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_teacher_new';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;


set hive.execution.engine=tez; ----当前上课学员情况

with tab_1 as (select case
                          when t0.xe_app_id = 'appcafhwq5q8671' then '太极'
                          when t0.xe_app_id = 'appkphtrc9e6132' then '古典舞'
                          else '其他' end                                                                cat
                    , t3.title
                    , split(split(t3.title, '】')[0], '【')[1]                                             goods_name_period ---期次
                    , t4.name
--,case when t2.order_state IN(1,10,11) and t2.resource_type IN (6, 8) then t2.price
--end  price
                    , count(distinct if(t2.order_state IN (1, 10, 11) and t2.resource_type IN (6, 8),
                                        t0.xiaoe_member_id, null))                                       cnt_1
                    , sum(if(t2.order_state IN (1, 10, 11) and t2.resource_type IN (6, 8), t2.price, 0)) cnt_2
                    , count(distinct if(t2.order_state IN (10, 11) and t2.resource_type IN (6, 8),
                                        t0.xiaoe_member_id, null))                                       cnt_3
                    , sum(if(t2.order_state IN (10, 11) and t2.resource_type IN (6, 8), t2.price, 0))    cnt_4
               from dw.tdlive_xiaoe_vip_member t0
                        left join dw.tdlive_xiaoe_member t1
                                  on t0.xiaoe_member_id = t1.id
                        left join dw.tdlive_xiaoe_order t2
                                  on t1.xe_id = t2.user_id
                        left join dw.tdlive_xiaoe_class t3
                                  on t0.class_id = t3.id
                        left join dw.tdlive_place_sales t4
                                  on t0.class_sales_id = t4.id
               where --t3.title='【231226期】迪迪老师·零基础·古典舞系统课'
                   t2.xiaoe_order_type != '开放API导入订单'
                 and t2.price > 0
               group by case
                            when t0.xe_app_id = 'appcafhwq5q8671' then '太极'
                            when t0.xe_app_id = 'appkphtrc9e6132' then '古典舞'
                            else '其他' end
                      , t3.title
                      , split(split(t3.title, '】')[0], '【')[1]
                      , t4.name
--,case when t2.order_state IN(1,10,11) and t2.resource_type IN (6, 8) then t2.price
--end
)


---太极续费

   , tab_4 as (select t2.title, t1.order_state, t1.price, t3.id
               from dw.tdlive_xiaoe_order t1
                        left join dw.tdlive_xiaoe_class t2
                                  on t1.resource_id = t2.resource_id
                        LEFT JOIN dw.tdlive_xiaoe_member t3
                                  ON t1.user_id = t3.xe_id
               where t1.xiaoe_order_type != '开放API导入订单'
                 and t1.price > 0
                 and (t2.title like '%42天%' OR t2.title like '%56天%')
                 and t2.title not like '%测试%'
                 and t1.order_state IN (1, 10, 11)
               group by t2.title, t1.order_state, t1.price, t3.id)

   , tab_5 as (select case
                          when t1.xe_app_id = 'appcafhwq5q8671' then '太极'
                          when t1.xe_app_id = 'appkphtrc9e6132' then '古典舞'
                          else '其他' end               cat
                    , t2.title
                    , t3.name
                    --,t4.price
                    , count(distinct case
                                         when t2.title like '%28天%' then
                                             case when t5.title like '%42天%' then t5.id else null end
                                         when t2.title like '%42天%' then
                                             case when t5.title like '%56天%' then t5.id else null end
                                         else null end) cnt_2
                    , sum(case
                              when t2.title like '%28天%' then
                                  case when t5.title like '%42天%' then t5.price else 0 end
                              when t2.title like '%42天%' then
                                  case when t5.title like '%56天%' then t5.price else 0 end
                              else 0 end)               sum_1
               from dw.tdlive_xiaoe_vip_member t1
                        left join dw.tdlive_xiaoe_class t2
                                  on t1.class_id = t2.id
                        left join dw.tdlive_place_sales t3
                                  on t1.class_sales_id = t3.id
                        left join dw.tdlive_xiaoe_order t4
                                  on t1.xiaoe_order_id = t4.xe_id
                        left join tab_4 t5
                                  on t1.xiaoe_member_id = t5.id and t4.price < t5.price
               where --t2.title='【231018期】【武当秘传】28天舒气润腑・养生太极筑基营'
                   t4.order_state IN (1, 10, 11)
                 and t4.price > 0
                 and t4.xiaoe_order_type != '开放API导入订单'
               group by case
                            when t1.xe_app_id = 'appcafhwq5q8671' then '太极'
                            when t1.xe_app_id = 'appkphtrc9e6132' then '古典舞'
                            else '其他' end, t2.title, t3.name--,t4.price
)


--古典舞续费
   , tab_6 as (select case
                          when t1.xe_app_id = 'appcafhwq5q8671' then '太极'
                          when t1.xe_app_id = 'appkphtrc9e6132' then '古典舞'
                          else '其他' end               cat
                    , t2.title
                    , t3.name
                    --,t4.price
                    , count(distinct case
                                         when t2.title like '%试学课%' then
                                             case when t5.type = 4 then t5.id else null end
                                         when t2.title like '%系统课%' then
                                             case when t5.type = 5 then t5.id else null end
                                         else null end) cnt_1
                    , sum(case
                              when t2.title like '%试学课%' then
                                  case when t5.type = 4 then t5.price else 0 end
                              when t2.title like '%系统课%' then
                                  case when t5.type = 5 then t5.price else 0 end
                              else 0 end)               sum_1
               from dw.tdlive_xiaoe_vip_member t1
                        left join dw.tdlive_xiaoe_class t2
                                  on t1.class_id = t2.id
                        left join dw.tdlive_place_sales t3
                                  on t1.class_sales_id = t3.id
                        left join dw.tdlive_xiaoe_order t4
                                  on t1.xiaoe_order_id = t4.xe_id
                        left join (select t2.title, t2.type, t1.price, t3.id
                                   from dw.tdlive_xiaoe_order t1
                                            left join dw.tdlive_xiaoe_class t2
                                                      on t1.resource_id = t2.resource_id
                                            LEFT JOIN dw.tdlive_xiaoe_member t3
                                                      ON t1.user_id = t3.xe_id
                                   where t1.xiaoe_order_type != '开放API导入订单'
                                     and t1.price > 0
                                     and t2.type IN (4, 5)
                                     and t2.title not like '%测试%'
                                     and t1.order_state IN (1, 10, 11)
                                   group by t2.title, t2.type, t1.price, t3.id) t5
                                  on t1.xiaoe_member_id = t5.id
               where t4.order_state IN (1, 10, 11)
                 and t4.price > 0
                 and t4.xiaoe_order_type != '开放API导入订单'
               --and t2.title='【230426期】迪迪老师·零基础·古典舞系统课'
               group by case
                            when t1.xe_app_id = 'appcafhwq5q8671' then '太极'
                            when t1.xe_app_id = 'appkphtrc9e6132' then '古典舞'
                            else '其他' end, t2.title, t3.name--,t4.price


)


   , tab_2 as ( ---申请延期期次对应情况
    select case
               when t2.xe_app_id = 'appcafhwq5q8671' then '太极'
               when t2.xe_app_id = 'appkphtrc9e6132' then '古典舞'
               else '其他' end                                        cat
         , case
               when t1.apply_type = 1 then t6.goods_name
               when t1.apply_type = 2 then t4.goods_name end          goods_name
         , t5.name
--,case when t3.order_state IN(1,10,11) and t3.resource_type IN (6, 8) then t3.price
--end  price
         , count(distinct t1.member_id)                               cnt_1
         , count(distinct if(t1.new_class <> '', t1.member_id, null)) cnt_2
    from dw.tdlive_crm_vip_apply_delay t1
             left join dw.tdlive_xiaoe_member t2
                       on t1.member_id = t2.id
             left join dw.tdlive_xiaoe_order t3
                       on t2.xe_id = t3.user_id
             left join dw.tdlive_xiaoe_special t4
                       on t1.curr_class = t4.xe_id
             left join dw.tdlive_place_sales t5
                       on t1.curr_class_sale_id = t5.id
             left join dw.tdlive_xiaoe_special t6
                       on t3.resource_id = t6.xe_id
    where t3.order_state = 1
      and t3.price > 0
    --and case when t1.apply_type=1 then t6.goods_name
    -- when t1.apply_type=2 then t4.goods_name end ='【231226期】迪迪老师·零基础·古典舞系统课'
    group by case
                 when t2.xe_app_id = 'appcafhwq5q8671' then '太极'
                 when t2.xe_app_id = 'appkphtrc9e6132' then '古典舞'
                 else '其他' end
           , case
                 when t1.apply_type = 1 then t6.goods_name
                 when t1.apply_type = 2 then t4.goods_name end
           , t5.name
--,case when t3.order_state IN(1,10,11) and t3.resource_type IN (6, 8) then t3.price
--end
)


   ----申请延期且已开课对应情况
   , tab_3 as (select case
                          when t2.xe_app_id = 'appcafhwq5q8671' then '太极'
                          when t2.xe_app_id = 'appkphtrc9e6132' then '古典舞'
                          else '其他' end          cat
                    , t4.goods_name
                    , t5.name
                    --,case when t3.order_state IN(1,10,11) and t3.resource_type IN (6, 8) then t3.price end price
                    , count(distinct t1.member_id) cnt_1
               from dw.tdlive_crm_vip_apply_delay t1
                        left join dw.tdlive_xiaoe_member t2
                                  on t1.member_id = t2.id
                        left join dw.tdlive_xiaoe_order t3
                                  on t2.xe_id = t3.user_id
                        left join dw.tdlive_xiaoe_special t4
                                  on t1.new_class = t4.xe_id
                        left join dw.tdlive_place_sales t5
                                  on t1.new_class_sale_id = t5.id
               where t3.order_state = 1
                 and t3.price > 0
               --and t4.goods_name='【231226期】迪迪老师·零基础·古典舞系统课'
               group by case
                            when t2.xe_app_id = 'appcafhwq5q8671' then '太极'
                            when t2.xe_app_id = 'appkphtrc9e6132' then '古典舞'
                            else '其他' end
                      , t4.goods_name
                      , t5.name
    --,case when t3.order_state IN(1,10,11) and t3.resource_type IN (6, 8) then t3.price end
)

INSERT
OVERWRITE
TABLE
app.c_app_course_teacher_new
PARTITION
(
dt = '${datebuf}'
)

select '${datebuf}'
     , t1.cat
     , t1.title
     , t1.goods_name_period
     , t1.name--,t1.price
     , nvl(sum(t1.cnt_1), 0) cn_1
     , nvl(sum(t1.cnt_2), 0) cn_2
     , nvl(sum(t1.cnt_3), 0) cn_3
     , nvl(sum(t1.cnt_4), 0) cn_4
     , nvl(sum(t2.cnt_1), 0) cn_5
     , nvl(sum(t2.cnt_2), 0) cn_6
     , nvl(sum(t3.cnt_1), 0) cn_7
     , nvl(sum(t5.cnt_2), 0) cn_8
     , nvl(sum(t5.sum_1), 0) cn_9
     , nvl(sum(t6.cnt_1), 0) cn_10
     , nvl(sum(t6.sum_1), 0) cn_11
from tab_1 t1
         left join tab_2 t2
                   on t1.cat = t2.cat and t1.title = t2.goods_name and t1.name = t2.name --and t1.price =t2.price
         left join tab_3 t3 --
                   on t1.cat = t3.cat and t1.title = t3.goods_name and t1.name = t3.name --and t1.price =t3.price
         left join tab_5 t5
                   on t1.cat = t5.cat and t1.title = t5.title and t1.name = t5.name --and t1.price =t5.price
         left join tab_6 t6 --
                   on t1.cat = t6.cat and t1.title = t6.title and t1.name = t6.name --and t1.price =t6.price
---where t1.title IN('【230426期】迪迪老师·零基础·古典舞系统课'
--,'【231018期】【武当秘传】28天舒气润腑・养生太极筑基营')
group by t1.cat, t1.title, t1.goods_name_period, t1.name;

dfs -touchz /dw/app/c_app_course_teacher_new/dt=${datebuf}/_SUCCESS;



















