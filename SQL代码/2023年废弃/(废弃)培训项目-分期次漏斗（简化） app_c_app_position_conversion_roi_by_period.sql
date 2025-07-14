set mapred.job.name="c_app_position_conversion_roi_by_period#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_position_conversion_roi_by_period
(
    d_date              string comment '日期',
    d_cat               string comment '品类',
    d_goods_name_period string comment '期次',
    d_linktype          string comment '链路类型',
    d_pos               string comment '版位',
    m_cost_real         float comment '实际消耗',
    m_uv_real           int comment '例子数',
    leads_Percentage    float comment '例子占比',
    order_real          float comment '订单数',
    user_conv_rate      float comment '订单转化率=D6-8订单数/前端例子数(%)',
    m_course_yuan       float comment 'D6-8总GMV',
    ROI                 float comment 'ROI',
    cac                 float comment 'CAC'
)
    COMMENT '期次-分版位-转化-ROI'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_position_conversion_roi_by_period';

set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;


INSERT OVERWRITE TABLE app.c_app_position_conversion_roi_by_period PARTITION (dt = '${datebuf}')
select '${datebuf}',
       t1.d_cat,
       t1.d_goods_name_period,
       t1.d_linktype,
       t1.d_pos,
       sum(t1.m_cost_real)                                      m_cost_real,
       sum(t1.m_uv_real)                                        uv_real,
       sum(t1.m_uv_real) * 100 / sum(t2.all_uv)              as leads_Percentage,
--        sum(t1.m_course_yuan) / 3980                             order_real,
--        (sum(t1.m_course_yuan) * 100 / 3980) / sum(m_uv_real) as Conversion,
      case when t1.d_cat like '%古典舞%' then  sum(t1.m_course_yuan) / 3980
          when t1.d_cat like '%太极%' then sum(t1.m_course_yuan) / 1980 end order_real,
       case when t1.d_cat like '%古典舞%' then  (sum(t1.m_course_yuan) * 100 / 3980) / sum(m_uv_real)
          when t1.d_cat like '%太极%' then (sum(t1.m_course_yuan) * 100 / 1980) / sum(m_uv_real) end Conversion,
       sum(t1.m_course_yuan)                                    GMV,
       sum(t1.m_course_yuan) / sum(m_cost_real)                 ROI,
       sum(t1.m_cost_real) / sum(m_uv_real)                     cac
FROM (select *
      from app.c_app_course_roi_behavior_by_period_v3
      where dt = '${datebuf}'
        and d_grouptype LIKE '%分版位%'
        AND (d_cat LIKE '%古典舞%' or d_cat like '%太极%')
        and d_pos NOT IN ('腾讯')) as t1
         LEFT JOIN
     (select d_cat,
             d_goods_name_period,
             d_linktype,
             sum(m_uv_real) all_uv
      FROM app.c_app_course_roi_behavior_by_period_v3
      WHERE dt = '${datebuf}'
        and d_grouptype LIKE '%分版位%'
        AND  (d_cat LIKE '%古典舞%' or d_cat like '%太极%')
        and d_pos NOT IN ('腾讯')
      GROUP BY d_cat,
               d_goods_name_period,
               d_linktype) as t2
     on
                 t1.d_cat = t2.d_cat AND t1.d_goods_name_period = t2.d_goods_name_period AND
                 t1.d_linktype = t2.d_linktype


GROUP BY t1.d_cat,
         t1.d_goods_name_period,
         t1.d_pos,
         t1.d_linktype
order by t1.d_goods_name_period asc,
         t1.d_linktype desc,
         uv_real asc
