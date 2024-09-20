WITH cost AS
(
	SELECT  costid    AS cost_id
	       ,d_date
	       ,SUM(cost) AS cost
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
	FROM cost a
	LEFT JOIN user_num b
	ON a.cost_id = b.cost_id AND a.d_date = b.d_date
)
SELECT  a.h5_id
       ,a.p_source
       ,a.platform_name
       ,a.pos
       ,to_date(a.created_at) AS d_date
       ,COUNT(*)              AS user_num
       ,SUM(nvl(b.cac,0))     AS cost
FROM dw.dwd_xt_user a
LEFT JOIN cac b
ON a.cost_id = b.cost_id AND b.d_date = to_date(a.created_at)
WHERE a.dt = '2024-08-12'
and to_date(a.created_at) >= '2024-07-01'
AND a.member_status = 1
AND a.trade_state IN ('SUCCESS', 'PREPARE')
AND a.sales_id > 0
GROUP BY  a.h5_id
         ,a.p_source
         ,a.platform_name
         ,a.pos
         ,to_date(a.created_at)