-- drop table app.c_app_course_roi_profile_by_period;
set mapred.job.name="c_app_course_roi_profile_by_period#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_roi_profile_by_period
(
    d_date             string comment '投放日期',
    goods_name_period  string comment '期次',
    d_grouptype        string comment '分组类型',
    d_cat              string comment '品类',
    d_platform_big     string comment '渠道',
    h5_id              int comment 'h5_id(预留字段)',
    d_linktype         string comment '链路类型',
    d_pos              string comment '版位',
    collect_age_level  string comment '年龄层',
    collect_city_level string comment '城市等级',
    collect_work       string comment '职业',
    wxuv               int comment '加微信uv',
    rate1              float comment '占比'
)
    COMMENT '培训主题数仓-app层-ROI分期次画像漏斗'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_roi_profile_by_period';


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
                WHEN t1.d_pricetype = 1 AND h5_id = 22 THEN '1元无手机号' END                   d_linktype
          , t1.d_pos
          , t1.adid
          , t1.d_if1yuan
          , t1.h5_id
          , t1.id
          -- , t2.collect_age_level
          -- , t2.collect_city_level
          -- , t2.collect_work
          , case when trim(t2.collect_age_level) = '' then null else t2.collect_age_level end   collect_age_level
          , case when trim(t2.collect_city_level) = '' then null else t2.collect_city_level end collect_city_level
          , case when trim(t2.collect_work) = '' then null else t2.collect_work end             collect_work
          , t3.ex_unionid
          , t5.ifcollect
          , t5.ifbuy
          , t5.buy_total_price
          , goods_name_period
     FROM (SELECT d_created_dt   dt
                , d_platform_big platform
                , h5_id
                , id
                , unionid
                , d_adid         adid
                , d_cat          cat
                , d_pricetype
                , d_pos
                , d_if1yuan
           FROM dw.tdlive_place_member_parse
           WHERE dt = date_sub(current_date, 1)
             AND d_created_dt = '${datebuf}'
             AND platform_id not like '%refunds%') t1
              LEFT JOIN
          (SELECT id
                , collect_age_level
                , collect_city_level
                , collect_work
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
                         , goods_name_period
           FROM da.da_course_user_behavior
           WHERE dt = date_sub(current_date, 1)) t5
          ON t1.id = t5.id)

   , r1 as (SELECT goods_name_period
                 ,
                 -- , GROUPING__ID as grouptype

                case
                    when GROUPING__ID = 59 then '1_分品类年龄'
                    when GROUPING__ID = 27 then '2_分渠道年龄'
                    when GROUPING__ID = 19 then '3_分版位年龄'
                    when GROUPING__ID = 61 then '4_分品类城市'
                    when GROUPING__ID = 29 then '5_分渠道城市'
                    when GROUPING__ID = 21 then '6_分版位城市'
                    when GROUPING__ID = 62 then '7_分品类工作'
                    when GROUPING__ID = 30 then '8_分渠道工作'
                    when GROUPING__ID = 22 then '9_分版位工作'
                    end      grouptype

                 , cat
                 , platform
                 , ''        h5_id
                 , d_linktype
                 , d_pos
                 --    ,adid
                 , collect_age_level
                 , collect_city_level
                 , collect_work
                 , SUM(wxuv) wxuv
                 -- ,SUM(wxuv)*100/SUM(all_wxuv) rate1
            FROM (
                     -- SELECT  dt
                     --        ,cat
                     --        ,platform
                     --        ,d_linktype
                     --        ,d_pos
                     --     ,h5_id
                     --        ,adid
                     --        ,collect_age_level
                     --        ,collect_city_level
                     --        ,collect_work
                     --        ,wxuv
                     --        ,all_wxuv
                     -- FROM
                     -- (
                     SELECT t1.dt
                          , t1.cat
                          , t1.platform
                          , t1.d_linktype
                          , t1.d_pos
                          , t1.adid
                          , t1.h5_id
                          , t1.collect_age_level
                          , t1.collect_city_level
                          , t1.collect_work
                          , t1.goods_name_period
                          -- ,t2.all_wxuv
                          , COUNT(distinct t1.id)                                                           uv
                          , COUNT(distinct if(t1.d_if1yuan = 1 AND t1.ex_unionid is not null, t1.id, null)) wxuv
                     FROM userinfo t1
                          -- LEFT JOIN all_wxuv t2
                          -- ON t1.dt = t2.dt AND t1.cat = t2.cat AND t1.platform = t2.platform AND t1.d_linktype = t2.d_linktype AND t1.adid = t2.adid AND t1.d_pos = t2.d_pos
                     GROUP BY t1.dt
                            , t1.cat
                            , t1.platform
                            , t1.d_linktype
                            , t1.d_pos
                            , t1.h5_id
                            , t1.adid
                            , t1.goods_name_period
                            , t1.collect_age_level
                            , t1.collect_city_level
                            , t1.collect_work
                     -- ,t2.all_wxuv
                     -- ) t
                 ) t
            GROUP BY goods_name_period
                    , cat
                    , platform
                    , d_linktype
                    , d_pos
                     --  ,adid
                     -- ,h5_id
                    , collect_age_level
                    , collect_city_level
                    , collect_work
                GROUPING SETS (
                ( goods_name_period, cat, collect_age_level),
                ( goods_name_period, cat, platform, collect_age_level),
                ( goods_name_period, cat, platform, d_pos, collect_age_level),
                ( goods_name_period, cat, collect_city_level),
                ( goods_name_period, cat, platform, collect_city_level),
                ( goods_name_period, cat, platform, d_pos, collect_city_level),
                ( goods_name_period, cat, collect_work),
                ( goods_name_period, cat, platform, collect_work),
                ( goods_name_period, cat, platform, d_pos, collect_work)
                ))

