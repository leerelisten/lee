set mapred.job.name="c_app_course_roi_profile#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_roi_profile
(
    d_date             string comment '投放日期',
    d_grouptype        string comment '分组类型',
    d_cat              string comment '品类',
    d_platform_big     string comment '渠道',
    h5_id              int comment 'h5_id(预留字段)',
    d_linktype         string comment '链路类型',
    d_pos              string comment '版位',
    d_adid             string comment '投放id(计划id)',
    collect_age_level  string comment '年龄层',
    collect_city_level string comment '城市等级',
    collect_work       string comment '职业',
    wxuv               int comment '加微信uv',
    rate1              float comment '占比'
)
    COMMENT '培训主题数仓-app层-画像分布'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_roi_profile';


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
     FROM (SELECT d_created_dt   dt
                , d_platform_big platform
                , h5_id
                , id
                , unionid
                , d_adid         adid
                , d_cat          cat
                , d_pricetype
                , d_pos
                -- ,h5_id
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
          (SELECT  id
                         , max(ifcollect) ifcollect
                         , max(ifbuy) ifbuy
                         , max(buy_total_price) buy_total_price
           FROM da.da_course_user_behavior
           WHERE dt = date_sub(current_date, 1)
           group by id) t5
          ON t1.id = t5.id)
-- , all_wxuv AS
-- (
-- 	SELECT  dt
-- 	       ,cat
-- 	       ,platform
-- 	       ,d_linktype
-- 	       ,d_pos
-- 	       ,adid
--            ,h5_id
-- 	       ,COUNT(distinct if(d_if1yuan = 1 AND ex_unionid is not null,id,null)) all_wxuv
-- 	FROM userinfo
-- 	GROUP BY  dt
-- 	         ,cat
-- 	         ,platform
-- 	         ,d_linktype
-- 	         ,d_pos
--              ,h5_id
-- 	         ,adid
-- )

   , r1 as (SELECT dt as     d_date
                 ,
                 -- ,GROUPING__ID as grouptype

                case
                    when GROUPING__ID = 43 then '1_分版位年龄'
                    when GROUPING__ID = 35 then '2_分投放id年龄'
                    when GROUPING__ID = 45 then '3_分版位城市'
                    when GROUPING__ID = 37 then '4_分投放id城市'
                    when GROUPING__ID = 46 then '5_分版位工作'
                    when GROUPING__ID = 38 then '6_分投放id工作'
                    end      grouptype

                 , cat
                 , platform
                 , ''        h5_id
                 , d_linktype
                 , d_pos
                 , adid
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
                            , t1.collect_age_level
                            , t1.collect_city_level
                            , t1.collect_work
                     -- ,t2.all_wxuv
                     -- ) t
                 ) t
            GROUP BY dt
                   , cat
                   , platform
                   , d_linktype
                   , d_pos
                   , adid
            -- ,h5_id
                   , collect_age_level
                   , collect_city_level
                   , collect_work
                GROUPING SETS ( (dt, cat, platform, d_pos, collect_age_level), (dt, cat, platform, d_pos, adid
                   , collect_age_level)
                   , (dt, cat, platform, d_pos, collect_city_level), (dt, cat, platform, d_pos, adid, collect_city_level)
                   , (dt, cat, platform, d_pos, collect_work), (dt, cat, platform, d_pos, adid, collect_work)
                ))

-- 1_分版位年龄
-- 2_分投放id年龄
-- 3_分版位城市
-- 4_分投放id城市
-- 5_分版位工作
-- 6_分投放id工作


   , pos as (SELECT d_date, grouptype, cat, platform, d_pos, sum(wxuv) all_wxuv
             from r1
             group by d_date, grouptype, cat, platform, d_pos)
   , adid as (SELECT d_date, grouptype, cat, platform, d_pos, adid, sum(wxuv) all_wxuv
              from r1
              group by d_date, grouptype, cat, platform, d_pos, adid)
   , mid as (SELECT r1.*, r1.wxuv * 100 / r2.all_wxuv wxuv_rate
             from (select * from r1 where grouptype like '%分版位%') r1
                      left join pos r2
                                on r1.d_date = r2.d_date and r1.grouptype = r2.grouptype and r1.cat = r2.cat and
                                   r1.platform = r2.platform
                                    and r1.d_pos = r2.d_pos

             union all

             SELECT r1.*, r1.wxuv * 100 / r2.all_wxuv
             from (select * from r1 where grouptype like '%分投放id%') r1
                      left join adid r2
                                on r1.d_date = r2.d_date and r1.grouptype = r2.grouptype and r1.cat = r2.cat and
                                   r1.platform = r2.platform
                                    and r1.d_pos = r2.d_pos and r1.adid = r2.adid)


insert
OVERWRITE
table
app.c_app_course_roi_profile
PARTITION
(
dt = '${datebuf}'
)

select distinct d_date,grouptype,cat,platform,h5_id,d_linktype,d_pos,concat("id_",adid),collect_age_level,collect_city_level,collect_work,wxuv,wxuv_rate
from mid

-- SELECT r1.*, r1.wxuv * 100 / r2.all_wxuv
-- from r1
--          left join (SELECT d_date, grouptype, sum(wxuv) all_wxuv from r1 group by d_date, grouptype) r2
--                    on r1.d_date = r2.d_date and r1.grouptype = r2.grouptype;


-- 0824~0905done

-- 0801~0823在回溯

