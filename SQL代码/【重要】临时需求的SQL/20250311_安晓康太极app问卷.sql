
CREATE TEMPORARY FUNCTION unicode2string AS 'com.td.bigdata.udf.unicode.Unicode2String' USING JAR 'hdfs:///wuhan_hive/udf_jars/udf-2.0-SNAPSHOT-jar-with-dependencies.jar';

drop TABLE temp.dws_sale_questionnaire_day;
CREATE table temp.dws_sale_questionnaire_day as
SELECT t2.user_id   AS                            xe_id
     , t2.form_name
     , t2.form_cat
     , t2.collect_time
     , t2.sex
     , t2.age
     ,CASE  when t2.age <= 40 then '40岁及以下'
            when t2.age   BETWEEN 41 and  50 then '41~50岁'
            when t2.age   BETWEEN 51 and  60 then '51~60岁'
            when t2.age   BETWEEN 61 and  70 then '61~70岁'
            when t2.age >= 71 then '71岁及以上' end as age_level

     , t2.address
     , t3.city_live AS                            city_level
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
           , extra_original
           , GET_JSON_OBJECT(t1.extra, '$.age')                  age
           , GET_JSON_OBJECT(t1.extra, '$.sex')                  sex
           , GET_JSON_OBJECT(t1.extra, '$.work')                 work


           , REGEXP_REPLACE(
            REGEXP_REPLACE(
                    REGEXP_REPLACE(
                            REGEXP_REPLACE(
                                    REGEXP_REPLACE(
                                            REGEXP_REPLACE(extra, '您之前有学过太极课程吗？|您之前有学过太极或八段锦课程吗？| 3、您之前有学过瑜伽课程吗？【单选题】', 'exp')
                                        , '您之前的太极、八段锦基础怎么样呢？|您之前的太极基础怎么样呢？|2、您之前的瑜伽基础怎么样呢\\?【单选题】', 'basic')
                                , '您最希望解决的问题是【单选】|4、您最想解决的身体问题是？【单选题】', 'hope')
                        ,
                            '您来小糖课堂学习太极、八段锦的核心原因是什么呢？|您来小糖课堂学习太极的核心原因是什么呢？|您来小糖课堂学习太极八段锦的核心原因是什么呢？|1、您来小糖课堂学习瑜伽的初衷是什么呢\\?【单选题】',
                            'cause')
                , '您目前对太极养生的了解和兴趣程度如何', 'interest')
        , '现有的健康问题对您生活的影响如何', 'influence')       extra --20241125 汤文奇 增加瑜伽问卷解析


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
                 ELSE GET_JSON_OBJECT(t1.extra, '$.address') END address


      FROM (SELECT user_id
                 , form_name
                 , collect_time
                 , unicode2string(extra)  AS                       extra_original
                 , REPLACE(REPLACE(REPLACE(REPLACE(REPLACE((REPLACE(unicode2string(extra), '地址', 'address')), '年龄',
                                                           'age'), '性别', 'sex'), '您的职业是', 'work'), '您的职业',
                                   'work') , '职业', 'work')                                extra -- 20241125 增加瑜伽职业解析
                 , form_id
                 , CASE
                       WHEN form_name RLIKE '古典舞' THEN '古典舞'
                       WHEN form_name RLIKE '居家养生|中医' THEN '养生'
                       WHEN form_name RLIKE '太极' THEN '太极'
                       WHEN form_name RLIKE '瑜伽' THEN '瑜伽' END form_cat
                 , ROW_NUMBER() OVER (PARTITION BY user_id,CASE
                                                               WHEN form_name RLIKE '古典舞' THEN '古典舞'
                                                               WHEN form_name RLIKE '居家养生|中医' THEN '养生'
                                                               WHEN form_name RLIKE '太极' THEN '太极'
                                                               WHEN form_name RLIKE '瑜伽' THEN '瑜伽' END
              ORDER BY collect_time DESC) AS                       rnum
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
                , 'in_1Qdxal5JRpMcUGOa' -- 武当秘传太极养生功•5天精修训练营入学问卷【海外】 20250213 康斌添加
                , 'in_uJWL1W5JZ8ly2Fpx' --《经络瑜伽养生训练营》入学登记-安妮老师20250310 郑牧添加
                , 'in_app_form'         --太极APP问卷 20250312康斌添加
                )) t1
      WHERE t1.rnum = 1) t2
         LEFT JOIN dw.tdlive_dim_place_city t3
                   ON t2.address = t3.address;



