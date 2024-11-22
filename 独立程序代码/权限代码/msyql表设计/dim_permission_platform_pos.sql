DROP TABLE bigdata_app.dim_permission_platform_pos;
CREATE TABLE bigdata_app.dim_permission_platform_pos
(
    `id`           int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
    `record_id`    varchar(200) COMMENT '权限表格记录id',
    `platform`     text COMMENT '权限-渠道',
    `pos`          text COMMENT '权限-版位',
    `platform_pos` text COMMENT '权限-渠道_版位',
    `create_time`  varchar(19) COMMENT '创建时间',
    `creator_name` varchar(100) COMMENT '创建人',
    `update_time`  varchar(19) COMMENT '更新时间',
    `updater_name` varchar(100) COMMENT '更新人',
    PRIMARY KEY (`id`),
    KEY `record_id` (`record_id`),
    KEY `create_time` (`create_time`),
    KEY `update_time` (`update_time`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8 COMMENT ='权限渠道、版位纬表';