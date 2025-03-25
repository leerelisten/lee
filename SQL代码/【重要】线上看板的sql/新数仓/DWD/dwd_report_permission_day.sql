CREATE TABLE IF NOT EXISTS dwd.dwd_report_permission_day
(
    `id`                bigint,
    `record_id`         varchar(400) COMMENT '权限表格记录id',
    `report_id`         bigint COMMENT '报表id',
    `staff_name`        varchar(200) COMMENT '员工名称',
    `email`             varchar(200) COMMENT 'email',
    `belong_department` varchar(200) COMMENT '员工所属部门',
    `belong_group`      varchar(200) COMMENT '员工所属组',
    `all_permission`    int COMMENT '是否拥有全部权限',
    `is_abroad`         varchar(20) COMMENT '海内外',
    `cat`               string COMMENT '权限-品类',
    `ad_department`     string COMMENT '投放部门',
    `platform_name`     string COMMENT '权限-渠道',
    `pos`               string COMMENT '权限-版位',
    `platform_pos`      string COMMENT '权限-渠道_版位',
    `department`        string COMMENT '权限-部门',
    `ai_sop`            string COMMENT 'AI销售SOP版本',
    `group`             string COMMENT '权限-小组',
    `agent_name`        string COMMENT '权限-个人',
    `create_time`       varchar(38) COMMENT '创建时间',
    `creator_name`      varchar(200) COMMENT '创建人',
    `update_time`       varchar(38) COMMENT '更新时间',
    `updater_name`      varchar(200) COMMENT '更新人'
)
    COMMENT 'DWD层权限表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE;


ALTER TABLE dwd.dwd_report_permission_day
    DROP IF EXISTS PARTITION (dt = '${datebuf}');
ALTER TABLE dwd.dwd_report_permission_day
    ADD IF NOT EXISTS PARTITION (dt = '${datebuf}');

-- 取最新的权限记录
INSERT INTO dwd.dwd_report_permission_day PARTITION (dt = '${datebuf}')
SELECT id
     , record_id
     , report_id
     , IF(staff_name = '', NULL, staff_name)               AS staff_name
     , IF(email = '', NULL, email)                         AS email
     , IF(belong_department = '', NULL, belong_department) AS belong_department
     , IF(belong_group = '', NULL, belong_group)           AS belong_group
     , all_permission
     , is_abroad
     , IF(cat = '', NULL, cat)                             AS cat
     , IF(ad_department = '', NULL, ad_department)         AS ad_department
     , platform_name
     , pos
     , IF(platform_pos = '', NULL, platform_pos)           AS platform_pos
     , IF(department = '', NULL, department)               AS department
     , IF(ai_sop = '', NULL, ai_sop)                       AS ai_sop
     , IF(`group` = '', NULL, `group`)                     AS `group`
     , IF(`agent_name` = '', NULL, `agent_name`)           AS `agent_name`
     , create_time
     , creator_name
     , update_time
     , updater_name
FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY report_id,email,is_abroad ORDER BY update_time DESC) AS rn
      FROM ods.ods_report_permission_day
      WHERE dt = '${datebuf}') a
WHERE a.rn = 1;