DROP TABLE xiaoe_info_collect;
CREATE TEMPORARY TABLE xiaoe_info_collect AS
SELECT CASE
           -- 匹配 "71岁及以上"
           WHEN REGEXP_EXTRACT(extra_original, '"你的年龄？":"([0-9]+岁及以上)"', 1) != ''
               THEN REGEXP_EXTRACT(extra_original, '"你的年龄？":"([0-9]+岁及以上)"', 1)
           -- 匹配 "40岁及以下"
           WHEN REGEXP_EXTRACT(extra_original, '"你的年龄？":"([0-9]+岁及以下)"', 1) != ''
               THEN REGEXP_EXTRACT(extra_original, '"你的年龄？":"([0-9]+岁及以下)"', 1)
           -- 匹配 "51岁到60岁之间"
           WHEN REGEXP_EXTRACT(extra_original, '"你的年龄？":"([0-9]+岁到[0-9]+岁之间)"', 1) != ''
               THEN CONCAT(
                   REGEXP_EXTRACT(extra_original, '"你的年龄？":"([0-9]+)岁到', 1),
                   '~',
                   REGEXP_EXTRACT(extra_original, '"你的年龄？":"[0-9]+岁到([0-9]+)岁之间"', 1),
                   '岁'
               )
           -- 默认值
           ELSE '未知'
           END AS age_level,
       xe_id
        ,
       form_name
FROM temp.dws_sale_questionnaire_day
WHERE form_name = 'APP问卷V1'
GROUP BY CASE
             -- 匹配 "71岁及以上"
             WHEN REGEXP_EXTRACT(extra_original, '"你的年龄？":"([0-9]+岁及以上)"', 1) != ''
                 THEN REGEXP_EXTRACT(extra_original, '"你的年龄？":"([0-9]+岁及以上)"', 1)
             -- 匹配 "40岁及以下"
             WHEN REGEXP_EXTRACT(extra_original, '"你的年龄？":"([0-9]+岁及以下)"', 1) != ''
                 THEN REGEXP_EXTRACT(extra_original, '"你的年龄？":"([0-9]+岁及以下)"', 1)
             -- 匹配 "51岁到60岁之间"
             WHEN REGEXP_EXTRACT(extra_original, '"你的年龄？":"([0-9]+岁到[0-9]+岁之间)"', 1) != ''
                 THEN CONCAT(
                     REGEXP_EXTRACT(extra_original, '"你的年龄？":"([0-9]+)岁到', 1),
                     '~',
                     REGEXP_EXTRACT(extra_original, '"你的年龄？":"[0-9]+岁到([0-9]+)岁之间"', 1),
                     '岁'
                 )
             -- 默认值
             ELSE '未知'
             END, xe_id, form_name

UNION ALL
SELECT age_level,
       xe_id,
       form_name
FROM temp.dws_sale_questionnaire_day
WHERE form_name <> 'APP问卷V1'
GROUP BY age_level, xe_id, form_name
;



