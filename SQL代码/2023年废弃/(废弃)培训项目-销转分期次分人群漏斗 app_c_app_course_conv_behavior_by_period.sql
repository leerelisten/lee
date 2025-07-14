set mapred.job.name="c_app_course_conv_behavior_by_period#${datebuf}";
use app;

CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_conv_behavior_by_period
(
    d_date              string comment '日期',
    d_grouptype         string comment '分组类型',
    d_cat               string comment '品类',
    d_goods_name_period string comment '期次',
    d_linktype          string comment '链路类型',
    d_type              string comment '分群类型',
    d_detail            string comment '分群',
    uv                  int comment '例子数',
    rate1               float comment '占比',
    buy_total_price     float comment '总GMV',
    user_conv_rate      float comment '人头转化率=付费uv/例子数(%)',
    order_conv_rate     float comment '订单转化率=GMV/39.8等/例子数(%)',--20231018调整
    d0_come_rate        float comment '导学课到课/例子数(%)',
    d0_ok_rate          float comment '导学课完课/例子数(%)',
    d1_come_rate        float comment 'd1到课/例子数(%)',
    d1_ok_rate          float comment 'd1完课/例子数(%)',
    d1_work_rate        float comment 'd1作业/例子数(%)',
    d2_come_rate        float comment 'd2到课/例子数(%)',
    d2_ok_rate          float comment 'd2完课/例子数(%)',
    d2_work_rate        float comment 'd2作业/例子数(%)',
    d3_come_rate        float comment 'd3到课/例子数(%)',
    d3_ok_rate          float comment 'd3完课/例子数(%)',
    d3_work_rate        float comment 'd3作业/例子数(%)',
    d4_come_rate        float comment 'd4到课/例子数(%)',
    d4_ok_rate          float comment 'd4完课/例子数(%)',
    d4_work_rate        float comment 'd4作业/例子数(%)',
    d5_come_rate        float comment 'd5到课/例子数(%)',
    d5_ok_rate          float comment 'd5完课/例子数(%)',
    d5_work_rate        float comment 'd5作业/例子数(%)',
    d6_come_rate        float comment 'd6到课/例子数(%)',
    d6_ok_rate          float comment 'd6完课/例子数(%)',
    d6_work_rate        float comment 'd6作业/例子数(%)',
    d7_come_rate        float comment 'd7到课/例子数(%)',
    d7_ok_rate          float comment 'd7完课/例子数(%)',
    d7_work_rate        float comment 'd7作业/例子数(%)'
)
    COMMENT '培训主题数仓-app层-订单转化率漏斗'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_conv_behavior_by_period';



set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;


