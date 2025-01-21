
--表使用方法：2025-01-20 为初始化全量数据 之后为每天增量
INSERT  OVERWRITE TABLE dwd.dwd_place_sales_change_record PARTITION (dt = '${datebuf}')
SELECT `table`                                             AS table_name
     , type                                                AS alter_type
     , GET_JSON_OBJECT(data, '$[0].id')                    AS sales_id
     , GET_JSON_OBJECT(data, '$[0].name')                  AS sales_name
     , GET_JSON_OBJECT(data, '$[0].bussiness_line')        AS bussiness_line        --appkphtrc9e6132 培训-舞蹈 appgxppmvex5184 培训-钢琴 2会员
     , GET_JSON_OBJECT(data, '$[0].nickname')              AS nickname
     , GET_JSON_OBJECT(data, '$[0].phone')                 AS phone
     , GET_JSON_OBJECT(data, '$[0].status')                AS status                --1上线 2下线
     , GET_JSON_OBJECT(data, '$[0].department')            AS department
     , GET_JSON_OBJECT(data, '$[0].user_group')            AS user_group
     , GET_JSON_OBJECT(data, '$[0].qcode')                 AS qcode                 --二维码
     , GET_JSON_OBJECT(data, '$[0].level')                 AS level                 --1超级管理员2运营3销售4主管 5 经理 6总监
     , GET_JSON_OBJECT(data, '$[0].privilege_level')       AS privilege_level       --权限等级
     , GET_JSON_OBJECT(data, '$[0].uptime')                AS uptime
     , GET_JSON_OBJECT(data, '$[0].admin_uid')             AS admin_uid             --操作人UID
     , GET_JSON_OBJECT(data, '$[0].corp_userid')           AS corp_userid           --企微帐号
     , GET_JSON_OBJECT(data, '$[0].corp_xt_userid')        AS corp_xt_userid        --小糖企微id
     , GET_JSON_OBJECT(data, '$[0].corpid')                AS corpid                --企业微信id
     , GET_JSON_OBJECT(data, '$[0].user_type')             AS user_type             --负责用户类型 1 男性 2 女性 3全部
     , GET_JSON_OBJECT(data, '$[0].business_line_visible') AS business_line_visible --COMMENT '业务线可见范围 舞蹈：1 形体：2 太极：4 多选则各为各业务线之和',
     , GET_JSON_OBJECT(data, '$[0].customer_link_id')      AS customer_link_id      --微信获课助手link_id
     , GET_JSON_OBJECT(data, '$[0].email')                 AS email
     , GET_JSON_OBJECT(data, '$[0].qcode_config_id')       AS qcode_config_id       --企微客户联系「联系我」管理新增联系方式的配置id 活码
     , GET_JSON_OBJECT(data, '$[0].data_scope')            AS data_scope            --数据范围
     , GET_JSON_OBJECT(data, '$[0].office_type')           AS office_type           --办公形式：远程/现场
     , GET_JSON_OBJECT(data, '$[0].qw_status')             AS qw_status             --激活状态:0=未加入 1=已激活，2=已禁用，4=未激活，5=退出企业
     , GET_JSON_OBJECT(data, '$[0].voice_group')           AS voice_group           --语音模板:1=永超,2=筱晨,3=男号,4=女号
     , GET_JSON_OBJECT(data, '$[0].is_follow')             AS is_follow             --是否追单 0 否 1 是
FROM ods.ods_tdlive_change_log
WHERE dt = '${datebuf}'
  AND `table` = 'place_sales'
  AND (type = 'INSERT' OR type = 'UPDATE')
  AND isDdl = 'false'
;