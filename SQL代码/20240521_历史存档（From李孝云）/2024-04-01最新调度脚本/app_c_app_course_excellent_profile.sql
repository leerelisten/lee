set mapred.job.name="c_app_course_excellent_profile#${datebuf}";
use app;

CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_excellent_profile
(
    d_date         string comment '投放日期',
    d_grouptype    string comment '分组类型',
    d_cat          string comment '品类',
    d_platform_big string comment '渠道',
    h5_id          int comment 'h5_id(预留字段)',
    d_linktype     string comment '链路类型',
    d_pos          string comment '版位',
    d_adid         string comment '投放id(计划id)',
    d_type         string comment '类别',
    m_wxuv         int comment '加微信uv',
    rate1          float comment '占比%',
    buy_num        float comment '订单数',
    conv_rate      float comment '转化率%',
    base_rate      float comment '历史占比%',
    base_conv_rate float comment '历史转化率%'
)
    COMMENT '培训主题数仓-app层-优质用户画像占比和转化'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_excellent_profile';

set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;



WITH collect AS
    (SELECT *
          , row_number() over (partition BY id ORDER BY goods_name_period) rnum
     FROM da.da_course_crm_userinfo
     WHERE dt = date_sub(current_date, 1)
       AND to_date(created_at) = '${datebuf}')
   , userinfo AS
    (SELECT t1.dt
          , t1.cat
          , t1.platform
          , CASE
                WHEN t1.d_pricetype = 0 THEN '0元无手机号'
                WHEN t1.d_pricetype = 1 AND h5_id <> 22 THEN '1元有手机号'
                WHEN t1.d_pricetype = 1 AND h5_id = 22 THEN '1元无手机号' END d_linktype
          , t1.d_pos
          , t1.adid
          , t1.d_if1yuan
          , t1.h5_id
          , t1.id
          , t3.ex_unionid
          , t5.ifcollect
          , t5.ifbuy
          , t5.buy_total_price
          , t2.learning_exp
          , t2.collect_work
          , t2.collect_age_level
          , t2.collect_city_level
     FROM (SELECT d_created_dt   dt
                , d_platform_big platform
                , h5_id
                , id
                , unionid
                , d_adid         adid
                , d_cat          cat
                , d_pricetype
                , d_pos -- , h5_id
                , d_if1yuan
           FROM dw.tdlive_place_member_parse
           WHERE dt = date_sub(current_date, 1)
             AND d_created_dt = '${datebuf}'
             AND platform_id not like '%refunds%') t1
              LEFT JOIN
          (SELECT id
                , if(extra not like '%零基础%' or extra not like '%没有%', 1, 0) learning_exp
                , collect_work
                , collect_age_level
                , collect_city_level
           FROM collect
           WHERE rnum = 1) t2
          ON t2.id = t1.id
              LEFT JOIN
          (SELECT ex_unionid
           FROM dw.tdlive_place_contact
           WHERE to_date(created_at) >= '${datebuf}'
             AND to_date(created_at) <= date_add('${datebuf}', 11)
           GROUP BY ex_unionid) t3
          ON t1.unionid = t3.ex_unionid
              LEFT JOIN
          (SELECT distinct id
                         , ifcollect
                         , ifbuy
                         , buy_total_price
           FROM da.da_course_user_behavior
           WHERE dt = date_sub(current_date, 1)) t5
          ON t1.id = t5.id)
   , r1 as (
    -- select dt
    --              , GROUPING__ID
    --              , cat
    --              , platform
    --              , d_linktype
    --              , d_pos
    --              , adid
    --              , h5_id
    --              , learning_exp
    --              , collect_age_level
    --              , collect_city_level
    --              , collect_work
    --              , sum(wxuv)         wxuv
    --              , sum(user_buy_num) user_buy_num
    --         from (
    SELECT dt
         , cat
         , platform
         , d_linktype
         , d_pos
         , adid
         , h5_id
         , ifcollect
         , learning_exp
         , collect_age_level
         , collect_city_level
         , collect_work
         -- ,t2.all_wxuv
         , COUNT(distinct if(d_if1yuan = 1 AND ex_unionid is not null, id, null)) wxuv
         , (COUNT(distinct if(buy_total_price in (3980, 1980, 1880), id, null)) +
            COUNT(distinct if(buy_total_price = 999, id, null)) / 4)              user_buy_num
    FROM userinfo t1
         -- LEFT JOIN all_wxuv t2
         -- ON t1.dt = t2.dt AND t1.cat = t2.cat AND t1.platform = t2.platform AND t1.d_linktype = t2.d_linktype AND t1.adid = t2.adid AND t1.d_pos = t2.d_pos
    GROUP BY dt
           , cat
           , platform
           , d_linktype
           , d_pos
           , adid
           , h5_id
           , ifcollect
           , learning_exp
           , collect_age_level
           , collect_city_level
           , collect_work
    --              ) temp
    -- group by dt
    --        , cat
    --        , platform
    --        , d_linktype
    --        , d_pos
    --        , adid
    --        , h5_id
    --        , learning_exp
    --        , collect_age_level
    --        , collect_city_level
    --        , collect_work
    --     GROUPING SETS (
    --        (dt, cat, platform, d_linktype, d_pos, adid, h5_id, learning_exp)
    --        , (dt, cat, platform, d_linktype, d_pos, adid, h5_id, collect_work)
    --        , (dt, cat, platform, d_linktype, d_pos, adid, h5_id, collect_city_level, collect_age_level)
    --     )
)
   , work AS
    (SELECT dt
          , cat
          , platform
          , h5_id
          , d_linktype
          , d_pos
          , adid
          , '职业'                                                               d_type
          , SUM(if(collect_work IN ('企事业单位', '退休人员'), wxuv, 0))         wxuv
          , SUM(if(collect_work IN ('企事业单位', '退休人员'), user_buy_num, 0)) buy_num
          , SUM(wxuv)                                                            alluv
     FROM r1
          --  WHERE collect_work is not null
     GROUP BY dt
            , cat
            , platform
            , h5_id
            , d_linktype
            , d_pos
            , adid)
   , learning AS
    (SELECT dt
          , cat
          , platform
          , h5_id
          , d_linktype
          , d_pos
          , adid
          , '学舞基础'                                 d_type
          , SUM(if(learning_exp = 1, wxuv, 0))         wxuv
          , SUM(if(learning_exp = 1, user_buy_num, 0)) buy_num
          , SUM(wxuv)                                  alluv
     FROM r1
          --  WHERE learning_exp is not null
     GROUP BY dt
            , cat
            , platform
            , h5_id
            , d_linktype
            , d_pos
            , adid)
   , age_city AS
    (SELECT dt
          , cat
          , platform
          , h5_id
          , d_linktype
          , d_pos
          , adid
          , '年龄层&城市等级'   d_type
          , SUM(if(
                (
                        (collect_city_level = '一线城市' AND
                         (collect_age_level IN ('46-50岁', '51-55岁', '56-60岁', '61-65岁', '65岁以上')))
                        or (collect_city_level IN ('新一线城市', '二线城市') AND
                            (collect_age_level IN ('51-55岁', '56-60岁', '61-65岁', '65岁以上')))
                        or (collect_city_level IN ('三线城市', '四线城市') AND
                            (collect_age_level IN ('56-60岁', '61-65岁', '65岁以上')))
                    )
            , wxuv, 0))         wxuv
          , SUM(if(
                (
                        (collect_city_level = '一线城市' AND
                         (collect_age_level IN ('46-50岁', '51-55岁', '56-60岁', '61-65岁', '65岁以上')))
                        or (collect_city_level IN ('新一线城市', '二线城市') AND
                            (collect_age_level IN ('51-55岁', '56-60岁', '61-65岁', '65岁以上')))
                        or (collect_city_level IN ('三线城市', '四线城市') AND
                            (collect_age_level IN ('56-60岁', '61-65岁', '65岁以上')))
                    )
            , user_buy_num, 0)) buy_num
          , SUM(wxuv)           alluv
     FROM r1
          --  WHERE collect_city_level is not null
     GROUP BY dt
            , cat
            , platform
            , h5_id
            , d_linktype
            , d_pos
            , adid)
   , uncollect as
    (SELECT dt
          , cat
          , platform
          , h5_id
          , d_linktype
          , d_pos
          , adid
          , '未填写问卷'        d_type
          , SUM(if(
                    ifcollect = 0
            , wxuv, 0))         wxuv
          , SUM(if(
                    ifcollect = 0
            , user_buy_num, 0)) buy_num
          , SUM(wxuv)           alluv
     FROM r1
     GROUP BY dt
            , cat
            , platform
            , h5_id
            , d_linktype
            , d_pos
            , adid)
   , r2 as (SELECT dt
                 , cat
                 , platform
                 , h5_id
                 , d_linktype
                 , d_pos
                 , adid
                 , d_type
                 , wxuv
                 , buy_num
                 , alluv
            FROM work
            UNION ALL
            SELECT dt
                 , cat
                 , platform
                 , h5_id
                 , d_linktype
                 , d_pos
                 , adid
                 , d_type
                 , wxuv
                 , buy_num
                 , alluv
            FROM learning
            UNION ALL
            SELECT dt
                 , cat
                 , platform
                 , h5_id
                 , d_linktype
                 , d_pos
                 , adid
                 , d_type
                 , wxuv
                 , buy_num
                 , alluv
            FROM age_city
            union all
            SELECT dt
                 , cat
                 , platform
                 , h5_id
                 , d_linktype
                 , d_pos
                 , adid
                 , d_type
                 , wxuv
                 , buy_num
                 , alluv
            FROM uncollect)

