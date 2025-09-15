CREATE TABLE IF NOT EXISTS app.c_app_course_daily_dashboard_waste_adid_monitor
(
    d_date        string COMMENT '日期',
    ad_department STRING COMMENT '投放部门',
    cost_id       string COMMENT '账户id',
    ad_id         string COMMENT   'adid',
    cost          float COMMENT '账面消耗(元)',
    cost_real     float COMMENT '实际消耗(元)',
    submit_num    int COMMENT '表单填写例子数(个)',
    payment_num   int COMMENT '支付成功例子数(个)',
    user_num      int COMMENT '例子数(个)',
    cac           float COMMENT 'CAC=实际支出/例子数(元/个)'
)
    COMMENT '培训主题数仓-投放数据日报表(空耗)'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_daily_dashboard_waste_adid_monitor';


-- api抓取的消耗数据
DROP TABLE IF EXISTS cost_api;
CREATE TEMPORARY TABLE cost_api AS
    (SELECT d_date                                               -- 投放日期                                              -- 品类
--           ,CASE
--                WHEN cost_id IN ( '直播二组-视频号直播八段锦', '直播二组-千川直播八段锦','直播一组-千川直播（虚拟）八段锦','直播一组-视频号直播八段锦') THEN '道门八段锦'
--                WHEN cost_id IN ('信息流一部-新浪粉丝通','直播一组-千川直播（虚拟）', '海外投放组-TikTok（北美）','直播二组-千川直播','直播二组-视频号直播测试','直播二组-视频号直播') THEN '太极'
--                else cat
--             end as cat
          , cat
          , platform-- 渠道
          , price                                                -- 价格
          , mobile-- 收集手机号
          , link_type_v2                                         -- 链路类型(新),获客助手等
          , pos                                                  -- 版位
          , cost_id                                              -- 账户id
          , advertiser_name                                      -- 账户名称
          , agent
          , IF(ad_department = '信息流三部' or cost_id rlike '千川直播', cost_id, ad_id) AS ad_id -- 计划id
          , cost                                                 -- 账面消耗
          , cost_real                                            -- 实际消耗
--           , CASE
--                 WHEN cost_id IN ('直播二组-千川直播', '直播二组-视频号直播八段锦', '直播二组-视频号直播', '直播二组-视频号直播测试', '直播二组-千川直播八段锦') THEN '直播二部'
--                 WHEN cost_id IN ('直播一组-千川直播（虚拟）', '直播一组-千川直播（虚拟）八段锦','直播一组-视频号直播八段锦') THEN '直播一部'
--                 WHEN cost_id IN ('海外投放组-TikTok（北美）') THEN '海外投放部'
--                 WHEN cost_id IN ('信息流一部-新浪粉丝通') THEN '信息流一部'
--                 ELSE ad_department END                  AS ad_department
          , ad_department

     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '${datebuf}' -- 20240821改为单pt记录所有数据
--     and dt >= '2024-07-06'
       AND d_date <= '${datebuf}'
         AND (pos <> '千川直播（虚拟）' OR d_date >= '2025-07-14')

--        AND (ad_department <> '信息流三部' OR cost_id NOT RLIKE '^[0-9]+$')
--       and (pos <> '千川直播（虚拟）' or cost_id NOT RLIKE '^[0-9]+$' )
--        AND (pos <> '千川直播' OR cost_id NOT RLIKE '^[0-9]+$')
       AND (pos <> '千川直播' OR d_date >= '2025-07-14')
       AND (pos <> 'TikTok（北美）' OR   d_date >= '2025-06-12')   --20250612 tiktok  录入消耗 改成 api  把之前录入数据排除掉
       and (pos <> '海外投放组-TikTok（北美）' OR   d_date > '${datebuf}') --之后录的的数据都不要
       and (cost_id <> '直播一组-千川直播（虚拟）' OR   d_date > '${datebuf}') --之后录的的数据都不要
        and (cost_id <> '直播二组-千川直播' '' OR   d_date > '${datebuf}') --之后录的的数据都不要
    )
;

--
-- DROP TABLE IF EXISTS cost_api_beimei;
-- CREATE TEMPORARY TABLE  cost_api_beimei as
-- --手工录的海外北美数据
-- SELECT
--     d_date                                               -- 投放日期                                              -- 品类
--      , '太极' as  cat
--      , platform-- 渠道
--      , price                                                -- 价格
--      , mobile-- 收集手机号
--      , link_type_v2                                         -- 链路类型(新),获客助手等
--      , pos                                                  -- 版位
--      , cost_id                                              -- 账户id
--      , advertiser_name                                      -- 账户名称
--      , agent
--      ,  ad_id -- 计划id
--      , cost                                                 -- 账面消耗
--      , cost_real                                            -- 实际消耗
--      , case when cost_id = '海外投放组-TikTok（北美）' then '海外投放一部'
--         when  cost_id = '直播一组-千川直播（虚拟）' then '直播一部-4组'
--         when cost_id  = '直播二组-千川直播' then '直播二部'
--         end as ad_department
-- from da.da_course_daily_cost_by_adid
-- WHERE dt = '${datebuf}' --
--   AND
--     ((d_date   < '2025-06-12'
--         and cost_id = '海外投放组-TikTok（北美）')
--     or ( d_date< '2025-07-14' and cost_id  = '直播一组-千川直播（虚拟）')
--
--     or  ( d_date< '2025-07-14' and cost_id  = '直播二组-千川直播')
--         )
-- ;

