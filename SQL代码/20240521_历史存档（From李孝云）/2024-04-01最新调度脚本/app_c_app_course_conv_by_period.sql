set mapred.job.name="c_app_course_conv_by_period#${datebuf}";
use app;


CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_conv_by_period
(
    d_date              string comment '日期',
    d_grouptype         string comment '分组类型',
    d_cat               string comment '品类',
    d_goods_name_period string comment '期次',
    -- d_linktype string comment '链路类型',
    d_department        string comment '部门',
    d_user_group        string comment '组',
    -- d_newuser string comment '新老用户',
    d_toufang_source    string comment '例子来源',
    uv                  int comment '例子数',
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
    COMMENT '培训主题数仓-app层-销转多维度分期次订单转化漏斗'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_conv_by_period';



set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;



WITH users AS
         (SELECT d_cat
               , regexp_replace(trim(goods_name),'【2024','【24') goods_name
               , regexp_replace(goods_name_period,'【2024','【24')goods_name_period
               , CASE
                     WHEN d_pricetype = 0 THEN '0元无手机号'
                     WHEN d_pricetype = 1 AND h5_id <> 22 THEN '1元有手机号'
                     WHEN d_pricetype = 1 AND h5_id = 22 THEN '1元无手机号' END d_linktype
               , department
               , user_group
               , id
               , d_newuser
               , d_toufang_source
          FROM (SELECT *
                     , row_number() over (PARTITION BY id,goods_name ORDER BY created_at DESC) AS rnum
                FROM da.da_course_crm_userinfo
                WHERE dt = '${datebuf}') t
          WHERE rnum = 1
            AND sales_name not like '%水军%'
          UNION ALL
          SELECT d_cat
               , regexp_replace(trim(d_goods_name),'【2024','【24') goods_name
               , regexp_replace(d_goods_name_period,'【2024','【24') goods_name_period
               , CASE
                     WHEN d_pricetype = 0 THEN '0元无手机号'
                     WHEN d_pricetype = 1 AND h5_id <> 22 THEN '1元有手机号'
                     WHEN d_pricetype = 1 AND h5_id = 22 THEN '1元无手机号' END d_linktype
               , d_department
               , d_user_group
               , id
               , '1'
               , d_toufang_source
          FROM dw.tdlive_place_member_parse
          WHERE dt = '${datebuf}'
            AND d_if1yuan_order = 1
            AND d_goods_name is not null
            AND id not IN (SELECT id FROM da.da_course_crm_userinfo WHERE dt = '${datebuf}')
            and length(trim(mobile))=11
            and d_trade_state='PREPARE'
          ),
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
          WHERE dt = '${datebuf}')
,t1 AS
         (SELECT t1.d_cat
               --, t1.goods_name_period
               , regexp_replace(t1.goods_name,'【2024','【24') goods_name_period
               , t1.d_linktype
               , t1.department
               , t1.user_group
               , t1.d_newuser
               , t1.d_toufang_source
               , COUNT(distinct t1.id)                        uv
               -- , COUNT(DISTINCT if(wx_relation_status IN ('2已添加微信', '3单向好友'), t1.id, NULL)) wxuv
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
          FROM users t1
                   LEFT JOIN behavior t2
                             ON t1.id = t2.id AND t1.goods_name = t2.goods_name
          GROUP BY t1.d_cat
                 --, t1.goods_name_period
                 , regexp_replace(t1.goods_name,'【2024','【24')  
                 , t1.d_linktype
                 , t1.department
                 , t1.user_group
                 , t1.d_newuser
                 , t1.d_toufang_source)
--
INSERT
OVERWRITE
TABLE
app.c_app_course_conv_by_period
PARTITION
(
dt = '${datebuf}'
)
SELECT '${datebuf}'
     , CASE
           WHEN GROUPING__ID = 63 THEN '1_分品类'
           WHEN GROUPING__ID = 31 THEN '2_分品类分期次'
           WHEN GROUPING__ID = 30 THEN '3_分品类分期次分用户来源'
           WHEN GROUPING__ID = 23 THEN '4_分品类分期次分部门'
           WHEN GROUPING__ID = 19 THEN '5_分品类分期次分部门分组' END grouptype
