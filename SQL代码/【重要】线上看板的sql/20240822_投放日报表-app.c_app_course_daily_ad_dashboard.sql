-- tittle
-- 投放日期 分组类型 
-- 品类 渠道 价格 新链路 手机号 版位 代理 账户id 计划id 
-- 账面支出 实际支出
-- 表单填写uv 支付成功uv 例子数(分配销售uv) 加微uv 问卷填写uv 正价课订单数 正价课金额 ROI=正价课金额/实际支出 转化率=正价课订单数/分配销售uv 实际CAC=实际支出/分配销售uv 
-- 加微率 主动加微率 问卷率 主动问卷填写率 导学课到课率 导学课完课率 D1-D5到课完课率
-- 主动加微uv 主动问卷填写uv 导学课到课uv 导学课完课uv D1-D5到课完课uv
-- #账面CAC=账面支出/分配销售uv #加微CAC=实际支出/加微uv #主动加微uv #主动问卷填写uv  #D1-D7到课完课作业uv #素材id #购买正价课uv
-- 回传预留: 提交表单回传 支付成功回传 加微成功回传 问卷填写回传 导学课到课回传 D1到课回传

-- 1_品类
-- 2_品类x渠道
-- 3_品类x渠道x版位
-- 4_品类x价格
-- 5_品类x渠道x版位x价格
-- 6_品类x渠道x版位x价格x新链路
-- 7_品类x渠道x版位x价格x新链路x手机号
-- 8_品类x渠道x版位x价格x新链路x手机号x代理
-- 9_品类x渠道x版位x价格x新链路x手机号x代理x账户
-- 10_品类x渠道x版位x价格x新链路x手机号x代理x账户x计划


set mapred.job.name="c_app_course_daily_ad_dashboard#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_daily_ad_dashboard
(
    d_date                  string  comment '日期',
    grouptype               string  comment '分组类型',
    cat                     string  comment '品类',
    platform_name           string  comment '渠道',
    pos                     string  comment '版位',
    price                   string  comment '价格',
    link_type_v2            string  comment '链路类型(新)',
    mobile                  string  comment '收集手机号',
    agent                   string  comment '代理',
    cost_id                 string  comment '账户id',
    ad_id                   string  comment '计划id',
    cost                    float   comment '账面消耗(元)',
    cost_real               float   comment '实际消耗(元)',
    submit_num              int     comment '表单填写例子数(个)',
    payment_num             int     comment '支付成功例子数(个)',
    user_num                int     comment '例子数(个)',
    wx_num                  int     comment '加微例子数(个)',
    collect_num             int     comment '填问卷例子数(个)',
    pay_user_num            int     comment '购买正价课例子数(个)',
    pay_num                 float   comment '正价课订单数(个)',
    pay_sum                 float   comment '正价课GMV(元)',
    roi                     float   comment 'ROI=正价课GMV/实际支出',
    conv_rate               float   comment '转化率=正价课订单数/例子数(%)',
    cac                     float   comment 'CAC=实际支出/例子数(元/个)',
    wx_rate                 float   comment '加微率=加微例子数/例子数(%)',
    wx_active_rate          float   comment '主动加微率=主动加微例子数/例子数(%)',
    collect_rate            float   comment '问卷率=填问卷例子数/例子数(%)',
    collect_active_rate     float   comment '主动问卷率=主动填问卷例子数/例子数(%)',
    ifcome0_rate            float   comment '导学课到课率(%)',
    ifok0_rate              float   comment '导学课完课率(%)',
    ifcome1_rate            float   comment 'D1到课率(%)',
    ifok1_rate              float   comment 'D1完课率(%)',
    ifcome2_rate            float   comment 'D2到课率(%)',
    ifok2_rate              float   comment 'D2完课率(%)',
    ifcome3_rate            float   comment 'D3到课率(%)',
    ifok3_rate              float   comment 'D3完课率(%)',
    ifcome4_rate            float   comment 'D4到课率(%)',
    ifok4_rate              float   comment 'D4完课率(%)',
    ifcome5_rate            float   comment 'D5到课率(%)',
    ifok5_rate              float   comment 'D5完课率(%)',
    wx_active_num           int     comment '主动加微例子数(个)',
    collect_active_num      int     comment '主动填问卷例子数(个)',
    ifcome0                 int     comment '导学课到课例子数(个)',
    ifok0                   int     comment '导学课完课例子数(个)',
    ifcome1                 int     comment 'D1到课例子数(个)',
    ifok1                   int     comment 'D1完课例子数(个)',
    ifcome2                 int     comment 'D2到课例子数(个)',
    ifok2                   int     comment 'D2完课例子数(个)',
    ifcome3                 int     comment 'D3到课例子数(个)',
    ifok3                   int     comment 'D3完课例子数(个)',
    ifcome4                 int     comment 'D4到课例子数(个)',
    ifok4                   int     comment 'D4完课例子数(个)',
    ifcome5                 int     comment 'D5到课例子数(个)',
    ifok5                   int     comment 'D5完课例子数(个)'
)
    COMMENT '培训主题数仓-投放数据日报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_daily_ad_dashboard';

