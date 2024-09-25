select '期次','类别','渠道','版位','账面消耗','实际消耗','例子数','CAC','D4订单数','D4GMV','D4ROI','最终订单数','最终GMV','最终ROI';

WITH base1 AS
(
	SELECT  goods_name
	       ,grouptype
	       ,platform_name
	       ,pos
	       ,cost
	       ,cost_real
	       ,user_num
	       ,cac
	       ,pay_num_d4
	       ,pay_sum_d4
	       ,roi_d4
	FROM app.c_app_course_period_ad_dashboard
	WHERE grouptype = '3_期次x渠道x版位'
	AND dt = date_sub(current_date(),2)
	AND date_add(concat('20', substr(goods_name, 2, 2), '-', substr(goods_name, 4, 2), '-', substr(goods_name, 6, 2)), 6) = date_sub(current_date(),1)
) , buycourse AS
(
	SELECT  a.user_id
	       ,a.owner_class
	-- , b.cat -- 20240821去掉人为定义的品类
	       ,SUM(pay_num) AS pay_num
	       ,SUM(pay_sum) AS pay_sum
	FROM dw.tdlive_xiaoe_order_dt a
	JOIN
	(
		SELECT  xe_id
		       ,CASE WHEN TRIM(goods_name) LIKE '%筑基%' THEN '太极'
		             WHEN TRIM(goods_name) LIKE '%唤活养生%' THEN '养生'
		             WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
		             WHEN TRIM(goods_name) RLIKE '(系统课|试学课)$|形韵课' THEN '古典舞' END AS cat
		       ,CASE WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%',0.5,1.0)
		             WHEN TRIM(goods_name) LIKE '%唤活养生%' THEN 1.0
		             WHEN TRIM(goods_name) LIKE '%瑜伽%' THEN 1.0
		             WHEN TRIM(goods_name) RLIKE '系统课$|形韵课' THEN 1.0
		             WHEN TRIM(goods_name) RLIKE '试学课$' THEN 0.25  ELSE 0.0 END  AS pay_num
		       ,CASE WHEN TRIM(goods_name) LIKE '%筑基%' THEN IF(TRIM(goods_name) LIKE '%21天%',999,1980)
		             WHEN TRIM(goods_name) RLIKE '唤活养生|形韵课|瑜伽' THEN 1980
		             WHEN TRIM(goods_name) RLIKE '系统课$' THEN 3980
		             WHEN TRIM(goods_name) RLIKE '试学课$' THEN 999  ELSE 0 END     AS pay_sum
		FROM dw.tdlive_xiaoe_special
		WHERE goods_name NOT RLIKE '测试|定金|占座|老学员|回放'
		AND goods_name RLIKE '筑基|唤活养生|瑜伽|形韵课|(系统课|试学课)$'
		AND price_high > 19900
	) b
	ON a.resource_id = b.xe_id
	WHERE a.dt = date_sub(current_date(),1)
	AND TO_DATE(a.pay_time) <= date_sub(current_date(),1)
	AND a.resource_type IN (8, 100008)
	AND a.order_state IN (1, 10, 11)
	AND a.price > 0
	AND a.xiaoe_order_type != '开放API导入订单'
	AND b.xe_id IS NOT NULL
	GROUP BY  a.user_id
	         ,a.owner_class
) , deals AS
(
	SELECT  a.goods_name
	       ,a.platform_name
	       ,a.pos
	       ,SUM(b.pay_num) AS pay_num
	       ,SUM(b.pay_sum) AS pay_sum
	FROM dw.dwd_xt_user a
	LEFT JOIN buycourse b
	ON a.special_id = b.owner_class AND a.xe_id = b.user_id
	WHERE a.dt = date_sub(current_date(),2)
	AND date_add(concat('20', substr(a.goods_name, 2, 2), '-', substr(a.goods_name, 4, 2), '-', substr(a.goods_name, 6, 2)), 6) = date_sub(current_date(),1)
	AND a.member_status = 1
	AND a.trade_state IN ('SUCCESS', 'PREPARE')
	AND a.sales_id > 0
	GROUP BY  a.goods_name
	         ,a.platform_name
	         ,a.pos
)
SELECT  a.*
       ,nvl(b.pay_num,0)          AS pay_num
       ,nvl(b.pay_sum,0)          AS pay_sum
       ,nvl(b.pay_sum / a.cost,0) AS roi
FROM base1 a
LEFT JOIN deals b
ON a.goods_name = b.goods_name AND a.platform_name = b.platform_name AND a.pos = b.pos
;