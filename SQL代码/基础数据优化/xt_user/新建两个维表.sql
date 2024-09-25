CREATE EXTERNAL TABLE IF NOT EXISTS dim.user_group
(
    user_group      int COMMENT 'group_id',
    user_group_name string COMMENT 'user_group枚举'
)
    COMMENT '用户小组表' ROW FORMAT DELIMITED
    FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/dim/user_group/';



CREATE EXTERNAL TABLE IF NOT EXISTS dim.platform_name
(
    platform      string COMMENT '平台',
    platform_name string COMMENT '平台名'
)
    COMMENT '平台名' ROW FORMAT DELIMITED
    FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/dim/platform_name/';