set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=8192;
set mapreduce.reduce.memory.mb=8192;

-- with cost_row as 
-- (
--     select from_unixtime(unix_timestamp(d_date, 'yyyy/MM/dd'), 'yyyy-MM-dd') d_date,
--            if(trim(cat) = '舞蹈', '古典舞', trim(cat))                       cat,
--            case
--                when platform like '%百度%' then '百度'
--                when platform like '%腾讯%' then '腾讯'
--                when platform like '%头条%' then '头条'
--                else trim(platform)
--                end                                                           platform,
--            case
--                when platform like '%0元%' then '0元无手机号'
--                when platform = '头条1元无手机号' then '1元无手机号'
--                else '1元有手机号'
--                end                                                           link_type_v1,
--             ''                                                               link_type_v2,
--            case
--                when platform like '%腾讯%' then
--                    case
--                        when platform like '%朋友圈%' then '腾讯朋友圈'
--                        when platform like '%视频号%' then '腾讯视频号'
--                        when lower(platform) like '%pcad%' then '腾讯pcad'
--                        when platform like '%公众号%' then '腾讯公众号'
--                        else '腾讯'
--                        end
--                when platform like '%头条直播%' then '头条直播'
--                when platform like '%头条%' then '头条信息流'
--                else trim(platform)
--                end                                                           pos,
--            trim(costid)                                                      costid,
--            trim(name)                                                        name,
--            trim(adid)                                                        adid,
--            sum(cost)                                                         cost
--     from dim.live_course_cost
--     where from_unixtime(unix_timestamp(d_date, 'yyyy/MM/dd'), 'yyyy-MM-dd') = '${datebuf}'
--     group by from_unixtime(unix_timestamp(d_date, 'yyyy/MM/dd'), 'yyyy-MM-dd'),
--              if(trim(cat) = '舞蹈', '古典舞', trim(cat)),
--              case
--                  when platform like '%百度%' then '百度'
--                  when platform like '%腾讯%' then '腾讯'
--                  when platform like '%头条%' then '头条'
--                  else trim(platform)
--                  end,

--              case
--                  when platform like '%0元%' then '0元无手机号'
--                  when platform = '头条1元无手机号' then '1元无手机号'
--                  else '1元有手机号'
--                  end,
--              case
--                  when platform like '%腾讯%' then
--                      case
--                          when platform like '%朋友圈%' then '腾讯朋友圈'
--                          when platform like '%视频号%' then '腾讯视频号'
--                          when lower(platform) like '%pcad%' then '腾讯pcad'
--                          when platform like '%公众号%' then '腾讯公众号'
--                          else '腾讯'
--                          end
--                  when platform like '%头条直播%' then '头条直播'
--                  when platform like '%头条%' then '头条信息流'
--                  else trim(platform)
--                  end,
--              trim(costid),
--              trim(name),
--              trim(adid)
-- )

