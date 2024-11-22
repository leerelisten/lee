DROP TABLE bigdata_app.dim_permission_department_group;
CREATE TABLE bigdata_app.dim_permission_department_group
(
    `id`           int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
    `record_id`    varchar(200) COMMENT '权限表格记录id',
    `department`   text COMMENT '权限-部门',
    `group`        text COMMENT '权限-小组',
    `create_time`  varchar(19) COMMENT '创建时间',
    `creator_name` varchar(100) COMMENT '创建人',
    `update_time`  varchar(19) COMMENT '更新时间',
    `updater_name` varchar(100) COMMENT '更新人',
    PRIMARY KEY (`id`),
    KEY `record_id` (`record_id`),
    KEY `create_time` (`create_time`),
    KEY `update_time` (`update_time`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8 COMMENT ='权限部门、小组纬表';