set mapred.job.name="c_app_course_period_live_dashboard#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_period_live_dashboard
(
    d_date                      string  comment '日期',
    grouptype                   string  comment '分组',
    goods_name                  string  comment '期次',
    cat                         string  comment '品类',
	platform_name               string  comment '渠道',
	pos                         string  comment '版位',
	h5_id                       string  comment 'H5ID',
	price                       string  comment '价格',
    link_type_v2                string  comment '链路类型(新)',
	mobile                      string  comment '收集手机号',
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
	pay_num_D4                  float   comment 'D4正价课订单数',
    pay_sum_D4                  float   comment 'D4正价课GMV',
    roi_D4                      float   comment 'D4ROI',
    pay_num                     float   comment '正价课订单数(个)',
    pay_sum                     float   comment '正价课GMV(元)',
    roi                         float   comment 'ROI=正价课GMV/实际支出',
    cac                         float   comment '账面CAC',
    cac_real                    float   comment '实际CAC',  
    conv_rate                   float   comment '转化率=正价课订单数/例子数(%)',       
    wx_rate                 float   comment '加微率=加微例子数/例子数(%)',
    wx_active_rate          float   comment '主动加微率=主动加微例子数/例子数(%)',
    collect_rate                float   comment '问卷率=填问卷例子数/例子数(%)',
	collect_active_rate     float   comment '主动问卷率=主动填问卷例子数/例子数(%)',
    d0_come_rate                float   comment '导学课到课率(%)',
    d0_ok_rate                  float   comment '导学课完课率(%)',
    d1_come_rate                float   comment 'D1到课率(%)',
    d1_ok_rate                  float   comment 'D1完课率(%)',    
    d2_come_rate                float   comment 'D2到课率(%)',
    d2_ok_rate                  float   comment 'D2完课率(%)',   
    d3_come_rate                float   comment 'D3到课率(%)',
    d3_ok_rate                  float   comment 'D3完课率(%)',    
    d4_come_rate                float   comment 'D4到课率(%)',
    d4_ok_rate                  float   comment 'D4完课率(%)',    
    d5_come_rate                float   comment 'D5到课率(%)',
    d5_ok_rate                  float   comment 'D5完课率(%)',      
    m_olduv_rate                float   comment '老用户例子占比(%)'  
)
    COMMENT '培训主题数仓-直播分期次报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_period_live_dashboard';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;


