set mapred.job.name="c_app_tdlive_system_renew_v2#${datebuf}"
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_tdlive_system_renew_v2
(
    d_date     string COMMENT '时间',
    grouptype  string COMMENT '分组类型',
    title      string COMMENT '期次',
    types      string COMMENT '班级',
    name       string COMMENT '班主任',
    paid_uv    int COMMENT '付费学员数',
    refund_uv  int COMMENT '退款学员数',
    valid_uv   int COMMENT '有效学员数=付费学员-退生学员-延期到其他期次学员+延期到本期次已开课学员',
    renew_uv   int COMMENT '总续费人头',
    renew_rate float COMMENT '累计续生率=总续费人头/有效学员数(%)'
)
    COMMENT '古典舞-系统课各班级续费数据报表_v2(日期分区)'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_tdlive_system_renew_v2';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;


--其他期次延期到本期次且已开课
with tab_1 AS
    (select to_date(t3.apply_begin_class_at) dt
          , t5.title
          , case
                when t5.type = 2 then '试学班'
                when t5.type IN (3, 4) then '系统班'
                when t5.type = 5 then '高徒班'
            end                              types
          , t4.name
          , count(distinct t3.member_id)     user_1 ---延期到本期次且已开课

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
            , case
                  when t5.type = 2 then '试学班'
                  when t5.type IN (3, 4) then '系统班'
                  when t5.type = 5 then '高徒班'
         end
            , t4.name)

--购课期次延期至其他期次且已开课
   , tab_2 AS
    (select to_date(apply_begin_class_at) dt
          , t2.title
          , case
                when t2.type = 2 then '试学班'
                when t2.type IN (3, 4) then '系统班'
                when t2.type = 5 then '高徒班'
            end                           types
          , t3.name
          , count(distinct if(t4.new_class <> t6.resource_id
                                  and t4.new_class <> ''
            , t4.member_id, null))        user_2---延期到其他期次且已开课

     from dw.tdlive_xiaoe_vip_member t1

              left join dw.tdlive_xiaoe_class t2
                        on t1.class_id = t2.id

              left join dw.tdlive_place_sales t3
                        on t1.class_sales_id = t3.id

              left join dw.tdlive_crm_vip_apply_delay t4
                        on t1.xiaoe_member_id = t4.member_id

              left join dw.tdlive_xiaoe_order t6
                        on t4.order_id = t6.id
     where t6.order_state = 1
       and t6.xiaoe_order_type <> '开放API导入订单'
       and t6.price > 0
       and t6.resource_type = 8
       and t6.xe_app_id = 'appkphtrc9e6132'
       and t3.level = 7
       and t2.title is not null
       and t2.title <> ''
       and t2.title not like '%测试%'
     group by to_date(apply_begin_class_at)
            , t2.title
            , case
                  when t2.type = 2 then '试学班'
                  when t2.type IN (3, 4) then '系统班'
                  when t2.type = 5 then '高徒班'
         end
            , t3.name)


--付费学员
   , tab_3 AS
    (select to_date(t4.pay_time)       dt
          , t2.title
          , case
                when t2.type = 2 then '试学班'
                when t2.type IN (3, 4) then '系统班'
                when t2.type = 5 then '高徒班'
            end                        types
          , t3.name
          , count(distinct t4.user_id) user_3 --付费学员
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
       and to_date(t4.pay_time) is not null
     group by to_date(t4.pay_time), t2.title,
              case
                  when t2.type = 2 then '试学班'
                  when t2.type IN (3, 4) then '系统班'
                  when t2.type = 5 then '高徒班'
                  end, t3.name)

--退费学员
   , tab_4 AS
    (select to_date(t4.refund_created_at) dt
          , t2.title
          , case
                when t2.type = 2 then '试学班'
                when t2.type IN (3, 4) then '系统班'
                when t2.type = 5 then '高徒班'
            end                           types
          , t3.name
          , count(distinct t4.user_id)    user_4--退费学员
     from dw.tdlive_xiaoe_vip_member t1
              left join dw.tdlive_xiaoe_class t2
                        on t1.class_id = t2.id
              left join dw.tdlive_place_sales t3
                        on t1.class_sales_id = t3.id
              left join dw.tdlive_xiaoe_order t4
                        on t1.xiaoe_order_id = t4.xe_id
     where t4.xe_app_id = 'appkphtrc9e6132'
       and t4.order_state IN (10, 11)
       and t4.refund_money <> 4000
       and t4.xiaoe_order_type <> '开放API导入订单'
       and t4.price > 0
       and t4.resource_type = 8
       and t3.level = 7
       and t2.title is not null
       and t2.title <> ''
       and t2.title not like '%测试%'
       and to_date(t4.refund_created_at) is not null
     group by to_date(t4.refund_created_at), t2.title,
              case
                  when t2.type = 2 then '试学班'
                  when t2.type IN (3, 4) then '系统班'
                  when t2.type = 5 then '高徒班'
                  end, t3.name)


