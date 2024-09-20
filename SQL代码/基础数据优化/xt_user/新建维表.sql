CREATE EXTERNAL TABLE IF NOT EXISTS dim.user_group
(
    user_group      int COMMENT 'group_id',
    enum_user_group string COMMENT 'user_group枚举'
)
    COMMENT '用户小组表' ROW FORMAT DELIMITED
    FIELDS TERMINATED BY '|'
    STORED AS TEXTFILE
    LOCATION '/olap/db/user_group/';



CREATE EXTERNAL TABLE IF NOT EXISTS dim.platform_name
(
    platform      int COMMENT '平台',
    platform_name string COMMENT '平台名'
)
    COMMENT '平台名' ROW FORMAT DELIMITED
    FIELDS TERMINATED BY '|'
    STORED AS TEXTFILE
    LOCATION '/olap/db/platform_name/';