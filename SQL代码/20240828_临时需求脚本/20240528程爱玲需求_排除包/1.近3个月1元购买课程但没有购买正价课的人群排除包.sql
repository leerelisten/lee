SET hive.execution.engine = tez;

SELECT  md5(t1.mobile)
FROM dw.tdlive_place_member_parse t1
LEFT JOIN
(
	SELECT  user_id
	FROM dw.tdlive_xiaoe_order
	WHERE to_date(pay_time) >= '2024-02-27'
	AND resource_type IN (6, 8, 100008) --正价课
	AND order_state IN (1, 11) --支付成功和部分退款
	AND xiaoe_order_type != '开放API导入订单'
	AND price > 200 
) t2
ON t1.id = t2.user_id
WHERE t1.dt = '2024-05-27'
AND t1.d_created_dt >= '2024-02-27'
AND t1.d_if1yuan_order = 1
AND t2.user_id is null
AND length(t1.mobile) = 11
GROUP BY  md5(t1.mobile);