-- drop table app.c_app_course_roi_behavior_add_olduser_h5id;
set mapred.job.name="c_app_course_daily_live_dashboard#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_daily_live_dashboard
(
    d_date                      string  comment '日期',
    grouptype                   string  comment '分组',
    cat                         string  comment '品类',
	platform_name               string  comment '渠道',
	pos                         string  comment '版位',
    h5_id                       string     comment 'H5ID',
	price                   string  comment '价格',
    link_type_v2            string  comment '链路类型(新)',
    mobile                  string  comment '收集手机号',     
    agent                       string  comment '代理',
    cost_id                     string  comment '账户id',
    ad_id                       string  comment '计划id',
    sucai_id                    string COMMENT '素材id',
    sucai_name                  string COMMENT '素材名称',
    cost                        float   comment '账面消耗(元)',
    cost_real                   float   comment '实际消耗(元)',
    submit_num                  int     comment '表单填写例子数(个)',
    payment_num                 int     comment '支付成功例子数(个)', 
    user_num                    int     comment '例子数(个)',
    wx_num                      int     comment '加微例子数(个)',
    pay_num                     int     comment '正价课订单数(个)',
    pay_sum                     float   comment '正价课GMV(元)',
    roi                         float   comment 'ROI=正价课GMV/实际支出',
    cac                         float   comment '账面CAC',
    cac_real                    float   comment '实际CAC',  
    conv_rate                   float   comment '转化率=正价课订单数/例子数(%)', 
    wx_rate                 float   comment '加微率=加微例子数/例子数(%)',
    wx_active_rate          float   comment '主动加微率=主动加微例子数/例子数(%)',
    collect_rate                float   comment '问卷率=填问卷例子数/例子数(%)',
	collect_active_rate     float   comment '主动问卷率=主动填问卷例子数/例子数(%)',
    d0_come_rate                float   comment '导学课到课率',
    d0_ok_rate                  float   comment '导学课完课率',
    d1_come_rate                float   comment 'D1到课率',
    d1_ok_rate                  float   comment 'D1完课率',   
    d2_come_rate                float   comment 'D2到课率',
    d2_ok_rate                  float   comment 'D2完课率',    
    d3_come_rate                float   comment 'D3到课率',
    d3_ok_rate                  float   comment 'D3完课率',  
    d4_come_rate                float   comment 'D4到课率',
    d4_ok_rate                  float   comment 'D4完课率',   
    d5_come_rate                float   comment 'D5到课率',
    d5_ok_rate                  float   comment 'D5完课率',
    m_olduv_rate                float   comment '老用户例子占比'   
)
    COMMENT '培训主题数仓-app层-直播日报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_daily_live_dashboard';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine=tez;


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
    WHERE dt = '${datebuf}'
    and d_date <= '${datebuf}'
)


, buycourse as 
( -- 用户+归属期次对应的订单数和金额，不考虑退费
        SELECT   a.user_id
                ,a.owner_class
                ,b.cat
                ,sum(pay_num) pay_num
                ,sum(pay_sum) pay_sum
        FROM dw.tdlive_xiaoe_order_dt a
        LEFT JOIN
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
                 ,b.cat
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
			,if(c.ifwork1 = 1,1,0) ifwork1
            ,if(c.ifcome2 = 1,1,0) ifcome2
            ,if(c.ifok2 = 1,1,0) ifok2
			,if(c.ifwork2 = 1,1,0) ifwork2
            ,if(c.ifcome3 = 1,1,0) ifcome3
            ,if(c.ifok3 = 1,1,0) ifok3
			,if(c.ifwork3 = 1,1,0) ifwork3
            ,if(c.ifcome4 = 1,1,0) ifcome4
            ,if(c.ifok4 = 1,1,0) ifok4
			,if(c.ifwork4 = 1,1,0) ifwork4
            ,if(c.ifcome5 = 1,1,0) ifcome5
            ,if(c.ifok5 = 1,1,0) ifok5
			,if(c.ifwork5 = 1,1,0) ifwork5
			,if(c.ifcome6 = 1,1,0) ifcome6
            ,if(c.ifok6 = 1,1,0) ifok6
			,if(c.ifwork6 = 1,1,0) ifwork6
			,if(c.ifcome7 = 1,1,0) ifcome7
            ,if(c.ifok7 = 1,1,0) ifok7
			,if(c.ifwork7 = 1,1,0) ifwork7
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
				,ifwork1
                ,ifcome2
                ,ifok2
				,ifwork2
                ,ifcome3
                ,ifok3
				,ifwork3
                ,ifcome4
                ,ifok4
				,ifwork4
                ,ifcome5
                ,ifok5
				,ifwork5
				,ifcome6
                ,ifok6
				,ifwork6
				,ifcome7
                ,ifok7
				,ifwork7
        from da.da_course_user_class_records
        where dt = '${datebuf}'
        group by id
                ,goods_id
                ,ifcome0
                ,ifok0
                ,ifcome1
                ,ifok1
				,ifwork1
                ,ifcome2
                ,ifok2
				,ifwork2
                ,ifcome3
                ,ifok3
				,ifwork3
                ,ifcome4
                ,ifok4
				,ifwork4
                ,ifcome5
                ,ifok5
				,ifwork5
				,ifcome6
                ,ifok6
				,ifwork6
				,ifcome7
                ,ifok7
				,ifwork7
    ) c 
    on c.id = a.member_id
    and c.goods_id = a.special_id
    where a.dt = '${datebuf}'
    and to_date(a.created_at) <= '${datebuf}'
