SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;
set hive.execution.engine=tez;



select a.goods_name
     , regexp_replace(a.sales_name, '[a-zA-Z0-9]', '') as sales_name_1
     , nvl(b.type, '人工')                             as type
     , case
           when a.platform_name rlike '腾讯' then '腾讯'
           when a.platform_name rlike '抖音|头条' then '抖音'
           when a.platform_name rlike '太极APP' then '创新'
           else '其他' end                             as platform
     , sum(a.user_num)                                 as user_num
     , sum(cost_real)                                  as cost_real
     , sum(pay_sum_d4)                                 as pay_sum_d4
from app.c_app_course_period_sale_deliver_dashboard a
     left join (
                   select id
                        , name
                        , xe_app_id
                        , speical_id
                        , goods_name
                        , cat
                        , corp_userid
                        , ai_version
                        , sales_id
                        , regexp_replace(sales_name, '[a-zA-Z0-9]', '') as sales_name
                        , corp_id
                        , corp_name
                        , crm_sale_name
                        , case ai_version
                              when 1 then 'A2'
                              when 7 then 'A2'
                              when 3 then 'A1'
                              when 6 then 'B'
                              else '' end                               as type
                   from dws.dws_ai_sales_dt
                   where dt = '2025-03-18'
                     and goods_name rlike '武当秘传太极养生功•5天训练营'
                     and substr(goods_name, 2, 6) >= '250315'
               ) b
     on regexp_replace(a.sales_name, '[a-zA-Z0-9]', '') = b.sales_name
         and a.goods_name = b.goods_name
where a.dt = '2025-03-18'
  and a.grouptype rlike '9_海内外x期次x品'
  and a.goods_name rlike '武当秘传太极养生功•5天训练营'
  and substr(a.goods_name, 2, 6) >= '250315'
  and regexp_replace(a.sales_name, '[a-zA-Z0-9]', '') not rlike '汇总'
group by a.goods_name
       , regexp_replace(a.sales_name, '[a-zA-Z0-9]', '')
       , nvl(b.type, '人工')
       , case
             when a.platform_name rlike '腾讯' then '腾讯'
             when a.platform_name rlike '抖音|头条' then '抖音'
             when a.platform_name rlike '太极APP' then '创新'
             else '其他' end
             ;



--250327期 期之前版本
SELECT '1'                                             AS flag
     , a.goods_name
     , SUBSTR(a.goods_name, 4, 5)                      AS goods_period
     , REGEXP_REPLACE(a.sales_name, '[a-zA-Z0-9]', '') AS sales_name_1
     , CASE
           WHEN a.period >= '250323期' AND c.ai_type IS NOT NULL AND TRIM(c.ai_type) <> '' THEN ai_type
           WHEN a.period < '250323期' AND b.actual_version_unified IS NOT NULL AND TRIM(b.actual_version_unified) <> ''
               THEN b.actual_version_unified
           ELSE '人工' END                               AS type

     , CASE
           WHEN a.platform_name RLIKE '腾讯' THEN '腾讯'
           WHEN a.platform_name RLIKE '抖音|头条' THEN '抖音'
           WHEN a.platform_name RLIKE '太极APP' THEN '创新渠道(太极APP)'
           ELSE '其他' END                               AS platform
     , CASE
           WHEN a.platform_name RLIKE '太极APP' THEN '创新'
           ELSE '非创新' END                              AS platform_type
     , SUM(a.user_num)                                 AS user_num
     , SUM(cost_real)                                  AS cost_real
     , SUM(pay_sum_d4)                                 AS pay_sum_d4
     , SUM(pay_sum_d7)                                 AS pay_sum_d7
     , SUM(pay_sum_d8)                                 AS pay_sum_d8
     , SUM(pay_num_d14)                                AS pay_sum_d14
     , SUM(pay_sum)                                    AS pay_sum
