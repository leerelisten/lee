-- drop table app.c_app_course_roi_behavior_by_period_summary;
set mapred.job.name="c_app_course_roi_behavior_by_period_summary#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_roi_behavior_by_period_summary
(
    d_date            string comment '日期',
    goods_name_period string comment '期次',
    d_grouptype       string comment '分组类型',
    d_cat             string comment '品类',
    d_platform_big    string comment '渠道',
    h5_id             int comment 'h5_id(预留字段)',
    d_linktype        string comment '链路类型',
    d_pos             string comment '版位',
-- d_costname   string  comment  '代理',
-- d_costid string  comment  '账户id',
-- d_adid   string  comment  '投放id(计划id)',
-- collect_age_level string comment  '年龄层',
--         collect_city_level string    comment  '城市等级',
--         collect_work string  comment  '职业',
    m_cost            float comment '支出(元)=账户消耗数',
    m_uv              int comment '表单填写uv',
    m_uv1yaun         int comment '支付1元uv',
    m_uvsales         int comment '分配销售(=支付1元)',
    m_wxuv            int comment '加微信uv',
    m_course_uv       int comment '购买正价课uv',
    m_course_yuan     float comment '购买正价课金额',
    m_roi             float comment 'ROI=购买正价课金额/支出',
    m_cac             float comment 'CAC=支出/加微信uv',
    m_rate1           float comment '转化率1=ROI/（39.8/CAC）',
    m_rate2           float comment '转化率2=报名正价格uv/加微uv(%)',
    collect_rate      float comment '问卷填写率=问卷填写数/加微uv',
    d0_come_rate      float comment '导学课到课率',
    d0_ok_rate        float comment '导学课完课率',
    d1_come_rate      float comment 'd1到课率',
    d1_ok_rate        float comment 'd1完课率',
    d1_work_rate      float comment 'd1作业率',
    d2_come_rate      float comment 'd2到课率',
    d2_ok_rate        float comment 'd2完课率',
    d2_work_rate      float comment 'd2作业率',
    d3_come_rate      float comment 'd3到课率',
    d3_ok_rate        float comment 'd3完课率',
    d3_work_rate      float comment 'd3作业率',
    d4_come_rate      float comment 'd4到课率',
    d4_ok_rate        float comment 'd4完课率',
    d4_work_rate      float comment 'd4作业率',
    d5_come_rate      float comment 'd5到课率',
    d5_ok_rate        float comment 'd5完课率',
    d5_work_rate      float comment 'd5作业率',
    d6_come_rate      float comment 'd6到课率',
    d6_ok_rate        float comment 'd6完课率',
    d6_work_rate      float comment 'd6作业率',
    d7_come_rate      float comment 'd7到课率',
    d7_ok_rate        float comment 'd7完课率',
    d7_work_rate      float comment 'd7作业率',
    conv_rate         float comment '总转化率',
    full_conv_rate    float comment '转化率-正价课',
    exp_conv_rate     float comment '转化率-体验课',
    buy_total_price   float comment '总GMV'
)
    COMMENT '培训主题数仓-app层-ROI分期次漏斗（期次全量表）'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_roi_behavior_by_period_summary';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;



WITH t1 AS
         (SELECT goods_name_period
               , d_cat
               , d_platform_big
               , h5_id
               , d_linktype
               , d_pos
               , SUM(m_cost)                  m_cost
               , SUM(m_uv)                    m_uv
               , SUM(m_uv1yaun)               m_uv1yaun
               , SUM(m_uvsales)               m_uvsales
               , SUM(m_wxuv)                  m_wxuv
               , SUM(m_course_uv)             m_course_uv
               , SUM(m_course_yuan)           m_course_yuan
               , SUM(collect_rate * m_wxuv)   collect_rate
               , SUM(d0_come_rate * m_wxuv)   d0_come_rate
               , SUM(d0_ok_rate * m_wxuv)     d0_ok_rate
               , SUM(d1_come_rate * m_wxuv)   d1_come_rate
               , SUM(d1_ok_rate * m_wxuv)     d1_ok_rate
               , SUM(d1_work_rate * m_wxuv)   d1_work_rate
               , SUM(d2_come_rate * m_wxuv)   d2_come_rate
               , SUM(d2_ok_rate * m_wxuv)     d2_ok_rate
               , SUM(d2_work_rate * m_wxuv)   d2_work_rate
               , SUM(d3_come_rate * m_wxuv)   d3_come_rate
               , SUM(d3_ok_rate * m_wxuv)     d3_ok_rate
               , SUM(d3_work_rate * m_wxuv)   d3_work_rate
               , SUM(d4_come_rate * m_wxuv)   d4_come_rate
               , SUM(d4_ok_rate * m_wxuv)     d4_ok_rate
               , SUM(d4_work_rate * m_wxuv)   d4_work_rate
               , SUM(d5_come_rate * m_wxuv)   d5_come_rate
               , SUM(d5_ok_rate * m_wxuv)     d5_ok_rate
               , SUM(d5_work_rate * m_wxuv)   d5_work_rate
               , SUM(d6_come_rate * m_wxuv)   d6_come_rate
               , SUM(d6_ok_rate * m_wxuv)     d6_ok_rate
               , SUM(d6_work_rate * m_wxuv)   d6_work_rate
               , SUM(d7_come_rate * m_wxuv)   d7_come_rate
               , SUM(d7_ok_rate * m_wxuv)     d7_ok_rate
               , SUM(d7_work_rate * m_wxuv)   d7_work_rate
               , SUM(conv_rate * m_wxuv)      conv_rate
               , SUM(full_conv_rate * m_wxuv) full_conv_rate
               , SUM(exp_conv_rate * m_wxuv)  exp_conv_rate
               , SUM(buy_total_price)         buy_total_price
          FROM app.c_app_course_roi_behavior_by_period
          WHERE dt <= '${datebuf}'
            and goods_name_period is not null
            and d_cat is not null
            and d_grouptype = '6_分期次品类渠道链路类型版位'
          GROUP BY goods_name_period
                 , d_cat
                 , d_platform_big
                 , h5_id
                 , d_linktype
                 , d_pos)


