set mapred.job.name="c_app_tdlive_sell_efficiency#${datebuf}"
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_tdlive_sell_efficiency
(
    d_date     string COMMENT '时间',
    goods_name string COMMENT '期次',
    cat        string COMMENT '品类',
    system_uv  int COMMENT '前段例子',
    sell_uv    int COMMENT '销售分配例子',
    sell_uv_1  int COMMENT '未含经理销售人数',
    sell_uv_2  int COMMENT '未含经理销售人数+1',
    order_uv   float COMMENT '订单数',--古典舞订单=商品含“试学课”OR“系统课”，剔除“第三阶段·第七阶段”，剔除测试,的订单实收金额/3980
    --太极订=商品名包含“筑基营”OR“筑基-炼气联合营”的订单实收金额/3980
    order_rate float COMMENT '转化率=订单数/销售分配例子数(%)',
	efficiency_1 float COMMENT '人效(未含经理)',
	efficiency_2 float COMMENT '人效(未含经理+1)'
)
    COMMENT '培训项目-销售人效报表(期次分区)'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_tdlive_sell_efficiency';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;
-------------------------------------------------------------------------------------------------------前段例子数
with tab_1 as (select TRIM(d_goods_name_period) goods_name
                    , d_cat                     cat
                    , sum(m_uv_real)            cnt_1
               from app.c_app_course_roi_behavior_by_period_add_olduser
               where dt = date_sub(current_date, 1)
                 and d_grouptype = '1_分期次品类'
                 and d_goods_name_period like '%训练营%'
                 and d_cat IN ('古典舞', '太极')
               group by TRIM(d_goods_name_period)
                      , d_cat)

---------------------------------------------------------------------------------------------------------分配销售情况
   , tab_2 as (select TRIM(goods_name)                               goods_name
                    , cat
                    , sum(cnt_2)                                     cnt_2
                    , count(distinct if(level <> 5, name, null))     cnt_3
                    , count(distinct if(level <> 5, name, null)) + 1 cnt_4
               from (select goods_name
                          , cat
                          , REGEXP_EXTRACT(name, '^[^（）0-9\\-【】]+', 0) name
                          , level
                          , count(distinct id)                         cnt_2
                     from (select t3.goods_name
                                , case
                                      when t1.xe_app_id = 'appcafhwq5q8671' then '太极'
                                      when t1.xe_app_id = 'appkphtrc9e6132' then '古典舞'
                             end cat
                                , t2.name
                                , t2.level
                                , t1.id
                           from dw.tdlive_xiaoe_member t1
                                    left join dw.tdlive_place_sales t2
                                              on t1.sales_id = t2.id
                                    left join dw.tdlive_xiaoe_special t3
                                              on t1.special_id = t3.xe_id
                           where t1.xe_app_id IN ('appcafhwq5q8671', 'appkphtrc9e6132')
                             and t3.goods_name like '%训练营%'
                             and t1.platform <> 'share'
                           group by t3.goods_name,
                                    case
                                        when t1.xe_app_id = 'appcafhwq5q8671' then '太极'
                                        when t1.xe_app_id = 'appkphtrc9e6132' then '古典舞'
                                        end, t2.name, t2.level, t1.id


                           union all

                           select t4.goods_name
                                , case
                                      when t5.bussiness_line = 'appcafhwq5q8671' then '太极'
                                      when t5.bussiness_line = 'appkphtrc9e6132' then '古典舞'
                               end cat
                                , t3.name
                                , t3.level
                                , t1.id
                           from dw.tdlive_place_member t1
                                    left join dw.tdlive_place_order t2
                                              on t2.member_id = t1.id
                                    left join dw.tdlive_place_sales t3
                                              on t1.sales_id = t3.id
                                    left join dw.tdlive_xiaoe_special t4
                                              on t1.special_id = t4.xe_id
                                    left join dw.tdlive_place_h5 t5
                                              on t1.h5_id = t5.id
                           where t2.trade_state = 'PREPARE'
                             and t1.mobile <> ''
                             and t5.bussiness_line IN ('appcafhwq5q8671', 'appkphtrc9e6132')
                             and t4.goods_name like '%训练营%'
                             and t1.platform <> 'share'
                           group by t4.goods_name,
                                    case
                                        when t5.bussiness_line = 'appcafhwq5q8671' then '太极'
                                        when t5.bussiness_line = 'appkphtrc9e6132' then '古典舞'
                                        end, t3.name, t3.level, t1.id) a
                     where name not like '%测试%'
                        or name not like '%未分配%'
                     group by goods_name, cat, REGEXP_EXTRACT(name, '^[^（）0-9\\-【】]+', 0), level
                     having count(distinct id) > 10) b
               group by TRIM(goods_name), cat)
