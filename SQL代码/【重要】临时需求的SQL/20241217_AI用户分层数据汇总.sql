SET hive.exec.dynamic.partition.mode=nonstrict;
SET hive.auto.convert.join=false;
SET mapreduce.map.memory.mb=4096;
SET mapreduce.reduce.memory.mb=8192;
SET yarn.nodemanager.vmem-check-enabled=false;
SET hive.execution.engine= tez;
DROP TABLE users;
CREATE TEMPORARY TABLE users AS
SELECT  pm.id
       ,pm.member_id
       ,pm.state
       ,pm.ai_reason
--pm.state,
       ,pm.score
       ,pm.ai_recommend_time
       ,pm.project_id
       ,pm.user_level
       ,p.business
       ,p.start_time                                                                                       AS p_start_time
       ,p.state                                                                                            AS p_state
       ,c.ex_nickname                                                                                      AS nickname
       ,m.mobile
       ,o.special_id
       ,o.created_at                                                                                       AS addtime
       ,res.goods_name
       ,s.id                                                                                               AS sales_id
       ,s.name
       ,c.tags
       ,if(instr(c.tags,'高意向') > 0,1,0)                                                                    AS if_intention
       ,if(instr(c.tags,'D1作业') > 0,1,0)+if(instr(c.tags,'D2作业') > 0,1,0)+if(instr(c.tags,'D3作业') > 0,1,0) AS work_cnt
       ,if(instr(c.tags,'D4回复') > 0,1,0)                                                                   AS work_active_cnt1
       ,c.userid
       ,c.corpid
       ,c.ex_userid
       ,xm.xe_id
       ,xm.is_get_ticket
       ,o.department
       ,o.user_group
FROM dw.tdlive_crm_project_member AS pm
LEFT JOIN dw.tdlive_crm_projects AS p
ON p.id = pm.project_id
LEFT JOIN dw.dwd_xt_user AS o
ON o.member_id = pm.member_id AND o.special_id = p.training_camp_id
LEFT JOIN dw.tdlive_place_member AS m
ON m.id = pm.member_id
LEFT JOIN dw.tdlive_place_sales AS s
ON s.id = o.sales_id
LEFT JOIN dw.tdlive_place_contact AS c
ON c.corpid = s.corpid AND c.userid = s.corp_userid AND c.ex_unionid = m.unionid
LEFT JOIN dw.tdlive_xiaoe_special AS res
ON res.xe_id = p.training_camp_id
LEFT JOIN dw.tdlive_xiaoe_member AS xm
ON o.member_id = xm.id
WHERE p.state IN (1, 3)
AND o.member_status = 1
AND o.sales_id > 0
AND o.trade_state IN ('SUCCESS', 'PREPARE')
AND res.goods_name rlike '2412'
AND res.goods_name rlike '太极'
AND array_contains(split(p.userids, ','), s.corp_userid)
;
-- 上课互动
 DROP TABLE class_active;
CREATE TEMPORARY TABLE class_active AS
SELECT  customer_exuserid
       ,project_id
       ,if(d1_cnt > 0,1,0)+if(d2_cnt > 0,1,0)+if(d3_cnt > 0,1,0) class_active_cnt
FROM
(
	SELECT  customer_exuserid
	       ,project_id
	       ,SUM(if(material_key IN ('T_D1_21_youganjue','T_D1_21_wuganjue'),1,0)) d1_cnt
	       ,SUM(if(material_key IN ('T_D2_21_peihedaowei','T_D2_21_peihebudaowei'),1,0)) d2_cnt
	       ,SUM(if(material_key IN ('T_D2_0000_nanyali','T_D2_0000_bunanyali'),1,0)) d3_cnt
	FROM dw.tdlive_crm_chat_message_delay
	WHERE message_type = 10000
	AND material_key IN ('T_D1_21_youganjue', 'T_D1_21_wuganjue', 'T_D2_21_peihedaowei', 'T_D2_21_peihebudaowei', 'T_D2_0000_nanyali', 'T_D2_0000_bunanyali')
	GROUP BY  customer_exuserid
	         ,project_id
) t;
-- 作业互动
 DROP TABLE work_active;
CREATE TEMPORARY TABLE work_active AS
SELECT  customer_exuserid
       ,project_id
       ,if(d1_cnt > 0,1,0)+if(d2_cnt > 0,1,0) work_active_cnt2
FROM
(
	SELECT  customer_exuserid
	       ,project_id
	       ,SUM(if(material_key IN ('T_D2_0000_jiankan1','T_D2_0000_shuimian2','T_D2_0000_yaoxi2','T_D2_0000_qixue2','T_D2_0000_jianjing2','T_D2_0000_shiyu2','T_D2_0000_sangao2','T_D2_0000_dikangli2') ,1,0)) d1_cnt
	       ,SUM(if(material_key IN ('T_D3_0000_jiankan1','T_D3_0000_shuimian1','T_D3_0000_dikangli1','T_D3_0000_tuijiaowuli1','T_D3_0000_shiyu1','T_D3_0000_jianjingyaobei1','T_D3_0000_qixuebuzu1','T_D3_0000_sangao1','T_D3_0000_qita1') ,1,0)) d2_cnt
	FROM dw.tdlive_crm_chat_message_delay
	WHERE message_type = 10000
	AND material_key IN ('T_D2_0000_jiankan1', 'T_D2_0000_shuimian2', 'T_D2_0000_yaoxi2', 'T_D2_0000_qixue2', 'T_D2_0000_jianjing2', 'T_D2_0000_shiyu2', 'T_D2_0000_sangao2', 'T_D2_0000_dikangli2', 'T_D3_0000_jiankan1', 'T_D3_0000_shuimian1', 'T_D3_0000_dikangli1', 'T_D3_0000_tuijiaowuli1', 'T_D3_0000_shiyu1', 'T_D3_0000_jianjingyaobei1', 'T_D3_0000_qixuebuzu1', 'T_D3_0000_sangao1', 'T_D3_0000_qita1')
	GROUP BY  customer_exuserid
	         ,project_id
) t;