FROM (
         SELECT goods_name
              , SUBSTR(goods_name, 2, 7)                      AS period
              , platform_name
              , REGEXP_REPLACE(sales_name, '[a-zA-Z0-9]', '') AS sales_name
              , user_num
              , cost_real
              , pay_sum_d4
              , pay_sum_d7
              , pay_num_d14
              , pay_sum_d8
              , pay_sum
         FROM app.c_app_course_period_sale_deliver_dashboard
         WHERE dt = DATE_SUB(CURRENT_DATE, 1)
           AND grouptype RLIKE '9_海内外x期次x品'
           AND goods_name RLIKE '武当秘传太极养生功•5天训练营$'
           AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                              SUBSTR(goods_name, 6, 2))) BETWEEN DATE_SUB(CURRENT_DATE, 10) AND CURRENT_DATE
           AND REGEXP_REPLACE(sales_name, '[a-zA-Z0-9]', '') NOT RLIKE '汇总'
     ) a
         LEFT JOIN (
    --ai维表 0301~0321期以此表为准
    SELECT goods_name
         , period
         , sales AS sales_name
         , actual_version
         , actual_version_unified
    FROM dwd.dwd_ai_version_0320
    WHERE goods_name <> 'goods_name'
) b
                   ON a.sales_name = b.sales_name
                       AND a.period = b.period
         LEFT JOIN (
    SELECT goods_name
         , SUBSTR(goods_name, 2, 7)                      AS period
         , REGEXP_REPLACE(sales_name, '[a-zA-Z0-9]', '') AS sales_name
         , ai_type
    FROM dws.dws_ai_sales_dt
    WHERE dt = DATE_SUB(CURRENT_DATE, 1)
      AND SUBSTR(goods_name, 2, 6) >= '250323'
      AND goods_name RLIKE '武当秘传太极养生功•5天训练营$'
    GROUP BY goods_name
           , SUBSTR(goods_name, 2, 7)
           , REGEXP_REPLACE(sales_name, '[a-zA-Z0-9]', '')
           , ai_type
) c
                   ON a.period = c.period
                       AND a.sales_name = c.sales_name

GROUP BY a.goods_name
       , a.sales_name
       , CASE
             WHEN a.period >= '250323期' AND c.ai_type IS NOT NULL AND TRIM(c.ai_type) <> '' THEN ai_type
             WHEN a.period < '250323期' AND b.actual_version_unified IS NOT NULL AND TRIM(b.actual_version_unified) <> ''
                 THEN b.actual_version_unified
             ELSE '人工' END
       , CASE
             WHEN a.platform_name RLIKE '腾讯' THEN '腾讯'
             WHEN a.platform_name RLIKE '抖音|头条' THEN '抖音'
             WHEN a.platform_name RLIKE '太极APP' THEN '创新渠道(太极APP)'
             ELSE '其他' END
       , CASE
             WHEN a.platform_name RLIKE '太极APP' THEN '创新'
             ELSE '非创新' END
;


--0327期之后版本 太极app创新渠道 归在对应的抖音或者腾讯
SELECT '1'                                             AS flag
     , a.goods_name
     , SUBSTR(a.goods_name, 4, 5)                      AS goods_period
     , REGEXP_REPLACE(a.sales_name, '[a-zA-Z0-9]', '') AS sales_name_1
     , CASE
           WHEN a.period >= '250323期' AND c.ai_type IS NOT NULL AND TRIM(c.ai_type) <> '' THEN ai_type
           WHEN a.period < '250323期' AND b.actual_version_unified IS NOT NULL AND TRIM(b.actual_version_unified) <> ''
               THEN b.actual_version_unified
           ELSE '人工' END                               AS type


     , CASE
           WHEN a.period < '250327期'
               THEN
               CASE
                   WHEN a.platform_name RLIKE '腾讯' THEN '腾讯'
                   WHEN a.platform_name RLIKE '抖音|头条' THEN '抖音'
                   WHEN a.platform_name RLIKE '太极APP' THEN '创新渠道(太极APP)'
                   ELSE '其他' END
           WHEN a.period >= '250327期'
               THEN
               CASE
                   WHEN (a.platform_name RLIKE '腾讯' OR (a.platform_name RLIKE '太极APP' AND a.pos = '腾讯信息流下载')) THEN '腾讯'
                   WHEN (a.platform_name RLIKE '抖音|头条' OR (a.platform_name RLIKE '太极APP' AND a.pos = '抖音信息流下载'))
                       THEN '抖音'
                   ELSE '其他' END
    END                                                AS platform


     , CASE
           WHEN a.period < '250327期' THEN CASE
                                              WHEN
                                                      a.platform_name RLIKE '太极APP' THEN '创新'
                                              ELSE '非创新' END

           WHEN a.period >= '250327期' THEN '非创新' END   AS platform_type
     , SUM(a.user_num)                                 AS user_num
     , SUM(cost_real)                                  AS cost_real
     , SUM(pay_sum_d4)                                 AS pay_sum_d4
     , SUM(pay_sum_d7)                                 AS pay_sum_d7
     , SUM(pay_sum_d8)                                 AS pay_sum_d8
     , SUM(pay_num_d14)                                AS pay_sum_d14
     , SUM(pay_sum)                                    AS pay_sum
