DROP TEMPORARY FUNCTION IF EXISTS unicode2string;
CREATE TEMPORARY FUNCTION unicode2string AS 'com.td.bigdata.udf.unicode.Unicode2String' USING JAR 'hdfs:///user/admin/udf-2.0-SNAPSHOT-jar-with-dependencies.jar';

SET mapred.job.name="c_app_course_xt_user_profile#${datebuf}";
USE app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_xt_user_profile
(
    d_date              string COMMENT '创建日期',        --用户最新的领课时间
    cat                 string COMMENT '品类',
    member_id           int COMMENT '用户ID',
    contact_ex_nickname string COMMENT '用户名',
    phone               string COMMENT '联系电话',
    goods_name          string COMMENT '专栏',
    department          string COMMENT '部门',
    user_group          string COMMENT '组',
    sales_name          string COMMENT '销售姓名',
    cost_id             string COMMENT '广告账户',
    wx_rel_status       string COMMENT '微信关系',
    is_get_ticket       string COMMENT '是否领券',
    xe_id               string COMMENT '小鹅通ID',
    h5_id               int COMMENT 'h5_id',
    platform_name       string COMMENT '渠道名称',
    pos                 string COMMENT '版位',
    price               string COMMENT '价格',
    mobile              string COMMENT '手机号',
    link_type_v2        string COMMENT '链路类型',
    wx_add_time         string COMMENT '加微时间',
    pay_num             string COMMENT '一转订单数',
    pay_sum             string COMMENT '一转GMV',
    collect_time        string COMMENT '问卷填写时间',
    form_name           string COMMENT '问卷名称',
    form_cat            string COMMENT '问卷品类',
    extra               string COMMENT '问卷json',
    sex                 string COMMENT '性别',
    address             string COMMENT '地址',
    city_level          string COMMENT '城市等级',
    age                 string COMMENT '年龄',
    age_level           string COMMENT '年龄层',
    work                string COMMENT '职业',
    taiji_exp           string COMMENT '太极-学习历史',
    taiji_basic         string COMMENT '太极-学习基础',
    taiji_hope          string COMMENT '太极-核心问题',
    taiji_cause         string COMMENT '太极-学习原因',   -- 20240626新增维度
    taiji_interest      string COMMENT '太极-了解和兴趣', -- 20240919新增维度
    taiji_influence     string COMMENT '太极-健康问题的影响'
)
    COMMENT '培训主题数仓-app层-用户画像'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_xt_user_profile';

