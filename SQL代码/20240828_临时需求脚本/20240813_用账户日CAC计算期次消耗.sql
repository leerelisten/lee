set hive.execution.engine = tez;
WITH cost AS
(
	SELECT  costid    AS cost_id
	       ,d_date
	       ,SUM(cost) AS cost
		   ,SUM(cost_real) AS cost_real
	FROM da.da_course_daily_cost_by_adid
	WHERE dt >= '2024-07-01'
	GROUP BY  costid
	         ,d_date
) , user_num AS
(
	SELECT  cost_id
	       ,to_date(created_at) AS d_date
	       ,COUNT(*) num
	FROM dw.dwd_xt_user
	WHERE dt = '2024-08-12'
	AND member_status = 1
	AND trade_state IN ('SUCCESS', 'PREPARE')
	AND sales_id > 0
    and to_date(created_at) >= '2024-07-01'
	GROUP BY  cost_id
	         ,to_date(created_at)
) , cac AS
(
	SELECT  a.cost_id
	       ,a.d_date
	       ,nvl(a.cost/b.num,0) AS cac
		   ,nvl(a.cost_real/b.num,0) AS cac_real
	FROM cost a
	LEFT JOIN user_num b
	ON a.cost_id = b.cost_id 
	AND a.d_date = b.d_date
)
SELECT  *
FROM dw.dwd_xt_user a
LEFT JOIN cac b
ON a.cost_id = b.cost_id 
AND b.d_date = to_date(a.created_at)
WHERE a.dt = '2024-08-12'
and to_date(a.created_at) >= '2024-07-01'
AND a.member_status = 1
AND a.trade_state IN ('SUCCESS', 'PREPARE')
AND a.sales_id > 0
