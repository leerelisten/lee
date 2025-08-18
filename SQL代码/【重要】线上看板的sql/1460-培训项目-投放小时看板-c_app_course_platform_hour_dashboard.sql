SET mapred.job.name="c_app_course_platform_hour_dashboard#${datebuf}";


-- 背景：目前部分渠道进量时间比较集中，为了更好的优化投放质量，需要各渠道各时间段的领课数据作为渠道投放的优化方向
-- 需求：在BI看板中增加渠道&学员领课时间的数据看板
-- 【分时段需求新增看板】
-- 1.维度
--         小时段、期次、H5id、渠道、版位
-- 2.指标
--         例子数、D4～D10订单数、D4～D10 GMV
USE app;
CREATE TABLE IF NOT EXISTS app.c_app_course_platform_hour_dashboard
(
    d_date string COMMENT '日期'
    , hh string comment '小时'
    , group_type string comment '分组类型'
    , goods_name string comment '期次'
    , is_abroad string comment '国内海外'
    , cat string comment '品类'
    , ad_department string comment '投放部门'
    , h5_id string comment 'h5id'
    , h5_owner_name string comment 'h5归属人'
    , platform_name string comment '渠道名称'
    , pos string comment '版位'
    , user_num   bigint comment '例子数'
    , pay_num_D4          double comment 'D4正价课订单数'
    , pay_num_D5          double comment 'D5正价课订单数'
    , pay_num_D6          double comment 'D6正价课订单数'
    , pay_num_D7          double comment 'D7正价课订单数'
    , pay_num_D8          double comment 'D8正价课订单数'
    , pay_num_D9          double comment 'D9正价课订单数'
    , pay_num_D10          double comment 'D10正价课订单数'
    , pay_sum_D4          double comment 'D4正价课GMV' 
    , pay_sum_D5          double comment 'D5正价课GMV'
    , pay_sum_D6          double comment 'D6正价课GMV'
    , pay_sum_D7          DOUBLE comment 'D7正价课GMV'
    , pay_sum_D8          double comment 'D8正价课GMV'
    , pay_sum_D9          double comment 'D9正价课GMV'
    , pay_sum_D10          double comment 'D10正价课GMV'
    , permission           string COMMENT '权限用户'
)
    COMMENT '培训主题数仓-1460-培训项目-投放小时看板'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_platform_hour_dashboard';



CREATE TEMPORARY TABLE c_app_course_platform_hour_dashboard_temp AS
    (
        SELECT
        to_date(created_at) as d_date
        ,hour(created_at) as hh
        ,goods_name
        ,is_abroad
        ,cat
        ,ad_department        
        ,nvl(h5_id,"ALL-汇总") as h5_id
        ,nvl(h5_owner_name,"ALL-汇总") as h5_owner_name
        ,nvl(platform,"ALL-汇总") as platform
        ,nvl(platform_name,"ALL-汇总") as platform_name
        ,nvl(pos,"ALL-汇总") as pos
        , CASE GROUPING__ID
            WHEN 25 THEN '1_小时x期次x海内外x品类x投放部门x渠道' 
            WHEN 24 THEN '2_小时x期次x海内外x品类x投放部门x渠道x版位'
            WHEN 1 THEN '3_小时x期次x海内外x品类x投放部门xh5_idx归属人x渠道'
            WHEN 0 THEN '4_小时x期次x海内外x品类x投放部门xh5_idx归属人x渠道x版位' 
        END as group_type
        , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))           AS user_num  

        , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D4,
                            0))                AS pay_num_D4          -- D4正价课订单数
        , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D5,
                            0))                AS pay_num_D5          -- D5正价课订单数
        , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D6,
                            0))                AS pay_num_D6          -- D6正价课订单数
        , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D7,
                            0))                AS pay_num_D7          -- D7正价课订单数
        , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D8,
                            0))                AS pay_num_D8          -- D8正价课订单数
        , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D9,
                            0))                AS pay_num_D9          -- D9正价课订单数
        , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D10,
                            0))                AS pay_num_D10          -- D10正价课订单数
        , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D4,
                            0))                AS pay_sum_D4          -- D4正价课GMV
        , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D5,
                            0))                AS pay_sum_D5          -- D5正价课GMV
        , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D6,
                            0))                AS pay_sum_D6          -- D6正价课GMV
        , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D7,
                            0))                AS pay_sum_D7          -- D7正价课GMV
        , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D8,
                            0))                AS pay_sum_D8          -- D8正价课GMV
        , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D9,
                            0))                AS pay_sum_D9          -- D9正价课GMV
        , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D10,
                            0))                AS pay_sum_D10          -- D10正价课GMV

        from (
        select 
         created_at
        ,goods_name
        ,nvl(is_abroad,"未知") as is_abroad
        ,nvl(cat,"未知") as cat
        ,nvl(ad_department,"未知") as ad_department        
        ,nvl(h5_id,"未知") as h5_id
        ,nvl(h5_owner_name,"未知") as h5_owner_name
        ,nvl(platform,"未知") as platform
        ,nvl(platform_name,"未知") as platform_name
        ,nvl(pos,"未知") as pos
        ,member_status
        ,trade_state 
        ,sales_id 
        ,member_id
        ,place_order_id
        ,pay_num_D4         
        ,pay_num_D5         
        ,pay_num_D6         
        ,pay_num_D7         
        ,pay_num_D8         
        ,pay_num_D9         
        ,pay_num_D10         
        ,pay_sum_D4         
        ,pay_sum_D5         
        ,pay_sum_D6         
        ,pay_sum_D7         
        ,pay_sum_D8         
        ,pay_sum_D9         
        ,pay_sum_D10  

        from dws.dws_sale_camping_user_day a
        where dt =  '${datebuf}'
        -- 以下同1417 限制逻辑
         AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       --这里先注释掉 背景：20250403 发现业务方有 期次包含“测试”二字 但是数据是需要的
--        AND a.goods_name NOT LIKE '%测试%'
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码
        )t
        group by 
        to_date(created_at)
        ,hour(created_at)
        ,goods_name
        ,is_abroad
        ,cat
        ,ad_department        
        ,h5_id
        ,h5_owner_name
        ,platform
        ,platform_name
        ,pos
         grouping sets(
         (to_date(created_at),hour(created_at),goods_name,goods_name,is_abroad,cat,ad_department  ,h5_id,h5_owner_name,platform,platform_name,pos)
        ,(to_date(created_at),hour(created_at),goods_name,goods_name,is_abroad,cat,ad_department  ,h5_id,h5_owner_name,platform,platform_name)
        ,(to_date(created_at),hour(created_at),goods_name,goods_name,is_abroad,cat,ad_department  ,platform,platform_name,pos)
        ,(to_date(created_at),hour(created_at),goods_name,goods_name,is_abroad,cat,ad_department  ,platform,platform_name)
        )
    );