insert
OVERWRITE
table
app.c_app_course_excellent_profile
PARTITION
(
dt = '${datebuf}'
)

select t1.*, t2.rate2, conv_rate2
from (select dt
           , case
                 when GROUPING__ID = 126 then '1_日总览'
                 when GROUPING__ID = 94 then '2_分渠道占比'
                 when GROUPING__ID = 62 then '3_分品类占比'
                 when GROUPING__ID = 30 then '4_分品类按渠道占比'
                 when GROUPING__ID = 22 then '5_分品类按渠道链路占比'
                 when GROUPING__ID = 18 then '6_分品类按渠道链路版位占比'
                 when GROUPING__ID = 16 then '7_分品类按渠道链路版位计划占比' end grouptype
           , cat
           , platform
           , h5_id
           , d_linktype
           , d_pos
           , adid
           , d_type
           , sum(wxuv)                                                            wxuv
           , (sum(wxuv) * 100 / sum(alluv))                                       rate1
           , sum(buy_num)                                                         buy_num
           , (sum(buy_num) * 100 / sum(alluv))                                    conv_rate
      from r2
      group by dt
             , cat
             , platform
             , h5_id
             , d_linktype
             , d_pos
             , adid
             , d_type
          GROUPING SETS (
             (dt, d_type), (dt, cat, d_type), (dt, platform, d_type), (dt, cat, platform, d_type)
             , (dt, cat, platform, d_linktype, d_type)
             , (dt, cat, platform, d_linktype, d_pos, d_type)
             , (dt, cat, platform, d_linktype, d_pos, d_type)
             , (dt, cat, platform, d_linktype, d_pos, d_type)
             , (dt, cat, platform, d_linktype, d_pos, adid, d_type))
      order by dt, grouptype) t1
         left join (select '职业' d_type, 47.89 rate2, 5.47 conv_rate2
                    union all
                    select '学舞基础' d_type, 26.99 rate2, 5.40 conv_rate2
                    union all
                    select '年龄层&城市等级' d_type, 38.78 rate2, 5.54 conv_rate2
                    union all
                    select '未填写问卷' d_type, 25.10 rate2, 5.03 conv_rate2) t2
                   on t1.d_type = t2.d_type


