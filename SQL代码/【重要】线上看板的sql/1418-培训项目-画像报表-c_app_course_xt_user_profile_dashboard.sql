SET mapred.job.name="c_app_course_xt_user_profile_dashboard#${datebuf}";
USE app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_xt_user_profile_dashboard
(
    d_date        string COMMENT '时间',
    grouptype     string COMMENT '分组类型',
    grouptype2    string COMMENT '画像类型',
    cat           string COMMENT '品类',
    goods_name    string COMMENT '期次',
    platform_name string COMMENT '渠道',
    pos           string COMMENT '版位',
    h5_id         string COMMENT 'h5_id',
    price         string COMMENT '价格',
    mobile        string COMMENT '手机号',
    link_type_v2  string COMMENT '链路',
    cost_id       string COMMENT '广告账户',
    portrait      string COMMENT '属性',
    user_nem      int COMMENT '例子数(个)',
    pay_num       float COMMENT '订单数(单)',
    pay_sum       float COMMENT 'GMV(元)',
    conv_rate     float COMMENT '转化率(%)',
    permission    string COMMENT '权限用户'
)
    COMMENT '培训项目-画像报表_新(期次分区)'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_xt_user_profile_dashboard';


SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=2048;
SET mapreduce.reduce.memory.mb=2048;
-- set hive.execution.engine = tez;   -- 潘孟姣240910：表里用了tez引擎和unionall操作，导致数据写入dt下的不同分区了，impala加载不出来


-- SELECT  '${datebuf}'
--        ,case GROUPING__ID when 254 then '太极-学习原因'
--                           when 253 then '太极-核心问题'
--                           when 251 then '太极-学习基础'
--                           when 247 then '太极-学习历史'
--                           when 239 then '职业'
--                           when 223 then '城市等级'
--                           when 191 then '年龄层'
--                           when 127 then '性别'
--             end as grouptype
--        ,goods_name
--        ,sex
--        ,age_level
--        ,city_level
--        ,work
--        ,taiji_exp
--        ,taiji_basic
--        ,taiji_hope
--        ,taiji_cause
--        ,COUNT(member_id) as user_num
--        ,sum(pay_num) as pay_num
--        ,sum(pay_sum) as pay_sum
--        ,sum(pay_num) / COUNT(member_id) * 100 as conv_rate
-- FROM app.c_app_course_xt_user_profile
-- WHERE dt = '${datebuf}'
-- and goods_name <> ''
--
-- GROUP BY  goods_name
--          ,sex
--          ,age_level
--          ,city_level
--          ,work
--          ,taiji_exp
--          ,taiji_basic
--          ,taiji_hope
--          ,taiji_cause
-- GROUPING SETS (  (goods_name,sex )
--                 ,(goods_name,age_level )
--                 ,(goods_name,city_level)
--                 ,(goods_name,work)
--                 ,(goods_name,taiji_exp)
--                 ,(goods_name,taiji_basic)
--                 ,(goods_name,taiji_hope)
--                 ,(goods_name,taiji_cause)
--                 )
-- ;
CREATE TEMPORARY TABLE c_app_course_xt_user_profile_dashboard_tmp AS
--1.性别
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                      AS grouptype
     , '性别'                                AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , sex                                   AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , sex
    GROUPING SETS (
       (cat, sex)
       , (cat, goods_name, sex)
       , (cat, goods_name, platform_name, sex)
       , (cat, goods_name, platform_name, pos, sex)
       , (cat, goods_name, platform_name, pos, h5_id, sex)
       , (cat, goods_name, platform_name, pos, h5_id, price, sex)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, sex)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, sex)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, cost_id, sex)
    )
UNION ALL
--2.年龄层
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                      AS grouptype
     , '年龄层'                              AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , age_level                             AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , age_level
    GROUPING SETS (
       (cat, age_level)
       , (cat, goods_name, age_level)
       , (cat, goods_name, platform_name, age_level)
       , (cat, goods_name, platform_name, pos, age_level)
       , (cat, goods_name, platform_name, pos, h5_id, age_level)
       , (cat, goods_name, platform_name, pos, h5_id, price, age_level)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, age_level)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, age_level)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, cost_id, age_level)
    )