INSERT
    OVERWRITE
    TABLE app.c_app_course_platform_hour_dashboard
    PARTITION
    (dt = '${datebuf}')
SELECT a.d_date
    , concat_ws("~",concat(lpad(a.hh,2,"0"),"点"),concat(lpad(a.hh+1,2,"0"),"点")) as hh
    , a.group_type
    , a.goods_name
    , a.is_abroad
    , a.cat
    , a.ad_department        
    , a.h5_id
    , a.h5_owner_name
    , a.platform_name
    , a.pos
    , a.user_num  
    , a.pay_num_D4         
    , a.pay_num_D5         
    , a.pay_num_D6         
    , a.pay_num_D7         
    , a.pay_num_D8         
    , a.pay_num_D9         
    , a.pay_num_D10         
    , a.pay_sum_D4         
    , a.pay_sum_D5         
    , a.pay_sum_D6         
    , a.pay_sum_D7         
    , a.pay_sum_D8         
    , a.pay_sum_D9         
    , a.pay_sum_D10         
     , CONCAT_WS(',', COLLECT_SET(pm.emails)) AS permission
FROM c_app_course_platform_hour_dashboard_temp a
         LEFT JOIN (SELECT is_abroad
                         , cat
                         , platform_name
                         , pos
                         , ad_department
                         , sale_department
                         , sop_type
                         , emails
                    FROM dws.dws_report_permission_day
                    WHERE dt = '${datebuf}'
                      AND report_id = '1460') pm
                   ON (pm.is_abroad = '全部' OR a.is_abroad = pm.is_abroad)
                       AND (pm.cat = '全部' OR a.cat = pm.cat)
                       AND (pm.platform_name = '全部' OR a.platform_name = pm.platform_name)
                       AND (pm.pos = '全部' OR a.pos = pm.pos)
                       AND (pm.ad_department = '全部' OR a.ad_department = pm.ad_department)

GROUP BY a.d_date
    , a.hh
    , a.group_type
    , a.goods_name
    , a.is_abroad
    , a.cat
    , a.ad_department        
    , a.h5_id
    , a.h5_owner_name
    , a.platform_name
    , a.pos
    , a.user_num  
    , a.pay_num_D4         
    , a.pay_num_D5         
    , a.pay_num_D6         
    , a.pay_num_D7         
    , a.pay_num_D8         
    , a.pay_num_D9         
    , a.pay_num_D10         
    , a.pay_sum_D4         
    , a.pay_sum_D5         
    , a.pay_sum_D6         
    , a.pay_sum_D7         
    , a.pay_sum_D8         
    , a.pay_sum_D9         
    , a.pay_sum_D10         