drop TABLE user_info;
CREATE TEMPORARY TABLE user_info as
WITH cost AS
    (SELECT cost_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '2025-03-12'
     GROUP BY cost_id
            , d_date)
   , users AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT a.member_id
          , a.cat
          , a.platform
          , a.platform_name
          , a.department
          , a.user_group
          , a.h5_id
          , a.p_source
          , a.pos
          , a.price
          , a.mobile
          , a.link_type_v1
          , a.link_type_v2
          , a.cost_id
          , a.cost_id2
          , a.ad_id
          , a.sucai_id
          , a.created_at
          , a.wx_rel_status
          , a.goods_name
          , a.xe_id
          , a.ifcollect
          , a.trade_state
          , a.member_status
          , a.sales_id
          , a.sales_name
          , a.ifbuy
          , a.first_pay_time
          , a.pay_num
          , a.pay_sum
          , a.pay_num_D4
          , a.pay_sum_D4
          , a.pay_num_D4_24h
          , a.pay_sum_D4_24h
          , a.pay_num_D5
          , a.pay_sum_D5
          , a.pay_num_D6
          , a.pay_sum_D6
          , a.pay_num_D7
          , a.pay_sum_D7
          , a.pay_num_D14
          , a.pay_sum_D14
          , a.ifcome0
          , a.ifok0
          , a.ifcome1
          , a.ifok1
          , a.ifcome2
          , a.ifok2
          , a.ifcome3
          , a.ifok3
          , a.ifcome4
          , a.ifok4
          , a.ifcome5
          , a.ifok5
          , a.wx_active
          , a.collect_active
          , a.cac
          , a.cac_real
          , a.d_date
          , a.dt
          , a.is_get_ticket
          , a.is_abroad
          ,  concat('m_',a.member_id) as new_xe_id
     FROM dw.dws_sale_camping_user_day a
     WHERE a.dt = '2025-03-12'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       AND a.goods_name NOT LIKE '%测试%'
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码
    )
   , user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '2025-03-12'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
       -- and to_date(created_at) >= '2024-07-01'
     GROUP BY cost_id2
            , d_date)
   , cac AS
    (SELECT a.cost_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2
                            AND a.d_date = b.d_date)
   , user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id
             , a.cat
             , a.platform_name
             , a.h5_id
             , a.p_source
             , a.pos
             , a.mobile
             , a.price
             , CASE WHEN a.link_type_v2 = '新一键' THEN '新一键授权' ELSE a.link_type_v2 END AS link_type_v2
             , a.created_at
             , a.wx_rel_status
             , a.goods_name
             , a.xe_id
             , a.new_xe_id
             , a.ifcollect
             , a.trade_state
             , a.member_status
             , a.sales_id
             , a.cost_id2                                                            AS cost_id -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
             , a.ifbuy
             , a.pay_num
             , a.pay_sum
             , a.ifcome0
             , a.ifok0
             , a.ifcome1
             , a.ifok1
             , a.ifcome2
             , a.ifok2
             , a.ifcome3
             , a.ifok3
             , a.ifcome4
             , a.ifok4
             , a.ifcome5
             , a.ifok5
             , a.wx_active
             , a.collect_active
             -- 人为定义非标等渠道的消耗
             , COALESCE(a.cac, d.cac, 0)                                             AS cac
             , COALESCE(a.cac_real, d.cac_real, 0)                                   AS cac_real
             , a.pay_num_D4
             , a.pay_sum_D4
             , a.pay_num_D7
             , a.pay_sum_D7
             , a.pay_num_D14
             , a.pay_sum_D14
             , a.is_get_ticket
             , a.is_abroad
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date
        WHERE a.created_at >= '2025-02-11 00:00:00'
          AND a.created_at <= '2025-03-07 23:59:59'
          AND a.h5_id = '1428'
          AND a.member_status = 1
          AND a.trade_state IN ('SUCCESS', 'PREPARE')
          AND a.sales_id > 0
          AND a.wx_rel_status IN (2, 3, 4)
          and a.cat ='太极'
    )

SELECT
    *
from user_info
;

