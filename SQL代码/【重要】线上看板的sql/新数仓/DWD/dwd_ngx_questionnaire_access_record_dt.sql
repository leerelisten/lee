DROP TEMPORARY FUNCTION IF EXISTS unicode2string;
CREATE TEMPORARY FUNCTION unicode2string AS 'com.td.bigdata.udf.unicode.Unicode2String' USING JAR 'hdfs:///wuhan_hive/udf_jars/unicode2String-1.0-SNAPSHOT.jar';

DROP TEMPORARY FUNCTION IF EXISTS parse_url_to_json;
CREATE TEMPORARY FUNCTION parse_url_to_json AS 'com.td.bigdata.udf.UrlToJsonUDF' USING JAR 'hdfs:///wuhan_hive/udf_jars/parse_url-3.0-SNAPSHOT.jar';



CREATE TABLE IF NOT EXISTS dwd.dwd_ngx_questionnaire_access_record_dt
(
    `category`       string COMMENT '品类',
    `platform`       string COMMENT '渠道',
    `h5_id`          string COMMENT 'H5_ID',
    `metadata`       string COMMENT '',
    `event_time`     timestamp COMMENT '',
    `body`           string COMMENT '',
    `client_ip`      string COMMENT '',
    `event_datetime` timestamp COMMENT '',
    `extra`          string COMMENT '',
    `event_fields`   string COMMENT '',
    `host`           string COMMENT '',
    `http_host`      string COMMENT '',
    `method`         string COMMENT '',
    `referer`        string COMMENT '',
    `req_time`       float COMMENT '',
    `req_uri`        string COMMENT '',
    `server_ip`      string COMMENT '',
    `size`           float COMMENT '',
    `event_status`   float COMMENT '',
    `upstream_time`  float COMMENT '',
    `user_agent`     string COMMENT '',
    `xff`            string COMMENT ''
)
    COMMENT 'H5访问ngx日志'
    PARTITIONED BY (`dt` string COMMENT '分区日期')
    STORED AS ORC;

/*-- 开启动态分区
SET hive.exec.dynamic.partition=true;
-- 设置非严格模式
SET hive.exec.dynamic.partition.mode=nonstrict;
SET hive.support.concurrency=false;
-- 设置最大分区数，默认为100个
SET hive.exec.max.dynamic.partitions=100000;
SET hive.exec.max.dynamic.partitions.pernode=100000;*/

INSERT OVERWRITE TABLE dwd.dwd_ngx_questionnaire_access_record_dt PARTITION (dt = '${datebuf}')
SELECT GET_JSON_OBJECT(req_uri_json, '$.params._category') AS category
     , GET_JSON_OBJECT(req_uri_json, '$.params.platform')  AS platform
     , GET_JSON_OBJECT(req_uri_json, '$.params.h5_id')     AS h5_id
     , metadata
     , event_time
     , body
     , client_ip
     , event_datetime
     , extra
     , event_fields
     , host
     , http_host
     , method
     , referer
     , req_time
     , req_uri
     , server_ip
     , size
     , event_status
     , upstream_time
     , user_agent
     , xff
FROM (SELECT metadata
           , event_time
           , body
           , client_ip
           , event_datetime
           , extra
           , event_fields
           , host
           , http_host
           , method
           , referer
           , req_time
           , req_uri
           , parse_url_to_json(unicode2string(req_uri)) AS req_uri_json
           , server_ip
           , size
           , event_status
           , upstream_time
           , user_agent
           , xff
      FROM ods.ods_ngx_tdcrm_accesslog_dt
      WHERE dt = '${datebuf}'
        AND req_uri LIKE '%/api/wechat/collect_save%') a;


