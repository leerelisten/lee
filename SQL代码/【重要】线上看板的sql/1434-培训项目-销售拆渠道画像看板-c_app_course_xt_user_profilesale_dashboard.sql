SET mapred.job.name="c_app_course_xt_user_profilesale_dashboard#${datebuf}";
USE app;
CREATE TABLE IF NOT EXISTS app.c_app_course_xt_user_profilesale_dashboard
(
    d_date        string COMMENT '时间',
    grouptype     string COMMENT '分组类型',
    grouptype2    string COMMENT '画像类型',
    is_abroad     string COMMENT '海外/国内',
    cat           string COMMENT '品类',
    goods_name    string COMMENT '期次',
    platform_name string COMMENT '渠道',
    pos           string COMMENT '版位',
    department    string COMMENT '部门',
    user_group    string COMMENT '组',
    sales_name    string COMMENT '销售姓名',
    --price         string COMMENT '价格',
    --mobile        string COMMENT '手机号',
    --link_type_v2  string COMMENT '链路',
    --cost_id       string COMMENT '广告账户',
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
    LOCATION '/dw/app/c_app_course_xt_user_profilesale_dashboard';


SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=2048;
SET mapreduce.reduce.memory.mb=2048;
-- set hive.execution.engine = tez;   -- 潘孟姣240910：表里用了tez引擎和unionall操作，导致数据写入dt下的不同分区了，impala加载不出来


CREATE TEMPORARY TABLE c_app_course_xt_user_profilesale_dashboard_tmp AS
--1.性别
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类_期次'
           WHEN 30 THEN '3_海内外x品类_期次x渠道'
           WHEN 14 THEN '4_海内外x品类_期次x渠道x版位'
           WHEN 6 THEN '5_海内外x品类_期次x渠道x版位x部门'
           WHEN 2 THEN '6_海内外x品类_期次x渠道x版位x部门x组'
           WHEN 0 THEN '7_海内外x品类_期次x渠道x版位x部门x组x销售'
    END                                      AS grouptype
     , '性别'                                AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , platform_name
     , pos
     , department
     , user_group
     , sales_name
     --, price
     --, mobile
     --, link_type_v2
     --, cost_id
     , sex                                   AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
GROUP BY is_abroad
       , cat
       , goods_name
       , platform_name
       , pos
       , department
       , user_group
       , sales_name
--, price
--, mobile
--, link_type_v2
--, cost_id
       , sex
    GROUPING SETS (
       (is_abroad, cat, sex)
       , (is_abroad, cat, goods_name, sex)
       , (is_abroad, cat, goods_name, platform_name, sex)
       , (is_abroad, cat, goods_name, platform_name, pos, sex)
       , (is_abroad, cat, goods_name, platform_name, pos, department, sex)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, sex)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, sales_name, sex)
    )
UNION ALL
--2.年龄层
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类_期次'
           WHEN 30 THEN '3_海内外x品类_期次x渠道'
           WHEN 14 THEN '4_海内外x品类_期次x渠道x版位'
           WHEN 6 THEN '5_海内外x品类_期次x渠道x版位x部门'
           WHEN 2 THEN '6_海内外x品类_期次x渠道x版位x部门x组'
           WHEN 0 THEN '7_海内外x品类_期次x渠道x版位x部门x组x销售'
    END                                      AS grouptype
     , '年龄层'                              AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , platform_name
     , pos
     , department
     , user_group
     , sales_name
     --, price
     --, mobile
     --, link_type_v2
     --, cost_id
     , age_level                             AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
GROUP BY is_abroad
       , cat
       , goods_name
       , platform_name
       , pos
       , department
       , user_group
       , sales_name
--, price
--, mobile
--, link_type_v2
--, cost_id
       , age_level
    GROUPING SETS (
       (is_abroad, cat, age_level)
       , (is_abroad, cat, goods_name, age_level)
       , (is_abroad, cat, goods_name, platform_name, age_level)
       , (is_abroad, cat, goods_name, platform_name, pos, age_level)
       , (is_abroad, cat, goods_name, platform_name, pos, department, age_level)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, age_level)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, sales_name, age_level)
    )
