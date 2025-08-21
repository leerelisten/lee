DROP TEMPORARY FUNCTION IF EXISTS unicode2string;
CREATE TEMPORARY FUNCTION unicode2string AS 'com.td.bigdata.udf.unicode.Unicode2String' USING JAR 'hdfs:///wuhan_hive/udf_jars/unicode2String-1.0-SNAPSHOT.jar';

DROP TEMPORARY FUNCTION IF EXISTS parse_url2;
CREATE TEMPORARY FUNCTION parse_url2 AS 'com.td.bigdata.udf.UrlToJsonUDF' USING JAR 'hdfs:///wuhan_hive/udf_jars/parse_url-3.0-SNAPSHOT.jar';



CREATE TABLE IF NOT EXISTS dwd.dwd_ngx_h5_access_record_dt
(
    `request_decode` string COMMENT '请求体',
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
    `request_json`   string COMMENT '请求体JSON',
    `request_time`   timestamp COMMENT '请求时间',
    `version`        string COMMENT '版本',
    `status`         string COMMENT '请求状态',
    `row_json`       string COMMENT '原始json'
)
    COMMENT 'H5访问ngx日志'
    PARTITIONED BY (`dt` string COMMENT '分区日期')
    STORED AS ORC;

-- -- 开启动态分区
-- set hive.exec.dynamic.partition=true;
-- -- 设置非严格模式
-- set hive.exec.dynamic.partition.mode=nonstrict;
-- set hive.support.concurrency=false;
-- -- 设置最大分区数，默认为100个
-- SET hive.exec.max.dynamic.partitions=100000;
-- SET hive.exec.max.dynamic.partitions.pernode=100000;

INSERT OVERWRITE TABLE dwd.dwd_ngx_h5_access_record_dt PARTITION (dt = '${datebuf}')
SELECT unicode2string(request)                                                                             AS request_decode
     , GET_JSON_OBJECT(parse_url2(SPLIT(SPLIT(unicode2string(request), ' ')[1], ' ')[0]), '$.params.link') AS query_link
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
     , request_json
     , request_time
     , VERSION
     , STATUS
     , row_json
FROM ods.ods_es_activity_ngx_dt
WHERE dt = '${datebuf}'
  AND unicode2string(request) LIKE '%/course/place/h5index%'