drop TABLE collect_process_data;
CREATE TEMPORARY TABLE collect_process_data as
SELECT
    a.member_id
     , a.cat
     , a.platform_name
     , a.h5_id
     , a.p_source
     , a.pos
     , a.mobile
     , a.price
     , a.link_type_v2
     , a.created_at
     , a.wx_rel_status
     , a.goods_name
     , a.xe_id
     , a.new_xe_id
     , a.ifcollect
     , a.trade_state
     , a.member_status
     , a.sales_id
     , a.cost_id -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
     , a.ifbuy
     , a.pay_num
     , a.pay_sum
     , a.ifcome0
     , a.ifok0
     , a.ifcome1
     , a.ifok1
     , a.ifcome2
     , a.ifok2
     , a.ifcome3
     , a.ifok3
     , a.ifcome4
     , a.ifok4
     , a.ifcome5
     , a.ifok5
     , a.wx_active
     , a.collect_active
     -- 人为定义非标等渠道的消耗
     , a.cac
     , a.cac_real
     , a.pay_num_D4
     , a.pay_sum_D4
     , a.pay_num_D7
     , a.pay_sum_D7
     , a.pay_num_D14
     , a.pay_sum_D14
     , a.is_get_ticket
     , a.is_abroad
     , coalesce(b.age_level,c.age_level) as age_level
     , coalesce(b.form_name,c.form_name) as form_name
from user_info a
         left join xiaoe_info_collect b
                   on a.xe_id = b.xe_id
         left join xiaoe_info_collect c
                   on a.new_xe_id = c.xe_id
;



SELECT age_level
     , SUM(user_num)  as user_num
     , NVL(SUM(get_ticket_num) / SUM(user_num) * 100, 0) copue_rate
     , NVL(SUM(buy_num) / SUM(get_ticket_num) * 100, 0)        copue_covster_rate
     , NVL(SUM(ifcome0) / SUM(user_num) * 100, 0)        ifcome0_rate
     , NVL(SUM(ifok0) / SUM(user_num) * 100, 0)          ifok0_rate
     , NVL(SUM(ifcome1) / SUM(user_num) * 100, 0)        ifcome1_rate
     , NVL(SUM(ifok1) / SUM(user_num) * 100, 0)          ifok1_rate
     , NVL(SUM(ifcome2) / SUM(user_num) * 100, 0)        ifcome2_rate
     , NVL(SUM(ifok2) / SUM(user_num) * 100, 0)          ifok2_rate
     , NVL(SUM(ifcome3) / SUM(user_num) * 100, 0)        ifcome3_rate
     , NVL(SUM(ifok3) / SUM(user_num) * 100, 0)          ifok3_rate
     , NVL(SUM(ifcome4) / SUM(user_num) * 100, 0)        ifcome4_rate
     , NVL(SUM(ifok4) / SUM(user_num) * 100, 0)          ifok4_rate
     , NVL(SUM(ifcome5) / SUM(user_num) * 100, 0)        ifcome5_rate
     , NVL(SUM(ifok5) / SUM(user_num) * 100, 0)          ifok5_rate
FROM (
         SELECT age_level
              , COUNT(member_id)                                                 AS user_num --加微有效例子数
              , COUNT(IF(is_get_ticket = '2是', member_id, NULL))                 AS get_ticket_num
              , COUNT(IF(is_get_ticket = '2是' AND ifbuy = '1', member_id, NULL)) AS buy_num
              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome0,
                       0))                                                       AS ifcome0  -- 导学课到课
              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok0,
                       0))                                                       AS ifok0    -- 导学课完课
              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome1,
                       0))                                                       AS ifcome1  -- D1到课
              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok1,
                       0))                                                       AS ifok1    -- D1完课
              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome2,
                       0))                                                       AS ifcome2
              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok2,
                       0))                                                       AS ifok2
              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome3,
                       0))                                                       AS ifcome3
              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok3,
                       0))                                                       AS ifok3
              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome4,
                       0))                                                       AS ifcome4
              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok4,
                       0))                                                       AS ifok4
              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome5,
                       0))                                                       AS ifcome5
              , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok5,
                       0))                                                       AS ifok5
         FROM collect_process_data
         GROUP BY age_level
     ) a
GROUP BY age_level
;





