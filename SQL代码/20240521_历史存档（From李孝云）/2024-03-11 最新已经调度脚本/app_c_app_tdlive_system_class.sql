set mapred.job.name="c_app_tdlive_system_class#${datebuf}"
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_tdlive_system_class
(
    d_date         string COMMENT '时间',
    grouptype      string COMMENT '分组类型',
    goods_names    string COMMENT '期次',
    name           string COMMENT '班主任',
    paid_uv        int COMMENT '付费学员数',
    valid_uv       int COMMENT '有效学员数=付费学员-退费学员-延期到其他期次开课+延期到本期次开课',
    wx_add_uv      int COMMENT '添加微信学员数',
    follow_up_uv   int COMMENT '首通学员数',
    follow_up_rate float COMMENT '首通率=首通学员数/有效学员数(%)',
    postpone_uv    int COMMENT '已延期学员数',
--postpone_open_uv        int    COMMENT '已开课延期学员数',
--postpone_unopened_uv    int    COMMENT '未开课延期学员数=已延期学员数-已开课延期学员数',
--postpone_return         int    COMMENT '退费且已延期学员数',
    postpone_rate  float COMMENT '延期率=已延期学员数/有效学员数(%)',
    refund_uv      int COMMENT '退款学员数',
    refund_rate    float COMMENT '退款率=退费学员/有效学员(%)'

)
    COMMENT '古典舞-系统课各班主任业务数据报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_tdlive_system_class';

set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;


--总付费学员
with tab_1 as (select t2.title
                    , t3.name
                    , count(distinct t4.user_id) user_1
               from dw.tdlive_xiaoe_vip_member t1
                        left join dw.tdlive_xiaoe_class t2
                                  on t1.class_id = t2.id
                        left join dw.tdlive_place_sales t3
                                  on t1.class_sales_id = t3.id
                        left join dw.tdlive_xiaoe_order t4
                                  on t1.xiaoe_order_id = t4.xe_id
               where t4.xe_app_id = 'appkphtrc9e6132'
                 and t4.order_state IN (1, 10, 11)
                 and t4.xiaoe_order_type <> '开放API导入订单'
                 and t4.price > 0
                 and t4.resource_type = 8
                 and t3.level = 7
                 and t2.title is not null
                 and t2.title <> ''
                 and t2.title not like '%测试%'
               group by t2.title, t3.name)

--付费学员(分日期)
   , tab_2 as (select to_date(t1.pay_time)       dt
                    , t2.title
                    , t3.name
                    , count(distinct t4.user_id) user_2
               from dw.tdlive_xiaoe_vip_member t1
                        left join dw.tdlive_xiaoe_class t2
                                  on t1.class_id = t2.id
                        left join dw.tdlive_place_sales t3
                                  on t1.class_sales_id = t3.id
                        left join dw.tdlive_xiaoe_order t4
                                  on t1.xiaoe_order_id = t4.xe_id
               where t4.xe_app_id = 'appkphtrc9e6132'
                 and t4.order_state IN (1, 10, 11)
                 and t4.xiaoe_order_type <> '开放API导入订单'
                 and t4.price > 0
                 and t4.resource_type = 8
                 and t3.level = 7
                 and t2.title is not null
                 and t2.title <> ''
                 and t2.title not like '%测试%'
               group by to_date(t1.pay_time), t2.title, t3.name
               having dt is not null)

--退费学员数
   , tab_3 as (select to_date(t4.refund_created_at)                                                       dt
                    , t2.title
                    , t3.name
                    , count(distinct if(t4.order_state IN (10, 11) AND t4.refund_money <> 4000, t4.user_id,
                                        null))                                                            user_3 ---退费学员数
               from dw.tdlive_xiaoe_vip_member t1
                        left join dw.tdlive_xiaoe_class t2
                                  on t1.class_id = t2.id

                        left join dw.tdlive_place_sales t3
                                  on t1.class_sales_id = t3.id

                        left join dw.tdlive_xiaoe_order t4
                                  on t1.xiaoe_order_id = t4.xe_id

               where t4.xiaoe_order_type <> '开放API导入订单'
                 and t4.price > 0
                 and t4.resource_type = 8
                 and t4.xe_app_id = 'appkphtrc9e6132'
                 and t3.level = 7
                 and t2.title is not null
                 and t2.title <> ''
                 and t2.title not like '%测试%'
               group by to_date(t4.refund_created_at)
                      , t2.title
                      , t3.name
               HAVING dt IS NOT NULL)

