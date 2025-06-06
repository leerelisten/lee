CREATE TABLE IF NOT EXISTS dwd.dwd_es_activity_ngx_dt
(
    `http_host`    varchar(200) COMMENT '请求地址',
    `size`         varchar(200) COMMENT 'size',
    `body`         string COMMENT '请求体',
    `referer`      string COMMENT 'referer',
    `backtime`     string COMMENT '返回响应时间',
    `agent`        string COMMENT 'user_agent',
    `host`         string COMMENT 'host',
    `log_path`     string COMMENT '日志文件地址',
    `clientip`     string COMMENT 'clientip',
    `xff`          string COMMENT '客户端公网IP',
    `responsetime` string COMMENT '响应时间',
    `request`      string COMMENT '请求体',
    `request_json` string COMMENT '请求体JSON',
    `request_time` timestamp COMMENT '请求时间',
    `version`      string COMMENT '版本',
    `status`       string COMMENT '请求状态',
    `row_json`     string COMMENT '原始json'
)
    COMMENT 'activity项目ngx日志'
    PARTITIONED BY (
        `dt` string COMMENT '分区日期')
    STORED AS ORC;


INSERT OVERWRITE TABLE dwd.dwd_es_activity_ngx_dt PARTITION (dt = '${datebuf}')
SELECT http_host
     , size
     , body
     , referer
     , backtime
     , agent
     , host
     , log_path
     , clientip
     , xff
     , responsetime
     , request
     , request_json
     , request_time
     , VERSION
     , status
     , row_json
FROM ods.ods_es_activity_ngx_dt
WHERE dt = '${datebuf}'
  AND http_host = 'api-h5.xiaotangketang.com'
  AND status = 200;