UNION ALL
--3.城市等级
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类_期次'
           WHEN 30 THEN '3_海内外x品类_期次x渠道'
           WHEN 14 THEN '4_海内外x品类_期次x渠道x版位'
           WHEN 6 THEN '5_海内外x品类_期次x渠道x版位x部门'
           WHEN 2 THEN '6_海内外x品类_期次x渠道x版位x部门x组'
           WHEN 0 THEN '7_海内外x品类_期次x渠道x版位x部门x组x销售'
    END                                      AS grouptype
     , '城市等级'                            AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , platform_name
     , pos
     , department
     , user_group
     , sales_name
     --, price
     --, mobile
     --, link_type_v2
     --, cost_id
     , city_level                            AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
GROUP BY is_abroad
       , cat
       , goods_name
       , platform_name
       , pos
       , department
       , user_group
       , sales_name
--, price
--, mobile
--, link_type_v2
--, cost_id
       , city_level
    GROUPING SETS (
       (is_abroad, cat, city_level)
       , (is_abroad, cat, goods_name, city_level)
       , (is_abroad, cat, goods_name, platform_name, city_level)
       , (is_abroad, cat, goods_name, platform_name, pos, city_level)
       , (is_abroad, cat, goods_name, platform_name, pos, department, city_level)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, city_level)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, sales_name, city_level)
    )
UNION ALL
-- 4.职业
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类_期次'
           WHEN 30 THEN '3_海内外x品类_期次x渠道'
           WHEN 14 THEN '4_海内外x品类_期次x渠道x版位'
           WHEN 6 THEN '5_海内外x品类_期次x渠道x版位x部门'
           WHEN 2 THEN '6_海内外x品类_期次x渠道x版位x部门x组'
           WHEN 0 THEN '7_海内外x品类_期次x渠道x版位x部门x组x销售'
    END                                      AS grouptype
     , '职业'                                AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , platform_name
     , pos
     , department
     , user_group
     , sales_name
     --, price
     --, mobile
     --, link_type_v2
     --, cost_id
     , work
     , COUNT(member_id)                      AS user_num
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
GROUP BY is_abroad
       , cat
       , goods_name
       , platform_name
       , pos
       , department
       , user_group
       , sales_name
--, price
--, mobile
--, link_type_v2
--, cost_id
       , work
    GROUPING SETS (
       (is_abroad, cat, work)
       , (is_abroad, cat, goods_name, work)
       , (is_abroad, cat, goods_name, platform_name, work)
       , (is_abroad, cat, goods_name, platform_name, pos, work)
       , (is_abroad, cat, goods_name, platform_name, pos, department, work)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, work)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, sales_name, work)
    )
UNION ALL
-- 5.太极报名历史
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类_期次'
           WHEN 30 THEN '3_海内外x品类_期次x渠道'
           WHEN 14 THEN '4_海内外x品类_期次x渠道x版位'
           WHEN 6 THEN '5_海内外x品类_期次x渠道x版位x部门'
           WHEN 2 THEN '6_海内外x品类_期次x渠道x版位x部门x组'
           WHEN 0 THEN '7_海内外x品类_期次x渠道x版位x部门x组x销售'
    END                                      AS grouptype
     , '报名历史'                            AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , platform_name
     , pos
     , department
     , user_group
     , sales_name
     --, price
     --, mobile
     --, link_type_v2
     --, cost_id
     , taiji_exp                             AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
GROUP BY is_abroad
       , cat, goods_name
       , platform_name
       , pos
       , department
       , user_group
       , sales_name
--, price
--, mobile
--, link_type_v2
--, cost_id
       , taiji_exp
    GROUPING SETS (
       (is_abroad, cat, taiji_exp)
       , (is_abroad, cat, goods_name, taiji_exp)
       , (is_abroad, cat, goods_name, platform_name, taiji_exp)
       , (is_abroad, cat, goods_name, platform_name, pos, taiji_exp)
       , (is_abroad, cat, goods_name, platform_name, pos, department, taiji_exp)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, taiji_exp)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, sales_name, taiji_exp)
    )
UNION ALL
-- 6.太极基础
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类_期次'
           WHEN 30 THEN '3_海内外x品类_期次x渠道'
           WHEN 14 THEN '4_海内外x品类_期次x渠道x版位'
           WHEN 6 THEN '5_海内外x品类_期次x渠道x版位x部门'
           WHEN 2 THEN '6_海内外x品类_期次x渠道x版位x部门x组'
           WHEN 0 THEN '7_海内外x品类_期次x渠道x版位x部门x组x销售'
    END                                      AS grouptype
     , '太极基础'                            AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , platform_name
     , pos
     , department
     , user_group
     , sales_name
     --, price
     --, mobile
     --, link_type_v2
     --, cost_id
     , taiji_basic                           AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