--已延期学员数
   , tab_4 as
    (select to_date(t4.created_at)                                           dt
          , t2.title
          , t3.name
          , count(distinct if(t4.member_id is not null, t4.member_id, null)) user_4 ---已延期学员
     from dw.tdlive_xiaoe_vip_member t1

              left join dw.tdlive_xiaoe_class t2
                        on t1.class_id = t2.id

              left join dw.tdlive_place_sales t3
                        on t1.class_sales_id = t3.id

              left join dw.tdlive_crm_vip_apply_delay t4
                        on t1.xiaoe_member_id = t4.member_id

              left join dw.tdlive_xiaoe_member t5
                        on t1.xiaoe_member_id = t5.id

              left join dw.tdlive_xiaoe_order t6
                        on t5.xe_id = t6.user_id
     where t6.xiaoe_order_type <> '开放API导入订单'
       and t6.price > 0
       and t6.order_state = 1
       and t6.resource_type = 8
       and t6.xe_app_id = 'appkphtrc9e6132'
       and t3.level = 7
       and t2.title is not null
       and t2.title <> ''
       and t2.title not like '%测试%'
     group by to_date(t4.created_at)
            , t2.title
            , t3.name
     HAVING dt IS NOT NULL)

--购课期次延期到其他期次且已开课
   , tab_5 as
    (select to_date(t4.apply_begin_class_at) dt
          , t2.title
          , t3.name
          , count(distinct if(t4.new_class <> t6.resource_id
                                  and t4.new_class <> ''
            , t4.member_id, null))           user_5---延期到其他期次且已开课

     from dw.tdlive_xiaoe_vip_member t1

              left join dw.tdlive_xiaoe_class t2
                        on t1.class_id = t2.id

              left join dw.tdlive_place_sales t3
                        on t1.class_sales_id = t3.id

              left join dw.tdlive_crm_vip_apply_delay t4
                        on t1.xiaoe_member_id = t4.member_id

              left join dw.tdlive_xiaoe_member t5
                        on t1.xiaoe_member_id = t5.id

              left join dw.tdlive_xiaoe_order t6
                        on t5.xe_id = t6.user_id
     where t6.order_state = 1
       and t6.xiaoe_order_type <> '开放API导入订单'
       and t6.price > 0
       and t6.resource_type = 8
       and t6.xe_app_id = 'appkphtrc9e6132'
       and t3.level = 7
       and t2.title is not null
       and t2.title <> ''
       and t2.title not like '%测试%'
     group by to_date(t4.apply_begin_class_at)
            , t2.title
            , t3.name
     having dt is not null)


--延期到本期次且开课
   , tab_6 as (select to_date(t3.apply_begin_class_at) dt
                    , t5.title
                    , t4.name
                    , count(distinct t3.member_id)     user_6 ---延期到本期次且已开课

               from dw.tdlive_crm_vip_apply_delay t3

                        left join dw.tdlive_place_sales t4
                                  on t3.new_class_sale_id = t4.id

                        left join dw.tdlive_xiaoe_class t5
                                  on t3.new_class = t5.resource_id

                        left join dw.tdlive_xiaoe_order t1
                                  on t3.order_id = t1.id

               where t3.new_class <> ''
                 and t1.order_state = 1
                 and t1.xiaoe_order_type <> '开放API导入订单'
                 and t1.price > 0
                 and t1.resource_type = 8
                 and t1.xe_app_id = 'appkphtrc9e6132'
                 and t4.level = 7
                 and t5.title is not null
                 and t5.title <> ''
                 and t5.title not like '%测试%'
               group by to_date(t3.apply_begin_class_at)
                      , t5.title
                      , t4.name
               having dt is not null)


--加微用户
   , tab_7 as (select to_date(t1.class_wx_created_at)    dt
                    , t2.title
                    , t3.name
                    , count(distinct t1.xiaoe_member_id) user_7
               from dw.tdlive_xiaoe_vip_member t1

                        left join dw.tdlive_xiaoe_class t2
                                  on t1.class_id = t2.id

                        left join dw.tdlive_place_sales t3
                                  on t1.class_sales_id = t3.id

                        left join dw.tdlive_xiaoe_member t5
                                  on t1.xiaoe_member_id = t5.id

                        left join dw.tdlive_xiaoe_order t6
                                  on t5.xe_id = t6.user_id
               where t6.order_state = 1
                 and class_wx_relation_status = 2
                 and t6.xiaoe_order_type <> '开放API导入订单'
                 and t6.price > 0
                 and t6.resource_type = 8
                 and t6.xe_app_id = 'appkphtrc9e6132'
                 and t3.level = 7
                 and t2.title is not null
                 and t2.title <> ''
                 and t2.title not like '%测试%'
               group by to_date(t1.class_wx_created_at)
                      , t2.title
                      , t3.name
               having dt is not null)


