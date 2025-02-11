


CREATE TABLE IF NOT EXISTS dwd.dim_place_costname_change_record
(
    table_name          string COMMENT '表名',
    alter_type          string COMMENT '修改类型',
    id                  int COMMENT 'ID自增',
    name_type           string COMMENT '类型(NEW为新增,MODIFIED为修改)',
    main_account        string COMMENT '主体',
    open_agent          string COMMENT '开户代理商',
    operation_agent     string COMMENT '运营代理商',
    material_agent      string COMMENT '素材代理商',
    ad_method           string COMMENT '投放方式',
    d_cat               string COMMENT '品类',
    d_platform          string COMMENT '渠道',
    d_pos               string COMMENT '版位',
    age                 string COMMENT '年龄',
    price               string COMMENT '价格',
    collect_phone_type  string COMMENT '收集手机号类型',
    d_linktype          string COMMENT '链路类型',
    sort_number         string COMMENT '账户序号',
    full_version_name   string COMMENT '完整版名称',
    simple_version_name string COMMENT '简单版名称',
    cost_id             string COMMENT '广告账户id',
    old_name            string COMMENT '旧名称',
    operator_man        string COMMENT '操作人',
    created_at          string COMMENT '添加时间',
    updated_at          string COMMENT '修改时间',
    area                string COMMENT '地区'
)
    COMMENT '历史全部账户名称表-全量变化记录'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
;


--最新carfa数据从2025-01-17号开始
DROP TABLE IF EXISTS place_dim_place_costname;
CREATE TEMPORARY TABLE place_dim_place_costname AS
SELECT `table`                                           AS table_name
     , type                                              AS alter_type
     , GET_JSON_OBJECT(data, '$[0].id')                  AS id
     , GET_JSON_OBJECT(data, '$[0].name_type')           AS name_type
     , GET_JSON_OBJECT(data, '$[0].main_account')        AS main_account
     , GET_JSON_OBJECT(data, '$[0].open_agent')          AS open_agent
     , GET_JSON_OBJECT(data, '$[0].operation_agent')     AS operation_agent
     , GET_JSON_OBJECT(data, '$[0].material_agent')      AS material_agent
     , GET_JSON_OBJECT(data, '$[0].ad_method')           AS ad_method
     , GET_JSON_OBJECT(data, '$[0].d_cat')               AS d_cat
     , GET_JSON_OBJECT(data, '$[0].d_platform')          AS d_platform
     , GET_JSON_OBJECT(data, '$[0].d_pos')               AS d_pos
     , GET_JSON_OBJECT(data, '$[0].age')                 AS age
     , GET_JSON_OBJECT(data, '$[0].price')               AS price
     , GET_JSON_OBJECT(data, '$[0].collect_phone_type')  AS collect_phone_type
     , GET_JSON_OBJECT(data, '$[0].d_linktype')          AS d_linktype
     , GET_JSON_OBJECT(data, '$[0].sort_number')         AS sort_number
     , GET_JSON_OBJECT(data, '$[0].full_version_name')   AS full_version_name
     , GET_JSON_OBJECT(data, '$[0].simple_version_name') AS simple_version_name
     , GET_JSON_OBJECT(data, '$[0].cost_id')             AS cost_id
     , GET_JSON_OBJECT(data, '$[0].old_name')            AS old_name
     , GET_JSON_OBJECT(data, '$[0].operator_man')        AS operator_man
     , GET_JSON_OBJECT(data, '$[0].created_at')          AS created_at
     , GET_JSON_OBJECT(data, '$[0].updated_at')          AS updated_at
     , GET_JSON_OBJECT(data, '$[0].area')                AS area
FROM ods.ods_tdlive_change_log
WHERE dt = '2025-01-20' --初始化日志表全量记录
  AND `table` = 'dim_place_costname'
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
  AND GET_JSON_OBJECT(detail, '$.table') = 'dim_place_costname'
  AND (GET_JSON_OBJECT(detail, '$.type') = 'INSERT' OR GET_JSON_OBJECT(detail, '$.type') = 'UPDATE')
;