WITH collect AS
         (SELECT d_cat
               , trim(goods_name) goods_name
               , goods_name_period
               , CASE
                     WHEN d_pricetype = 0 THEN '0元无手机号'
                     WHEN d_pricetype = 1 AND h5_id <> 22 THEN '1元有手机号'
                     WHEN d_pricetype = 1 AND h5_id = 22 THEN '1元无手机号' END d_linktype
               , '年龄层'                                                       type
               , collect_age_level                                              detail
               , id
               , wx_relation_status
          FROM da.da_course_crm_userinfo
          WHERE dt = '${datebuf}'
          UNION ALL
          SELECT d_cat
               , trim(goods_name)
               , goods_name_period
               , CASE
                     WHEN d_pricetype = 0 THEN '0元无手机号'
                     WHEN d_pricetype = 1 AND h5_id <> 22 THEN '1元有手机号'
                     WHEN d_pricetype = 1 AND h5_id = 22 THEN '1元无手机号' END d_linktype
               , '城市等级'
               , collect_city_level
               , id
               , wx_relation_status
          FROM da.da_course_crm_userinfo
          WHERE dt = '${datebuf}'
          UNION ALL
          SELECT d_cat
               , trim(goods_name)
               , goods_name_period
               , CASE
                     WHEN d_pricetype = 0 THEN '0元无手机号'
                     WHEN d_pricetype = 1 AND h5_id <> 22 THEN '1元有手机号'
                     WHEN d_pricetype = 1 AND h5_id = 22 THEN '1元无手机号' END d_linktype
               , '职业'
               , collect_work
               , id
               , wx_relation_status
          FROM da.da_course_crm_userinfo
          WHERE dt = '${datebuf}'),
     behavior AS
         (SELECT id
               , trim(goods_name) goods_name
               , goods_name_period
               , ifcollect
               , ifcome0
               , ifok0
               , ifcome1
               , ifok1
               , ifwork1
               , ifcome2
               , ifok2
               , ifwork2
               , ifcome3
               , ifok3
               , ifwork3
               , ifcome4
               , ifok4
               , ifwork4
               , ifcome5
               , ifok5
               , ifwork5
               , ifcome6
               , ifok6
               , ifwork6
               , ifcome7
               , ifok7
               , ifwork7
               , ifbuy
               , buy_total_price
          FROM da.da_course_user_behavior
          WHERE dt = '${datebuf}'),
     t1 AS
         (SELECT t1.d_cat
               , t1.goods_name goods_name_period
               , t1.d_linktype
               , t1.type
               , t1.detail
               , COUNT(distinct t1.id)                        uv
               --    ,COUNT(DISTINCT if(wx_relation_status IN ('2已添加微信','3单向好友'),t1.id,NULL)) wxuv
               , COUNT(distinct if(ifcome0 = 1, t1.id, null)) user_come0_num
               , COUNT(distinct if(ifok0 = 1, t1.id, null))   user_ok0_num
               , COUNT(distinct if(ifcome1 = 1, t1.id, null)) user_come1_num
               , COUNT(distinct if(ifok1 = 1, t1.id, null))   user_ok1_num
               , COUNT(distinct if(ifwork1 = 1, t1.id, null)) user_work1_num
               , COUNT(distinct if(ifcome2 = 1, t1.id, null)) user_come2_num
               , COUNT(distinct if(ifok2 = 1, t1.id, null))   user_ok2_num
               , COUNT(distinct if(ifwork2 = 1, t1.id, null)) user_work2_num
               , COUNT(distinct if(ifcome3 = 1, t1.id, null)) user_come3_num
               , COUNT(distinct if(ifok3 = 1, t1.id, null))   user_ok3_num
               , COUNT(distinct if(ifwork3 = 1, t1.id, null)) user_work3_num
               , COUNT(distinct if(ifcome4 = 1, t1.id, null)) user_come4_num
               , COUNT(distinct if(ifok4 = 1, t1.id, null))   user_ok4_num
               , COUNT(distinct if(ifwork4 = 1, t1.id, null)) user_work4_num
               , COUNT(distinct if(ifcome5 = 1, t1.id, null)) user_come5_num
               , COUNT(distinct if(ifok5 = 1, t1.id, null))   user_ok5_num
               , COUNT(distinct if(ifwork5 = 1, t1.id, null)) user_work5_num
               , COUNT(distinct if(ifcome6 = 1, t1.id, null)) user_come6_num
               , COUNT(distinct if(ifok6 = 1, t1.id, null))   user_ok6_num
               , COUNT(distinct if(ifwork6 = 1, t1.id, null)) user_work6_num
               , COUNT(distinct if(ifcome7 = 1, t1.id, null)) user_come7_num
               , COUNT(distinct if(ifok7 = 1, t1.id, null))   user_ok7_num
               , COUNT(distinct if(ifwork7 = 1, t1.id, null)) user_work7_num
               , COUNT(distinct if(ifbuy = 1, t1.id, null))   user_buy_num
               , SUM(buy_total_price)                         buy_total_price
          FROM collect t1
                   LEFT JOIN behavior t2
                             ON t1.id = t2.id AND t1.goods_name = t2.goods_name
          GROUP BY t1.d_cat
                 , t1.goods_name
                 , t1.d_linktype
                 , t1.type
                 , t1.detail)

INSERT
OVERWRITE
TABLE
app.c_app_course_conv_behavior_by_period
PARTITION
(
dt = '${datebuf}'
)

SELECT '${datebuf}'
     , CASE
           WHEN GROUPING__ID = 12 THEN '1_分品类'
           WHEN GROUPING__ID = 4 THEN '2_分品类分期次'
           WHEN GROUPING__ID = 0 THEN '3_分品类分期次分链路类型' END grouptype
     , t1.d_cat
     , t1.goods_name_period
     , t1.d_linktype
     , t1.type
     , t1.detail
     , SUM(uv)                                                       uv
     , SUM(uv) / SUM(all_uv)                                         rate1
     , SUM(buy_total_price)                                          buy_total_price
     , SUM(user_buy_num) * 100 / SUM(uv)                             user_conv_rate
