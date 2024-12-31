SET hive.exec.dynamic.partition.mode = nonstrict;
SET hive.auto.convert.join = false;
SET mapreduce.map.memory.mb = 4096;
SET mapreduce.reduce.memory.mb = 8192;
SET yarn.nodemanager.vmem-check-enabled = false;
SET hive.execution.engine = tez;

drop TABLE if EXISTS chat_info;
CREATE TEMPORARY TABLE chat_info as
SELECT  botuserid
        ,customerexternaluserid
        ,if(isself = 'true','销售','学员') AS sender
        ,case "source"
                when '0' then '手机消息推送'
                when '1' then '控制台手动发送消息'
                when '2' then '群发'
                when '3' then '自动回复'
                when '4' then '创建群聊'
                when '5' then '机器人回复'
                when '6' then 'API消息'
                when '7' then 'SOP应答'
                when '8' then '企微语音'
                when '9' then '标签SOP'
                else '未知'
            end as source_type
        ,case messagetype
                WHEN '0' THEN '未知'
                WHEN '1' THEN '文件'
                WHEN '2' THEN '语音'
                WHEN '3' THEN '名片'
                WHEN '4' THEN '聊天历史'
                WHEN '5' THEN '表情'
                WHEN '6' THEN '图片'
                WHEN '7' THEN '文字'
                WHEN '8' THEN '位置'
                WHEN '9' THEN '小程序'
                WHEN '10' THEN '钱相关'
                WHEN '11' THEN '撤回消息'
                WHEN '12' THEN '图文消息'
                WHEN '13' THEN '视频'
                WHEN '14' THEN '视频号'
                WHEN '15' THEN '语音视频通话'
                WHEN '16' THEN '接龙'
                WHEN '9999' THEN '入群邀请'
                WHEN '10000' THEN '秒回系统消息'
                WHEN '10001' THEN '企业微信系统消息'
                WHEN '100' THEN '企业微信语音通话'
                WHEN '110' THEN 'DZ外呼通话'
                WHEN '120' THEN '其他情况'
                else '未知'
            end AS message_type
        ,payload
        ,timestamp_date
        ,to_date(timestamp_date) as timestamp_day
        ,case c_platform
                when 'juzi' then '句子'
                when 'wxb' then '企微宝'
                when 'qiwei' then '企微'
                else '其他'
            end as platform
FROM dw.lexue_message_all_platform
WHERE dt >= '2024-12-12'
AND imroomid = ''
and imbotid like '1688%'
AND c_platform IN ('juzi', 'wxb','qiwei')
;
drop TABLE if EXISTS chat_info_lag;
CREATE TEMPORARY TABLE chat_info_lag as
SELECT  *
       ,LAG(sender) OVER (PARTITION BY botuserid,customerexternaluserid ORDER BY  timestamp_date)     AS prev_sender
       ,LAG(timestamp_date) OVER (PARTITION BY botuserid,customerexternaluserid ORDER BY timestamp_date) AS prev_timestamp_date
FROM chat_info
;
drop table if exists chat_info_processed;
CREATE TEMPORARY TABLE chat_info_processed as
SELECT  *
       ,CASE WHEN sender = prev_sender THEN prev_timestamp_date  ELSE NULL END  AS last_same_sender_time
       ,CASE WHEN sender != prev_sender THEN prev_timestamp_date  ELSE NULL END AS last_diff_sender_time
       ,prev_sender as last_sender
FROM chat_info_lag
;

drop table if exists user_info;
create temporary table user_info as --用户信息
SELECT  a.member_id
       ,a.xe_id
       ,a.unionid
       ,a.special_id
       ,a.goods_name
       ,a.corp_userid
       ,a.sales_name
       ,a.department
       ,a.user_group
       ,a.ex_userid
       ,a.wx_rel_status
FROM
(
	SELECT  a.member_id
	       ,a.xe_id
	       ,a.unionid
	       ,a.special_id
	       ,a.goods_name
	       ,b.corp_userid
	       ,a.sales_name
	       ,a.department
	       ,a.user_group
           ,c.ex_userid
	       ,a.wx_rel_status
	FROM dw.dwd_xt_user a
	LEFT JOIN dw.tdlive_place_sales b
	ON a.sales_id = b.id
    left join dw.tdlive_place_contact c
    on a.unionid = c.ex_unionid
    and b.corp_userid = c.userid
	WHERE a.dt = '2024-12-23'
	AND member_status = 1
	AND trade_state IN ('SUCCESS', 'PREPARE')
	AND sales_id > 0
	AND substr(a.goods_name, 2, 6) >= '241215'
    AND substr(a.goods_name, 2, 6) <= '241221'
) a
;

drop table if exists chat_user_detail;
CREATE TEMPORARY TABLE chat_user_detail as
select  a.member_id
       ,a.xe_id
       ,a.unionid
       ,a.special_id
       ,a.goods_name
       ,a.sales_name
       ,a.department
       ,a.user_group
       ,a.wx_rel_status
       ,b.botuserid
       ,b.customerexternaluserid
       ,b.sender
       ,b.source_type
       ,b.message_type
       ,b.payload
       ,b.timestamp_date
       ,b.timestamp_day
       ,b.platform
       ,b.last_same_sender_time
       ,b.last_diff_sender_time
       ,b.last_sender
from user_info a
left join chat_info_processed b
on a.corp_userid = b.botuserid
and a.ex_userid = b.customerexternaluserid
;

select *
from chat_user_detail
where goods_name = '【241215期】•武当秘传太极养生功•5天训练营'
and department = '销售X部'
and sales_name = '郑玲利A1'
-- limit 100;