--     and to_date(created_at) >= '2024-07-06'
)
,olduser as (
	select member_id oldid
	from dw.dwd_xt_user
	where dt = '${datebuf}'
	and to_date(created_at) <= '${datebuf}'
	and member_status = 1 
	and trade_state in ('SUCCESS','PREPARE') 
	and sales_id > 0
	group by member_id having count(1)>1
)
,mid as 
( -- 按日+adid维度聚合用户
    select   to_date(created_at) as d_date
        --    ,cat
        --    ,platform
        --    ,platform_name
        --    ,price
        --    ,link_type_v1
        --    ,link_type_v2
        --    ,mobile
        --    ,pos
			  ,h5_id -- 多了h5_id
        --    ,cost_id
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
			,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifwork1,0)) as ifwork1 -- D1作业
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome2,0)) as ifcome2 
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok2,0)) as ifok2
			,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifwork2,0)) as ifwork2 
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome3,0)) as ifcome3 
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok3,0)) as ifok3
			,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifwork3,0)) as ifwork3
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome4,0)) as ifcome4 
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok4,0)) as ifok4
			,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifwork4,0)) as ifwork4
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome5,0)) as ifcome5 
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok5,0)) as ifok5
			,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifwork5,0)) as ifwork5
			,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome6,0)) as ifcome6
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok6,0)) as ifok6
			,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifwork6,0)) as ifwork6
			,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifcome7,0)) as ifcome7
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifok7,0)) as ifok7
			,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,ifwork7,0)) as ifwork7
			,COUNT(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,olduser.oldid,null)) as olduser_num -- 老用户例子数
			,sum(COUNT(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,member_id,null))) over (partition by to_date(created_at),ad_id) as user_num_all -- 日+计划粒度的总用户
    from user_info
	left join olduser
	on user_info.member_id = olduser.oldid
    group by to_date(created_at)
        --    ,cat
        --    ,platform
        --    ,platform_name
        --    ,price
        --    ,link_type_v1
        --    ,link_type_v2
        --    ,mobile
        --    ,pos
			,h5_id -- 多了h5_id
        --    ,cost_id
            ,ad_id      -- 2012 5 1234    2012 6 1234

)  --这里用户的度量是按天、H5ID、adid的粒度算的