--已首通学员
   , tab_8 as (select to_date(addtime)             dt
                    , t2.title
                    , t3.name
                    , count(distinct t4.member_id) user_8
               from dw.tdlive_xiaoe_vip_member t1

                        left join dw.tdlive_xiaoe_class t2
                                  on t1.class_id = t2.id

                        left join dw.tdlive_place_sales t3
                                  on t1.class_sales_id = t3.id

                        left join dw.tdlive_xiaoe_member_follow_up t4
                                  on t1.xiaoe_member_id = t4.member_id

                        left join dw.tdlive_xiaoe_member t5
                                  on t1.xiaoe_member_id = t5.id

                        left join dw.tdlive_xiaoe_order t6
                                  on t5.xe_id = t6.user_id

               where t6.order_state = 1
                 and t4.follow_type = 2
                 and t4.class_step = 0
                 and content is not null
                 and content <> ''
                 and class_wx_relation_status = 2
                 and t6.xiaoe_order_type <> '开放API导入订单'
                 and t6.price > 0
                 and t6.resource_type = 8
                 and t6.xe_app_id = 'appkphtrc9e6132'
                 and t3.level = 7
                 and t2.title is not null
                 and t2.title <> ''
                 and t2.title not like '%测试%'
               group by to_date(addtime)
                      , t2.title
                      , t3.name
               having dt is not null)

   , tab_9 as
    (select dt
          , title
          , name
          , sum(user_2) user_2
          , sum(user_3) user_3
          , sum(user_4) user_4
          , sum(user_5) user_5
          , sum(user_6) user_6
          , sum(user_7) user_7
          , sum(user_8) user_8
     from (select dt
                , title
                , name
                , user_2
                , 0 user_3
                , 0 user_4
                , 0 user_5
                , 0 user_6
                , 0 user_7
                , 0 user_8
           from tab_2

           union all

           select dt
                , title
                , name
                , 0 user_2
                , user_3
                , 0 user_4
                , 0 user_5
                , 0 user_6
                , 0 user_7
                , 0 user_8
           from tab_3

           union all

           select dt
                , title
                , name
                , 0 user_2
                , 0 user_3
                , user_4
                , 0 user_5
                , 0 user_6
                , 0 user_7
                , 0 user_8
           from tab_4

           union all

           select dt
                , title
                , name
                , 0 user_2
                , 0 user_3
                , 0 user_4
                , user_5
                , 0 user_6
                , 0 user_7
                , 0 user_8
           from tab_5

           union all

           select dt
                , title
                , name
                , 0 user_2
                , 0 user_3
                , 0 user_4
                , 0 user_5
                , user_6
                , 0 user_7
                , 0 user_8
           from tab_6

           union all

           select dt
                , title
                , name
                , 0 user_2
                , 0 user_3
                , 0 user_4
                , 0 user_5
                , 0 user_6
                , user_7
                , 0 user_8
           from tab_7

           union all

           select dt
                , title
                , name
                , 0 user_2
                , 0 user_3
                , 0 user_4
                , 0 user_5
                , 0 user_6
                , 0 user_7
                , user_8
           from tab_8) A
     group by dt, title, name
     having dt is not null)


insert
OVERWRITE
table
app.c_app_tdlive_system_class
PARTITION
(
dt = '${datebuf}'
)


select dt
     , case
           when GROUPING__ID = 0 then '分班主任'
           when GROUPING__ID = 1 then '不分班主任汇总'
    end                                                                            grouptype
     , a.title
     , a.name
     , sum(user_1)                                                                 user_1  --总付费学员
     , sum(user_2) - sum(user_3) - sum(user_5) + sum(user_6)                       user_9  --有效学员
     , sum(user_7)                                                                 user_7  --加微学员
     , sum(user_8)                                                                 user_8  --首通学员
     , sum(user_8) * 100 / (sum(user_2) - sum(user_3) - sum(user_5) + sum(user_6)) user_10 --首通率
--,sum(user_2) user_2 --付费学员
     , sum(user_4)                                                                 user_4  --已延期学员
--,sum(user_5) user_5 --购买期次延期到其他期次开课
--,sum(user_6) user_6 --延期到本期次开课
     , sum(user_4) * 100 / (sum(user_2) - sum(user_3) - sum(user_5) + sum(user_6)) user_11 --延期率
     , sum(user_3)                                                                 user_3  --退费学员
     , sum(user_3) * 100 / (sum(user_2) - sum(user_3) - sum(user_5) + sum(user_6)) user_12 --退费率
from tab_9 a
         left join tab_1 b
                   on a.title = b.title and a.name = b.name
where dt is not null
group by dt, a.title, a.name
    grouping sets (( dt, a.title, a.name), ( dt, a.title))
;

dfs -touchz /dw/app/c_app_tdlive_system_class/dt=${datebuf}/_SUCCESS;










