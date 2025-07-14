CREATE TABLE IF NOT EXISTS dim.dim_media_rebate_rules
(
    `start_date`            string COMMENT '开始时间',
    `end_date`              string COMMENT '结束时间',
    `platform_name`         string COMMENT '渠道',
    `pos`                   string COMMENT '版位',
    `open_agent`            string COMMENT '开户代理',
    `douyin_type_logic`     string COMMENT '抖音账户运算逻辑',
    `douyin_account_type`   string COMMENT '抖音账户类型',
    `type`                  string COMMENT '自投/代投',
    `douyin_flag`           string COMMENT '抖音标志',
    `material_agent_logic`  string COMMENT '素材代理运算逻辑',
    `material_agent`        string COMMENT '素材代理',
    `operation_agent_logic` string COMMENT '运营代理运算逻辑',
    `operation_agent`       string COMMENT '运营代理',
    `cost_id`               string COMMENT 'AD账户',
    `cat`                   string COMMENT '品类',
    `settlement_method`     string COMMENT '返点方式',
    `rebate_rate`           double COMMENT '返点比例'
) COMMENT '媒体返点维表'
    STORED AS ORC;



CREATE TEMPORARY TABLE temp_media_rebate_rules AS
SELECT start_date
     , end_date
     , platform_name
     , pos_name
     , open_agent_name
     , douyin_type_logic
     , douyin_account_type
     , type
     , douyin_flag
     , material_agent_logic
     , material_agent_name
     , operation_agent_logic
     , operation_agent_name
     , cost_id
     , cat
     , settlement_method
     , rebate_rate
FROM ods.ods_media_rebate_rules
         LATERAL VIEW EXPLODE(SPLIT(NVL(platform, '全部'), ',')) exploded_table AS platform_name
         LATERAL VIEW EXPLODE(SPLIT(NVL(pos, '全部'), ',')) exploded_table AS pos_name
         LATERAL VIEW EXPLODE(SPLIT(NVL(open_agent, '全部'), ',')) exploded_table AS open_agent_name
         LATERAL VIEW EXPLODE(SPLIT(NVL(douyin_type, '全部'), ',')) exploded_table AS douyin_account_type
         LATERAL VIEW EXPLODE(SPLIT(NVL(material_agent, '全部'), ',')) exploded_table AS material_agent_name
         LATERAL VIEW EXPLODE(SPLIT(NVL(operation_agent, '全部'), ',')) exploded_table AS operation_agent_name
         LATERAL VIEW EXPLODE(SPLIT(NVL(costid, '全部'), ',')) exploded_table AS cost_id;


select * from temp_media_rebate_rules;

INSERT OVERWRITE TABLE dim.dim_media_rebate_rules
SELECT NVL(start_date, '2000-01-01')         start_date
     , NVL(end_date, '2099-12-31')           end_date
     , platform_name
     , pos_name                           AS pos
     , open_agent_name                    AS open_agent
     , douyin_type_logic
     , douyin_account_type
     , NVL(type, '全部')                  AS type
     , NVL(douyin_flag, '全部')           AS douyin_flag
     , material_agent_logic
     , material_agent_name                AS material_agent
     , operation_agent_logic
     , operation_agent_name               AS operation_agent
     , cost_id
     , NVL(cat, '全部')                   AS cat
     , NVL(settlement_method, '现金返点') AS settlement_method
     , rebate_rate
FROM temp_media_rebate_rules;

INSERT OVERWRITE TABLE dim.dim_media_rebate_rules
SELECT NVL(start_date, '2000-01-01')         start_date
     , NVL(end_date, '2099-12-31')           end_date
     , platform_name
     , pos                                AS pos
     , open_agent                         AS open_agent
     , douyin_type_logic
     , douyin_account_type
     , NVL(type, '全部')                  AS type
     , NVL(douyin_flag, '全部')           AS douyin_flag
     , material_agent_logic
     , material_agent                     AS material_agent
     , operation_agent_logic
     , operation_agent                    AS operation_agent
     , cost_id
     , NVL(cat, '全部')                   AS cat
     , NVL(settlement_method, '现金返点') AS settlement_method
     , rebate_rate
FROM dim.dim_media_rebate_rules;


SELECT *
FROM dim.dim_media_rebate_rules;