GROUP BY is_abroad
       , cat, goods_name
       , platform_name
       , pos
       , department
       , user_group
       , sales_name
--, price
--, mobile
--, link_type_v2
--, cost_id
       , taiji_basic
    GROUPING SETS (
       (is_abroad, cat, taiji_basic)
       , (is_abroad, cat, goods_name, taiji_basic)
       , (is_abroad, cat, goods_name, platform_name, taiji_basic)
       , (is_abroad, cat, goods_name, platform_name, pos, taiji_basic)
       , (is_abroad, cat, goods_name, platform_name, pos, department, taiji_basic)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, taiji_basic)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, sales_name, taiji_basic)
    )
UNION ALL
-- 7.太极核心问题
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类_期次'
           WHEN 30 THEN '3_海内外x品类_期次x渠道'
           WHEN 14 THEN '4_海内外x品类_期次x渠道x版位'
           WHEN 6 THEN '5_海内外x品类_期次x渠道x版位x部门'
           WHEN 2 THEN '6_海内外x品类_期次x渠道x版位x部门x组'
           WHEN 0 THEN '7_海内外x品类_期次x渠道x版位x部门x组x销售'
    END                                      AS grouptype
     , '核心问题'                            AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , platform_name
     , pos
     , department
     , user_group
     , sales_name
     --, price
     --, mobile
     --, link_type_v2
     --, cost_id
     , taiji_hope                            AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
GROUP BY is_abroad
       , cat, goods_name
       , platform_name
       , pos
       , department
       , user_group
       , sales_name
--, price
--, mobile
--, link_type_v2
--, cost_id
       , taiji_hope
    GROUPING SETS (
       (is_abroad, cat, taiji_hope)
       , (is_abroad, cat, goods_name, taiji_hope)
       , (is_abroad, cat, goods_name, platform_name, taiji_hope)
       , (is_abroad, cat, goods_name, platform_name, pos, taiji_hope)
       , (is_abroad, cat, goods_name, platform_name, pos, department, taiji_hope)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, taiji_hope)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, sales_name, taiji_hope)
    )
UNION ALL
-- 8.太极学习原因
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类_期次'
           WHEN 30 THEN '3_海内外x品类_期次x渠道'
           WHEN 14 THEN '4_海内外x品类_期次x渠道x版位'
           WHEN 6 THEN '5_海内外x品类_期次x渠道x版位x部门'
           WHEN 2 THEN '6_海内外x品类_期次x渠道x版位x部门x组'
           WHEN 0 THEN '7_海内外x品类_期次x渠道x版位x部门x组x销售'
    END                                      AS grouptype
     , '学习原因'                            AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , platform_name
     , pos
     , department
     , user_group
     , sales_name
     --, price
     --, mobile
     --, link_type_v2
     --, cost_id
     , taiji_cause                           AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
GROUP BY is_abroad
       , cat, goods_name
       , platform_name
       , pos
       , department
       , user_group
       , sales_name
--, price
--, mobile
--, link_type_v2
--, cost_id
       , taiji_cause
    GROUPING SETS (
       (is_abroad, cat, taiji_cause)
       , (is_abroad, cat, goods_name, taiji_cause)
       , (is_abroad, cat, goods_name, platform_name, taiji_cause)
       , (is_abroad, cat, goods_name, platform_name, pos, taiji_cause)
       , (is_abroad, cat, goods_name, platform_name, pos, department, taiji_cause)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, taiji_cause)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, sales_name, taiji_cause)
    )
UNION ALL
-- 9.太极的兴趣度
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类_期次'
           WHEN 30 THEN '3_海内外x品类_期次x渠道'
           WHEN 14 THEN '4_海内外x品类_期次x渠道x版位'
           WHEN 6 THEN '5_海内外x品类_期次x渠道x版位x部门'
           WHEN 2 THEN '6_海内外x品类_期次x渠道x版位x部门x组'
           WHEN 0 THEN '7_海内外x品类_期次x渠道x版位x部门x组x销售'
    END                                      AS grouptype
     , '兴趣度'                              AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , platform_name
     , pos
     , department
     , user_group
     , sales_name
     --, price
     --, mobile
     --, link_type_v2
     --, cost_id
     , taiji_interest                        AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
