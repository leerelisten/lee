
-- 需求说明：https://wiki.tangdou.com/pages/viewpage.action?pageId=25178602
-- 需要 以例子为主键，关联销售属性“集团部门，集团员工，专栏（商品名），用户类型，有无手机号”
-- 新增统计指标 ：
-- R值=GMV /例子数 -- 原来数据中有不管
-- 派单人数：派单用户数
-- 派单付费单数：派单后成交的订单数
-- 派单转化率=派单付费订单数/派单人数 -- 有数据后可以计算，不管
-- 派单GMV：派单付费用户的回款金额
-- 派单R值=派单GMV/例子数 -- 有数据后可以计算，不管
-- 回放率=每节课下课后15分钟后至下一节课开课前1小时观看回放用户数/例子数 -- 需要查看

-- 创建类似天 camping_user的表，只保留需要的字段，关联需要的表


USE dws;
CREATE TABLE  IF NOT EXISTS dws_crm_sales_assign_order_detail (
    `place_order_id` bigint NULL COMMENT 'place_order_id',
    `member_id` bigint NULL COMMENT 'member_id',
    `special_id` text NULL COMMENT '期次ID',
    `is_assign_order` int NULL DEFAULT '0' COMMENT '是否派单,1:是派单,0:不是派单',
    `etl_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP comment '计算时间'
) ENGINE = OLAP 
DUPLICATE KEY (`place_order_id`, `member_id`) 
COMMENT '集团销售数据统计-派单'
;



USE dws;
TRUNCATE TABLE dws_crm_sales_assign_order_detail;

with  t_dim_ai_version_config as (
    SELECT key_json,item
    , json_extract(item, '$.id')                     as id
    , json_extract(item, '$.name')                   as name
    , json_extract(item, '$.agent_template_id')      as agent_template_id
    , json_extract(item, '$.sop_template_id')        as sop_template_id
    , json_extract(item, '$.sop_type')               as sop_type
    , json_extract(item, '$.intention_agent_tpl_id') as intention_agent_tpl_id
    , json_extract(item, '$.response_agent_tpl_id')  as response_agent_tpl_id
    FROM mysql_tdlive.tdlive.crm_config_center 
    LATERAL VIEW explode_json_array_json(key_json) exploded_table AS item
    where key_name = 'ai:versions'
)
, t_ai_hour as (
    SELECT 
      aa.speical_id    
    , aa.sales_id     
    , if(dim.sop_type = 2,1,0) as process_type
    FROM (
        SELECT 
              a.training_camp_id              AS speical_id
            , ai_version
            , b.id                            AS sales_id      
        FROM (
            SELECT  training_camp_id
                    , if(length(original_userid)=0 , userids,original_userid) AS corp_userid
                    , ai_version
                FROM mysql_tdlive.tdlive.crm_projects a
                WHERE  a.deleted_at = 0 and  a.is_debug = 0   
                group by training_camp_id
                    , if(length(original_userid)=0 , userids,original_userid)
                    , ai_version              
                ) a
                -- innerjoin去除测试
            INNER JOIN mysql_tdlive.tdlive.xiaoe_special xs
            ON a.training_camp_id = xs.xe_id
                -- innerjoin去除测试
            INNER JOIN mysql_tdlive.tdlive.place_sales b
            ON a.corp_userid = b.corp_userid
            group by  a.training_camp_id
            , ai_version
            , b.id
        ) aa
    left join t_dim_ai_version_config dim
    on aa.ai_version = dim.id  
    group by aa.speical_id    
    , aa.sales_id     
    , if(dim.sop_type = 2,1,0)
)
,t_place_user_hour as(
    SELECT t1.id as place_order_id
     , t1.member_id
     , t1.sales_id
     , t1.trade_state
     , t1.member_status
     , t1.special_id
     , t3.goods_name
     ,t1.created_at

FROM (
    SELECT id 
     , member_id
     , special_id
     , member_status
     , IF(sales_id = 0, NULL, sales_id)              AS sales_id
     , IF(trade_state = '', NULL, trade_state)       AS trade_state
     ,created_at
    FROM mysql_tdlive.tdlive.place_order
    WHERE DATE(created_at)>=  date_sub(CURRENT_DATE(),15)
      ) t1
    INNER JOIN mysql_tdlive.tdlive.xiaoe_special t3
            ON t1.special_id = t3.xe_id
)
,t_raw as (
SELECT a.place_order_id
     , a.member_id
     , a.special_id
     , a.member_status
     , a.sales_id
     ,a.trade_state 
     , if(length(pp.process_type)=0, 0,pp.process_type)                              AS process_type   --是否AI全流程
     , IF(pd.special_id IS NOT NULL AND pd.member_id IS NOT NULL, 1, 0)              AS is_sales_assign_order  
     ,a.created_at
FROM t_place_user_hour a
LEFT JOIN
    (
--判断是否AI全流程
    SELECT sales_id
        , speical_id
        , process_type
    FROM t_ai_hour
    GROUP BY sales_id
        , speical_id
        , process_type
        ) pp
    ON a.special_id = pp.speical_id
        AND a.sales_id = pp.sales_id
LEFT JOIN
    (
        --是否销售派单
        SELECT special_id
            , member_id
        FROM mysql_tdlive.tdlive.crm_ai_notifications 
       WHERE notify_type in( 'pending_order', 'sale_takeover')
       AND deleted_at = 0
        -- 2025-09-13 添加 'pending_order'
        -- 以下BI派单率口径已调整为：
        -- a.派单率：（销售派单用户数+超时订单数）/ai接管总例子数（ps:必须是全流程）
        -- b.派单成功率：销售派单成功转化订单数/（销售派单用户数+超时订单数）
        GROUP BY special_id, member_id
        ) pd
    ON a.special_id = pd.special_id
        AND a.member_id = pd.member_id
)
INSERT INTO dws.dws_crm_sales_assign_order_detail
select
    place_order_id
    ,member_id  
    ,special_id  
    ,case
        when member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
        AND process_type = 1
        and is_sales_assign_order = 1 then 1
        else 0
    end as is_assign_order -- 是否派单
    ,from_unixtime(unix_timestamp(date(created_at),"yyyy-MM-dd"),'yyyy-MM-dd HH:mm:ss') as etl_time     
from t_raw
;