--增量json 文件处理
DROP TABLE IF EXISTS incremnet_parse_data;
CREATE TEMPORARY TABLE incremnet_parse_data AS
SELECT table_name
     , table_type
     , GET_JSON_OBJECT(data, '$[0].id')                  AS id
     , GET_JSON_OBJECT(data, '$[0].name_type')           AS name_type
     , GET_JSON_OBJECT(data, '$[0].main_account')        AS main_account
     , GET_JSON_OBJECT(data, '$[0].open_agent')          AS open_agent
     , GET_JSON_OBJECT(data, '$[0].operation_agent')     AS operation_agent
     , GET_JSON_OBJECT(data, '$[0].material_agent')      AS material_agent
     , GET_JSON_OBJECT(data, '$[0].ad_method')           AS ad_method
     , GET_JSON_OBJECT(data, '$[0].d_cat')               AS d_cat
     , GET_JSON_OBJECT(data, '$[0].d_platform')          AS d_platform
     , GET_JSON_OBJECT(data, '$[0].d_pos')               AS d_pos
     , GET_JSON_OBJECT(data, '$[0].age')                 AS age
     , GET_JSON_OBJECT(data, '$[0].price')               AS price
     , GET_JSON_OBJECT(data, '$[0].collect_phone_type')  AS collect_phone_type
     , GET_JSON_OBJECT(data, '$[0].d_linktype')          AS d_linktype
     , GET_JSON_OBJECT(data, '$[0].sort_number')         AS sort_number
     , GET_JSON_OBJECT(data, '$[0].full_version_name')   AS full_version_name
     , GET_JSON_OBJECT(data, '$[0].simple_version_name') AS simple_version_name
     , GET_JSON_OBJECT(data, '$[0].cost_id')             AS cost_id
     , GET_JSON_OBJECT(data, '$[0].old_name')            AS old_name
     , GET_JSON_OBJECT(data, '$[0].operator_man')        AS operator_man
     , GET_JSON_OBJECT(data, '$[0].created_at')          AS created_at
     , GET_JSON_OBJECT(data, '$[0].updated_at')          AS updated_at
     , GET_JSON_OBJECT(data, '$[0].area')                AS area
FROM row_data
;




--历史json文件处理
DROP TABLE IF EXISTS json_parse;
CREATE TEMPORARY TABLE json_parse AS
SELECT *
FROM dw.ods_es_db_tdlive_history
WHERE GET_JSON_OBJECT(detail, '$.table_name') = 'dim_place_costname'
  AND (GET_JSON_OBJECT(detail, '$.table_type') = 'insert'
    OR GET_JSON_OBJECT(detail, '$.table_type') = 'update'
    );

--历史文件解析处理
DROP TABLE IF EXISTS dim_place_costname_history_v2;
CREATE TEMPORARY TABLE dim_place_costname_history_v2 AS
SELECT GET_JSON_OBJECT(detail, '$.table_name')            AS table_name
     ,CASE GET_JSON_OBJECT(detail, '$.table_type')
          WHEN 'insert' THEN 'INSERT'
          WHEN 'update' THEN 'UPDATE'
    END AS table_type
     , GET_JSON_OBJECT(detail, '$.id')                  AS id
     , GET_JSON_OBJECT(detail, '$.name_type')           AS name_type
     , GET_JSON_OBJECT(detail, '$.main_account')        AS main_account
     , GET_JSON_OBJECT(detail, '$.open_agent')          AS open_agent
     , GET_JSON_OBJECT(detail, '$.operation_agent')     AS operation_agent
     , GET_JSON_OBJECT(detail, '$.material_agent')      AS material_agent
     , GET_JSON_OBJECT(detail, '$.ad_method')           AS ad_method
     , GET_JSON_OBJECT(detail, '$.d_cat')               AS d_cat
     , GET_JSON_OBJECT(detail, '$.d_platform')          AS d_platform
     , GET_JSON_OBJECT(detail, '$.d_pos')               AS d_pos
     , GET_JSON_OBJECT(detail, '$.age')                 AS age
     , GET_JSON_OBJECT(detail, '$.price')               AS price
     , GET_JSON_OBJECT(detail, '$.collect_phone_type')  AS collect_phone_type
     , GET_JSON_OBJECT(detail, '$.d_linktype')          AS d_linktype
     , GET_JSON_OBJECT(detail, '$.sort_number')         AS sort_number
     , GET_JSON_OBJECT(detail, '$.full_version_name')   AS full_version_name
     , GET_JSON_OBJECT(detail, '$.simple_version_name') AS simple_version_name
     , GET_JSON_OBJECT(detail, '$.cost_id')             AS cost_id
     , GET_JSON_OBJECT(detail, '$.old_name')            AS old_name
     , GET_JSON_OBJECT(detail, '$.operator_man')        AS operator_man
     , GET_JSON_OBJECT(detail, '$.created_at')          AS created_at
     , GET_JSON_OBJECT(detail, '$.updated_at')          AS updated_at
     , GET_JSON_OBJECT(detail, '$.area')                AS area
FROM json_parse
;



INSERT  OVERWRITE TABLE dwd.dim_place_costname_change_record PARTITION (dt = '2025-01-20')
SELECT
    *
from  place_dim_place_costname
union all
SELECT
    *
from  incremnet_parse_data
union all
SELECT
    *
from  dim_place_costname_history_v2
;