GROUP BY is_abroad
       , cat, goods_name
       , platform_name
       , pos
       , department
       , user_group
       , sales_name
--, price
--, mobile
--, link_type_v2
--, cost_id
       , taiji_interest
    GROUPING SETS (
       (is_abroad, cat, taiji_interest)
       , (is_abroad, cat, goods_name, taiji_interest)
       , (is_abroad, cat, goods_name, platform_name, taiji_interest)
       , (is_abroad, cat, goods_name, platform_name, pos, taiji_interest)
       , (is_abroad, cat, goods_name, platform_name, pos, department, taiji_interest)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, taiji_interest)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, sales_name, taiji_interest)
    )
UNION ALL
-- 10.太极健康问题的紧迫度
SELECT '${datebuf}'                          AS d_date
     , CASE GROUPING__ID
           WHEN 126 THEN '1_海内外x品类'
           WHEN 62 THEN '2_海内外x品类_期次'
           WHEN 30 THEN '3_海内外x品类_期次x渠道'
           WHEN 14 THEN '4_海内外x品类_期次x渠道x版位'
           WHEN 6 THEN '5_海内外x品类_期次x渠道x版位x部门'
           WHEN 2 THEN '6_海内外x品类_期次x渠道x版位x部门x组'
           WHEN 0 THEN '7_海内外x品类_期次x渠道x版位x部门x组x销售'
    END                                      AS grouptype
     , '紧迫度'                              AS grouptype2
     , is_abroad
     , cat
     , goods_name
     , platform_name
     , pos
     , department
     , user_group
     , sales_name
     --, price
     --, mobile
     --, link_type_v2
     --, cost_id
     , taiji_influence                       AS portrait
     , COUNT(member_id)                      AS user_nem
     , SUM(pay_num)                          AS pay_num
     , SUM(pay_sum)                          AS pay_sum
     , SUM(pay_num) / COUNT(member_id) * 100 AS conv_rate
FROM app.c_app_course_xt_user_profile
WHERE dt = '${datebuf}'
  AND goods_name <> ''
GROUP BY is_abroad
       , cat
       , goods_name
       , platform_name
       , pos
       , department
       , user_group
       , sales_name
--, price
--, mobile
--, link_type_v2
--, cost_id
       , taiji_influence
    GROUPING SETS (
       (is_abroad, cat, taiji_influence)
       , (is_abroad, cat, goods_name, taiji_influence)
       , (is_abroad, cat, goods_name, platform_name, taiji_influence)
       , (is_abroad, cat, goods_name, platform_name, pos, taiji_influence)
       , (is_abroad, cat, goods_name, platform_name, pos, department, taiji_influence)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, taiji_influence)
       , (is_abroad, cat, goods_name, platform_name, pos, department, user_group, sales_name, taiji_influence)
    )
;

INSERT OVERWRITE TABLE app.c_app_course_xt_user_profilesale_dashboard PARTITION (dt = '${datebuf}')
SELECT d_date
     , grouptype
     , grouptype2
     , is_abroad
     , cat
     , goods_name
     , platform_name
     , pos
     , department
     , user_group
     , sales_name
     , portrait
     , user_nem
     , pay_num
     , pay_sum
     , conv_rate
     , CONCAT(
        IF(cat = '瑜伽', 'luohao@tangdou.com,yangchen@tangdou.com,wangyating@tangdou.com,', ''), --20241126新增瑜伽权限
        CONCAT(
                'fuchuanhong@tangdou.com,yinky@tangdou.com,zhout@tangdou.com,wangdonglei@tangdou.com,zhengm@tangdou.com,tangwenqi@tangdou.com,liyifei@tangdou.com,kangbin@tangdou.com,shuchang@tangdou.com,xieliang@tangdou.com,wangzy@tangdou.com,chenghr@tangdou.com,'
            , CASE
                  WHEN department = '销售一部' THEN 'chenghr@tangdou.com'
                  WHEN department = '销售二部' THEN 'wangzy@tangdou.com'
                  WHEN department = '销售三部' THEN 'zhangyonggui@tangdou.com'
                  WHEN department = '销售X部' THEN 'wangzy@tangdou.com,zhangyonggui@tangdou.com'
                  ELSE '' END
        )) AS permission
FROM c_app_course_xt_user_profilesale_dashboard_tmp