drop table if exists user_active;
create  TEMPORARY TABLE user_active AS
SELECT  a.*
       ,nvl(b.class_active_cnt,0) as class_active_cnt
       ,a.work_active_cnt1+nvl(c.work_active_cnt2,0) AS work_active_cnt
FROM users a
LEFT JOIN class_active b
ON a.ex_userid = b.customer_exuserid AND a.project_id = b.project_id
LEFT JOIN work_active c
ON a.ex_userid = c.customer_exuserid AND a.project_id = c.project_id;


drop table if exists talk_test_1;
create temporary table talk_test_1 as
select botuserid
     , customerexternaluserid
--      , to_date(timestamp_date)         as `day`
     , sum(if(isself = 'true', 1, 0))  as sale_talk
     , sum(if(isself != 'true', 1, 0)) as user_talk
from dw.lexue_message_all_platform
where dt >= '2024-12-12'
  and imroomid = ''
  and get_json_object(payload, '$.text') is not null
  AND imbotid LIKE '1688%' -- 销售微信ID以 '1688' 开头
  AND (get_json_object(ext,'$.chat_wxid') LIKE '788%' or get_json_object(ext,'$.td_imContactId')LIKE '788%' ) -- 客户微信ID以 '788' 开头
group by botuserid
       , customerexternaluserid
--        , c_platform
--        , to_date(timestamp_date)
;

-- select * from talk_test_1
-- where botuserid = 'zhangxin1_2056'
-- and customerexternaluserid = 'wmgYGfDQAAmFZoRwmqbkGR9PNO1aJ0pg'
-- ;
-- select * from dw.lexue_message_all_platform
-- where dt >= '2024-12-12'
-- and botuserid = 'zhangxin1_2056'
-- and customerexternaluserid = 'wmgYGfDQAAmFZoRwmqbkGR9PNO1aJ0pg'
-- limit 100;
--
-- select * from dw.tdlive_place_contact
-- where ex_unionid ='oND7Zjk4mK1WyE-HgQZUUPSF0HX8';

-- zhangxin1_2056,wmgYGfDQAAmFZoRwmqbkGR9PNO1aJ0pg

DROP TABLE IF EXISTS summary_v1_zm;
CREATE temporary TABLE summary_v1_zm AS
SELECT  a.ex_userid
       ,a.userid
       ,sum(b.user_talk) as user_chat_num
       ,sum(b.sale_talk) as boter_chat_num
FROM users a
LEFT JOIN talk_test_1 b
ON a.ex_userid = b.customerexternaluserid
AND a.userid = b.botuserid
-- AND DATEDIFF(
--         FROM_UNIXTIME(UNIX_TIMESTAMP(day, 'yyyy-MM-dd')),
--         FROM_UNIXTIME(UNIX_TIMESTAMP(substr(goods_name,2,6), 'yyMMdd'))
--                 ) + 1 >= -2
-- AND DATEDIFF(
--         FROM_UNIXTIME(UNIX_TIMESTAMP(day, 'yyyy-MM-dd')),
--         FROM_UNIXTIME(UNIX_TIMESTAMP(substr(goods_name,2,6), 'yyMMdd'))
--                 ) + 1 <= 6
GROUP BY  a.ex_userid
       ,a.userid
;
drop table if exists tmp_result1;
create temporary table tmp_result1 as
select a.member_id,a.goods_name,a.xe_id,a.name as sales_name
     ,coalesce(IF(dept.name = '销售四部', '销售X部', dept.name), '其他') as department
          , coalesce(grp.name, '其他')                                    as      user_group
     ,a.if_intention,a.work_cnt,a.class_active_cnt,a.work_active_cnt
     ,b.user_chat_num
     ,b.boter_chat_num
,c.sex
,c.age_level
,c.city_level
,c.work
,c.taiji_interest
,c.taiji_influence
,nvl(d.pay_num,0) as pay_num
,nvl(d.pay_sum,0) as pay_sum
,f.wx_rel_status
,f.ifcollect
,f.ifcome0
,f.ifok0
,f.ifcome1
,f.ifok1
,f.ifcome2
,f.ifok2
,f.ifcome3
,f.ifok3
,f.ifcome4
,f.ifok4
,f.ifcome5
,f.ifok5
,f.wx_active
,f.collect_active
from user_active a
left join summary_v1_zm b
on a.userid = b.userid
and a.ex_userid = b.ex_userid
left join (select * from dw.dws_sale_questionnaire_day where dt = '2024-12-16' and form_cat = '太极') c
on a.xe_id = c.xe_id
left join (select * from dw.dws_sale_buy_course_day where dt = '2024-12-16') d
on a.xe_id = d.user_id
and a.special_id = d.owner_class
LEFT JOIN (SELECT * FROM dw.tdlive_crm_department_group WHERE parentid = 0) dept
                        ON a.department = dept.id
LEFT JOIN (SELECT * FROM dw.tdlive_crm_department_group WHERE parentid != 0) grp
                        ON a.user_group = grp.id
left join (select * from dw.dws_sale_camping_user_day where dt = '2024-12-16') f
    on f.member_id = a.member_id
and f.special_id = a.special_id;


select * from tmp_result1
