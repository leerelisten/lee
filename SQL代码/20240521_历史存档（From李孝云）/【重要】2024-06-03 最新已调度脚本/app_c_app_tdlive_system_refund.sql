set mapred.job.name="c_app_tdlive_system_refund#${datebuf}"
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_tdlive_system_refund
(
    d_date           string COMMENT '时间',
    grouptype        string COMMENT '分组类型',
    goods_names      string COMMENT '期次',
    types            string COMMENT '班级',
    name             string COMMENT '班主任',
    paid_uv          int COMMENT '付费学员数',
    refund_uv        int COMMENT '退款学员数',
    refund_rate      float COMMENT '退款学员占比=退款学员数/付费学员数(%)',
    before_uv        int COMMENT '开课前退款学员数',
    before_rate      float COMMENT '开课前退款学员占比=开课前退款学员数/付费学员数(%)',
    later_uv         int COMMENT '开课后退款学员数',
    later_rate       float COMMENT '开课后退款学员占比=开课后学员数/付费学员数(%)',
    week_refund_uv   int COMMENT '本周新增退生学员数',
    week_refund_rate float COMMENT '本周新增退生学员占比=本周新增退生学员数/付费学员数(%)'
)
    COMMENT '古典舞-系统课各班级退生数据报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_tdlive_system_refund';

set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;

insert
    OVERWRITE
    table app.c_app_tdlive_system_refund
    PARTITION
(dt = '${datebuf}')


select '${datebuf}'
     , case
           when GROUPING__ID = 0 then '分班主任'
           when GROUPING__ID = 1 then '不分班主任汇总'
    end                                                                                                           grouptype
     , t5.goods_name
     , case
           when t3.type = 2 then '试学班'
           when t3.type = 3 then '系统班'
           when t3.type = 4 then '系统课续费班'
           when t3.type = 5 then '高徒班' end                                                                     types
     , t4.name
     , count(distinct if(t1.order_state IN (1, 10, 11), t1.user_id, null))                                        user_1 --付费学员数
     , count(distinct if(t1.order_state IN (10, 11) AND t1.refund_money <> 4000, t1.user_id,
                         null))                                                                                   user_2 --退费学员数
     , count(distinct if(t1.order_state IN (10, 11) AND t1.refund_money <> 4000, t1.user_id, null)) * 100 /
       count(distinct if(t1.order_state IN (1, 10, 11), user_id, null))                                           user_3 --退费学员占比
     , count(distinct if(t1.refund_created < t5.live__time and t1.order_state IN (10, 11) AND t1.refund_money <> 4000,
                         t1.user_id,
                         null))                                                                                   user_4 --开课前退费学员数
     , count(distinct if(t1.refund_created < t5.live__time and t1.order_state IN (10, 11) AND t1.refund_money <> 4000,
                         t1.user_id, null)) * 100 /
       count(distinct if(t1.order_state IN (1, 10, 11), t1.user_id, null))                                        user_5 --开课前退费率
     , count(distinct if(t1.refund_created >= t5.live__time and t1.order_state IN (10, 11) AND t1.refund_money <> 4000,
                         t1.user_id,
                         null))                                                                                   user_6 --开课后退费学员数
     , count(distinct if(t1.refund_created >= t5.live__time and t1.order_state IN (10, 11) AND t1.refund_money <> 4000,
                         t1.user_id, null)) /
       count(distinct if(t1.order_state IN (1, 10, 11), t1.user_id, null))                                        user_7 --开课后退费率
     , count(distinct if(
            t1.refund_created between date_sub(next_day(current_date, 'MO'), 7) and date_sub(next_day(current_date, 'MO'), 1) and
            t1.order_state IN (10, 11) AND t1.refund_money <> 4000, t1.user_id,
            null))                                                                                                user_8 --本周新增退生学员数
     , count(distinct if(
            t1.refund_created between date_sub(next_day(current_date, 'MO'), 7) and date_sub(next_day(current_date, 'MO'), 1) and
            t1.order_state IN (10, 11) AND t1.refund_money <> 4000, t1.user_id, null)) * 100 /
       count(distinct if(t1.order_state IN (1, 10, 11), t1.user_id, null))                                        user_9 ---本周新增退生学员数占比
from (select user_id
           , xe_id
           , resource_id
           , to_date(refund_created_at) refund_created --退款时间
           , order_state                               --订单状态
           , refund_money
      from dw.tdlive_xiaoe_order
      where xe_app_id = 'appkphtrc9e6132'
        and xiaoe_order_type <> '开放API导入订单'
        and price > 0
        and resource_type = 8) t1
         left join
     dw.tdlive_xiaoe_vip_member t2
     on t1.xe_id = t2.xiaoe_order_id
         left join dw.tdlive_xiaoe_class t3
                   on t2.class_id = t3.id
         left join dw.tdlive_place_sales t4
                   on t2.class_sales_id = t4.id

         left join
     (SELECT r.goods_id,
             srs.goods_name,
             regexp_extract(replace(replace(s.goods_name, '【', '('), '】', ')'), '\\(([^\\)]+)\\)', 1) goods_names,
             min(to_date(l.alive_start_at)) AS                                                        live__time
      FROM dw.tdlive_xiaoe_relation AS r
               LEFT JOIN dw.tdlive_xiaoe_relation AS sr ON r.resource_id = sr.goods_id
               LEFT JOIN dw.tdlive_xiaoe_special AS s ON s.xe_id = sr.resource_id
               LEFT JOIN dw.tdlive_xiaoe_special as srs ON srs.xe_id = r.goods_id
               LEFT JOIN dw.tdlive_xiaoe_live AS l ON sr.resource_id = l.xe_id
      WHERE r.goods_type = 8
        and s.is_deleted = 0
        and l.alive_start_at is not NULL
        and l.alive_start_at <> ''
      GROUP BY r.goods_id,
               srs.goods_name,
               regexp_extract(replace(replace(s.goods_name, '【', '('), '】', ')'), '\\(([^\\)]+)\\)', 1)) t5
     on t1.resource_id = t5.goods_id
where t3.type <> 1
  and t5.goods_names is not NULL
  and t5.goods_names <> ''
  and t5.goods_names like '%期%'
  and t4.level = 7
group by t5.goods_name,
         case
             when t3.type = 2 then '试学班'
             when t3.type = 3 then '系统班'
             when t3.type = 4 then '系统课续费班'
             when t3.type = 5 then '高徒班' end, t4.name
    grouping sets (( t5.goods_name,
         case
             when t3.type = 2 then '试学班'
             when t3.type = 3 then '系统班'
             when t3.type = 4 then '系统课续费班'
             when t3.type = 5 then '高徒班' end, t4.name), ( t5.goods_name,
         case
             when t3.type = 2 then '试学班'
             when t3.type = 3 then '系统班'
             when t3.type = 4 then '系统课续费班'
             when t3.type = 5 then '高徒班' end))
;
dfs -touchz /dw/app/c_app_tdlive_system_refund/dt=${datebuf}/_SUCCESS;



