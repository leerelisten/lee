
--- 新BI 同步1448到doris

CREATE TABLE IF NOT EXISTS app.app_course_xt_user_profilestage_dashboard
(
    period_date        date null COMMENT '期次时间',
    grouptype         int null comment '分组类型',
    grouptype2        int null comment '画像类型',
    is_abroad         int null comment '海外/国内',
    cat               varchar(20) null comment '品类',
    goods_name        varchar(200) null comment '期次',
    ad_department     varchar(50) null comment '投放部门',
    platform_name     varchar(50) null comment '渠道',
    pos               varchar(100) null comment '版位',
    h5_id             varchar(20) null comment 'h5_id',
    h5_owner_name     varchar(20) null comment 'h5归属人',
    portrait          varchar(200) null comment '属性',
    user_num          int null comment '例子数(个)',
    lv1_user_num      int null comment '一转学员数',
    lv2_user_num      int null comment '二转学员数',
    lv3_user_num      int null comment '三转学员数',
    lv1_pay_num       float null comment '一转订单数(单)',
    lv1_pay_sum       float null comment '一转GMV(元)',
    lv1_conv_rate     float null comment '一转转化率(%)',
    lv2_pay_num       float null comment '二转订单数(单)',
    lv2_pay_sum       float null comment '二转GMV(元)',
    lv2_conv_rate     float null comment '二转转化率(%)',
    lv3_pay_num       float null comment '三转订单数(单)',
    lv3_pay_sum       float null comment '三转GMV(元)',
    lv3_conv_rate     float null comment '三转转化率(%)',
    lv4_pay_num       float null comment '四转订单数(单)',
    lv4_pay_sum       float null comment '四转GMV(元)',
    lv4_conv_rate     float null comment '四转转化率(%)',
    lv2_pay_num_vip   float null comment '二转会员订单数(单)',
    lv2_pay_sum_vip   float null comment '二转会员GMV(元)',
    lv2_conv_rate_vip float null comment '二转会员转化率(%)',
    lv3_pay_num_vip   float null comment '三转会员订单数(单)',
    lv3_pay_sum_vip   float null comment '三转会员GMV(元)',
    lv3_conv_rate_vip float null comment '三转转化率(%)',
    lv4_pay_num_vip   float null comment '四转会员订单数(单)',
    lv4_pay_sum_vip   float null comment '四转会员GMV(元)',
    lv4_conv_rate_vip float null comment '四转会员转化率(%)'

) ENGINE = OLAP DUPLICATE KEY(period_date,grouptype, grouptype2, is_abroad)  COMMENT '培训项目-一到四转画像报表' DISTRIBUTED BY HASH(period_date,grouptype, grouptype2, is_abroad ) BUCKETS 10 PROPERTIES (
    "replication_allocation" = "tag.location.default: 3",
    "storage_format" = "V2",
    "inverted_index_storage_format" = "V2",
    "in_memory" = "false",
    "compression" = "zstd"
);


TRUNCATE TABLE app.app_course_xt_user_profilestage_dashboard;

INSERT INTO
    app.app_course_xt_user_profilestage_dashboard
select 
 DATE_FORMAT(CONCAT('20', SUBSTR(goods_name, 2, 2), '-', SUBSTR(goods_name, 4, 2), '-', SUBSTR(goods_name, 6, 2)),
                   'yyyy-MM-dd')          AS period_date
,SUBSTRING_INDEX(grouptype, '_', 1) AS grouptype      
,case 
    when grouptype2='性别' then 1
    when grouptype2='城市等级' then 2
    when grouptype2='年龄层' then 3
    when grouptype2='紧迫度' then 4
    when grouptype2='兴趣度' then 5
    when grouptype2='职业' then 6
    when grouptype2='报名历史' then 7
    when grouptype2='核心问题' then 8
    when grouptype2='学习原因' then 9
    when grouptype2='学习基础' then 10
    else -1
    end as  grouptype2        
 , IF(is_abroad = '海外', 1, 0)       AS is_abroad        
    ,cat               
    ,goods_name        
    ,ad_department     
    ,platform_name     
    ,pos               
    ,h5_id             
    ,h5_owner_name     
    ,portrait          
    ,user_num          
    ,lv1_user_num      
    ,lv2_user_num      
    ,lv3_user_num      
    ,lv1_pay_num       
    ,lv1_pay_sum       
    ,lv1_conv_rate     
    ,lv2_pay_num       
    ,lv2_pay_sum       
    ,lv2_conv_rate     
    ,lv3_pay_num       
    ,lv3_pay_sum       
    ,lv3_conv_rate     
    ,lv4_pay_num       
    ,lv4_pay_sum       
    ,lv4_conv_rate     
    ,lv2_pay_num_vip   
    ,lv2_pay_sum_vip   
    ,lv2_conv_rate_vip 
    ,lv3_pay_num_vip   
    ,lv3_pay_sum_vip   
    ,lv3_conv_rate_vip 
    ,lv4_pay_num_vip   
    ,lv4_pay_sum_vip   
    ,lv4_conv_rate_vip 
