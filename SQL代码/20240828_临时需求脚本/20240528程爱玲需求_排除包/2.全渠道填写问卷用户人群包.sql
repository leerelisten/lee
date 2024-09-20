SET hive.execution.engine = tez;
WITH user1 AS
(
	SELECT  user_id
	FROM dw.tdlive_xiaoe_info_collect
	WHERE form_id IN ('in_aitPUzd9GWs37HZ5', 'in_jsSBKhDAmYgsERFQ', 'in_Yj5KZFMUVn66uoqw', 'in_V2MV5uHAnVyDbWPv', 'in_pKWDfqVi97kzsKRG', 'in_ugmjfklXOMiE6WQv', 'in_chJFUHyf7Ni0YUig')
) 
,member_id as 
(
  select t1.id
  from dw.tdlive_xiaoe_member t1
  left join user1 t2 
  on t1.xe_id = t2.user_id
  where t2.user_id is not null
  group by t1.id
  
)
, t1 AS
(
	SELECT  md5(mobile) mobile_md5
	FROM dw.tdlive_place_member_parse
	WHERE id IN ( SELECT id FROM member_id)
	AND length(mobile) = 11 
	and dt = '2024-05-27'
	UNION ALL
	SELECT  md5(mobile) mobile_md5
	FROM dw.tdlive_place_member_history_parse
	WHERE id IN ( SELECT id FROM member_id)
	AND length(mobile) = 11
	and dt = '2024-05-27'
)
SELECT  mobile_md5
FROM t1
GROUP BY  mobile_md5