CREATE TABLE IF NOT EXISTS dwd.dwd_place_sales_zip
(
    sales_id       INT COMMENT 'ID自增',
    sales_name     STRING COMMENT '人员名称',
    sale_name_real STRING COMMENT '人员真名',
    nickname       STRING COMMENT '昵称',
    phone          STRING COMMENT '手机号',
    department     STRING COMMENT '部门',
    user_group     STRING COMMENT  '组',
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


INSERT OVERWRITE TABLE dwd.dwd_place_sales_zip
SELECT t1.sales_id
     , t1.sales_name
     , au.name                   AS sale_name_real
     , t1.nickname
     , t1.phone
     , t1.department
     , t1.user_group
     , LOWER(t1.clean_email)     AS clean_email
     , t1.corp_userid
     , t1.corp_xt_userid
     , t1.corpid
     , if(t1.rn =1 ,'0000-01-01 00:00:00',t1.update_time) as start_time
     , IF(LAG(t1.update_time) OVER (PARTITION BY t1.sales_id ORDER BY t1.update_time DESC ) IS NOT NULL,
          LAG(t1.update_time) OVER (PARTITION BY t1.sales_id ORDER BY t1.update_time DESC ),
          '9999-01-01 00:00:00') AS end_time --下一次时间
FROM (SELECT sales_id
           , sales_name
           , nickname
           , phone
           , department
           , user_group
           , update_time
           , clean_email
           , corp_userid
           , corp_xt_userid
           , corpid
           ,row_number() OVER (PARTITION BY sales_id ORDER BY update_time asc) as rn
      FROM (
               --历史全量变记录
               SELECT sales_id
                    , sales_name
                    , nickname
                    , phone
                    , department
                    , user_group
                    , update_time
                    , SPLIT(email, '_')[0]                                AS clean_email
                    , IF(TRIM(corp_userid) = '', NULL, corp_userid)       AS corp_userid
                    , IF(TRIM(corp_xt_userid) = '', NULL, corp_xt_userid) AS corp_xt_userid
                    , corpid
               FROM dwd.dwd_place_sales_change_record

                    --当前place_sales表数据
               UNION ALL
               SELECT id     AS sales_id
                    , name   AS sales_name
                    , nickname
                    , phone
                    , department
                    , user_group
                    , uptime AS update_time
                    , clean_email
                    , corp_userid
                    , corp_xt_userid
                    , corpid
               FROM dwd.dwd_place_sales) a
      GROUP BY sales_id
             , sales_name
             , nickname
             , phone
             , department
             , user_group
             , update_time
             , clean_email
             , corp_userid
             , corp_xt_userid
             , corpid) t1
         LEFT JOIN
     dwd.dwd_admin_users au
     ON LOWER(t1.clean_email) = LOWER(au.email)
WHERE t1.clean_email <> '' --没有email无法登录后台
;