DROP TEMPORARY FUNCTION IF EXISTS unicode2string;
CREATE TEMPORARY FUNCTION unicode2string AS 'com.td.bigdata.udf.unicode.Unicode2String' USING JAR 'hdfs:///wuhan_hive/udf_jars/unicode2String-1.0-SNAPSHOT.jar';

DROP TEMPORARY FUNCTION IF EXISTS parse_url_to_json;
CREATE TEMPORARY FUNCTION parse_url_to_json AS 'com.td.bigdata.udf.UrlToJsonUDF' USING JAR 'hdfs:///wuhan_hive/udf_jars/parse_url-3.0-SNAPSHOT.jar';

DROP TABLE dwd.dwd_ngx_h5_access_record_dt;

CREATE TABLE IF NOT EXISTS dwd.dwd_ngx_h5_access_record_dt
(
    `category`       string COMMENT '品类',
    `platform`       string COMMENT '渠道',
    `h5_id`          string COMMENT 'H5_ID',
    `click_id`       string COMMENT '点击ID',
    `request_decode` string COMMENT '请求体',
    `request_json`   string COMMENT '请求体JSON',
    `query_link`     string COMMENT '链路链接',
    `http_host`      varchar(200) COMMENT '请求地址',
    `size`           varchar(200) COMMENT 'size',
    `body`           string COMMENT '请求体',
    `referer`        string COMMENT 'referer',
    `backtime`       string COMMENT '返回响应时间',
    `agent`          string COMMENT 'user_agent',
    `host`           string COMMENT 'host',
    `log_path`       string COMMENT '日志文件地址',
    `clientip`       string COMMENT 'clientip',
    `xff`            string COMMENT '客户端公网IP',
    `responsetime`   string COMMENT '响应时间',
    `request`        string COMMENT '请求体',
    `request_time`   timestamp COMMENT '请求时间',
    `event_version`  string COMMENT '版本',
    `event_status`   string COMMENT '请求状态',
    `row_json`       string COMMENT '原始json'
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

INSERT OVERWRITE TABLE dwd.dwd_ngx_h5_access_record_dt PARTITION (dt = '${datebuf}')
SELECT GET_JSON_OBJECT(request_json, '$.params._category') AS category
     , GET_JSON_OBJECT(request_json, '$.params.platform')  AS platform
     , GET_JSON_OBJECT(request_json, '$.params.h5_id')     AS h5_id
     , GET_JSON_OBJECT(request_json, '$.params.clickid')   AS click_id
     , request_decode
     , request_json
     , query_link
     , http_host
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
     , request_time
     , event_version
     , event_status
     , row_json
FROM (SELECT unicode2string(request)                                                  AS request_decode
           , parse_url_to_json(SPLIT(SPLIT(unicode2string(request), ' ')[1], ' ')[0]) AS request_json
           , GET_JSON_OBJECT(parse_url_to_json(SPLIT(SPLIT(unicode2string(request), ' ')[1], ' ')[0]),
                             '$.params.link')                                         AS query_link
           , http_host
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
           , request_time
           , `VERSION`                                                                AS event_version
           , `STATUS`                                                                 AS event_status
           , row_json
      FROM ods.ods_es_activity_ngx_dt
      WHERE dt = '${datebuf}'
        AND unicode2string(request) LIKE '%/course/place/h5index%'
        AND `STATUS` = 200) a;