--续费高徒班学员数
   , tab_5 AS (select dt
                    , title
                    , '系统班'                  types
                    , name
                    , count(distinct B.user_id) user_5
               from (select t2.title
                          , t3.name
                          , t4.user_id
                     from dw.tdlive_xiaoe_vip_member t1
                              left join dw.tdlive_xiaoe_class t2
                                        on t1.class_id = t2.id

                              left join dw.tdlive_place_sales t3
                                        on t1.class_sales_id = t3.id

                              left join dw.tdlive_xiaoe_order t4
                                        on t1.xiaoe_order_id = t4.xe_id
                     where t4.xiaoe_order_type <> '开放API导入订单'
                       and t4.order_state IN (1, 10, 11)
                       and t4.price > 0
                       and t4.resource_type = 8
                       and t4.xe_app_id = 'appkphtrc9e6132'
                       and t3.level = 7
                       and t2.title is not null
                       and t2.title <> ''
                       and t2.title not like '%测试%'
                       and t2.type IN (3, 4)
                     group by t2.title, t3.name, t4.user_id) A
                        left join
                    (select to_date(t1.pay_time) dt
                          , t1.user_id
                     from dw.tdlive_xiaoe_order t1
                              left join dw.tdlive_xiaoe_class t2
                                        on t1.resource_id = t2.resource_id
                     where t1.xiaoe_order_type <> '开放API导入订单'
                       and t1.order_state = 1
                       and t1.price > 0
                       and t1.resource_type = 8
                       and t1.xe_app_id = 'appkphtrc9e6132'
                       and t2.type = 5
                     group by to_date(t1.pay_time)
                            , t1.user_id) B
                    on A.user_id = B.user_id
               where dt is not null
               group by dt, title, name)


--续费系统班学员数
   , tab_6 AS (select dt
                    , title
                    , '试学班'                  types
                    , name
                    , count(distinct B.user_id) user_6
               from (select t2.title
                          , t3.name
                          , t4.user_id
                     from dw.tdlive_xiaoe_vip_member t1
                              left join dw.tdlive_xiaoe_class t2
                                        on t1.class_id = t2.id

                              left join dw.tdlive_place_sales t3
                                        on t1.class_sales_id = t3.id

                              left join dw.tdlive_xiaoe_order t4
                                        on t1.xiaoe_order_id = t4.xe_id
                     where t4.xiaoe_order_type <> '开放API导入订单'
                       and t4.order_state IN (1, 10, 11)
                       and t4.price > 0
                       and t4.resource_type = 8
                       and t4.xe_app_id = 'appkphtrc9e6132'
                       and t3.level = 7
                       and t2.title is not null
                       and t2.title <> ''
                       and t2.title not like '%测试%'
                       and t2.type = 2
                     group by t2.title, t3.name, t4.user_id) A
                        left join
                    (select to_date(t1.pay_time) dt
                          , t1.user_id
                     from dw.tdlive_xiaoe_order t1
                              left join dw.tdlive_xiaoe_class t2
                                        on t1.resource_id = t2.resource_id
                     where t1.xiaoe_order_type <> '开放API导入订单'
                       and t1.order_state = 1
                       and t1.price > 0
                       and t1.resource_type = 8
                       and t1.xe_app_id = 'appkphtrc9e6132'
                       and t2.type = 4
                     group by to_date(t1.pay_time)
                            , t1.user_id) B
                    on A.user_id = B.user_id
               where dt is not null
               group by dt, title, name)

insert
OVERWRITE
table
app.c_app_tdlive_system_renew_v2
PARTITION
(
dt = '${datebuf}'
)


select dt
     , case
           when GROUPING__ID = 0 then '分班主任'
           when GROUPING__ID = 1 then '不分班主任汇总'
    end                                                                  grouptype
     , title
     , types
     , name
     , sum(user_3)                                                       user_3 ---付费学员
     , sum(user_4)                                                       user_4 ---退款学员
--,sum(user_5) user_5  ---续费高徒班
--,sum(user_6) user_6  ---续费系统班
--,sum(user_1) user_1  ---延期到本期次
--,sum(user_2) user_2  ---延期到其他期次
     , sum(user_3) - sum(user_4) - sum(user_2) + sum(user_1)             user_7 --有效学员
     , sum(case
               when types = '试学班' then user_6
               when types = '系统班' then user_5
    end)                                                                 user_8 ---总续费人头
     , sum(case
               when types = '试学班' then user_6
               when types = '系统班' then user_5
    end) * 100 / (sum(user_3) - sum(user_4) - sum(user_2) + sum(user_1)) user_9
from (select dt
           , title
           , types
           , name
           , user_1
           , 0 user_2
           , 0 user_3
           , 0 user_4
           , 0 user_5
           , 0 user_6
      from tab_1

      union all

      select dt
           , title
           , types
           , name
           , 0 user_1
           , user_2
           , 0 user_3
           , 0 user_4
           , 0 user_5
           , 0 user_6
      from tab_2

      union all

      select dt
           , title
           , types
           , name
           , 0 user_1
           , 0 user_2
           , user_3
           , 0 user_4
           , 0 user_5
           , 0 user_6
      from tab_3

      union all

      select dt
           , title
           , types
           , name
           , 0 user_1
           , 0 user_2
           , 0 user_3
           , user_4
           , 0 user_5
           , 0 user_6
      from tab_4

      union all

      select dt
           , title
           , types
           , name
           , 0 user_1
           , 0 user_2
           , 0 user_3
           , 0 user_4
           , user_5
           , 0 user_6
      from tab_5

      union all

      select dt
           , title
           , types
           , name
           , 0 user_1
           , 0 user_2
           , 0 user_3
           , 0 user_4
           , 0 user_5
           , user_6
      from tab_6) T
where dt is not null
group by dt, title, types, name
    grouping sets (( dt, title, types, name), ( dt, title, types));

dfs -touchz /dw/app/c_app_tdlive_system_renew_v2/dt=${datebuf}/_SUCCESS;