WITH base_user AS
    (SELECT TO_DATE(created_at)                                          AS d_date
          , cat
          , member_id
          , contact_ex_nickname
          , phone
          , REGEXP_REPLACE(TRIM(goods_name), '【2024', '【24')                goods_name
          , department
          , user_group
          , SPLIT(REGEXP_REPLACE(TRIM(sales_name), '[0-9]', ''), '（')[0] AS sales_name
          , CONCAT('id_', COALESCE(cost_id, 'other'))                       cost_id
          , wx_rel_status
          , is_get_ticket
          , xe_id
          , h5_id
          , platform_name
          , pos
          , price
          , mobile
          , link_type_v2
          , wx_add_time
          , special_id
     FROM dw.dwd_xt_user
     WHERE dt = '${datebuf}'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0)
   , collect_info AS
    (SELECT t2.user_id   AS                            xe_id
          , t2.collect_time
          , t2.form_name
          , t2.form_cat
          , t2.sex
          , t2.address
          , t3.city_live AS                            city_level
          , t2.age
          , CASE
                WHEN t2.age <= 40 THEN '40岁及以下'
                WHEN t2.age <= 45 THEN '41-45岁'
                WHEN t2.age <= 50 THEN '46-50岁'
                WHEN t2.age <= 55 THEN '51-55岁'
                WHEN t2.age <= 60 THEN '56-60岁'
                WHEN t2.age <= 65 THEN '61-65岁'
                WHEN t2.age <= 70 THEN '66-70岁'
                WHEN t2.age > 70 THEN '71岁及以上' END age_level
          , t2.work
          , t2.extra_original
          , GET_JSON_OBJECT(extra, '$.exp')            taiji_exp
          , GET_JSON_OBJECT(extra, '$.basic')          taiji_basic
          , GET_JSON_OBJECT(extra, '$.hope')           taiji_hope
          , GET_JSON_OBJECT(extra, '$.cause')          taiji_cause
          , GET_JSON_OBJECT(extra, '$.interest')       taiji_interest
          , GET_JSON_OBJECT(extra, '$.influence')      taiji_influence
     FROM (SELECT user_id
                , form_name
                , form_cat
                , collect_time
                , REGEXP_REPLACE(
                 REGEXP_REPLACE(
                         REGEXP_REPLACE(
                                 REGEXP_REPLACE(
                                         REGEXP_REPLACE(
                                                 REGEXP_REPLACE(extra, '您之前有学过太极课程吗？|您之前有学过太极或八段锦课程吗？', 'exp')
                                             , '您之前的太极、八段锦基础怎么样呢？|您之前的太极基础怎么样呢？', 'basic')
                                     , '您最希望解决的问题是【单选】', 'hope')
                             ,
                                 '您来小糖课堂学习太极、八段锦的核心原因是什么呢？|您来小糖课堂学习太极的核心原因是什么呢？|您来小糖课堂学习太极八段锦的核心原因是什么呢？',
                                 'cause')
                     , '您目前对太极养生的了解和兴趣程度如何', 'interest')
             , '现有的健康问题对您生活的影响如何', 'influence')       extra
                , GET_JSON_OBJECT(t1.extra, '$.age')                  age
                , GET_JSON_OBJECT(t1.extra, '$.sex')                  sex
                , CASE
                      WHEN GET_JSON_OBJECT(t1.extra, '$.address') IS NULL THEN '未填写'
                      WHEN form_id = 'in_pKWDfqVi97kzsKRG' THEN
                          CASE
                              WHEN GET_JSON_OBJECT(t1.extra, '$.address') LIKE '%北京%'
                                  THEN CONCAT('北京市', GET_JSON_OBJECT(t1.extra, '$.address'))
                              WHEN GET_JSON_OBJECT(t1.extra, '$.address') LIKE '%上海%'
                                  THEN CONCAT('上海市', GET_JSON_OBJECT(t1.extra, '$.address'))
                              WHEN GET_JSON_OBJECT(t1.extra, '$.address') LIKE '%天津%'
                                  THEN CONCAT('天津市', GET_JSON_OBJECT(t1.extra, '$.address'))
                              WHEN GET_JSON_OBJECT(t1.extra, '$.address') LIKE '%重庆%'
                                  THEN CONCAT('重庆市', GET_JSON_OBJECT(t1.extra, '$.address'))
                              ELSE GET_JSON_OBJECT(t1.extra, '$.address') END
                      ELSE GET_JSON_OBJECT(t1.extra, '$.address') END address
                , GET_JSON_OBJECT(t1.extra, '$.work')                 work
                , t1.extra_original
           FROM (SELECT user_id
                      , form_name
                      , collect_time
                      , REPLACE(
                       REPLACE(
                               REPLACE(
                                       REPLACE(
                                               REPLACE(unicode2string(extra), '地址', 'address')
                                           , '年龄', 'age')
                                   , '性别', 'sex')
                           , '您的职业', 'work')
                   , '职业', 'work')                                    extra
                      , unicode2string(extra)                           extra_original
                      , form_id
                      , CASE
                            WHEN form_name RLIKE '古典舞' THEN '古典舞'
                            WHEN form_name RLIKE '居家养生|中医' THEN '养生'
                            WHEN form_name RLIKE '太极' THEN '太极'
                            WHEN form_name RLIKE '瑜伽' THEN '瑜伽' END form_cat
                      , ROW_NUMBER() OVER (PARTITION BY user_id
                   ,CASE
                        WHEN form_name RLIKE '古典舞' THEN '古典舞'
                        WHEN form_name RLIKE '居家养生|中医' THEN '养生'
                        WHEN form_name RLIKE '太极' THEN '太极'
                        WHEN form_name RLIKE '瑜伽' THEN '瑜伽' END
                   ORDER BY collect_time DESC
                   ) AS                                                 rnum
                 FROM dw.tdlive_xiaoe_info_collect
                 WHERE form_id IN (
                                   'in_aitPUzd9GWs37HZ5' -- 《古典舞训练营》入学档案
                     , 'in_jsSBKhDAmYgsERFQ' -- 武当秘传太极养生入学登记
                     , 'in_Yj5KZFMUVn66uoqw' -- 武当秘传太极养生课入学登记
                     , 'in_V2MV5uHAnVyDbWPv' -- 【武当秘传】养生太极入学登记
                     , 'in_pKWDfqVi97kzsKRG' -- 古典舞训练营入学档案
                     , 'in_ugmjfklXOMiE6WQv' -- 《气血瑜伽养生训练营》入学登记
                     , 'in_chJFUHyf7Ni0YUig' -- 《居家养生益寿营》入学问卷
                     , 'in_66151f08a42a9' -- 古典舞训练营入学档案
                     , 'in_662b8f0e7afd8' -- 古典舞训练营入学档案
                     , 'in_AnYvAgJYkG1AwzwO' -- 武当太极八段锦养生营入学问卷【新版】
                     , 'in_C5s2oywysOIz2Hhu' -- 武当太极八段锦养生营入学问卷
                     , 'in_5Ti818ZkeidbIi0l' -- 居家养生训练营--入学问卷
                     , 'in_9cQJVHg8UuFqrXlN' -- 28天舒气润腑・养生太极筑基营入学档案
                     , 'in_QLqbx1e4U2vQZBnp' -- 【武当秘传】太极养生课入学登记
                     , 'in_ZzrMO2bd8ROyOLOl' -- 中医脏腑清毒营-入学问卷
                     , 'in_q3YSCatVOufe2WxO' -- 《气血瑜伽养生训练营》入学登记
                     , 'in_tZIEHP4FnLgfcOuh' -- 武当太极养生营入学问卷【新版】 20240827 汤文奇添加
                     , 'in_kn6mrjALSihv2Phc' --【武当秘传】太极养生入学登记 20240827 郑牧添加
                     )) t1
           WHERE t1.rnum = 1) t2
              LEFT JOIN dw.tdlive_dim_place_city t3
                        ON t2.address = t3.address)
   , buycourse AS
    ( -- 用户+归属期次对应的订单数和金额，不考虑退费
        SELECT a.user_id AS xe_id
             , a.owner_class
             , SUM(pay_num) pay_num
             , SUM(pay_sum) pay_sum
        FROM dw.tdlive_xiaoe_order_dt a
                 JOIN
             (SELECT xe_id
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%', 0.5, 1.0)
                         WHEN TRIM(goods_name) LIKE '%焕活养生%' THEN 1.0
                         WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN 1.0
                         WHEN TRIM(goods_name) RLIKE '系统课$|形韵课' THEN 1.0
                         WHEN TRIM(goods_name) RLIKE '试学课$' THEN 0.25
                         ELSE 0.0 END AS pay_num
                   , CASE
                         WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%', 999, 1980)
                         WHEN TRIM(goods_name) RLIKE '焕活养生|形韵课|瑜伽' THEN 1980
                         WHEN TRIM(goods_name) RLIKE '系统课$' THEN 3980
                         WHEN TRIM(goods_name) RLIKE '试学课$' THEN 999
                         ELSE 0 END   AS pay_sum
              FROM dw.tdlive_xiaoe_special
              WHERE goods_name NOT RLIKE '测试|定金|占座|老学员|回放'
                AND goods_name RLIKE '筑基|焕活养生|瑜伽|形韵课|(系统课|试学课)$'
                AND price_high > 19900) b
             ON a.resource_id = b.xe_id
        WHERE a.dt = '${datebuf}'
          AND TO_DATE(a.pay_time) <= '${datebuf}'
          AND a.resource_type IN (8, 100008)
          AND a.order_state IN (1, 10, 11)
          AND a.xiaoe_order_type != '开放API导入订单'
          AND a.price > 0 -- eg:用户A买课给用户B，用户B领课会生成0元订单，所以要限制正价课订单的支付金额>0
        GROUP BY a.user_id
               , a.owner_class)