-- 1_分品类年龄
-- 2_分渠道年龄
-- 3_分版位年龄
-- 4_分品类城市
-- 5_分渠道城市
-- 6_分版位城市
-- 7_分品类工作
-- 8_分渠道工作
-- 9_分版位工作

   , cat as (SELECT goods_name_period, grouptype, cat, sum(wxuv) all_wxuv
             from r1
             group by goods_name_period, grouptype, cat)
   , platform as (SELECT goods_name_period, grouptype, cat, platform, sum(wxuv) all_wxuv
                  from r1
                  group by goods_name_period, grouptype, cat, platform)

   , pos as (SELECT goods_name_period, grouptype, cat, platform, d_pos, sum(wxuv) all_wxuv
             from r1
             group by goods_name_period, grouptype, cat, platform, d_pos)

   , mid as (SELECT '${datebuf}' dt, r1.*, r1.wxuv * 100 / r2.all_wxuv
             from (select * from r1 where grouptype like '%分品类%') r1
                      left join cat r2
                                on r1.goods_name_period = r2.goods_name_period and r1.grouptype = r2.grouptype and
                                   r1.cat = r2.cat

             union all

             SELECT '${datebuf}' dt, r1.*, r1.wxuv * 100 / r2.all_wxuv
             from (select * from r1 where grouptype like '%分渠道%') r1
                      left join platform r2
                                on r1.goods_name_period = r2.goods_name_period and r1.grouptype = r2.grouptype and
                                   r1.cat = r2.cat and r1.platform = r2.platform

             union all

             SELECT '${datebuf}' dt, r1.*, r1.wxuv * 100 / r2.all_wxuv
             from (select * from r1 where grouptype like '%分版位%') r1
                      left join pos r2
                                on r1.goods_name_period = r2.goods_name_period and r1.grouptype = r2.grouptype and
                                   r1.cat = r2.cat and r1.platform = r2.platform
                                    and r1.d_pos = r2.d_pos)


insert
OVERWRITE
table
app.c_app_course_roi_profile_by_period
PARTITION
(
dt = '${datebuf}'
)

select distinct *
from mid

-- select '${datebuf}',r1.*,0 from r1


