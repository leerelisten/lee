CREATE TABLE IF NOT EXISTS dwd.dwd_place_contact_change_record
(
    id                 int COMMENT 'ID自增',
    table_name         string COMMENT '表名',
    alter_type         string COMMENT '修改类型',
    userid             string COMMENT '内部客服帐号',
    ex_userid          string COMMENT '外部联系人帐号',
    ex_unionid         string COMMENT '外部联系人unionid',
    ex_nickname        string COMMENT '外部联系人昵称',
    created_at         string COMMENT '创建时间',
    updated_at         string COMMENT '更新时间',
    delete_at          string COMMENT '删除时间',
    remark             string COMMENT '备注',
    tags               string COMMENT '标签',
    wx_relation_status int COMMENT '1未添加微信,2已添加微信,3单向好友',
    avatar             string COMMENT '企微头像',
    corpid             string COMMENT '企业id',
    add_way            smallint COMMENT '添加客户的来源'
)
    COMMENT '直播舞蹈大单课训练营企微联系人-全量记录表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
;


--最新carfa数据从2025-01-17号开始
DROP TABLE IF EXISTS place_contact_change_log;
CREATE TEMPORARY TABLE place_contact_change_log AS
SELECT GET_JSON_OBJECT(data, '$[0].id')                 AS id
     , `table`                                          AS table_name
     , type                                             AS alter_type
     , GET_JSON_OBJECT(data, '$[0].userid')             AS userid             --内部客服账号
     , GET_JSON_OBJECT(data, '$[0].ex_userid')          AS ex_userid          --外部联系人账号
     , GET_JSON_OBJECT(data, '$[0].ex_unionid')         AS ex_unionid         --外部联系人unionid
     , GET_JSON_OBJECT(data, '$[0].ex_nickname')        AS ex_nickname        --外部联系人昵称
     , GET_JSON_OBJECT(data, '$[0].created_at')         AS created_at         --创建时间
     , GET_JSON_OBJECT(data, '$[0].updated_at')         AS updated_at         --更新时间
     , GET_JSON_OBJECT(data, '$[0].delete_at')          AS delete_at          --删除时间
     , GET_JSON_OBJECT(data, '$[0].remark')             AS remark             --备注
     , GET_JSON_OBJECT(data, '$[0].tags')               AS tags               --标签
     , GET_JSON_OBJECT(data, '$[0].wx_relation_status') AS wx_relation_status --1未添加微信,2已添加微信,3单向好友',
     , GET_JSON_OBJECT(data, '$[0].avatar')             AS avatar             --企微头像',
     , GET_JSON_OBJECT(data, '$[0].corpid')             AS corpid             --企业id',
     , GET_JSON_OBJECT(data, '$[0].add_way')            AS add_way            -- 添加客户来源
     , GET_JSON_OBJECT(data, '$[0].follow_state')       AS follow_state       --跟进状态
FROM ods.ods_tdlive_change_log
WHERE dt = '2025-01-20' --初始化日志表全量记录
  AND `table` = 'place_contact'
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
  AND GET_JSON_OBJECT(detail, '$.table') = 'place_contact'
  AND (GET_JSON_OBJECT(detail, '$.type') = 'INSERT' OR GET_JSON_OBJECT(detail, '$.type') = 'UPDATE')
;


--增量json 文件处理
DROP TABLE IF EXISTS incremnet_parse_data;
CREATE TEMPORARY TABLE incremnet_parse_data AS
SELECT GET_JSON_OBJECT(data, '$[0].id')                 AS id
     , table_name
     , table_type
     , GET_JSON_OBJECT(data, '$[0].userid')             AS userid             --内部客服账号
     , GET_JSON_OBJECT(data, '$[0].ex_userid')          AS ex_userid          --外部联系人账号
     , GET_JSON_OBJECT(data, '$[0].ex_unionid')         AS ex_unionid         --外部联系人unionid
     , GET_JSON_OBJECT(data, '$[0].ex_nickname')        AS ex_nickname        --外部联系人昵称
     , GET_JSON_OBJECT(data, '$[0].created_at')         AS created_at         --创建时间
     , GET_JSON_OBJECT(data, '$[0].updated_at')         AS updated_at         --更新时间
     , GET_JSON_OBJECT(data, '$[0].delete_at')          AS delete_at          --删除时间
     , GET_JSON_OBJECT(data, '$[0].remark')             AS remark             --备注
     , GET_JSON_OBJECT(data, '$[0].tags')               AS tags               --标签
     , GET_JSON_OBJECT(data, '$[0].wx_relation_status') AS wx_relation_status --1未添加微信,2已添加微信,3单向好友',
     , GET_JSON_OBJECT(data, '$[0].avatar')             AS avatar             --企微头像',
     , GET_JSON_OBJECT(data, '$[0].corpid')             AS corpid             --企业id',
     , GET_JSON_OBJECT(data, '$[0].add_way')            AS add_way            -- 添加客户来源
     , GET_JSON_OBJECT(data, '$[0].follow_state')       AS follow_state       --跟进状态
FROM row_data
;


INSERT OVERWRITE TABLE dwd.dwd_place_contact_change_record PARTITION (dt = '2025-01-20')

SELECT id
     , table_name
     , alter_type
     , userid
     , ex_userid
     , ex_unionid
     , ex_nickname
     , created_at
     , updated_at
     , delete_at
     , remark
     , tags
     , wx_relation_status
     , avatar
     , corpid
     , add_way
FROM place_contact_change_log
UNION ALL
SELECT id
     , table_name
     , table_type
     , userid
     , ex_userid
     , ex_unionid
     , ex_nickname
     , created_at
     , updated_at
     , delete_at
     , remark
     , tags
     , wx_relation_status
     , avatar
     , corpid
     , add_way
FROM incremnet_parse_data
;


