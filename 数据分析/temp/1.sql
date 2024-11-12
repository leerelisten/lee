-- with user_1 as (
--     SELECT  xt.member_id
-- 	       ,xt.goods_name
-- 	       ,substr(trim(xt.goods_name),2,7) AS period
-- 	       ,xt.updated_at
-- 	       ,xt.cat
-- 	       ,xt.platform_name
-- 	       ,xt.pos
-- 	       ,xt.price
-- 	       ,xt.unionid
-- 	       ,xt.phone
-- 	       ,xt.sales_id
-- 	       ,xt.sales_name
-- 	       ,xt.department
-- 	       ,xt.user_group
-- 	       ,p.corp_userid
-- 	FROM dw.dwd_xt_user AS xt
-- 	LEFT JOIN dw.tdlive_place_sales AS p
-- 	ON xt.sales_id = p.id
-- 	WHERE xt.dt = '2024-11-10'
-- 	AND xt.member_status = 1
-- 	AND xt.trade_state IN ('SUCCESS', 'PREPARE')
-- 	AND xt.sales_id > 0
-- 	AND xt.cat = '太极'
-- 	AND substr(trim(xt.goods_name), 2, 7) IN ('241101期')
-- )
set hive.execution.engine = tez;
create temporary table talk1 as
SELECT  c.userid
       ,c.ex_userid
       ,c.ex_unionid
--        ,m.botid
--        ,m.messageid
--        ,m.source
       ,m.td_imbotid
       ,m.td_imcontactid
       ,CONCAT(m.td_imbotid,'-',m.td_imcontactid) AS chatid -- 新增字段：chatid，由 td_imbotid 和 td_imcontactid 组成，表示同一个私聊
--        ,m.td_externaluserid
--        ,m.messagetype
       ,m.td_role
--        ,m.td_botuserid
       ,m.td_usercontactname
       ,m.datetime
       ,m.dt
--        ,m.payload
FROM dw.tdlive_place_contact AS c
LEFT JOIN dw.lexue_message AS m
ON m.td_botuserid = c.userid AND m.td_externaluserid = c.ex_userid
-- LEFT JOIN user_1
-- ON user_1.corp_userid = c.userid
WHERE m.sourcetype = 'juzi' -- 条件1：消息来源为 juzi
AND m.imroomid = '' -- 条件2：群聊 ID 为空，即为私聊
AND m.td_imbotid LIKE '1688%' -- 销售微信ID以 '1688' 开头
AND m.td_imcontactid LIKE '788%' -- 客户微信ID以 '788' 开头
AND m.td_botuserid IN ('xiaotang7996') --限制有效销售企微账户
AND m.dt >= '2024-10-28'
AND m.dt <= '2024-11-10' --限制聊天时间范围
;