INSERT
OVERWRITE
TABLE
app.c_app_course_xt_user_profile
PARTITION
(
dt = '${datebuf}'
)
SELECT t1.d_date
     , t1.cat
     , t1.member_id
     , t1.contact_ex_nickname
     , t1.phone
     , t1.goods_name
     , t1.department
     , t1.user_group
     , t1.sales_name
     , t1.cost_id
     , t1.wx_rel_status
     , t1.is_get_ticket
     , t1.xe_id
     , t1.h5_id
     , t1.platform_name
     , t1.pos
     , t1.price
     , t1.mobile
     , t1.link_type_v2
     , t1.wx_add_time
     , NVL(t3.pay_num, 0)                pay_num
     , NVL(t3.pay_sum, 0)                pay_sum
     , NVL(t2.collect_time, '未填写')    collect_time
     , NVL(t2.form_name, '未填写')       form_name
     , NVL(t2.form_cat, '未填写')        form_cat
     , NVL(t2.extra_original, '未填写')  extra_original
     , NVL(t2.sex, '未填写')             sex
     , NVL(t2.address, '未填写')         address
     , NVL(t2.city_level, '未填写')      city_level
     , NVL(t2.age, '未填写')             age
     , NVL(t2.age_level, '未填写')       age_level
     , NVL(t2.work, '未填写')            work
     , NVL(t2.taiji_exp, '未填写')       taiji_exp
     , NVL(t2.taiji_basic, '未填写')     taiji_basic
     , NVL(t2.taiji_hope, '未填写')      taiji_hope
     , NVL(t2.taiji_cause, '未填写')     taiji_cause
     , NVL(t2.taiji_interest, '未填写')  taiji_interest
     , NVL(t2.taiji_influence, '未填写') taiji_influence
FROM base_user t1
         LEFT JOIN collect_info t2
                   ON t1.xe_id = t2.xe_id AND t1.cat = t2.form_cat
         LEFT JOIN buycourse t3
                   ON t1.xe_id = t3.xe_id AND t1.special_id = t3.owner_class
;