--      , SUM(buy_total_price) / 39.8 / SUM(uv)                          order_conv_rate
     , case when t1.d_cat='形体' then SUM(buy_total_price) / 18.8 / SUM(uv)
         when t1.d_cat='太极' then SUM(buy_total_price) / 19.8 / SUM(uv)
             else SUM(buy_total_price) / 39.8 / SUM(uv) end order_conv_rate
     , SUM(user_come0_num) * 100 / SUM(uv)                           d0_come_rate
     , SUM(user_ok0_num) * 100 / SUM(uv)                             d0_ok_rate
     , SUM(user_come1_num) * 100 / SUM(uv)                           d1_come_rate
     , SUM(user_ok1_num) * 100 / SUM(uv)                             d1_ok_rate
     , SUM(user_work1_num) * 100 / SUM(uv)                           d1_work_rate
     , SUM(user_come2_num) * 100 / SUM(uv)                           d2_come_rate
     , SUM(user_ok2_num) * 100 / SUM(uv)                             d2_ok_rate
     , SUM(user_work2_num) * 100 / SUM(uv)                           d2_work_rate
     , SUM(user_come3_num) * 100 / SUM(uv)                           d3_come_rate
     , SUM(user_ok3_num) * 100 / SUM(uv)                             d3_ok_rate
     , SUM(user_work3_num) * 100 / SUM(uv)                           d3_work_rate
     , SUM(user_come4_num) * 100 / SUM(uv)                           d4_come_rate
     , SUM(user_ok4_num) * 100 / SUM(uv)                             d4_ok_rate
     , SUM(user_work4_num) * 100 / SUM(uv)                           d4_work_rate
     , SUM(user_come5_num) * 100 / SUM(uv)                           d5_come_rate
     , SUM(user_ok5_num) * 100 / SUM(uv)                             d5_ok_rate
     , SUM(user_work5_num) * 100 / SUM(uv)                           d5_work_rate
     , SUM(user_come6_num) * 100 / SUM(uv)                           d6_come_rate
     , SUM(user_ok6_num) * 100 / SUM(uv)                             d6_ok_rate
     , SUM(user_work6_num) * 100 / SUM(uv)                           d6_work_rate
     , SUM(user_come7_num) * 100 / SUM(uv)                           d7_come_rate
     , SUM(user_ok7_num) * 100 / SUM(uv)                             d7_ok_rate
     , SUM(user_work7_num) * 100 / SUM(uv)                           d7_work_rate
FROM t1
         LEFT JOIN
     (SELECT d_cat
           , trim(goods_name) goods_name_period
           , CASE
                 WHEN d_pricetype = 0 THEN '0元无手机号'
                 WHEN d_pricetype = 1 AND h5_id <> 22 THEN '1元有手机号'
                 WHEN d_pricetype = 1 AND h5_id = 22 THEN '1元无手机号' END d_linktype
           , COUNT(DISTINCT id)                                             all_uv
      FROM da.da_course_crm_userinfo
      WHERE dt = '${datebuf}'
      GROUP BY d_cat
             , trim(goods_name)
             , CASE
                   WHEN d_pricetype = 0 THEN '0元无手机号'
                   WHEN d_pricetype = 1 AND h5_id <> 22 THEN '1元有手机号'
                   WHEN d_pricetype = 1 AND h5_id = 22 THEN '1元无手机号' END) t2
     ON t1.d_cat = t2.d_cat AND t1.goods_name_period = t2.goods_name_period AND t1.d_linktype = t2.d_linktype
GROUP BY t1.d_cat
       , t1.goods_name_period
       , t1.d_linktype
       , t1.type
       , t1.detail
    GROUPING SETS ( (t1.d_cat, t1.type, t1.detail), (t1.d_cat, t1.goods_name_period, t1.type, t1.detail), (t1.d_cat
       , t1.goods_name_period, t1.d_linktype, t1.type, t1.detail))
ORDER BY grouptype, t1.d_cat, t1.goods_name_period, t1.d_linktype, t1.type, t1.detail;