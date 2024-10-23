CREATE EXTERNAL TABLE IF NOT EXISTS dim.platform_pos_contact_info
(
    platform     string COMMENT '渠道',
    pos          string COMMENT '版位',
    platform_pos string COMMENT '渠道-版位',
    leader_email string COMMENT '负责人邮箱'
)
    COMMENT '渠道版位负责人信息' ROW FORMAT DELIMITED
    FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/dim/platform_pos_contact_info/';