drop TABLE IF EXISTS api_data_all;
CREATE TEMPORARY TABLE api_data_all as
-- SELECT
--     *
-- from cost_api_beimei
--
-- union all
--拼接上面完整数据
SELECT
    d_date
    ,ad_department
    ,cost_id
    ,ad_id
    ,sum(cost) as cost
    ,sum(cost_real) as cost_real
from cost_api
group by d_date, ad_department, cost_id, ad_id
;

drop TABLE IF EXISTS mid ;
CREATE TEMPORARY TABLE mid AS
    (
        -- 按日+adid维度聚合用户
        SELECT d_date
             , case when cost_id2 in ('直播二组-千川直播','直播二组-视频号直播八段锦','直播二组-视频号直播','直播二组-视频号直播测试','直播二组-千川直播八段锦') then '直播二部'
                    when cost_id2 in ('直播一组-千川直播（虚拟）','直播一组-千川直播（虚拟）八段锦','直播一组-视频号直播八段锦') then '直播一部'
                    when cost_id2 in ('海外投放组-TikTok（北美）') then '海外投放部'
                    when cost_id2 in ('信息流一部-新浪粉丝通') then '信息流一部'
                    else ad_department end as ad_department
             , cost_id2 as cost_id
             ,if( (ad_department IN ('信息流三部') or cost_id2 rlike '千川直播') OR (ad_department ='直播二部' AND cost_id2 NOT RLIKE '^[0-9]+$' ) ,cost_id2,ad_id) as ad_id
             , COUNT(member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id, NULL)) AS payment_num
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))                                                                    AS user_num           -- 例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4), member_id,
                        NULL))                                                                    AS wx_num             -- 加微uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
        FROM dws.dws_sale_camping_user_day
        WHERE dt = '${datebuf}'
          AND (platform_name != '小糖私域' OR pos != '私域群活码') -- 20241113 剔除私域群活码
        GROUP BY d_date
               , case when cost_id2 in ('直播二组-千川直播','直播二组-视频号直播八段锦','直播二组-视频号直播','直播二组-视频号直播测试','直播二组-千川直播八段锦') then '直播二部'
                      when cost_id2 in ('直播一组-千川直播（虚拟）','直播一组-千川直播（虚拟）八段锦','直播一组-视频号直播八段锦') then '直播一部'
                      when cost_id2 in ('海外投放组-TikTok（北美）') then '海外投放部'
                      when cost_id2 in ('信息流一部-新浪粉丝通') then '信息流一部'
                      else ad_department end
               ,if( (ad_department IN ('信息流三部') or cost_id2 rlike '千川直播') OR (ad_department ='直播二部' AND cost_id2 NOT RLIKE '^[0-9]+$' ) ,cost_id2,ad_id)
               , cost_id2
    )
;
--关联消耗和聚合的用户数
drop TABLE IF EXISTS r1;
CREATE TEMPORARY TABLE r1 AS
    (SELECT COALESCE(a.d_date, b.d_date)                                                                    AS d_date
          , COALESCE(a.ad_department, b.ad_department)                                                      AS ad_department
          , CONCAT('id_', COALESCE(a.cost_id, b.cost_id, 'other'))                                          AS cost_id
          , CONCAT('id_', COALESCE(a.ad_id, b.ad_id, 'other'))                                          AS ad_id
          , NVL(a.cost, 0)            AS cost
          , NVL(a.cost_real, 0)  AS cost_real
          , NVL(submit_num, 0)                                                                              AS submit_num
          , NVL(payment_num, 0)                                                                             AS payment_num
          , NVL(user_num, 0)                                                                                AS user_num
          , NVL(wx_num, 0)                                                                                  AS wx_num

     FROM api_data_all a
              left JOIN mid b
                        ON a.d_date = b.d_date
                            AND a.cost_id = b.cost_id
                            AND split(a.ad_department,'-')[0] = split(b.ad_department,'-')[0]
                            and a.ad_id = b.ad_id

    )
;
-- drop table if exists temp.waste_check_20250821;
-- create table temp.waste_check_20250821 AS 
INSERT OVERWRITE TABLE app.c_app_course_daily_dashboard_waste_adid_monitor PARTITION (dt = '${datebuf}')
SELECT d_date
     , ad_department                          AS ad_department
     , cost_id                                AS cost_id
     , ad_id
     , SUM(cost)                              AS cost
     , SUM(cost_real)                         AS cost_real
     , SUM(submit_num)                        AS submit_num
     , SUM(payment_num)                       AS payment_num
     , SUM(user_num)                          AS user_num
     , NVL(SUM(cost_real) / SUM(user_num), 0) AS cac

FROM r1
where  (d_date <> '2025-06-05' or cost_id not in (
                                                  'id_1849400432468249'
    ,'id_571458302515434'
    ,'id_512193798241323'
    ,'id_609408502077497'
    ))
  and  (d_date <> '2025-06-06' or cost_id not in (
                                                  'id_1802631620280071'
    ,'id_1061856179149991'
    ,'id_512193798241323'
    ,'id_1869154886957006'
    ,'id_571458302515434'
    ,'id_609408502077497'))
and cost_id not rlike '太极APP'
GROUP BY d_date
       , ad_department
       , cost_id
       , ad_id
;
