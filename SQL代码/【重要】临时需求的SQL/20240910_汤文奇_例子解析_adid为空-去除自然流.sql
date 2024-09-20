select t4.source,t1.* from dwd_xt_user t1
LEFT JOIN
	(
		SELECT  *
		FROM
		(
			SELECT  click_id
			       ,get_json_object(report_link_json,'$.promotion_id') adid
				   ,get_json_object(report_link_json,'$.creative_id') creative_id
				   ,get_json_object(report_link_json,'$.source') source
			       ,ROW_NUMBER() OVER (PARTITION BY click_id ORDER BY  created_at DESC) rank
			FROM dw.hd2016_marketing_ad_click --一个click_id仅对应一条记录，防止存在脏数据取最新记录
			WHERE click_id is not null
			--AND get_json_object(report_link_json, '$.promotion_id') is not null
			AND platform = 'douyin'
		) temp
		WHERE rank = 1
	) t4
on regexp_extract(t1.report_link,'clickid=([a-zA-Z0-9.]+)',1)=t4.click_id
where t1.dt='2024-08-22'
and t1.member_status = 1 and t1.trade_state in ('SUCCESS','PREPARE') and t1.sales_id > 0
and to_date(t1.created_at)>='2024-08-11'
and (t1.ad_id is null or t1.ad_id ='other')
AND t1.member_id='1678594'