--关联消耗和聚合的用户数
,r1 as 
(select   COALESCE(a.d_date,b.d_date) as d_date
         ,COALESCE(a.cat,'无') as cat
         ,COALESCE(a.platform,'无') as platform_name
         ,COALESCE(a.price,'无') as price
         ,COALESCE(concat(a.price,a.mobile),'无') as link_type_v1
         ,COALESCE(a.link_type_v2,'无') as link_type_v2
         ,COALESCE(a.mobile,'无') as mobile
         ,COALESCE(a.pos,'无') as pos
         ,COALESCE(b.h5_id,'无') as h5_id
         ,COALESCE(a.agent,'无') as agent
         ,concat('id_',COALESCE(a.cost_id,'other')) as cost_id
         ,COALESCE(a.advertiser_name,'') as cost_name
         ,concat('id_',COALESCE(a.ad_id,b.ad_id,'other')) as ad_id
         ,nvl(cost*user_num/user_num_all ,cost) as cost -- 20240823 tangwenqi 关联不上的消耗，取消耗，不做拆分处理
         ,nvl(cost_real*user_num/user_num_all,cost_real) as cost_real -- 20240823 tangwenqi 关联不上的消耗，取消耗，不做拆分处理
         ,nvl(submit_num,0) as submit_num
         ,nvl(payment_num,0) as payment_num
         ,nvl(user_num,0) as user_num
		 ,nvl(olduser_num,0) as olduser_num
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
		 ,nvl(ifwork1,0) as ifwork1
         ,nvl(ifcome2,0) as ifcome2
         ,nvl(ifok2,0) as ifok2
		 ,nvl(ifwork2,0) as ifwork2
         ,nvl(ifcome3,0) as ifcome3
         ,nvl(ifok3,0) as ifok3
		 ,nvl(ifwork3,0) as ifwork3
         ,nvl(ifcome4,0) as ifcome4
         ,nvl(ifok4,0) as ifok4
		 ,nvl(ifwork4,0) as ifwork4
         ,nvl(ifcome5,0) as ifcome5
         ,nvl(ifok5,0) as ifok5
		 ,nvl(ifwork5,0) as ifwork5
		 ,nvl(ifcome6,0) as ifcome6
         ,nvl(ifok6,0) as ifok6
		 ,nvl(ifwork6,0) as ifwork6
		 ,nvl(ifcome7,0) as ifcome7
         ,nvl(ifok7,0) as ifok7
		 ,nvl(ifwork7,0) as ifwork7
from cost_api a 
left join mid b 
on a.d_date = b.d_date
--and a.cat = b.cat 
--and a.platform = b.platform_name
--nd a.price = b.price
--and a.link_type_v1 = b.link_type_v1
--and a.link_type_v2 = b.link_type_v2
--and a.mobile = b.mobile
--and a.pos = b.pos
--and a.cost_id = b.cost_id
and a.ad_id = b.ad_id
)

