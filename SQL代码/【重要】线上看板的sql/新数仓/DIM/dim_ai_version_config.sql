CREATE TABLE IF NOT EXISTS dim.dim_ai_version_config
(
    `id`                    int,
    `name`                  string,
    `agent_template_id`     string,
    `sop_template_id`       string,
    `sop_type`              string,
    `intention_agent_tpl_id`  string,
    `response_agent_tpl_id`   string
) COMMENT 'AI版本配置信息表'
    STORED AS ORC;


INSERT OVERWRITE TABLE dim.dim_ai_version_config
SELECT get_json_object(concat(item, '}'), '$.id')                     as id
     , get_json_object(concat(item, '}'), '$.name')                   as name
     , get_json_object(concat(item, '}'), '$.agent_template_id')      as agent_template_id
     , get_json_object(concat(item, '}'), '$.sop_template_id')        as sop_template_id
     , get_json_object(concat(item, '}'), '$.sop_type')               as sop_type
     , get_json_object(concat(item, '}'), '$.intention_agent_tpl_id') as intention_agent_tpl_id
     , get_json_object(concat(item, '}'), '$.response_agent_tpl_id')  as response_agent_tpl_id
FROM (SELECT regexp_replace(regexp_replace(key_json, '^\\[|\\]$', ''), '\\}$', '') json
      FROM ods.ods_crm_config_center
      where key_name = 'ai:versions') a
         LATERAL VIEW explode(split(json, '},')) exploded_table AS item