from wuhan_hive.app.c_app_course_xt_user_profilestage_dashboard
WHERE
    dt = '${datebuf}'
    -- dt = '2025-09-09'
;

-- --- 新BI查询SQL
-- select  case when grouptype =1 and  period_date is null then date_add(current_date(),interval -1 day)  else period_date end as `期次日期`
-- ,case  grouptype
-- when 1	then '1_海内外x品类'
-- when 2	then '2_海内外x品类x期次'
-- when 3	then '3_海内外x品类x期次x投放部门x渠道'
-- when 4	then '4_海内外x品类x期次x投放部门x渠道x版位'
-- when 5	then '5_海内外x品类x期次x投放部门x渠道x版位xh5_id'
-- else '其他' end as  `分组类型`
-- ,case 
-- when grouptype2=1 then '性别'
-- when grouptype2=2 then '城市等级'
-- when grouptype2=3 then '年龄层'
-- when grouptype2=4 then '紧迫度'
-- when grouptype2=5 then '兴趣度'
-- when grouptype2=6 then '职业'
-- when grouptype2=7 then '报名历史'
-- when grouptype2=8 then '核心问题'
-- when grouptype2=9 then '学习原因'
-- when grouptype2=10 then '学习基础'
-- else '其他'
-- end as  `画像类型`        
-- ,case when is_abroad =0  then '国内'
--  when is_abroad =1 then '海外'
--  else -1
--  end as `海外/国内`,
--     cat               as `品类` ,
--     goods_name        as `期次` ,
--     ad_department     as `投放部门` ,
--     platform_name     as `渠道` ,
--     pos               as `版位` ,
--     h5_id             as `h5_id` ,
--     h5_owner_name     as `h5归属人` ,
--     portrait          as `属性` ,
--     user_num          as `例子数（个）` ,
--     lv1_user_num      as `一转学员数` ,
--     lv2_user_num      as `二转学员数` ,
--     lv3_user_num      as `三转学员数` ,
--     lv1_pay_num       as `一转订单数（单）` ,
--     lv1_pay_sum       as `一转GMV（元）` ,
--     lv1_conv_rate     as `一转转化率（%）` ,
--     lv2_pay_num       as `二转订单数（单）` ,
--     lv2_pay_sum       as `二转GMV（元）` ,
--     lv2_conv_rate     as `二转转化率（%）` ,
--     lv3_pay_num       as `三转订单数（单）` ,
--     lv3_pay_sum       as `三转GMV（元）` ,
--     lv3_conv_rate     as `三转转化率（%）` ,
--     lv4_pay_num       as `四转订单数（单）` ,
--     lv4_pay_sum       as `四转GMV（元）` ,
--     lv4_conv_rate     as `四转转化率（%）` ,
--     lv2_pay_num_vip   as `二转会员订单数（单）` ,
--     lv2_pay_sum_vip   as `二转会员GMV（元）` ,
--     lv2_conv_rate_vip as `二转会员转化率（%）` ,
--     lv3_pay_num_vip   as `三转会员订单数（单）` ,
--     lv3_pay_sum_vip   as `三转会员GMV（元）` ,
--     lv3_conv_rate_vip as `三转会员转化率（%）` ,
--     lv4_pay_num_vip   as `四转会员订单数（单）` ,
--     lv4_pay_sum_vip   as `四转会员GMV（元）` ,
--     lv4_conv_rate_vip as `四转会员转化率（%）` 
-- from internal.app.app_course_xt_user_profilestage_dashboard