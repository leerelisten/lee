-- Active: 1753167484944@@10.42.165.119@9030@dws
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
-- 需要根据需要再调整输出字段

USE dws;
CREATE TABLE  IF NOT EXISTS dws_crm_sales_assign_order_detail_day (
    `place_order_id` bigint NULL COMMENT 'place_order_id',
    `member_id` bigint NULL COMMENT 'member_id',
    `special_id` text NULL COMMENT '期次ID',
    `is_assign_order` int NULL DEFAULT '0' COMMENT '是否派单,1:是派单,0:不是派单',
    `etl_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP comment '计算时间'
) ENGINE = OLAP 
DUPLICATE KEY (`place_order_id`, `member_id`) 
COMMENT '集团销售数据统计-派单-天数据'
;


USE dws;
TRUNCATE TABLE dws_crm_sales_assign_order_detail_day;
insert
    overwrite
table dws_crm_sales_assign_order_detail_day 
select
    place_order_id,
    member_id,
    special_id,
    case
        when member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
        AND process_type = 1
        and (is_sales_assign_order = 1 or is_over_time =1) then 1
        else 0
    end as is_assign_order -- 是否派单
    ,from_unixtime(unix_timestamp(date(created_at),"yyyy-MM-dd"),'yyyy-MM-dd HH:mm:ss') as etl_time 
from wuhan_hive.dws.dws_sale_camping_user_day
where
    dt = '${datebuf}'
and date(created_at) >= date_sub('${datebuf}',30)
;

