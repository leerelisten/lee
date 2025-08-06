DROP TEMPORARY FUNCTION IF EXISTS unicode2string;
CREATE TEMPORARY FUNCTION unicode2string AS 'com.td.bigdata.udf.unicode.Unicode2String' USING JAR 'hdfs:///wuhan_hive/udf_jars/udf-2.0-SNAPSHOT-jar-with-dependencies.jar';


CREATE TABLE IF NOT EXISTS dwd.dwd_xiaoe_info_collect
(
    `user_id`         string COMMENT '用户ID',
    `form_name`       STRING COMMENT '问卷名',
    `cat`             STRING COMMENT '问卷品类',
    `collect_time`    STRING COMMENT '问卷时间',
    `sex`             STRING COMMENT '性别',
    `age`             STRING COMMENT '年龄',
    `address`         STRING COMMENT '住址',
    `work`            STRING COMMENT '工作',
    `taiji_exp`       STRING COMMENT '是否学过太极',
    `taiji_basic`     STRING COMMENT '太极基础',
    `taiji_hope`      STRING COMMENT '希望解决的问题',
    `taiji_cause`     STRING COMMENT '学习目的',
    `taiji_interest`  STRING COMMENT '对课程了解程度和兴趣度',
    `taiji_influence` STRING COMMENT '现在健康情况是否影响生活',
    `extra_original`  STRING COMMENT '原始问卷'
)
    COMMENT 'DWD层用户画像表'
    STORED AS ORC;

INSERT OVERWRITE TABLE dwd.dwd_xiaoe_info_collect
SELECT user_id
     , form_name
     , cat
     , collect_time
     , GET_JSON_OBJECT(t1.extra, '$.sex')                     sex
     , GET_JSON_OBJECT(t1.extra, '$.age')                     age
     , CASE
           WHEN GET_JSON_OBJECT(t1.extra, '$.address') IS NULL THEN '未填写'
           WHEN form_id = 'in_pKWDfqVi97kzsKRG'
               THEN CASE
                        WHEN GET_JSON_OBJECT(t1.extra, '$.address') LIKE '%北京%'
                            THEN CONCAT('北京市', GET_JSON_OBJECT(t1.extra, '$.address'))
                        WHEN GET_JSON_OBJECT(t1.extra, '$.address') LIKE '%上海%'
                            THEN CONCAT('上海市', GET_JSON_OBJECT(t1.extra, '$.address'))
                        WHEN GET_JSON_OBJECT(t1.extra, '$.address') LIKE '%天津%'
                            THEN CONCAT('天津市', GET_JSON_OBJECT(t1.extra, '$.address'))
                        WHEN GET_JSON_OBJECT(t1.extra, '$.address') LIKE '%重庆%'
                            THEN CONCAT('重庆市', GET_JSON_OBJECT(t1.extra, '$.address'))
                        ELSE GET_JSON_OBJECT(t1.extra, '$.address') END
           ELSE GET_JSON_OBJECT(t1.extra, '$.address') END AS address
     , GET_JSON_OBJECT(t1.extra, '$.work')                 AS work
     , GET_JSON_OBJECT(t1.extra, '$.exp')                  AS taiji_exp
     , GET_JSON_OBJECT(t1.extra, '$.basic')                AS taiji_basic
     , GET_JSON_OBJECT(t1.extra, '$.hope')                 AS taiji_hope
     , GET_JSON_OBJECT(t1.extra, '$.cause')                AS taiji_cause
     , GET_JSON_OBJECT(t1.extra, '$.interest')             AS taiji_interest
     , GET_JSON_OBJECT(t1.extra, '$.influence')            AS taiji_influence
     , extra_original

FROM (SELECT user_id
           , form_name
           , collect_time
           , extra_original
           , REGEXP_REPLACE(
            REGEXP_REPLACE(
                    REGEXP_REPLACE(
                            REGEXP_REPLACE(
                                    REGEXP_REPLACE(
                                            REGEXP_REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
                                                                                                   (REPLACE(extra_original, '地址', 'address')),
                                                                                                   '年龄',
                                                                                                   'age'), '性别',
                                                                                           'sex'), '您的职业是',
                                                                                   'work'), '您的职业',
                                                                           'work'), '职业', 'work'),
                                                           '您之前有学过太极课程吗？|您之前有学过太极或八段锦课程吗？|3、您之前有学过瑜伽课程吗？【单选题】',
                                                           'exp')
                                        ,
                                            '您之前的太极、八段锦基础怎么样呢？|您之前的太极基础怎么样呢？|2、您之前的瑜伽基础怎么样呢\\?【单选题】',
                                            'basic')
                                , '您最希望解决的问题是【单选】|4、您最想解决的身体问题是？【单选题】|您最希望解决的问题是',
                                    'hope')
                        ,
                            '您来小糖课堂学习太极、八段锦的核心原因是什么呢？|您来小糖课堂学习太极的核心原因是什么呢？|您来小糖课堂学习太极八段锦的核心原因是什么呢？|1、您来小糖课堂学习瑜伽的初衷是什么呢\\?【单选题】',
                            'cause')
                , '您目前对太极养生的了解和兴趣程度如何|您目前对道门八段锦的了解程度如何', 'interest')
        , '现有的健康问题对您生活的影响如何', 'influence')   extra -- 20241125 增加瑜伽职业解析
           , form_id
           , CASE
                 WHEN form_name RLIKE '古典舞' THEN '古典舞'
                 WHEN form_name RLIKE '居家养生|中医' THEN '养生'
                 WHEN form_name RLIKE '太极' THEN '太极'
                 WHEN form_name RLIKE '道门八段锦' THEN '道门八段锦'
                 WHEN form_name RLIKE '瑜伽' THEN '瑜伽' END cat
           , ROW_NUMBER() OVER (PARTITION BY user_id,CASE
                                                         WHEN form_name RLIKE '古典舞' THEN '古典舞'
                                                         WHEN form_name RLIKE '居家养生|中医' THEN '养生'
                                                         WHEN form_name RLIKE '太极' THEN '太极'
                                                         WHEN form_name RLIKE '道门八段锦' THEN '道门八段锦'
                                                         WHEN form_name RLIKE '瑜伽' THEN '瑜伽' END
        ORDER BY collect_time DESC) AS                       rnk
      FROM (SELECT *, REPLACE(REPLACE(unicode2string(extra), '\\n', ' '), '\n', '') AS extra_original
            FROM ods.ods_xiaoe_info_collect) a) t1
WHERE rnk = 1;