--------------------------------------------------------------------------------------------------------------转化订单情况
   , tab_3 as (select TRIM(A.goods_name) goods_name
                    , A.cat
                    , Round(sum(if(B.xe_app_id = 'appkphtrc9e6132'
                                       and (C.title like '%试学课%' OR C.title like '%系统课%')
                                       and C.title not like '%第3阶段~第7阶段%'
                                       and C.title not like '%占座%'
                                       AND B.order_state IN (1, 10, 11)
                                       and B.refund_money <> 4000
        , B.price, 0)) / 3980, 2)        cnt_5
                    , count(distinct if(
                    B.xe_app_id = 'appcafhwq5q8671' and (C.title like '%筑基营%' OR C.title like '%炼气联学营%')
                AND B.order_state IN (1, 10, 11)
                and C.title not like '%占座%'
        , B.xe_id, null))                cnt_6

               from (select goods_name
                          , cat
                          , xe_id
                     from (select t3.goods_name
                                , case
                                      when t1.xe_app_id = 'appcafhwq5q8671' then '太极'
                                      when t1.xe_app_id = 'appkphtrc9e6132' then '古典舞'
                             end cat
                                , t1.xe_id
                           from dw.tdlive_xiaoe_member t1
                                    left join dw.tdlive_place_sales t2
                                              on t1.sales_id = t2.id
                                    left join dw.tdlive_xiaoe_special t3
                                              on t1.special_id = t3.xe_id
                           where t1.xe_app_id IN ('appcafhwq5q8671', 'appkphtrc9e6132')
                             and t3.goods_name like '%训练营%'
                             and (t2.name not like '%测试%'
                               OR t2.name not like '%未分配%')
                             and t1.platform <> 'share'
                           group by t3.goods_name,
                                    case
                                        when t1.xe_app_id = 'appcafhwq5q8671' then '太极'
                                        when t1.xe_app_id = 'appkphtrc9e6132' then '古典舞'
                                        end, t1.xe_id


                           union all

                           select t4.goods_name
                                , case
                                      when t5.bussiness_line = 'appcafhwq5q8671' then '太极'
                                      when t5.bussiness_line = 'appkphtrc9e6132' then '古典舞'
                               end cat
                                , t1.xe_id
                           from dw.tdlive_place_member t1
                                    left join dw.tdlive_place_order t2
                                              on t2.member_id = t1.id
                                    left join dw.tdlive_place_sales t3
                                              on t1.sales_id = t3.id
                                    left join dw.tdlive_xiaoe_special t4
                                              on t1.special_id = t4.xe_id
                                    left join dw.tdlive_place_h5 t5
                                              on t1.h5_id = t5.id
                           where t2.trade_state = 'PREPARE'
                             and t1.mobile <> ''
                             and t5.bussiness_line IN ('appcafhwq5q8671', 'appkphtrc9e6132')
                             and t4.goods_name like '%训练营%'
                             and (t3.name not like '%测试%'
                               OR t3.name not like '%未分配%')
                             and t1.platform <> 'share'
                           group by t4.goods_name,
                                    case
                                        when t5.bussiness_line = 'appcafhwq5q8671' then '太极'
                                        when t5.bussiness_line = 'appkphtrc9e6132' then '古典舞'
                                        end, t1.xe_id) T
                     group by goods_name, cat, xe_id) A
                        left join dw.tdlive_xiaoe_order B
                                  on A.xe_id = B.user_id
                        left join dw.tdlive_xiaoe_class C
                                  on B.resource_id = C.resource_id
                                      and B.xiaoe_order_type <> '开放API导入订单'
                                      and B.price > 0
                                      and B.resource_type = 8
                                      and C.title not like '%测试%'
                                      AND to_date(B.pay_time) between date_sub(concat(substr(
                                                                                              cast(CONCAT(20, regexp_extract(goods_name, '\\d+', 0)) as string),
                                                                                              1, 4), '-', substr(
                                                                                              cast(CONCAT(20, regexp_extract(goods_name, '\\d+', 0)) as string),
                                                                                              5, 2), '-', substr(
                                                                                              cast(CONCAT(20, regexp_extract(goods_name, '\\d+', 0)) as string),
                                                                                              7, 2)), 3)
                                         and date_add(concat(substr(
                                                                     cast(CONCAT(20, regexp_extract(goods_name, '\\d+', 0)) as string),
                                                                     1, 4), '-', substr(
                                                                     cast(CONCAT(20, regexp_extract(goods_name, '\\d+', 0)) as string),
                                                                     5, 2), '-', substr(
                                                                     cast(CONCAT(20, regexp_extract(goods_name, '\\d+', 0)) as string),
                                                                     7, 2)), 7)
               group by TRIM(A.goods_name), A.cat)


insert
OVERWRITE
table
app.c_app_tdlive_sell_efficiency
PARTITION
(
dt = '${datebuf}'
)

select '${datebuf}'
     , goods_name
     , cat
     , sum(cnt_1)               cnt_1
     , sum(cnt_2)               cnt_2
     , sum(cnt_3)               cnt_3
     , sum(cnt_4)               cnt_4
     , sum(case
               when cat = '古典舞' then cnt_5
               when cat = '太极' then cnt_6
    end)                        cnt_7
     , Round(sum(case
                     when cat = '古典舞' then cnt_5
                     when cat = '太极' then cnt_6
    end) * 100 / sum(cnt_2), 2) cnt_8
	, sum(cnt_2)/sum(cnt_3) cnt_9
	, sum(cnt_2)/sum(cnt_4) cnt_10
from (select goods_name
           , cat
           , cnt_1
           , 0 cnt_2
           , 0 cnt_3
           , 0 cnt_4
           , 0 cnt_5
           , 0 cnt_6
      from tab_1

      union all

      select goods_name
           , cat
           , 0 cnt_1
           , cnt_2
           , cnt_3
           , cnt_4
           , 0 cnt_5
           , 0 cnt_6
      from tab_2

      union all

      select goods_name
           , cat
           , 0 cnt_1
           , 0 cnt_2
           , 0 cnt_3
           , 0 cnt_4
           , cnt_5
           , cnt_6
      from tab_3) F
group by goods_name, cat