---------------------未加微例子数
-- 改用账户日CAC进行计算
WITH cost AS
    (SELECT cost_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '2025-03-12'
     GROUP BY cost_id
            , d_date)
   , users AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT a.member_id
          , a.cat
          , a.platform
          , a.platform_name
          , a.department
          , a.user_group
          , a.h5_id
          , a.p_source
          , a.pos
          , a.price
          , a.mobile
          , a.link_type_v1
          , a.link_type_v2
          , a.cost_id
          , a.cost_id2
          , a.ad_id
          , a.sucai_id
          , a.created_at
          , a.wx_rel_status
          , a.goods_name
          , a.xe_id
          , a.ifcollect
          , a.trade_state
          , a.member_status
          , a.sales_id
          , a.sales_name
          , a.ifbuy
          , a.first_pay_time
          , a.pay_num
          , a.pay_sum
          , a.pay_num_D4
          , a.pay_sum_D4
          , a.pay_num_D4_24h
          , a.pay_sum_D4_24h
          , a.pay_num_D5
          , a.pay_sum_D5
          , a.pay_num_D6
          , a.pay_sum_D6
          , a.pay_num_D7
          , a.pay_sum_D7
          , a.pay_num_D14
          , a.pay_sum_D14
          , a.ifcome0
          , a.ifok0
          , a.ifcome1
          , a.ifok1
          , a.ifcome2
          , a.ifok2
          , a.ifcome3
          , a.ifok3
          , a.ifcome4
          , a.ifok4
          , a.ifcome5
          , a.ifok5
          , a.wx_active
          , a.collect_active
          , a.cac
          , a.cac_real
          , a.d_date
          , a.dt
          , a.is_get_ticket
          , a.is_abroad
          ,  concat('m_',a.member_id) as new_xe_id
     FROM dw.dws_sale_camping_user_day a
     WHERE a.dt = '2025-03-12'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       AND a.goods_name NOT LIKE '%测试%'
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码
    )
   , user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '2025-03-12'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
       -- and to_date(created_at) >= '2024-07-01'
     GROUP BY cost_id2
            , d_date)
   , cac AS
    (SELECT a.cost_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2
                            AND a.d_date = b.d_date)
   , user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id
             , a.cat
             , a.platform_name
             , a.h5_id
             , a.p_source
             , a.pos
             , a.mobile
             , a.price
             , CASE WHEN a.link_type_v2 = '新一键' THEN '新一键授权' ELSE a.link_type_v2 END AS link_type_v2
             , a.created_at
             , a.wx_rel_status
             , a.goods_name
             , a.xe_id
             , a.new_xe_id
             , a.ifcollect
             , a.trade_state
             , a.member_status
             , a.sales_id
             , a.cost_id2                                                            AS cost_id -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
             , a.ifbuy
             , a.pay_num
             , a.pay_sum
             , a.ifcome0
             , a.ifok0
             , a.ifcome1
             , a.ifok1
             , a.ifcome2
             , a.ifok2
             , a.ifcome3
             , a.ifok3
             , a.ifcome4
             , a.ifok4
             , a.ifcome5
             , a.ifok5
             , a.wx_active
             , a.collect_active
             -- 人为定义非标等渠道的消耗
             , COALESCE(a.cac, d.cac, 0)                                             AS cac
             , COALESCE(a.cac_real, d.cac_real, 0)                                   AS cac_real
             , a.pay_num_D4
             , a.pay_sum_D4
             , a.pay_num_D7
             , a.pay_sum_D7
             , a.pay_num_D14
             , a.pay_sum_D14
             , a.is_get_ticket
             , a.is_abroad
             , coalesce(b.age_level,c.age_level) as age_level
             , CASE WHEN   a.member_status = 1 AND a.trade_state IN ('SUCCESS', 'PREPARE')  AND a.sales_id > 0 AND a.wx_rel_status IN (2, 3, 4)  then '加微' else '未加微' end  as is_add_wechat
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date
                 left join xiaoe_info_collect b
                           on a.xe_id = b.xe_id
                 left join xiaoe_info_collect c
                           on a.new_xe_id = c.xe_id
        WHERE a.created_at >= '2025-02-11 00:00:00'
          AND a.created_at <= '2025-03-07 23:59:59'
          AND a.h5_id = '1428'
    )
SELECT
    age_level
     ,count(member_id)
from  user_info
where is_add_wechat = '未加微'
GROUP BY  age_level
;

