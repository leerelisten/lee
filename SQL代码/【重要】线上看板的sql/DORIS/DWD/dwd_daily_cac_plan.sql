CREATE TABLE if not exists dwd.dwd_daily_cac_plan
(
    d_date         string COMMENT '日期',
    cost_id        string COMMENT '账户ID',
    ad_id          string COMMENT '计划ID',
    cost_real      DECIMAL(10, 2) COMMENT '实际消耗(元)',
    user_num       INT COMMENT '例子数(个)',
    cac            DECIMAL(10, 2) COMMENT 'cac',
    goods_name     STRING COMMENT '期次名称',
    cat            STRING COMMENT '品类',
    today_user_num INT COMMENT '今日计划例子数'
) COMMENT '日计划CAC'
    partitioned by (
        dt string comment '日期分区'
        )
;



drop TABLE IF EXISTS api_data_all;
CREATE TEMPORARY TABLE api_data_all as
SELECT
    d_date
    ,cost_id
    ,ad_id
    ,sum(cost) as cost
    ,sum(cost_real) as cost_real
from   da.da_course_daily_cost_by_adid
     WHERE dt = date_sub('${datebuf}',1) -- 20240821改为单pt记录所有数据
--     and dt >= '2024-07-06'
       AND d_date <= date_sub('${datebuf}',1)
group by d_date, cost_id,ad_id
;




DROP TABLE IF EXISTS mid;
CREATE TEMPORARY TABLE mid AS
    (
        -- 按日+adid维度聚合用户
        SELECT  d_date
             , cost_id2                                                                           AS cost_id
             , ad_id
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))                                                                    AS user_num -- 例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4), member_id,
                        NULL))                                                                    AS wx_num   -- 加微uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
        FROM dws.dws_sale_camping_user_day
        WHERE dt = date_sub('${datebuf}',1)
          AND (platform_name != '小糖私域' OR pos != '私域群活码') -- 20241113 剔除私域群活码
        GROUP BY d_date
               , cost_id2
               , ad_id
    )
;
--关联消耗和聚合的用户数
DROP TABLE IF EXISTS r1;
CREATE TEMPORARY TABLE r1 AS
    (SELECT COALESCE(a.d_date, b.d_date)                           AS d_date
          , CONCAT('id_', COALESCE(a.cost_id, b.cost_id, 'other')) AS cost_id
          , CONCAT('id_', COALESCE(a.ad_id, b.ad_id, 'other')) AS ad_id
          , NVL(a.cost, 0)                                         AS cost
          , NVL(a.cost_real, 0)                                    AS cost_real
          , NVL(submit_num, 0)                                     AS submit_num
          , NVL(payment_num, 0)                                    AS payment_num
          , NVL(user_num, 0)                                       AS user_num
          , NVL(wx_num, 0)                                         AS wx_num

     FROM api_data_all a
              left JOIN mid b
                        ON a.d_date = b.d_date
                            AND a.cost_id = b.cost_id
                            and a.ad_id = b.ad_id
    )
;


drop table if exists result_xiansuo;
create temporary table result_xiansuo as
SELECT
    d_date
    ,cost_id
    ,ad_id
    ,cost
    ,cost_real
    ,submit_num
    ,payment_num
    ,user_num
    ,cac

from (
         SELECT d_date
              , cost_id                                AS cost_id
              , ad_id                                AS ad_id
              , SUM(cost)                              AS cost
              , SUM(cost_real)                         AS cost_real
              , SUM(submit_num)                        AS submit_num
              , SUM(payment_num)                       AS payment_num
              , SUM(user_num)                          AS user_num
              , NVL(SUM(cost_real) / SUM(user_num), 0) AS cac

         FROM r1
         GROUP BY d_date
                , cost_id
                ,ad_id
     )a
;


-- 处理非视频号的计划cac数据
drop table if exists flag_data;
create temporary table flag_data as
select '${datebuf}' as d_date
     , cost_id
     , ad_id
     , sum(cost_real) as                      cost_real
     , sum(user_num)  as                      user_num
     , nvl(sum(cost_real) / sum(user_num), 0) cac
from (select *
           , if(cost_real > 0 and user_num = 0, 1, 0) as if_waste  -- 是否空耗
           , if(cost_real = 0 and user_num = 0, 1, 0) as if_paichu -- 是否需要排除
           , if(cost_real = 0 and user_num > 0, 1, 0) as if_ziran  -- 是否自然流
      from (select d_date
                 , cost_id
                 , ad_id
                 , sum(cost_real) as cost_real
                 , sum(user_num)  as user_num
            from result_xiansuo
--                and d_date >= '2025-07-01'
              where  cost_id not rlike '太极APP|视频号直播|千川直播'
            group by d_date, cost_id, ad_id) a
      where cost_id <> 'id_SUCCESS') aa
where if_waste = 0
  and if_paichu = 0
  and if_ziran = 0
  AND TO_DATE(d_date) > DATE_SUB(CURRENT_DATE(), 6)  -- 近5天数据取平均值
group by cost_id, ad_id
;




-- 单独处理视频号
drop table if exists  video_data;
create temporary table  video_data as
select
    goods_name
    ,CONCAT_WS(
                   '-',
                   CONCAT('20', SUBSTR(goods_name, 2, 2)),
                   SUBSTR(goods_name, 4, 2),
                   SUBSTR(goods_name, 6, 2)) as d_date
    ,substr(goods_name,2,6) as goods_period
    ,cost_id
    , sum(cost_real) as cost_real
    , sum(user_num) as user_num
    , row_number() over (partition by cost_id order by substr(goods_name,2,6) desc ) as rn
from app.c_app_course_period_ad_dashboard
where dt = date_sub('${datebuf}',1)
and grouptype = '10_海内外x期次x品类x投放部门x渠道x版位x价格x新链路x手机号x账户'
and ad_department = '直播二部'
and substr(goods_name,2,6) <= DATE_FORMAT(DATE_SUB(CURRENT_TIMESTAMP(), 0), 'yyMMdd')
and cost_id <> 'id_99999'
and cost_id rlike '视频号直播'
and cost_id not rlike '测试'
and cost_real > 0
group by goods_name,cost_id
;


drop table if exists result_cac_data;
create temporary table result_cac_data AS
select d_date
     , cost_id
     , ad_id
     , cost_real
     , user_num
     , cac
from flag_data
union all

select '${datebuf}' as d_date
     , cost_id
     , cost_id        as                      ad_id
     , sum(cost_real) as                      cost_real
     , sum(user_num)  as                      user_num
     , nvl(sum(cost_real) / sum(user_num), 0) cac
from video_data
where rn <= 2 -- 只取近2期
group by cost_id, cost_id
;

msck repair table dw.dws_xt_user;
drop table today_user_num ;
create temporary table today_user_num AS
select
      goods_name
     ,cat
     ,concat('id_',ad_id) as ad_id
     ,count(1) as cnt
from dw.dws_xt_user
where dt ='${datebuf}'
and trade_state in ('PREPARE','SUCCESS')
and member_status = 1
and sales_id > 0
and process_type = 'AI'
and ad_id is not null
group by goods_name
        ,cat
        ,ad_id;

insert overwrite table  dwd.dwd_daily_cac_plan partition (dt = '${datebuf}')
select  d_date
       , cost_id
       , result_cac_data.ad_id
       , cost_real
       , user_num
       , cac
       , today_user_num.goods_name
       , today_user_num.cat
       , NVL(today_user_num.cnt,0) AS today_user_num
FROM result_cac_data
left join today_user_num
on result_cac_data.ad_id = today_user_num.ad_id
where cac > 0;