FROM (
         SELECT goods_name
              , SUBSTR(goods_name, 2, 7)                      AS period
              , platform_name
              , pos
              , REGEXP_REPLACE(sales_name, '[a-zA-Z0-9]', '') AS sales_name
              , user_num
              , cost_real
              , pay_sum_d4
              , pay_sum_d7
              , pay_num_d14
              , pay_sum_d8
              , pay_sum
         FROM app.c_app_course_period_sale_deliver_dashboard
         WHERE dt = DATE_SUB(CURRENT_DATE, 1)
           AND grouptype RLIKE '9_海内外x期次x品'
           AND goods_name RLIKE '武当秘传太极养生功•5天训练营$'
           AND TO_DATE(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-',
                              SUBSTR(goods_name, 6, 2))) BETWEEN DATE_SUB(CURRENT_DATE, 10) AND CURRENT_DATE
           AND REGEXP_REPLACE(sales_name, '[a-zA-Z0-9]', '') NOT RLIKE '汇总'
     ) a
         LEFT JOIN (
    --ai维表 0301~0321期以此表为准
    SELECT goods_name
         , period
         , sales AS sales_name
         , actual_version
         , actual_version_unified
    FROM dwd.dwd_ai_version_0320
    WHERE goods_name <> 'goods_name'
) b
                   ON a.sales_name = b.sales_name
                       AND a.period = b.period
         LEFT JOIN (
    SELECT goods_name
         , SUBSTR(goods_name, 2, 7)                      AS period
         , REGEXP_REPLACE(sales_name, '[a-zA-Z0-9]', '') AS sales_name
         , ai_type
    FROM dws.dws_ai_sales_dt
    WHERE dt = DATE_SUB(CURRENT_DATE, 1)
      AND SUBSTR(goods_name, 2, 6) >= '250323'
      AND goods_name RLIKE '武当秘传太极养生功•5天训练营$'
    GROUP BY goods_name
           , SUBSTR(goods_name, 2, 7)
           , REGEXP_REPLACE(sales_name, '[a-zA-Z0-9]', '')
           , ai_type
) c
                   ON a.period = c.period
                       AND a.sales_name = c.sales_name

GROUP BY a.goods_name
       , a.sales_name
       , CASE
             WHEN a.period >= '250323期' AND c.ai_type IS NOT NULL AND TRIM(c.ai_type) <> '' THEN ai_type
             WHEN a.period < '250323期' AND b.actual_version_unified IS NOT NULL AND TRIM(b.actual_version_unified) <> ''
                 THEN b.actual_version_unified
             ELSE '人工' END
       , CASE
             WHEN a.period < '250327期'
                 THEN
                 CASE
                     WHEN a.platform_name RLIKE '腾讯' THEN '腾讯'
                     WHEN a.platform_name RLIKE '抖音|头条' THEN '抖音'
                     WHEN a.platform_name RLIKE '太极APP' THEN '创新渠道(太极APP)'
                     ELSE '其他' END
             WHEN a.period >= '250327期'
                 THEN
                 CASE
                     WHEN (a.platform_name RLIKE '腾讯' OR (a.platform_name RLIKE '太极APP' AND a.pos = '腾讯信息流下载'))
                         THEN '腾讯'
                     WHEN (a.platform_name RLIKE '抖音|头条' OR (a.platform_name RLIKE '太极APP' AND a.pos = '抖音信息流下载'))
                         THEN '抖音'
                     ELSE '其他' END
    END
       , CASE
             WHEN a.period < '250327期' THEN CASE
                                                WHEN
                                                        a.platform_name RLIKE '太极APP' THEN '创新'
                                                ELSE '非创新' END

             WHEN a.period >= '250327期' THEN '非创新' END