-- -- 20230912加实际支出(剔除返点等)
-- , cost as (
--     SELECT  *
--         ,CASE WHEN t1.platform = '头条' AND (trim(t1.name) IN ('自运营','自投','') or t1.name is null) 
--                     THEN nvl(cost,0) / (1 + 0.07)
--                 WHEN t1.platform = '头条' AND (trim(t1.name) NOT IN ('自运营','自投','') AND t1.name is not null) 
--                     THEN nvl(cost,0) / (1 + 0.03)
--                 WHEN t1.platform = '腾讯' AND (trim(t1.name) IN ('自运营','自投','') or t1.name is null) 
--                     THEN if(dt < '2023-09-10',nvl(cost,0) / (1 + 0.12),nvl(cost,0) / (1 + 0.1))
--                 WHEN t1.platform = '腾讯' AND (trim(t1.name) NOT IN ('自运营','自投','') AND t1.name is not null) 
--                     THEN if(dt < '2023-09-10',nvl(cost,0) / (1 + 0.06),nvl(cost,0) / (1 + 0.05))
--                 WHEN t1.platform = '快手' AND (trim(t1.name) IN ('自运营','自投','') or t1.name is null) 
--                     THEN nvl(cost,0) / (1 + 0.1)
--                 WHEN t1.platform = '快手' AND (trim(t1.name) NOT IN ('自运营','自投','') AND t1.name is not null) 
--                     THEN nvl(cost,0) / (1 + 0.06)
--                 WHEN t1.platform = '百度' AND t1.d_pos = '百度信息流' 
--                     THEN nvl(cost,0) / (1 + 0.4)
--                 WHEN t1.platform = '百度' AND t1.d_pos = '百度搜索' 
--                     THEN nvl(cost,0) / (1 + 0.25)  
--                 ELSE nvl(cost,0) END cost_real
--     FROM cost_row t1
-- )
-- api抓取的消耗数据
with cost_api as 
( 
    SELECT  d_date -- 投放日期
            ,cat -- 品类
            ,case when platform = '腾讯pcad' then '腾讯' else platform end as platform-- 渠道
            ,price -- 价格
            ,case when mobile in ('收集手机号','收号','有号','授号','小程序授权手机号') then '有手机号'
                  when mobile in ('无','无号','无手机号') then '无手机号' 
                  else '无手机号' end as mobile-- 收集手机号
            ,case when link_type_v2 = '小程序' then '小程序加微'
                  when link_type_v2 = '新一键' then '新一键授权'
                  when link_type_v2 = '获客' then '获客助手'
                  else link_type_v2 end as link_type_v2 -- 链路类型(新),获客助手等
            ,pos -- 版位
            ,costid as cost_id -- 账户id
            ,advertiser_name -- 账户名称
            ,CONCAT_WS('-',split(advertiser_name,'-')[1],split(advertiser_name,'-')[2],split(advertiser_name,'-')[3],split(advertiser_name,'-')[4]) as agent
            ,adid as ad_id -- 计划id
            ,cost -- 账面消耗
            ,cost_real -- 实际消耗
    FROM da.da_course_daily_cost_by_adid
    WHERE dt = '${datebuf}' -- 20240821改为单pt记录所有数据
--     and dt >= '2024-07-06'
    and d_date <= '${datebuf}'
--     and d_date >= '2024-07-06'
)
, buycourse as 
( -- 用户+归属期次对应的订单数和金额，不考虑退费
        SELECT   a.user_id
                ,a.owner_class
                -- ,b.cat -- 20240821去掉人为定义的品类
                ,sum(pay_num) pay_num
                ,sum(pay_sum) pay_sum
        FROM dw.tdlive_xiaoe_order_dt a
        JOIN
        (
                SELECT   xe_id
                        ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN '太极'
                                WHEN trim(goods_name) LIKE '%唤活养生%' THEN '养生'
                                WHEN trim(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
                                WHEN trim(goods_name) rlike '(系统课|试学课)$|形韵课' THEN '古典舞' END AS cat
                        ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN if(trim(goods_name) like '%21天%',0.5,1.0) 
                                WHEN trim(goods_name) LIKE '%唤活养生%' THEN 1.0
                                WHEN trim(goods_name) LIKE '%瑜伽%' THEN 1.0
                                WHEN trim(goods_name) rlike '系统课$|形韵课' THEN 1.0
                                when trim(goods_name) rlike '试学课$' then 0.25 else 0.0 END AS pay_num
                        ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN if(trim(goods_name) like '%21天%',999,1980) 
                                WHEN trim(goods_name) rlike '唤活养生|形韵课|瑜伽' THEN 1980
                                WHEN trim(goods_name) rlike '系统课$' THEN 3980
                                when trim(goods_name) rlike '试学课$' then 999 else 0 END AS pay_sum
                FROM dw.tdlive_xiaoe_special
                WHERE goods_name not rlike '测试|定金|占座|老学员|回放'
                and goods_name rlike '筑基|唤活养生|瑜伽|形韵课|(系统课|试学课)$'
                AND price_high > 19900
        ) b
        ON a.resource_id = b.xe_id
        WHERE a.dt = '${datebuf}'
        AND to_date(a.pay_time) <= '${datebuf}'
        AND a.resource_type IN (8, 100008)
        AND a.order_state IN (1, 10, 11)
        AND a.xiaoe_order_type != '开放API导入订单'
        AND a.price > 0   -- eg:用户A买课给用户B，用户B领课会生成0元订单，所以要限制正价课订单的支付金额>0
        GROUP BY  a.user_id
                 ,a.owner_class
                --  ,b.cat
) 
,user_info as 
( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
    select   a.member_id     
            ,a.cat          
            ,a.platform     
            ,a.platform_name
            ,a.h5_id            
            ,a.p_source       
            ,a.pos 
            ,a.price  
            ,a.mobile           
            ,a.link_type_v1 
            ,case when a.link_type_v2 = '新一键' then '新一键授权' else a.link_type_v2 end as link_type_v2
            ,a.cost_id      
            ,a.ad_id        
            ,a.sucai_id     
            ,a.created_at    
            ,a.wx_rel_status 
            ,a.goods_name   
            ,a.xe_id
            ,a.ifcollect
            ,a.trade_state
            ,a.member_status
            ,a.sales_id
            ,if(b.user_id is not null,1,0) ifbuy
            ,nvl(b.pay_num,0) pay_num
            ,nvl(b.pay_sum,0) pay_sum
            ,if(c.ifcome0 = 1,1,0) ifcome0
            ,if(c.ifok0 = 1,1,0) ifok0
            ,if(c.ifcome1 = 1,1,0) ifcome1
            ,if(c.ifok1 = 1,1,0) ifok1
            ,if(c.ifcome2 = 1,1,0) ifcome2
            ,if(c.ifok2 = 1,1,0) ifok2
            ,if(c.ifcome3 = 1,1,0) ifcome3
            ,if(c.ifok3 = 1,1,0) ifok3
            ,if(c.ifcome4 = 1,1,0) ifcome4
            ,if(c.ifok4 = 1,1,0) ifok4
            ,if(c.ifcome5 = 1,1,0) ifcome5
            ,if(c.ifok5 = 1,1,0) ifok5
            ,if(wx_rel_status in (2,3) and unix_timestamp(a.wx_add_time)-unix_timestamp(a.created_at)<=300,1,0) wx_active
            ,if(ifcollect = 1 and unix_timestamp(a.collect_time)-unix_timestamp(a.wx_add_time)<=3600,1,0) collect_active
    from dw.dwd_xt_user a 
    left join buycourse b 
    on a.xe_id = b.user_id
    and a.special_id = b.owner_class
    left join (
        select   id
                ,goods_id
                ,ifcome0
                ,ifok0
                ,ifcome1
                ,ifok1
                ,ifcome2
                ,ifok2
                ,ifcome3
                ,ifok3
                ,ifcome4
                ,ifok4
                ,ifcome5
                ,ifok5
        from da.da_course_user_class_records
        where dt = '${datebuf}'
        group by id
                ,goods_id
                ,ifcome0
                ,ifok0
                ,ifcome1
                ,ifok1
                ,ifcome2
                ,ifok2
                ,ifcome3
                ,ifok3
                ,ifcome4
                ,ifok4
                ,ifcome5
                ,ifok5
    ) c 
    on c.id = a.member_id
    and c.goods_id = a.special_id
    where a.dt = '${datebuf}'
    and to_date(a.created_at) <= '${datebuf}'
--     and to_date(created_at) >= '2024-07-06'
)
,mid as 
( -- 按日+adid维度聚合用户
    select   to_date(created_at) as d_date
        --     ,cat
        --     ,platform
        --     ,platform_name
        --     ,price
        --     ,link_type_v2
        --     ,mobile
        --     ,pos
        --     ,cost_id
            ,ad_id
            ,count(member_id) as submit_num
            ,count(if(trade_state in ('SUCCESS','PREPARE'),member_id,null)) as payment_num
            ,COUNT(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,member_id,null)) as user_num -- 例子数
            ,count(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and wx_rel_status in (2,3),member_id,null)) as wx_num -- 加微uv
            ,count(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and wx_rel_status in (2,3) and wx_active = 1,member_id,null)) as wx_active_num -- 主动加微uv
            ,count(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and ifcollect = 1,member_id,null)) as collect_num -- 填问卷uv
            ,count(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0 and ifcollect = 1 and collect_active = 1,member_id,null)) as collect_active_num -- 主动问卷uv
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifbuy,0)) as pay_user_num -- 购买正价课uv
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,pay_num,0)) as pay_num -- 正价课订单数
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,pay_sum,0)) as pay_sum -- 正价课GMV
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome0,0)) as ifcome0 -- 导学课到课
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok0,0)) as ifok0 -- 导学课完课
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome1,0)) as ifcome1 -- D1到课
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok1,0)) as ifok1 -- D1完课
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome2,0)) as ifcome2 
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok2,0)) as ifok2
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome3,0)) as ifcome3 
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok3,0)) as ifok3
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome4,0)) as ifcome4 
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok4,0)) as ifok4
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome5,0)) as ifcome5 
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok5,0)) as ifok5
    from user_info
    group by to_date(created_at)
        --     ,cat
        --     ,platform
        --     ,platform_name
        --     ,price
        --     ,link_type_v2
        --     ,mobile
        --     ,pos
        --     ,cost_id
            ,ad_id 
)
--关联消耗和聚合的用户数
,r1 as 
(select   COALESCE(a.d_date,b.d_date) as d_date
         ,COALESCE(a.cat,'无') as cat
         ,COALESCE(a.platform,'无') as platform_name
         ,COALESCE(a.price,'无') as price 
         ,COALESCE(a.link_type_v2,'无') as link_type_v2
         ,COALESCE(a.mobile,'无') as mobile
         ,COALESCE(a.pos,'无') as pos
         ,COALESCE(a.agent,'无') as agent
         ,concat('id_',COALESCE(a.cost_id,'other')) as cost_id
         ,COALESCE(a.advertiser_name,'') as cost_name
         ,concat('id_',COALESCE(a.ad_id,b.ad_id,'other')) as ad_id
         ,nvl(cost ,0) as cost 
         ,nvl(cost_real,0) as cost_real 
         ,nvl(submit_num,0) as submit_num
         ,nvl(payment_num,0) as payment_num
         ,nvl(user_num,0) as user_num 
         ,nvl(wx_num,0) as wx_num 
         ,nvl(wx_active_num,0) as wx_active_num 
         ,nvl(collect_num,0) as collect_num
         ,nvl(collect_active_num,0) as collect_active_num
         ,nvl(pay_user_num,0) as pay_user_num
         ,nvl(pay_num,0) as pay_num
         ,nvl(pay_sum,0) as pay_sum
         ,nvl(ifcome0,0) as ifcome0
         ,nvl(ifok0,0) as ifok0
         ,nvl(ifcome1,0) as ifcome1
         ,nvl(ifok1,0) as ifok1
         ,nvl(ifcome2,0) as ifcome2
         ,nvl(ifok2,0) as ifok2
         ,nvl(ifcome3,0) as ifcome3
         ,nvl(ifok3,0) as ifok3
         ,nvl(ifcome4,0) as ifcome4
         ,nvl(ifok4,0) as ifok4
         ,nvl(ifcome5,0) as ifcome5
         ,nvl(ifok5,0) as ifok5
from cost_api a 
left join mid b 
on a.d_date = b.d_date
-- and a.cat = b.cat 
-- and a.platform = b.platform_name
-- and a.pos = b.pos
-- and a.price = b.price
-- and a.link_type_v2 = b.link_type_v2
-- and a.mobile = b.mobile
-- and a.cost_id = b.cost_id
and a.ad_id = b.ad_id
)

