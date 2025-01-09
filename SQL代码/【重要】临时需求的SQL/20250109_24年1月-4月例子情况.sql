SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;

drop TABLE IF EXISTS tmp_user;

CREATE temporary TABLE tmp_user AS
SELECT  d_created_dt dt
       ,d_cat cat
       ,CASE WHEN d_platform_big = '头条' THEN '抖音'  ELSE d_platform_big END AS platform
       ,unionid
       ,trim(d_goods_name) goods_name_period --20231018期次改成全称
       ,d_link_type_v2
       ,d_pos
       ,d_adid adid
       ,d_if1yuan
       ,id
--, d_goods_name_period goods_name_period
-- , d_pricetype
       ,d_if1yuan_order
       ,if(length(trim(mobile)) = 11,1,0) ifmobile
       ,created_at
       ,d_department
       ,xe_id
       ,special_id
FROM dw.tdlive_place_member_parse --课程用户解析表
WHERE dt = '2024-04-30'
AND d_created_dt <= '2024-04-30'
AND d_cat = '太极'
-- AND platform_id not LIKE '%refunds%' --去除0元挽留
 
UNION ALL
SELECT  a.d_created_dt dt
       ,a.d_cat cat
       ,CASE WHEN a.d_platform_big = '头条' THEN '抖音'  ELSE a.d_platform_big END AS platform
       ,a.unionid
       ,trim(a.d_goods_name) goods_name_period --20231018期次改成全称
       ,a.d_link_type_v2 d_linktype
       ,a.d_pos
       ,a.d_adid
       ,1 d_if1yuan
       ,a.id
       ,1 d_if1yuan_order
       ,1 ifmobile
       ,a.created_at
       ,CASE WHEN b.department = 100 THEN '其他'
             WHEN b.department = 200 THEN '教学服务部'
             WHEN b.department = 300 THEN '北京内容'
             WHEN b.department = 400 THEN '销售一部'
             WHEN b.department = 500 THEN '销售二部'
             WHEN b.department = 600 THEN '武汉内容'  ELSE '其他' END                AS department
       ,c.xe_id
       ,a.special_id
FROM dw.tdlive_place_member_history_parse a
LEFT JOIN dw.tdlive_place_sales b
ON a.sales_id = b.id
LEFT JOIN dw.tdlive_xiaoe_member c
ON c.id = a.id
WHERE dt = '2024-04-30'
AND d_created_dt <= '2024-04-30'
AND d_cat = '太极'
;

DROP TABLE IF EXISTS tmp_user2;
CREATE temporary TABLE tmp_user2 AS
SELECT  a.*
       ,if(b.price > 200,1980,0) AS pay_sum
FROM tmp_user a
LEFT JOIN
(
	SELECT  a.*
	FROM dw.tdlive_xiaoe_order a
	LEFT JOIN dw.tdlive_xiaoe_special b
	ON a.resource_id = b.xe_id
	WHERE TO_DATE(a.pay_time) <= '2025-01-08'
	AND a.resource_type IN (8, 100008)
	AND a.order_state IN (1, 10, 11)
	AND a.xiaoe_order_type != '开放API导入订单'
	AND a.price > 0
	AND b.goods_name rlike '筑基' 
)b
ON a.xe_id = b.user_id AND a.special_id = b.owner_class
;

DROP TABLE IF EXISTS user_num;
CREATE temporary TABLE user_num AS
SELECT  to_date(created_at) AS d_date
       ,platform
       ,d_pos
       ,COUNT(distinct id)  AS user_num
FROM tmp_user
WHERE goods_name_period rlike '太极'
AND d_if1yuan_order = 1
GROUP BY  to_date(created_at)
         ,platform
         ,d_pos
;

DROP TABLE IF EXISTS user_num_goods;
CREATE temporary TABLE user_num_goods AS
SELECT  to_date(created_at) AS d_date
       ,goods_name_period
       ,d_department
       ,platform
       ,d_pos
       ,COUNT(distinct id)  AS user_num
       ,SUM(pay_sum)        AS pay_sum
FROM tmp_user2
WHERE goods_name_period rlike '太极'
AND d_if1yuan_order = 1
AND d_department <> ''
GROUP BY  to_date(created_at)
         ,goods_name_period
         ,d_department
         ,platform
         ,d_pos
;

DROP TABLE IF EXISTS cost_real;
CREATE temporary TABLE cost_real AS
SELECT  d_date
       ,platform
       ,pos
       ,SUM(cost_real) AS cost_real
FROM da.da_course_daily_cost_by_adid
WHERE dt = '2025-01-08'
AND cat = '太极'
AND d_date <= '2024-04-30'
GROUP BY  d_date
         ,platform
         ,pos
;

DROP TABLE IF EXISTS tmp1;
CREATE temporary TABLE tmp1 AS
SELECT  a.d_date
       ,a.platform
       ,a.pos
       ,nvl(a.cost_real/b.user_num,0) AS cac
FROM cost_real a
LEFT JOIN user_num b
ON a.platform = b.platform AND a.pos = b.d_pos AND a.d_date = b.d_date
;

DROP TABLE IF EXISTS result1;
CREATE temporary TABLE result1 AS
SELECT  a.*
       ,nvl(b.cac,0) AS cac
FROM user_num_goods a
LEFT JOIN tmp1 b
ON a.d_date = b.d_date AND a.platform = b.platform AND a.d_pos = b.pos
;

SELECT  *
FROM result1
WHERE d_date >= '2024-01-01' or goods_name_period >= '【240101期】'
;

