DROP TABLE bigdata_app.report_permission;
CREATE TABLE bigdata_app.report_permission
(
    `id`                int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
    `record_id`         varchar(200) COMMENT '权限表格记录id',
    `report_id`         int COMMENT '报表id',
    `staff_name`        varchar(100) COMMENT '员工名称',
    `email`             varchar(100) COMMENT 'email',
    `belong_department` varchar(100) COMMENT '员工所属部门',
    `belong_group`      varchar(100) COMMENT '员工所属组',
    `all_permission`    boolean COMMENT '是否拥有全部权限',
    `cat`               text COMMENT '权限-品类',
    `platform`          text COMMENT '权限-渠道',
    `pos`               text COMMENT '权限-版位',
    `platform_pos`      text COMMENT '权限-渠道_版位',
    `department`        text COMMENT '权限-部门',
    `group`             text COMMENT '权限-小组',
    `agent_name`        text COMMENT '权限-个人',
    `create_time`       varchar(19) COMMENT '创建时间',
    `creator_name`      varchar(100) COMMENT '创建人',
    `update_time`       varchar(19) COMMENT '更新时间',
    `updater_name`      varchar(100) COMMENT '更新人',
    `dt`                varchar(10) COMMENT '日期',
    PRIMARY KEY (`id`),
    KEY `record_id` (`record_id`),
    KEY `dt` (`dt`),
    KEY `create_time` (`create_time`),
    KEY `update_time` (`update_time`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8 COMMENT ='报表权限';