insert
overwrite
table
app.c_app_course_roi_behavior_by_period_summary
partition
(
dt = '${datebuf}'
)
SELECT '${datebuf}'                                                              d_date
     , goods_name_period
     , case
           when GROUPING__ID = 31 then '1_分期次'
           when GROUPING__ID = 15 then '2_分期次分品类'
           when GROUPING__ID = 7 then '3_分期次分品类分渠道'
           when GROUPING__ID = 1 then '4_分期次分品类分渠道分链路'
           when GROUPING__ID = 0 then '5_分期次分品类分渠道分链路分版位' end as  grouptype
     , d_cat
     , d_platform_big
     , h5_id
     , d_linktype
     , d_pos
     , SUM(m_cost)                                                               m_cost
     , SUM(m_uv)                                                                 m_uv
     , SUM(m_uv1yaun)                                                            m_uv1yaun
     , SUM(m_uvsales)                                                            m_uvsales
     , SUM(m_wxuv)                                                               m_wxuv
     , SUM(m_course_uv)                                                          m_course_uv
     , SUM(m_course_yuan)                                                        m_course_yuan
     , SUM(m_course_yuan) / SUM(m_cost)                                          m_roi
     , SUM(m_cost) / SUM(m_wxuv)                                                 m_cac
     , (SUM(m_course_yuan) / SUM(m_cost)) / (39.8 / (SUM(m_cost) / SUM(m_wxuv))) rate1
     , SUM(m_course_uv) / SUM(m_wxuv)                                            rate2
     , SUM(collect_rate) / SUM(m_wxuv)                                           collect_rate
     , SUM(d0_come_rate) / SUM(m_wxuv)                                           d0_come_rate
     , SUM(d0_ok_rate) / SUM(m_wxuv)                                             d0_ok_rate
     , SUM(d1_come_rate) / SUM(m_wxuv)                                           d1_come_rate
     , SUM(d1_ok_rate) / SUM(m_wxuv)                                             d1_ok_rate
     , SUM(d1_work_rate) / SUM(m_wxuv)                                           d1_work_rate
     , SUM(d2_come_rate) / SUM(m_wxuv)                                           d2_come_rate
     , SUM(d2_ok_rate) / SUM(m_wxuv)                                             d2_ok_rate
     , SUM(d2_work_rate) / SUM(m_wxuv)                                           d2_work_rate
     , SUM(d3_come_rate) / SUM(m_wxuv)                                           d3_come_rate
     , SUM(d3_ok_rate) / SUM(m_wxuv)                                             d3_ok_rate
     , SUM(d3_work_rate) / SUM(m_wxuv)                                           d3_work_rate
     , SUM(d4_come_rate) / SUM(m_wxuv)                                           d4_come_rate
     , SUM(d4_ok_rate) / SUM(m_wxuv)                                             d4_ok_rate
     , SUM(d4_work_rate) / SUM(m_wxuv)                                           d4_work_rate
     , SUM(d5_come_rate) / SUM(m_wxuv)                                           d5_come_rate
     , SUM(d5_ok_rate) / SUM(m_wxuv)                                             d5_ok_rate
     , SUM(d5_work_rate) / SUM(m_wxuv)                                           d5_work_rate
     , SUM(d6_come_rate) / SUM(m_wxuv)                                           d6_come_rate
     , SUM(d6_ok_rate) / SUM(m_wxuv)                                             d6_ok_rate
     , SUM(d6_work_rate) / SUM(m_wxuv)                                           d6_work_rate
     , SUM(d7_come_rate) / SUM(m_wxuv)                                           d7_come_rate
     , SUM(d7_ok_rate) / SUM(m_wxuv)                                             d7_ok_rate
     , SUM(d7_work_rate) / SUM(m_wxuv)                                           d7_work_rate
     , SUM(conv_rate) / SUM(m_wxuv)                                              conv_rate
     , SUM(full_conv_rate) / SUM(m_wxuv)                                         full_conv_rate
     , SUM(exp_conv_rate) / SUM(m_wxuv)                                          exp_conv_rate
     , SUM(buy_total_price)                                                      buy_total_price
FROM t1
group by goods_name_period
       , d_cat
       , d_platform_big
       , h5_id
       , d_linktype
       , d_pos
    GROUPING SETS (
       (goods_name_period), (goods_name_period, d_cat), (goods_name_period, d_cat, d_platform_big), (goods_name_period
       , d_cat, d_platform_big, h5_id, d_linktype), (goods_name_period, d_cat, d_platform_big, h5_id, d_linktype, d_pos)
    )
order by goods_name_period, grouptype, d_cat, d_platform_big, h5_id, d_linktype, d_pos

