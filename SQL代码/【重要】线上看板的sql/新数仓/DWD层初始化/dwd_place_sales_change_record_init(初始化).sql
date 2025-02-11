
CREATE TABLE IF NOT EXISTS dwd.dwd_place_sales_change_record
(
    table_name            string COMMENT '表名',
    alter_type            string COMMENT '修改类型',
    sales_id              bigint COMMENT '销售iD',
    sales_name            string COMMENT '销售名字',
    bussiness_line        string COMMENT 'appkphtrc9e6132 培训-舞蹈 appgxppmvex5184 培训-钢琴 2会员',
    nickname              string COMMENT '昵称名子',
    phone                 string COMMENT '手机',
    status                bigint COMMENT '上线 2下线',
    department            bigint COMMENT '部门',
    user_group            bigint COMMENT '组别',
    qcode                 string COMMENT '二维码',
    level                 bigint COMMENT '1超级管理员2运营3销售4主管 5 经理 6总监',
    privilege_level       string COMMENT '权限等级',
    update_time           string COMMENT '更新时间',
    admin_uid             bigint COMMENT '操作人UID',
    corp_userid           string COMMENT '企微帐号',
    corp_xt_userid        string COMMENT '小糖企微id',
    corpid                string COMMENT '企业微信id',
    user_type             int COMMENT '负责用户类型 1 男性 2 女性 3全部',
    business_line_visible string COMMENT '业务线可见范围 舞蹈：1 形体：2 太极：4 多选则各为各业务线之和',
    customer_link_id      string COMMENT '微信获课助手link_id',
    email                 string COMMENT '邮箱',
    qcode_config_id       string COMMENT '企微客户联系「联系我」管理新增联系方式的配置id 活码',
    data_scope            string COMMENT '数据范围',
    office_type           int COMMENT '办公形式：远程/现场',
    qw_status             int COMMENT '激活状态:0=未加入 1=已激活，2=已禁用，4=未激活，5=退出企业',
    voice_group           int COMMENT '语音模板:1=永超,2=筱晨,3=男号,4=女号',
    is_follow             int COMMENT '是否追单 0 否 1 是'
) COMMENT '销售账户变更全量记录表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
;

--最新carfa数据从2025-01-17号开始
DROP TABLE IF EXISTS place_sales_change_log;
CREATE TEMPORARY TABLE place_sales_change_log AS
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
WHERE dt = '2025-01-20' --初始化日志表全量记录
  AND `table` = 'place_sales'
  AND (type = 'INSERT' OR type = 'UPDATE')
  AND isDdl = 'false'
;


-- 增量json文件增量数据处理 解析基础字段 只需要拿 2025-01-17 之前的数据
DROP TABLE IF EXISTS row_data;
CREATE TEMPORARY TABLE row_data AS
SELECT GET_JSON_OBJECT(detail, '$.id')       AS kafka_offset
     , GET_JSON_OBJECT(detail, '$.database') AS change_datebase
     , GET_JSON_OBJECT(detail, '$.table')    AS table_name
     , GET_JSON_OBJECT(detail, '$.type')     AS table_type
     , GET_JSON_OBJECT(detail, '$.data')     AS data
     , GET_JSON_OBJECT(detail, '$.old')      AS old
FROM dw.ods_topic_db_tdlive
WHERE dt <= '2025-01-16'
  AND GET_JSON_OBJECT(detail, '$.table') = 'place_sales'
  AND (GET_JSON_OBJECT(detail, '$.type') = 'INSERT' OR GET_JSON_OBJECT(detail, '$.type') = 'UPDATE')
;


--增量json 文件处理
DROP TABLE IF EXISTS incremnet_parse_data;
CREATE TEMPORARY TABLE incremnet_parse_data AS
SELECT table_name
     , table_type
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
FROM row_data
;


