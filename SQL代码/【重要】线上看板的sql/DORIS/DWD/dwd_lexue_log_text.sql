drop table IF EXISTS tmp.test_log_text;

CREATE TABLE tmp.test_log_text (
    id BIGINT   NOT NULL AUTO_INCREMENT,
    json_str TEXT
) ENGINE=OLAP
DUPLICATE KEY(id)
DISTRIBUTED BY HASH(id) BUCKETS 10
PROPERTIES("replication_num" = "1");

INSERT INTO tmp.test_log_text( json_str)

    SELECT *
      FROM hdfs(
              "uri" = "hdfs://uhadoop-op3raf-master1:8020/flume/${datebuf}/*/*",
              "fs.defaultFS" = "hdfs://uhadoop-op3raf-master1:8020",
              "hadoop.username" = "hadoop",
              "format" = "csv",
              "dfs.nameservices" = "Ucluster",
              "dfs.ha.namenodes.my_hdfs" = "nn1,nn2",
              "dfs.namenode.rpc-address.my_hdfs.nn1" = "uhadoop-op3raf-master1:8020",
              "dfs.namenode.rpc-address.my_hdfs.nn2" = "uhadoop-op3raf-master2:8020",
              "dfs.client.failover.proxy.provider.my_hdfs" =
              "org.apache.hadoop.hdfs.server.namenode.ha.ConfiguredFailoverProxyProvider");


INSERT INTO wuhan_hive.dw.dwd_lexue_log_text
SELECT json_str
     , request
     , (CONCAT('20', '${datebuf}')) AS dt
FROM (SELECT JSON_EXTRACT(`json_str`, '$.request')                                                        AS request
           , `json_str`                                                                                   AS json_str
           , EXTRACT_URL_PARAMETER(PARSE_URL(JSON_EXTRACT(`json_str`, '$.request'), 'QUERY'), 'event_id') AS event_id
      FROM tmp.test_log_text ) t
WHERE event_id IN
      (
       'e_dadan_course_notify_ck', 'e_dadan_course_notify_sw', 'e_dadan_course_sw', 'e_dadan_course_ck'
          );
-- 删除临时表
drop table IF EXISTS tmp.test_log_text;