,result_adid as(
select   d_date
        ,CASE WHEN GROUPING__ID = 7 THEN '0_H5ID'
             WHEN GROUPING__ID = 1 THEN '1_账户'
             WHEN GROUPING__ID = 0 THEN '2_计划'
             else GROUPING__ID
		 END grouptype
        ,cat
		--,link_type_v1
        ,platform_name
        ,pos
		,h5_id
        ,price 
        ,link_type_v2
        ,mobile
        ,agent
        ,cost_id
        ,ad_id		
        ,sum(cost) as cost -- 账面消耗
        ,sum(cost_real) as cost_real --实际消耗
        ,sum(submit_num) as submit_num --提交
        ,sum(payment_num) as payment_num --支付
        ,sum(user_num) as user_num --例子数
        ,sum(wx_num) as wx_num --加微数
        --,sum(collect_num) as collect_num --问卷数
        -- ,sum(pay_user_num) as pay_user_num --购买正价课例子数
        ,sum(pay_num) as pay_num --正价课订单数 ？？用哪个
        ,sum(pay_sum) as pay_sum --正价课GMV
        ,nvl(sum(pay_sum) / sum(cost_real),0) as roi -- roi 
		,nvl(sum(cost) / sum(user_num),0) as cac -- 账面cac		
        ,nvl(sum(cost_real) / sum(user_num),0) as cac_real -- 实际cac
		,nvl(sum(pay_num) / sum(user_num) * 100,0) as conv_rate  --转化率
        ,nvl(sum(wx_num) / sum(user_num) * 100,0) as wx_rate -- 加微率
        ,nvl(sum(wx_active_num) / sum(user_num) * 100,0) as wx_active_rate --主动加微率
        ,nvl(sum(collect_num) / sum(user_num) * 100,0) as collect_rate -- 问卷率
        ,nvl(sum(collect_active_num) / sum(user_num) * 100,0) as collect_active_rate --主动问卷率
        ,nvl(sum(ifcome0) / sum(user_num) * 100,0) ifcome0_rate
        ,nvl(sum(ifok0) / sum(user_num) * 100,0) ifok0_rate
        ,nvl(sum(ifcome1) / sum(user_num) * 100,0) ifcome1_rate
        ,nvl(sum(ifok1) / sum(user_num) * 100,0) ifok1_rate
		,nvl(sum(ifwork1) / sum(user_num) * 100,0) ifwork1_rate
        ,nvl(sum(ifcome2) / sum(user_num) * 100,0) ifcome2_rate
        ,nvl(sum(ifok2) / sum(user_num * 100),0) ifok2_rate
		,nvl(sum(ifwork2) / sum(user_num) * 100,0) ifwork2_rate
        ,nvl(sum(ifcome3) / sum(user_num) * 100,0) ifcome3_rate
        ,nvl(sum(ifok3) / sum(user_num) * 100,0) ifok3_rate
		,nvl(sum(ifwork3) / sum(user_num) * 100,0) ifwork3_rate
        ,nvl(sum(ifcome4) / sum(user_num) * 100,0) ifcome4_rate
        ,nvl(sum(ifok4) / sum(user_num) * 100,0) ifok4_rate
		,nvl(sum(ifwork4) / sum(user_num) * 100,0) ifwork4_rate
        ,nvl(sum(ifcome5) / sum(user_num) * 100,0) ifcome5_rate
        ,nvl(sum(ifok5) / sum(user_num) * 100,0) ifok5_rate
		,nvl(sum(ifwork5) / sum(user_num) * 100,0) ifwork5_rate
		,nvl(sum(ifcome6) / sum(user_num) * 100,0) ifcome6_rate
        ,nvl(sum(ifok6) / sum(user_num) * 100,0) ifok6_rate
		,nvl(sum(ifwork6) / sum(user_num) * 100,0) ifwork6_rate
		,nvl(sum(ifcome7) / sum(user_num) * 100,0) ifcome7_rate
        ,nvl(sum(ifok7) / sum(user_num) * 100,0) ifok7_rate
		,nvl(sum(ifwork7) / sum(user_num) * 100,0) ifwork7_rate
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
		,sum(ifcome6) as ifcome6
        ,sum(ifok6) as ifok6
        ,sum(ifcome7) as ifcome7
        ,sum(ifok7) as ifok7
		,nvl(sum(olduser_num)/sum(user_num)*100,0) as m_olduv_rate-- 老用户例子占比
from r1 
--where cat is not null 
--and cat <> '无'
group by d_date
        ,cat
		--,link_type_v1
        ,platform_name
        ,pos
		,h5_id -- add
        ,price 
        ,link_type_v2
        ,mobile
        ,agent
        ,cost_id
        ,ad_id
grouping sets (
               (d_date, cat,platform_name, pos, h5_id,price,link_type_v2,mobile)
              ,(d_date, cat,platform_name, pos, h5_id,price,link_type_v2,mobile,agent, cost_id)
              ,(d_date, cat,platform_name, pos, h5_id,price,link_type_v2,mobile,agent, cost_id,ad_id)
			  )
			
)

insert OVERWRITE table app.c_app_course_daily_live_dashboard partition(dt = '${datebuf}')
select d_date,grouptype,cat,platform_name,pos,h5_id,price,link_type_v2,mobile
       ,COALESCE(agent,'ALL-汇总') name
       ,COALESCE(cost_id,'ALL-汇总') costid
       ,COALESCE(ad_id,'ALL-汇总') adid
       ,'ALL-汇总'
       ,'ALL-汇总'
       ,cost
       ,cost_real,submit_num,payment_num,user_num,wx_num,pay_num,pay_sum,roi,cac,cac_real
       ,conv_rate,wx_rate,wx_active_rate,collect_rate,collect_active_rate,ifcome0_rate,ifok0_rate,ifcome1_rate,ifok1_rate
       ,ifcome2_rate,ifok2_rate,ifcome3_rate,ifok3_rate
       ,ifcome4_rate,ifok4_rate,ifcome5_rate,ifok5_rate      
       ,m_olduv_rate
from result_adid
where platform_name='抖音' and pos like '%直播%'
    --and link_type_v1!='无'
    --and h5_id!='未知'
    --and d_date>='2024-08-01'
ORDER BY grouptype
        ,cat        
        ,platform_name
        ,pos		
        ,h5_id
		,price
		,link_type_v2
		,mobile
        ,name
        ,costid
        ,adid;


