UNION ALL
--3.城市等级
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                      AS grouptype
     , '城市等级'                            AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , city_level                            AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , city_level
    GROUPING SETS (
       (cat, city_level)
       , (cat, goods_name, city_level)
       , (cat, goods_name, platform_name, city_level)
       , (cat, goods_name, platform_name, pos, city_level)
       , (cat, goods_name, platform_name, pos, h5_id, city_level)
       , (cat, goods_name, platform_name, pos, h5_id, price, city_level)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, city_level)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, city_level)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, cost_id, city_level)
    )
UNION ALL
-- 4.职业
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                      AS grouptype
     , '职业'                                AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , work
     , COUNT(member_id)                      AS user_num
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , work
    GROUPING SETS (
       (cat, work)
       , (cat, goods_name, work)
       , (cat, goods_name, platform_name, work)
       , (cat, goods_name, platform_name, pos, work)
       , (cat, goods_name, platform_name, pos, h5_id, work)
       , (cat, goods_name, platform_name, pos, h5_id, price, work)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, work)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, work)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, cost_id, work)
    )
UNION ALL
-- 5.太极报名历史
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                      AS grouptype
     , '报名历史'                            AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , taiji_exp                             AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , taiji_exp
    GROUPING SETS (
       (cat, taiji_exp)
       , (cat, goods_name, taiji_exp)
       , (cat, goods_name, platform_name, taiji_exp)
       , (cat, goods_name, platform_name, pos, taiji_exp)
       , (cat, goods_name, platform_name, pos, h5_id, taiji_exp)
       , (cat, goods_name, platform_name, pos, h5_id, price, taiji_exp)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, taiji_exp)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, taiji_exp)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, cost_id, taiji_exp)
    )
UNION ALL
-- 6.太极基础
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                      AS grouptype
     , '学习基础'                            AS grouptype2 --20241125 tangwenqi 修复瑜伽画像数据，由太极基础改为学习基础
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , taiji_basic                           AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , taiji_basic
    GROUPING SETS (
       (cat, taiji_basic)
       , (cat, goods_name, taiji_basic)
       , (cat, goods_name, platform_name, taiji_basic)
       , (cat, goods_name, platform_name, pos, taiji_basic)
       , (cat, goods_name, platform_name, pos, h5_id, taiji_basic)
       , (cat, goods_name, platform_name, pos, h5_id, price, taiji_basic)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, taiji_basic)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, taiji_basic)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, cost_id, taiji_basic)
    )
UNION ALL
-- 7.太极核心问题
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                      AS grouptype
     , '核心问题'                            AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , taiji_hope                            AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , taiji_hope
    GROUPING SETS (
       (cat, taiji_hope)
       , (cat, goods_name, taiji_hope)
       , (cat, goods_name, platform_name, taiji_hope)
       , (cat, goods_name, platform_name, pos, taiji_hope)
       , (cat, goods_name, platform_name, pos, h5_id, taiji_hope)
       , (cat, goods_name, platform_name, pos, h5_id, price, taiji_hope)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, taiji_hope)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, taiji_hope)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, cost_id, taiji_hope)
    )
UNION ALL
-- 8.太极学习原因
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                      AS grouptype
     , '学习原因'                            AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , taiji_cause                           AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , taiji_cause
    GROUPING SETS (
       (cat, taiji_cause)
       , (cat, goods_name, taiji_cause)
       , (cat, goods_name, platform_name, taiji_cause)
       , (cat, goods_name, platform_name, pos, taiji_cause)
       , (cat, goods_name, platform_name, pos, h5_id, taiji_cause)
       , (cat, goods_name, platform_name, pos, h5_id, price, taiji_cause)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, taiji_cause)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, taiji_cause)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, cost_id, taiji_cause)
    )
