
CREATE TABLE IF NOT EXISTS dwd.dwd_place_sales_zip
(
    sales_id       INT COMMENT 'ID自增',
    sales_name     STRING COMMENT '人员名称',
    nickname       STRING COMMENT '昵称',
    phone          STRING COMMENT '手机号',
    clean_email    STRING COMMENT '清洗后的email',
    corp_userid    STRING COMMENT '企微帐号',
    corp_xt_userid STRING COMMENT '小糖企微id',
    corpid         STRING COMMENT '企业微信id',
    start_time     string COMMENT '生效时间',
    end_time       string COMMENT '失效时间'
)
    COMMENT 'dwd层拉链表-销售人员'
    STORED AS orcfile;
;

INSERT  OVERWRITE TABLE dwd.dwd_place_sales_zip
SELECT sales_id
     , sales_name
     , nickname
     , phone
     , clean_email
     , corp_userid
     , corp_xt_userid
     , corpid
     , update_time               AS start_time
     , IF(LAG(update_time) OVER (PARTITION BY clean_email ORDER BY update_time DESC ) IS NOT NULL,
          LAG(update_time) OVER (PARTITION BY clean_email ORDER BY update_time DESC ),
          '9999-01-01 00:00:00') AS end_time --下一次时间
FROM (
         SELECT sales_id
              , sales_name
              , nickname
              , phone
              , update_time
              , clean_email
              , corp_userid
              , corp_xt_userid
              , corpid
         FROM (
                  --历史全量变记录
                  SELECT sales_id
                       , sales_name
                       , nickname
                       , phone
                       , update_time
                       , SPLIT(email, '_')[0]                                                            AS clean_email
                       , IF(TRIM(corp_userid) = '', NULL, corp_userid)  as corp_userid
                       , IF(TRIM(corp_xt_userid) = '', NULL, corp_xt_userid)  as corp_xt_userid
                       , corpid
                  FROM dwd.dwd_place_sales_change_record

                       --当前place_sales表数据
                  UNION ALL
                  SELECT id     AS sales_id
                       , name   AS sales_name
                       , nickname
                       , phone
                       , uptime AS update_time
                       , clean_email
                       , corp_userid
                       , corp_xt_userid
                       , corpid
                  FROM dwd.dwd_place_sales
              ) a
         GROUP BY sales_id
                , sales_name
                , nickname
                , phone
                , update_time
                , clean_email
                , corp_userid
                , corp_xt_userid
                , corpid
     ) t1
WHERE clean_email <> '' --没有email无法登录后台
;