-- , GROUPING__ID
     , t1.d_cat
	 ,t1.goods_name_period
     --, regexp_replace(t1.goods_name_period,'【2024','【24')  t1.goods_name_period --20240429 修改
-- , t1.d_linktype
     , t1.department
     , t1.user_group
-- , t1.d_newuser
     , t1.d_toufang_source
     , SUM(uv)                                                        uv
     , SUM(buy_total_price)                                           buy_total_price
     , SUM(user_buy_num) * 100 / SUM(uv)                              user_conv_rate
--      , SUM(buy_total_price) / 39.8 / SUM(uv)                          order_conv_rate
     , case when t1.d_cat='形体' then SUM(buy_total_price) / 18.8 / SUM(uv)
         when t1.d_cat='太极' then SUM(buy_total_price) / 19.8 / SUM(uv)
             else SUM(buy_total_price) / 39.8 / SUM(uv) end order_conv_rate
     , SUM(user_come0_num) * 100 / SUM(uv)                            d0_come_rate
     , SUM(user_ok0_num) * 100 / SUM(uv)                              d0_ok_rate
     , SUM(user_come1_num) * 100 / SUM(uv)                            d1_come_rate
     , SUM(user_ok1_num) * 100 / SUM(uv)                              d1_ok_rate
     , SUM(user_work1_num) * 100 / SUM(uv)                            d1_work_rate
     , SUM(user_come2_num) * 100 / SUM(uv)                            d2_come_rate
     , SUM(user_ok2_num) * 100 / SUM(uv)                              d2_ok_rate
     , SUM(user_work2_num) * 100 / SUM(uv)                            d2_work_rate
     , SUM(user_come3_num) * 100 / SUM(uv)                            d3_come_rate
     , SUM(user_ok3_num) * 100 / SUM(uv)                              d3_ok_rate
     , SUM(user_work3_num) * 100 / SUM(uv)                            d3_work_rate
     , SUM(user_come4_num) * 100 / SUM(uv)                            d4_come_rate
     , SUM(user_ok4_num) * 100 / SUM(uv)                              d4_ok_rate
     , SUM(user_work4_num) * 100 / SUM(uv)                            d4_work_rate
     , SUM(user_come5_num) * 100 / SUM(uv)                            d5_come_rate
     , SUM(user_ok5_num) * 100 / SUM(uv)                              d5_ok_rate
     , SUM(user_work5_num) * 100 / SUM(uv)                            d5_work_rate
     , SUM(user_come6_num) * 100 / SUM(uv)                            d6_come_rate
     , SUM(user_ok6_num) * 100 / SUM(uv)                              d6_ok_rate
     , SUM(user_work6_num) * 100 / SUM(uv)                            d6_work_rate
     , SUM(user_come7_num) * 100 / SUM(uv)                            d7_come_rate
     , SUM(user_ok7_num) * 100 / SUM(uv)                              d7_ok_rate
     , SUM(user_work7_num) * 100 / SUM(uv)                            d7_work_rate
FROM t1
GROUP BY t1.d_cat
       , t1.goods_name_period
       , t1.d_linktype
       , t1.department
       , t1.user_group
       , t1.d_newuser
       , t1.d_toufang_source
    GROUPING SETS ( (t1.d_cat), (t1.d_cat, t1.goods_name_period), (t1.d_cat, t1.goods_name_period, t1.department )
       , (t1.d_cat, t1.goods_name_period, t1.department, t1.user_group), (t1.d_cat, t1.goods_name_period
       , t1.d_toufang_source) )
ORDER BY grouptype, t1.d_cat, t1.goods_name_period, t1.department, t1.user_group, t1.d_toufang_source;

dfs -touchz /dw/app/c_app_course_conv_by_period/dt=${datebuf}/_SUCCESS;
