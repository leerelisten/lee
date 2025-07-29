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


CREATE TABLE IF NOT EXISTS dws.dws_crm_sales_assign_order_detail
(
    place_order_id                  int COMMENT 'place_order_id',
    member_id                       int COMMENT '用户ID',
    special_id                      STRING COMMENT '专栏id',
    is_assign_order int  COMMENT '是否派单,1:是派单,0:不是派单',
    etl_time                      STRING COMMENT 'etl_time'
) COMMENT '集团销售数据统计-派单,每天从Campion_user表中取created_at在30天内的的数据，用于同步到mysql，不存历史数据'
    STORED AS orcfile;


insert
    overwrite
table dws.dws_crm_sales_assign_order_detail 
select
    place_order_id,
    member_id,
    special_id,
    case
        when member_status = 1
        AND trade_state IN ('SUCCESS', 'PREPARE')
        AND sales_id > 0
        AND process_type = 1
        and is_sales_assign_order = 1 then 1
        else 0
    end as is_assign_order -- 是否派单
    ,'${datebuf}' as etl_time
from dws.dws_sale_camping_user_day
where
    dt = '${datebuf}'
and date(created_at) >= date_sub('${datebuf}',30)
;