--历史json文件处理
DROP TABLE IF EXISTS json_parse;
CREATE TEMPORARY TABLE json_parse AS
SELECT *
FROM dw.ods_es_db_tdlive_history
WHERE GET_JSON_OBJECT(detail, '$.table_name') = 'place_sales'
  AND (GET_JSON_OBJECT(detail, '$.table_type') = 'insert'
    OR GET_JSON_OBJECT(detail, '$.table_type') = 'update'
    );



--历史文件解析处理
DROP TABLE IF EXISTS place_sales_history;
CREATE TEMPORARY TABLE place_sales_history AS
SELECT GET_JSON_OBJECT(detail, '$.table_name')            AS table_name
     ,CASE GET_JSON_OBJECT(detail, '$.table_type')
          WHEN 'insert' THEN 'INSERT'
          WHEN 'update' THEN 'UPDATE'
    END AS table_type
     , GET_JSON_OBJECT(detail, '$.id')                    AS sales_id
     , GET_JSON_OBJECT(detail, '$.name')                  AS sales_name
     , GET_JSON_OBJECT(detail, '$.bussiness_line')        AS bussiness_line        --appkphtrc9e6132 培训-舞蹈 appgxppmvex5184 培训-钢琴 2会员
     , GET_JSON_OBJECT(detail, '$.nickname')              AS nickname
     , GET_JSON_OBJECT(detail, '$.phone')                 AS phone
     , GET_JSON_OBJECT(detail, '$.status')                AS status                --1上线 2下线
     , GET_JSON_OBJECT(detail, '$.department')            AS department
     , GET_JSON_OBJECT(detail, '$.user_group')            AS user_group
     , GET_JSON_OBJECT(detail, '$.qcode')                 AS qcode                 --二维码
     , GET_JSON_OBJECT(detail, '$.level')                 AS level                 --1超级管理员2运营3销售4主管 5 经理 6总监
     , GET_JSON_OBJECT(detail, '$.privilege_level')       AS privilege_level       --权限等级
     , GET_JSON_OBJECT(detail, '$.uptime')                AS uptime
     , GET_JSON_OBJECT(detail, '$.admin_uid')             AS admin_uid             --操作人UID
     , GET_JSON_OBJECT(detail, '$.corp_userid')           AS corp_userid           --企微帐号
     , GET_JSON_OBJECT(detail, '$.corp_xt_userid')        AS corp_xt_userid        --小糖企微id
     , GET_JSON_OBJECT(detail, '$.corpid')                AS corpid                --企业微信id
     , GET_JSON_OBJECT(detail, '$.user_type')             AS user_type             --负责用户类型 1 男性 2 女性 3全部
     , GET_JSON_OBJECT(detail, '$.business_line_visible') AS business_line_visible --COMMENT '业务线可见范围 舞蹈：1 形体：2 太极：4 多选则各为各业务线之和',
     , GET_JSON_OBJECT(detail, '$.customer_link_id')      AS customer_link_id      --微信获课助手link_id
     , GET_JSON_OBJECT(detail, '$.email')                 AS email
     , GET_JSON_OBJECT(detail, '$.qcode_config_id')       AS qcode_config_id       --企微客户联系「联系我」管理新增联系方式的配置id 活码
     , GET_JSON_OBJECT(detail, '$.data_scope')            AS data_scope            --数据范围
     , GET_JSON_OBJECT(detail, '$.office_type')           AS office_type           --办公形式：远程/现场
     , GET_JSON_OBJECT(detail, '$.qw_status')             AS qw_status             --激活状态:0=未加入 1=已激活，2=已禁用，4=未激活，5=退出企业
     , GET_JSON_OBJECT(detail, '$.voice_group')           AS voice_group           --语音模板:1=永超,2=筱晨,3=男号,4=女号
     , cast(NULL as string)                                               AS is_follow             --是否追单 0 否 1 是
FROM json_parse
;


INSERT  OVERWRITE TABLE dwd.dwd_place_sales_change_record PARTITION (dt = '2025-01-20')
SELECT
    *
from  place_sales_change_log
union all
SELECT
    *
from  incremnet_parse_data
union all
SELECT
    *
from  place_sales_history
;