UNION ALL
-- 9.太极的兴趣度
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                      AS grouptype
     , '兴趣度'                              AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , taiji_interest                        AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , taiji_interest
    GROUPING SETS (
       (cat, taiji_interest)
       , (cat, goods_name, taiji_interest)
       , (cat, goods_name, platform_name, taiji_interest)
       , (cat, goods_name, platform_name, pos, taiji_interest)
       , (cat, goods_name, platform_name, pos, h5_id, taiji_interest)
       , (cat, goods_name, platform_name, pos, h5_id, price, taiji_interest)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, taiji_interest)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, taiji_interest)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, cost_id, taiji_interest)
    )
UNION ALL
-- 10.太极健康问题的紧迫度
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 510 THEN '1_品类'
           WHEN 254 THEN '2_品类_期次'
           WHEN 126 THEN '3_品类_期次x渠道'
           WHEN 62 THEN '4_品类_期次x渠道x版位'
           WHEN 30 THEN '5_品类_期次x渠道x版位xh5_id'
           WHEN 14 THEN '6_品类_期次x渠道x版位xh5_idx价格'
           WHEN 6 THEN '7_品类_期次x渠道x版位xh5_idx价格x手机号'
           WHEN 2 THEN '8_品类_期次x渠道x版位xh5_idx价格x手机号x链路'
           WHEN 0 THEN '9_品类_期次x渠道x版位xh5_idx价格x手机号x链路x账户'
    END                                      AS grouptype
     , '紧迫度'                              AS grouptype2
     , cat
     , goods_name
     , platform_name
     , pos
     , h5_id
     , price
     , mobile
     , link_type_v2
     , cost_id
     , taiji_influence                       AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
  AND goods_name NOT LIKE '%测试%'
GROUP BY cat
       , goods_name
       , platform_name
       , pos
       , h5_id
       , price
       , mobile
       , link_type_v2
       , cost_id
       , taiji_influence
    GROUPING SETS (
       (cat, taiji_influence)
       , (cat, goods_name, taiji_influence)
       , (cat, goods_name, platform_name, taiji_influence)
       , (cat, goods_name, platform_name, pos, taiji_influence)
       , (cat, goods_name, platform_name, pos, h5_id, taiji_influence)
       , (cat, goods_name, platform_name, pos, h5_id, price, taiji_influence)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, taiji_influence)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, taiji_influence)
       , (cat, goods_name, platform_name, pos, h5_id, price, mobile, link_type_v2, cost_id, taiji_influence)
    )
;

INSERT OVERWRITE TABLE app.c_app_course_xt_user_profile_dashboard PARTITION (dt = '${datebuf}')
SELECT a.d_date
     , a.grouptype
     , a.grouptype2
     , a.cat
     , a.goods_name
     , a.platform_name
     , a.pos
     , a.h5_id
     , a.price
     , a.mobile
     , a.link_type_v2
     , a.cost_id
     , a.portrait
     , a.user_nem
     , a.pay_num
     , a.pay_sum
     , a.conv_rate
     , CONCAT_WS(',', all_p.emails, pp.emails, ct.emails) AS permission
FROM c_app_course_xt_user_profile_dashboard_tmp a
         LEFT JOIN (SELECT emails
                    FROM dws.dws_report_permission_day
                    WHERE dt = '${datebuf}'
                      AND report_id = '1418'
                      AND permission_type = 'all') all_p
                   ON 1 = 1
         LEFT JOIN (SELECT platform_name, pos, emails
                    FROM dws.dws_report_permission_day
                    WHERE dt = '${datebuf}'
                      AND report_id = '1418'
                      AND permission_type = 'platform_pos') pp
                   ON a.platform_name = pp.platform_name
                       AND a.pos = pp.pos
         LEFT JOIN (SELECT cat, emails
                    FROM dws.dws_report_permission_day
                    WHERE dt = '${datebuf}'
                      AND report_id = '1418'
                      AND permission_type = 'cat') ct
                   ON a.cat = ct.cat;