--改用账户日CAC进行计算
WITH cost AS
(
	SELECT  costid    AS cost_id
		   ,adid           AS ad_id
		   --,sucaiid        AS sucai_id
		   ,CONCAT_WS('-',split(advertiser_name,'-')[1],split(advertiser_name,'-')[2],split(advertiser_name,'-')[3],split(advertiser_name,'-')[4]) as agent
	       ,d_date
	       ,SUM(cost) AS cost
               ,sum(cost_real) as cost_real
	FROM da.da_course_daily_cost_by_adid
	WHERE dt = '${datebuf}'
	GROUP BY  costid
			 ,adid
			 --,sucaiid
			 ,advertiser_name
	         ,d_date
) , user_num AS
(
	SELECT  cost_id
	       ,ad_id
	       ,to_date(created_at) AS d_date
	       ,COUNT(*) num
	FROM dw.dwd_xt_user
	WHERE dt = '${datebuf}'
	AND member_status = 1
	AND trade_state IN ('SUCCESS', 'PREPARE')
	AND sales_id > 0
        -- and to_date(created_at) >= '2024-07-01'
	GROUP BY  cost_id
			 ,ad_id
		     --,sucai_id
	         ,to_date(created_at)
) , cac AS
(
	SELECT  a.cost_id
		   ,a.agent
		   ,a.ad_id
	       ,a.d_date
	       ,nvl(a.cost/b.num,0) AS cac
           ,nvl(a.cost_real/b.num,0) AS cac_real
	FROM cost a
	LEFT JOIN user_num b
	ON a.cost_id = b.cost_id AND a.ad_id = b.ad_id AND a.d_date = b.d_date
)
, buycourse as 
( -- 用户+归属期次对应的订单数和金额，不考虑退费
        SELECT   a.user_id
                ,a.owner_class
                --,b.cat
                ,min(a.pay_time) pay_time -- 如果同一期支付多次 只取首次支付成功时间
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
		and b.xe_id is not null
        GROUP BY  a.user_id
                 ,a.owner_class
                 --,b.cat
)
,buycourse_d4 as 
( -- 用于计算D4ROI相关数据
        SELECT  a.user_id
	       ,a.owner_class
	    --    ,b.cat -- 不使用自定义的品类，只使用用户小鹅通id+专栏id
	       ,a.pay_time 
	       ,b.pay_num 
	       ,b.pay_sum 
               ,ROW_NUMBER() over(partition by a.user_id,a.owner_class order by a.pay_time asc) as rnum  -- 如果同一期支付多次 只取首次支付成功时间
	FROM dw.tdlive_xiaoe_order_dt a
        JOIN
	(
		SELECT  xe_id
		       ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN '太极'
		             WHEN trim(goods_name) LIKE '%唤活养生%' THEN '养生'
		             WHEN trim(goods_name) LIKE '%瑜伽%' THEN '瑜伽'
		             WHEN trim(goods_name) rlike '(系统课|试学课)$|形韵课' THEN '古典舞' END AS cat
		       ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN if(trim(goods_name) LIKE '%21天%',0.5,1.0)
		             WHEN trim(goods_name) LIKE '%唤活养生%' THEN 1.0
		             WHEN trim(goods_name) LIKE '%瑜伽%' THEN 1.0
		             WHEN trim(goods_name) rlike '系统课$|形韵课' THEN 1.0
		             WHEN trim(goods_name) rlike '试学课$' THEN 0.25  ELSE 0.0 END  AS pay_num
		       ,CASE WHEN trim(goods_name) LIKE '%筑基%' THEN if(trim(goods_name) LIKE '%21天%',999,1980)
		             WHEN trim(goods_name) rlike '唤活养生|形韵课|瑜伽' THEN 1980
		             WHEN trim(goods_name) rlike '系统课$' THEN 3980
		             WHEN trim(goods_name) rlike '试学课$' THEN 999  ELSE 0 END     AS pay_sum
		FROM dw.tdlive_xiaoe_special
		WHERE goods_name not rlike '测试|定金|占座|老学员|回放'
		AND goods_name rlike '筑基'
		AND price_high > 19900 
	) b
	ON a.resource_id = b.xe_id
	WHERE a.dt = '${datebuf}'
	AND to_date(a.pay_time) <= '${datebuf}'
	-- AND to_date(a.pay_time) >= '2024-07-01'
	AND a.resource_type IN (8, 100008)
	AND a.order_state IN (1, 10, 11)
	AND a.price > 0
	AND a.xiaoe_order_type != '开放API导入订单' 
	and b.xe_id is not null
)
, user_info as 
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
			,d.agent
            ,a.ad_id        
            --,a.sucai_id     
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
			,nvl(d.cac ,0) cac 
            ,nvl(d.cac_real,0) cac_real			
			, NVL(CASE
               -- 24.09.29更新，从0930期开始接下来要跑的“线上训练营”的版本d4是7点55上课，9点57下课哈
               WHEN a.goods_name RLIKE '线上训练营' AND SUBSTR(a.goods_name, 2, 6) >= '240930' AND
                    e.pay_time IS NOT NULL
                   THEN IF(e.pay_time >
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) -
                                    3 * 24 * 3600) < 79020
                   , e.pay_num, 0) -- 9点57后30分钟，24.10.16张远要求，改成921点57分
               WHEN a.goods_name RLIKE '八段锦|5天训练营' AND e.pay_time IS NOT NULL
                   THEN IF(e.pay_time >
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                    3 * 24) < 21.5
                   , e.pay_num, 0) -- 改为直播结束后30分钟
               WHEN a.goods_name NOT RLIKE '八段锦|5天训练营' AND e.pay_time IS NOT NULL
                   THEN IF(e.pay_time >
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                    3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 20 + 5 / 6)
                   , e.pay_num, 0)
               WHEN a.goods_name RLIKE '晨课' AND e.pay_time IS NOT NULL
                   THEN IF(e.pay_time >
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                    3 * 24) < 8.5
                   , e.pay_num, 0) -- 0910起有晨课班,时间节点为早上8.30
               ELSE 0 END, 0) AS pay_num_D4
		,NVL(CASE
               WHEN a.goods_name RLIKE '线上训练营' AND SUBSTR(a.goods_name, 2, 6) >= '240930' AND
                    e.pay_time IS NOT NULL
                   THEN IF(e.pay_time >
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) -
                                    3 * 24 * 3600) < 79020
                   , e.pay_sum, 0) -- 9点57后30分钟，24.10.16张远要求，改成921点57分
               WHEN a.goods_name RLIKE '八段锦|5天训练营' AND e.pay_time IS NOT NULL
                   THEN IF(e.pay_time >
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                    3 * 24) < 21.5
                   , e.pay_sum, 0)
               WHEN a.goods_name NOT RLIKE '八段锦|5天训练营' AND e.pay_time IS NOT NULL
                   THEN IF(e.pay_time >
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                    3 * 24) < IF(SUBSTR(a.goods_name, 2, 6) >= '240903', 21, 21 + 5 / 6)
                   , e.pay_sum, 0)
               WHEN a.goods_name RLIKE '晨课' AND e.pay_time IS NOT NULL
                   THEN IF(e.pay_time >
                           TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)), SUBSTR(a.goods_name, 4, 2),
                                             SUBSTR(a.goods_name, 6, 2)))
                               AND ((TO_UNIX_TIMESTAMP(e.pay_time) -
                                     TO_UNIX_TIMESTAMP(TO_DATE(CONCAT_WS('-', CONCAT('20', SUBSTR(a.goods_name, 2, 2)),
                                                                         SUBSTR(a.goods_name, 4, 2),
                                                                         SUBSTR(a.goods_name, 6, 2))))) / 3600 -
                                    3 * 24) < 8.5
                   , e.pay_sum, 0) -- 0910起有晨课班,时间节点为早上8.30
               ELSE 0 END, 0) AS pay_sum_D4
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
	left join cac d 
    on d.cost_id = a.cost_id AND d.ad_id = a.ad_id
    and d.d_date = to_date(a.created_at)
	left join (
                select * 
                from buycourse_d4
                where rnum = 1
         ) e -- d4转化数据
    on a.xe_id = e.user_id
    and a.special_id = e.owner_class
    where a.dt = '${datebuf}'
    and to_date(concat('20', substr(a.goods_name, 2, 2), '-', substr(a.goods_name, 4, 2), '-', substr(a.goods_name, 6, 2))) >= '2024-05-01'
    and a.created_at >= '2024-05-01'
    and a.goods_name not like '%测试%'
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
( -- 按期次+投放属性聚合用户
    select   to_date(created_at) as d_date
            ,cat
            --,platform
            ,platform_name
            ,price
            ,link_type_v1
            ,link_type_v2
            ,mobile
            ,pos
			,h5_id -- 多了h5_id
            ,nvl(agent,'') as agent
			,concat('id_',COALESCE(cost_id,'other')) as cost_id	  
			,concat('id_',COALESCE(ad_id,'other')) as ad_id
			--,sucai_id
			       ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,cac,0)) as cost
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,cac_real,0)) as cost_real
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
			,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,pay_num_D4,0)) as pay_num_D4 -- 正价课订单数
            ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,pay_sum_D4,0)) as pay_sum_D4 -- 正价课GMV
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
			,goods_name
    from user_info
	left join olduser
	on user_info.member_id = olduser.oldid
    group by to_date(created_at)
			,goods_name
            ,cat            
            ,platform_name
            ,price
            ,link_type_v1
            ,link_type_v2
            ,mobile
            ,pos
			,h5_id -- 多了h5_id
            ,cost_id
			,agent
            ,ad_id 
)
,result_adid as(
select   '${datebuf}' as d_date
        ,case GROUPING__ID
            when 7 then '0_H5ID'
            when 1 then '1_账户'
            when 0 then '2_计划'            
        end as grouptype
		,goods_name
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
		,'ALL-汇总' sucai_id
		,'ALL-汇总' sucai_name		
        ,sum(cost) as cost -- 账面消耗
        ,sum(cost_real) as cost_real --实际消耗
        ,sum(submit_num) as submit_num --提交
        ,sum(payment_num) as payment_num --支付
        ,sum(user_num) as user_num --例子数
        ,sum(wx_num) as wx_num --加微数		
        --,sum(collect_num) as collect_num --问卷数
        -- ,sum(pay_user_num) as pay_user_num --购买正价课例子数
		,sum(pay_num_D4) as pay_num_D4
        ,sum(pay_sum_D4) as pay_sum_D4
        ,nvl(sum(pay_sum_D4) / sum(cost_real),0) as roi_D4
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
from mid
group by goods_name
		,cat		
        ,platform_name
        ,pos
        ,h5_id
		,price
		,link_type_v2
		,mobile
        ,agent
        ,cost_id
		,ad_id
grouping sets (
             (goods_name,cat,platform_name,pos,h5_id,price,link_type_v2,mobile) --7
            ,(goods_name,cat,platform_name,pos,h5_id,price,link_type_v2,mobile,agent,cost_id) --1
            ,(goods_name,cat,platform_name,pos,h5_id,price,link_type_v2,mobile,agent,cost_id,ad_id)      --0     
            )
)

insert OVERWRITE table app.c_app_course_period_live_dashboard partition(dt = '${datebuf}')
select d_date,grouptype,goods_name,cat,platform_name,pos,h5_id,price,link_type_v2,mobile
,COALESCE(agent,'ALL-汇总') name
,COALESCE(cost_id,'ALL-汇总') costid
,COALESCE(ad_id,'ALL-汇总') adid
,sucai_id,sucai_name,
cost,cost_real,submit_num,payment_num,user_num,wx_num,pay_num_D4,pay_sum_D4,
roi_D4,pay_num,pay_sum,roi,cac,cac_real,conv_rate,wx_rate,wx_active_rate,collect_rate,collect_active_rate,ifcome0_rate,ifok0_rate,ifcome1_rate,ifok1_rate,ifcome2_rate,ifok2_rate,ifcome3_rate,ifok3_rate,ifcome4_rate,ifok4_rate,ifcome5_rate,ifok5_rate,
m_olduv_rate
from result_adid
where platform_name='抖音' and pos like '%直播%'

