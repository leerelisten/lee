-- 增量数据，默认需要使用T - 2 之前的分区数据进行关联

CREATE TABLE IF NOT EXISTS dws.dws_src_ngx_parse_appname
(
    place_order_id bigint COMMENT 'place_order表主键ID',
    member_id      bigint,
    special_id     string COMMENT '期次ID',
    app_name       string COMMENT 'APP名称',
    mobile_type    string COMMENT '手机型号',
    keyword        string COMMENT 'APP关键字,来自于UA解析',
    ai_model_name  string COMMENT '识别AI模型名称',
    ip             string,
    user_agent     string COMMENT 'UA信息',
    request_time   string COMMENT 'NGX请求时间',
    request_json   string COMMENT '请求体JSON'
)
    COMMENT 'AI解析APP名称DWS明细表'
    PARTITIONED BY (dt string COMMENT '分区')
    STORED AS ORC;

INSERT OVERWRITE TABLE dws.dws_src_ngx_parse_appname PARTITION (dt = '${datebuf}')
SELECT a.place_order_id
     , a.member_id
     , a.special_id
     , NVL(b.app_name, '未知')    AS app_name
     , NVL(b.mobile_type, '未知') AS mobile_type
     , b.keyword
     , b.model_name               AS ai_model_name
     , a.ip
     , a.user_agent
     , a.request_time
     , a.request_json
FROM (SELECT * FROM dwd.dwd_ngx_parse_ua_dt WHERE dt = '${datebuf}') a
         LEFT JOIN
     ods.ods_ai_parse_app_name b
     ON a.place_order_id = b.place_order_id;


