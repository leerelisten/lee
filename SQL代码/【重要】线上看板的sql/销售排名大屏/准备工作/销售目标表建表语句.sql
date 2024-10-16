CREATE TABLE `tdlive`.`xiaoe_sale_goal_dashboard`
(
    `id`                   int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
    `goods_name`           varchar(256) NOT NULL DEFAULT '' COMMENT '标题',
    `goal_conversion_rate` float UNSIGNED NOT NULL DEFAULT '0' COMMENT '目标转化率',
    `R-Squared`            float UNSIGNED NOT NULL DEFAULT '0' COMMENT 'R值',
    `department`           varchar(256) DEFAULT NULL COMMENT '部门（总监）',
    `manager`              varchar(256) DEFAULT NULL COMMENT '经理',
    `senior_governor`      varchar(256) DEFAULT NULL COMMENT '高级主管',
    `user_group`           varchar(256) DEFAULT NULL COMMENT '用户组（主管）',
    `sale_name`            varchar(256) DEFAULT NULL COMMENT '销售同学',
    `created_at`           timestamp    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '添加时间',
    PRIMARY KEY (`id`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8 COMMENT ='销售目标表(销售排行看板大屏使用)';
