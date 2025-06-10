--dwd 层建表思路
--1.清洗测试数据、日期格式化、NULL值规范处理、脏数据处理、email格式化
--2.销售名称清洗后根据uptime 排序拼接序号_序号（ps:没有email无法处理、销售名称无规则的无法处理）
-- TODO 建议用AI或者自动抓取包的形式更新人名，避免名字抓取不准
CREATE TABLE IF NOT EXISTS dwd.dwd_place_sales_temp
(
    id                    INT COMMENT 'ID自增',
    name                  STRING COMMENT '人员名称',
    clean_name            STRING COMMENT '清洗后的名字',
    bussiness_line        STRING COMMENT 'appkphtrc9e6132 培训-舞蹈 appgxppmvex5184 培训-钢琴 2会员',
    status                SMALLINT COMMENT '1上线 2下线',
    nickname              STRING COMMENT '昵称',
    phone                 STRING COMMENT '手机号',
    department            SMALLINT COMMENT '部门',
    user_group            SMALLINT COMMENT '组别',
    level                 SMALLINT COMMENT '1超级管理员2运营3销售4主管 5 经理 6总监',
    privilege_level       STRING COMMENT '权限等级',
    uptime                STRING COMMENT '修改时间',
    admin_uid             INT COMMENT '操作人UID',
    qcode                 STRING COMMENT '二维码',
    corp_userid           STRING COMMENT '企微帐号',
    corp_xt_userid        STRING COMMENT '小糖企微id',
    corpid                STRING COMMENT '企业微信id',
    user_type             SMALLINT COMMENT '负责用户类型 1 男性 2 女性 3全部',
    business_line_visible INT COMMENT '业务线可见范围 舞蹈：1 形体：2 太极：4 多选则各为各业务线之和',
    customer_link_id      STRING COMMENT '微信获课助手link_id',
    email                 STRING COMMENT '与用户登录email一致',
    clean_email           STRING COMMENT '清洗后的email',
    qcode_config_id       STRING COMMENT '企微客户联系「联系我」管理新增联系方式的配置id 活码',
    dezhu_agent_id        STRING COMMENT '得助坐席ID',
    data_scope            STRING COMMENT '数据范围',
    custom_data_scope     STRING COMMENT '自定义数据范围',
    office_type           STRING COMMENT '办公形式：远程/现场',
    qw_status             BIGINT COMMENT '激活状态:0=未加入 1=已激活，2=已禁用，4=未激活，5=退出企业',
    voice_group           BIGINT COMMENT '语音模板:1=永超,2=筱晨,3=男号,4=女号',
    material_suffix       STRING COMMENT '个性素材后缀',
    is_follow             BIGINT COMMENT '是否追单 0 否 1 是',
    qcode_pw              STRING COMMENT '个人微信二维码'
)
    COMMENT 'dwd层-渠道课-销售人员'
    STORED AS orcfile;
;

CREATE
    TABLE
    dwd.dwd_place_sales_temp as
WITH base AS (SELECT id
                   , name
                   , bussiness_line
                   , status
                   , nickname
                   , phone
                   , department
                   , user_group
                   , level
                   , privilege_level
                   , DATE_FORMAT(uptime, 'yyyy-MM-dd HH:mm:ss')                                 AS uptime
                   , admin_uid
                   , qcode
                   , corp_userid
                   , IF(corp_xt_userid = 'null' OR TRIM(corp_xt_userid) = '', NULL,
                        corp_xt_userid)                                                         AS corp_xt_userid
                   , corpid
                   , user_type
                   , business_line_visible
                   , IF(TRIM(customer_link_id) = '', NULL, customer_link_id)                    AS customer_link_id
                   , IF(TRIM(email) = '', NULL, email)                                          AS email
                   , qcode_config_id
                   , IF(TRIM(dezhu_agent_id) = '', NULL, dezhu_agent_id)                        AS dezhu_agent_id
                   , data_scope

                   , IF(custom_data_scope = 'null' OR TRIM(custom_data_scope) = '', NULL,
                        custom_data_scope)                                                      AS custom_data_scope
                   , office_type
                   , qw_status
                   , voice_group
                   , IF(TRIM(material_suffix) = '', NULL, material_suffix)                      AS material_suffix
                   , is_follow
                   , IF(TRIM(qcode_pw) = '', NULL, qcode_pw)                                    AS qcode_pw
                   , ROW_NUMBER() OVER (PARTITION BY SPLIT(email, '_')[0] ORDER BY uptime ASC ) AS rn
                   , REGEXP_REPLACE(name, '[(（\\[【{｛][^])）\\]】}｝]*[])）\\]】}｝]|[^\\u4e00-\\u9fa5]',
                                    '')                                                         AS clean_name
                   , SPLIT(email, '_')[0]                                                       AS clean_email
              FROM ods.ods_place_sales
              WHERE name NOT RLIKE '测试')

SELECT id
     , name
     , CONCAT(clean_name, '_', rn) AS clean_name
     , bussiness_line
     , status
     , nickname
     , phone
     , department
     , user_group
     , level
     , privilege_level
     , uptime
     , admin_uid
     , qcode
     , corp_userid
     , corp_xt_userid
     , corpid
     , user_type
     , business_line_visible
     , customer_link_id
     , email
     , clean_email
     , qcode_config_id
     , dezhu_agent_id
     , data_scope
     , custom_data_scope
     , office_type
     , qw_status
     , voice_group
     , material_suffix
     , is_follow
     , qcode_pw
FROM base
WHERE email IS NOT NULL
UNION ALL
SELECT id
     , name
     , clean_name
     , bussiness_line
     , status
     , nickname
     , phone
     , department
     , user_group
     , level
     , privilege_level
     , uptime
     , admin_uid
     , qcode
     , corp_userid
     , corp_xt_userid
     , corpid
     , user_type
     , business_line_visible
     , customer_link_id
     , email
     , clean_email
     , qcode_config_id
     , dezhu_agent_id
     , data_scope
     , custom_data_scope
     , office_type
     , qw_status
     , voice_group
     , material_suffix
     , is_follow
     , qcode_pw
FROM base
WHERE email IS NULL
