INSERT INTO wuhan_hive.dw.dwd_lexue_log_text
SELECT json_str
     , request
     , (CONCAT('20', '${hdfs_file_dt}')) AS dt
FROM (SELECT JSON_EXTRACT(`c1`, '$.request')                                                        AS request
           , `c1`                                                                                   AS json_str
           , EXTRACT_URL_PARAMETER(PARSE_URL(JSON_EXTRACT(`c1`, '$.request'), 'QUERY'), 'event_id') AS event_id
      FROM (SELECT *
            FROM hdfs(
                         "uri" = "hdfs://uhadoop-op3raf-master1:8020/flume/${hdfs_file_dt}/*/*",
                         "fs.defaultFS" = "hdfs://uhadoop-op3raf-master1:8020",
                         "hadoop.username" = "hadoop",
                         "format" = "csv",
                         "dfs.nameservices" = "Ucluster",
                         "dfs.ha.namenodes.my_hdfs" = "nn1,nn2",
                         "dfs.namenode.rpc-address.my_hdfs.nn1" = "uhadoop-op3raf-master1:8020",
                         "dfs.namenode.rpc-address.my_hdfs.nn2" = "uhadoop-op3raf-master2:8020",
                         "dfs.client.failover.proxy.provider.my_hdfs" =
                         "org.apache.hadoop.hdfs.server.namenode.ha.ConfiguredFailoverProxyProvider")) a) t
WHERE event_id IN
      (
       'e_dadan_course_notify_ck', 'e_dadan_course_notify_sw', 'e_dadan_course_sw', 'e_dadan_course_ck'
          );
