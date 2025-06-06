CREATE TABLE IF NOT EXISTS dwd.dwd_ngx_parse_ua_dt
(
    place_order_id bigint COMMENT 'place_order表主键ID',
    member_id      bigint,
    special_id     string COMMENT '期次ID',
    ip             string,
    user_agent     string COMMENT 'UA信息',
    request_time   string COMMENT 'NGX请求时间',
    request_json   string COMMENT '请求体JSON'
)
    COMMENT 'NGX解析UA信息DWD明细表'
    PARTITIONED BY (dt string COMMENT '数据分区')
    STORED AS ORC;


INSERT OVERWRITE TABLE dwd.dwd_ngx_parse_ua_dt PARTITION (dt = '${datebuf}')
SELECT id    AS place_order_id
     , member_id
     , special_id
     , ip
     , agent AS user_agent
     , request_time
     , request_json
FROM (SELECT a.id
           , a.member_id
           , a.special_id
           , a.ip
           , b.agent
           , b.request_time
           , b.request_json
           , ROW_NUMBER() OVER (PARTITION BY a.id ORDER BY b.request_time ASC) AS rnk
      FROM (SELECT id, member_id, special_id, ip, created_at
            FROM ods.ods_place_order
            WHERE TO_DATE(created_at) = '${datebuf}') a
               LEFT JOIN
           (SELECT *
            FROM dwd.dwd_es_activity_ngx_dt
            WHERE dt BETWEEN DATE_SUB('${datebuf}', 2) AND '${datebuf}') b
           ON a.ip = b.xff) res
WHERE rnk = 1;