insert OVERWRITE table app.c_app_course_daily_ad_dashboard partition(dt = '${datebuf}')
select   d_date
        ,case GROUPING__ID 
            when 255 then '1_品类'
            when 127 then '2_品类x渠道'
            when 63 then '3_品类x渠道x版位'
            when 223 then '4_品类x价格'
            when 31 then '5_品类x渠道x版位x价格'
            when 15 then '6_品类x渠道x版位x价格x新链路'
            when 7 then '7_品类x渠道x版位x价格x新链路x手机号'
            when 3 then '8_品类x渠道x版位x价格x新链路x手机号x代理'
            when 1 then '9_品类x渠道x版位x价格x新链路x手机号x代理x账户'
            when 0 then '10_品类x渠道x版位x价格x新链路x手机号x代理x账户x计划'
         end as grouptype
        ,cat
        ,platform_name
        ,pos
        ,price 
        ,link_type_v2
        ,mobile
        ,agent
        ,cost_id
        ,ad_id
        ,sum(cost) as cost
        ,sum(cost_real) as cost_real
        ,sum(submit_num) as submit_num
        ,sum(payment_num) as payment_num
        ,sum(user_num) as user_num
        ,sum(wx_num) as wx_num
        ,sum(collect_num) as collect_num
        ,sum(pay_user_num) as pay_user_num
        ,sum(pay_num) as pay_num
        ,sum(pay_sum) as pay_sum
        ,nvl(sum(pay_sum) / sum(cost_real),0) as roi
        ,nvl(sum(pay_num) / sum(user_num) * 100,0) as conv_rate 
        ,nvl(sum(cost_real) / sum(user_num),0) as cac
        ,nvl(sum(wx_num) / sum(user_num) * 100,0) as wx_rate
        ,nvl(sum(wx_active_num) / sum(user_num) * 100,0) as wx_active_rate
        ,nvl(sum(collect_num) / sum(user_num) * 100,0) as collect_rate
        ,nvl(sum(collect_active_num) / sum(user_num) * 100,0) as collect_active_rate 
        ,nvl(sum(ifcome0) / sum(user_num) * 100,0) ifcome0_rate
        ,nvl(sum(ifok0) / sum(user_num) * 100,0) ifok0_rate
        ,nvl(sum(ifcome1) / sum(user_num) * 100,0) ifcome1_rate
        ,nvl(sum(ifok1) / sum(user_num) * 100,0) ifok1_rate
        ,nvl(sum(ifcome2) / sum(user_num) * 100,0) ifcome2_rate
        ,nvl(sum(ifok2) / sum(user_num ) * 100,0) ifok2_rate
        ,nvl(sum(ifcome3) / sum(user_num) * 100,0) ifcome3_rate
        ,nvl(sum(ifok3) / sum(user_num) * 100,0) ifok3_rate
        ,nvl(sum(ifcome4) / sum(user_num) * 100,0) ifcome4_rate
        ,nvl(sum(ifok4) / sum(user_num) * 100,0) ifok4_rate
        ,nvl(sum(ifcome5) / sum(user_num) * 100,0) ifcome5_rate
        ,nvl(sum(ifok5) / sum(user_num) * 100,0) ifok5_rate
        ,sum(wx_active_num) as wx_active_num
        ,sum(collect_active_num) as collect_active_num
        ,sum(ifcome0) as ifcome0
        ,sum(ifok0) as ifok0
        ,sum(ifcome1) as ifcome1
        ,sum(ifok1) as ifok1
        ,sum(ifcome2) as ifcome2
        ,sum(ifok2) as ifok2
        ,sum(ifcome3) as ifcome3
        ,sum(ifok3) as ifok3
        ,sum(ifcome4) as ifcome4
        ,sum(ifok4) as ifok4
        ,sum(ifcome5) as ifcome5
        ,sum(ifok5) as ifok5
from r1 
-- where cat is not null 
-- and cat <> '无'
group by d_date
        ,cat
        ,platform_name
        ,pos
        ,price 
        ,link_type_v2
        ,mobile
        ,agent
        ,cost_id
        ,ad_id
grouping sets (
             (d_date,cat)
            ,(d_date,cat,platform_name)
            ,(d_date,cat,platform_name,pos)
            ,(d_date,cat,price)
            ,(d_date,cat,platform_name,pos,price)
            ,(d_date,cat,platform_name,pos,price,link_type_v2)
            ,(d_date,cat,platform_name,pos,price,link_type_v2,mobile)
            ,(d_date,cat,platform_name,pos,price,link_type_v2,mobile,agent)
            ,(d_date,cat,platform_name,pos,price,link_type_v2,mobile,agent,cost_id)
            ,(d_date,cat,platform_name,pos,price,link_type_v2,mobile,agent,cost_id,ad_id)
            )
;
