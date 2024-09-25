-- tittle
-- 期次 分组类型 
-- 部门 组 销售
-- 账面支出 实际支出
-- 例子数 加微例子数 填问卷例子数 D4订单数 D4GMV D4ROI 正价课例子数 正价课订单数 正价课金额 ROI=正价课金额/实际支出 转化率=正价课订单数/例子数 实际CAC=实际支出/例子数
-- 主动加微率 主动问卷填写率 导学课到课率 导学课完课率 D1-D5到课完课率
-- 主动加微例子数 主动问卷填写例子数 导学课到课例子数 导学课完课例子数 D1-D5到课完课例子数

-- 分组类型:
-- 1_期次
-- 2_期次x部门
-- 3_期次x部门x组
-- 4_期次x部门x组x销售

-- 已按照期次报表兼容人工导入的消耗


set mapred.job.name="c_app_course_period_sales_dashboard#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_period_sales_dashboard
(
    d_date                  STRING  COMMENT '日期',
    goods_name              STRING  COMMENT '期次',
    grouptype               STRING  COMMENT '分组类型',
    department              STRING  COMMENT '部门',
    user_group              STRING  COMMENT '组',
    sales_name              STRING  COMMENT '销售',
    cost                    float   COMMENT '账面消耗(元)',
    cost_real               float   COMMENT '实际消耗(元)',
    user_num                int     COMMENT '例子数(个)',
    wx_num                  int     COMMENT '加微例子数(个)',
    collect_num             int     COMMENT '填问卷例子数(个)',
    pay_num_D4              float   COMMENT 'D4正价课订单数',
    pay_sum_D4              float   COMMENT 'D4正价课GMV',
    pay_num_D5              float   COMMENT 'D5正价课订单数',
    pay_sum_D5              float   COMMENT 'D5正价课GMV',
    pay_num_D6              float   COMMENT 'D6正价课订单数',
    pay_sum_D6              float   COMMENT 'D6正价课GMV',
    roi_D4                  float   COMMENT 'D4ROI',
    roi_D5                  float   COMMENT 'D5ROI',
    roi_D6                  float   COMMENT 'D6ROI',
    pay_user_num            int     COMMENT '购买正价课例子数(个)',
    pay_num                 float   COMMENT '正价课订单数',
    pay_sum                 float   COMMENT '正价课GMV',
    roi                     float   COMMENT 'ROI',
    conv_rate               float   COMMENT '转化率(%)',
    cac                     float   COMMENT 'CAC(元/个)',
    wx_rate                 float   COMMENT '加微率(%)',
    wx_active_rate          float   COMMENT '主动加微率(%)',
    collect_rate            float   COMMENT '问卷率(%)',
    collect_active_rate     float   COMMENT '主动问卷率(%)',
    ifcome0_rate            float   COMMENT '导学课到课率(%)',
    ifok0_rate              float   COMMENT '导学课完课率(%)',
    ifcome1_rate            float   COMMENT 'D1到课率(%)',
    ifok1_rate              float   COMMENT 'D1完课率(%)',
    ifcome2_rate            float   COMMENT 'D2到课率(%)',
    ifok2_rate              float   COMMENT 'D2完课率(%)',
    ifcome3_rate            float   COMMENT 'D3到课率(%)',
    ifok3_rate              float   COMMENT 'D3完课率(%)',
    ifcome4_rate            float   COMMENT 'D4到课率(%)',
    ifok4_rate              float   COMMENT 'D4完课率(%)',
    ifcome5_rate            float   COMMENT 'D5到课率(%)',
    ifok5_rate              float   COMMENT 'D5完课率(%)',
    wx_active_num           int     COMMENT '主动加微例子数(个)',
    collect_active_num      int     COMMENT '主动填问卷例子数(个)',
    ifcome0                 int     COMMENT '导学课到课例子数(个)',
    ifok0                   int     COMMENT '导学课完课例子数(个)',
    ifcome1                 int     COMMENT 'D1到课例子数(个)',
    ifok1                   int     COMMENT 'D1完课例子数(个)',
    ifcome2                 int     COMMENT 'D2到课例子数(个)',
    ifok2                   int     COMMENT 'D2完课例子数(个)',
    ifcome3                 int     COMMENT 'D3到课例子数(个)',
    ifok3                   int     COMMENT 'D3完课例子数(个)',
    ifcome4                 int     COMMENT 'D4到课例子数(个)',
    ifok4                   int     COMMENT 'D4完课例子数(个)',
    ifcome5                 int     COMMENT 'D5到课例子数(个)',
    ifok5                   int     COMMENT 'D5完课例子数(个)',
    permission              STRING  COMMENT '权限用户'
)
    COMMENT '培训主题数仓-销售数据期次报表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_period_sales_dashboard';

set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=8192;
set mapreduce.reduce.memory.mb=8192;



-- 用账户日CAC进行计算
WITH cost AS
(
	SELECT  costid    AS cost_id
	       ,d_date
	       ,SUM(cost) AS cost
               ,sum(cost_real) as cost_real
	FROM da.da_course_daily_cost_by_adid
	WHERE dt = '${datebuf}'
	GROUP BY  costid
	         ,d_date
)
, users as -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
(
       select   *
               ,case   when a.pos = '本地推直播' then '直播一组'
                       when a.pos = '腾讯视频号直播付费流' then '直播二组'
                       when a.pos = '千川直播' then '直播三组'
                 else a.cost_id end as cost_id2
               ,case   when a.pos in ('千川直播','腾讯视频号直播付费流','本地推直播') then concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2))
                 else to_date(a.created_at) end as d_date
       from dw.dwd_xt_user a
       where a.dt = '${datebuf}'
       and to_date(concat('20', substr(a.goods_name, 2, 2), '-', substr(a.goods_name, 4, 2), '-', substr(a.goods_name, 6, 2))) >= '2024-05-01'
       and a.created_at >= '2024-05-01'
       and a.goods_name not like '%测试%'
)
, user_num AS
(
	SELECT  cost_id2
	       ,d_date
	       ,COUNT(*) num
	FROM users
	WHERE dt = '${datebuf}'
	AND member_status = 1
	AND trade_state IN ('SUCCESS', 'PREPARE')
	AND sales_id > 0
        -- and to_date(created_at) >= '2024-07-01'
	GROUP BY cost_id2
	        ,d_date
)
, cac AS
(
	SELECT  a.cost_id
	       ,a.d_date
	       ,nvl(a.cost/b.num,0) AS cac
               ,nvl(a.cost_real/b.num,0) AS cac_real
	FROM cost a
	LEFT JOIN user_num b
	ON a.cost_id = b.cost_id2
        AND a.d_date = b.d_date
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
        and a.price > 0
        AND a.xiaoe_order_type != '开放API导入订单'
        and b.xe_id is not null
        GROUP BY  a.user_id
                 ,a.owner_class
                --  ,b.cat
)
,buycourse_d4 as
( -- 用于计算D4ROI相关数据
        SELECT  a.user_id
	       ,a.owner_class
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
	AND a.resource_type IN (8, 100008)
	AND a.order_state IN (1, 10, 11)
	AND a.price > 0
	AND a.xiaoe_order_type != '开放API导入订单'
	and b.xe_id is not null
)
,user_info as
( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        select   a.member_id
                ,a.cat
                ,a.platform_name
                ,a.h5_id
                ,a.p_source
                ,a.pos
                ,a.mobile
                ,a.price
                ,case when a.link_type_v2 = '新一键' then '新一键授权' else a.link_type_v2 end as link_type_v2
                ,a.created_at
                ,a.wx_rel_status
                ,a.goods_name
                ,a.xe_id
                ,a.ifcollect
                ,a.trade_state
                ,a.member_status
                ,a.sales_id
                ,a.department
                ,a.user_group
                ,split(regexp_replace(trim(a.sales_name),'[0-9]号|[0-9]',''),'（')[0] AS sales_name
                ,a.cost_id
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
                ,if(wx_rel_status in (2,3) and unix_timestamp(a.wx_add_time)-unix_timestamp(a.created_at) <= 300,1,0) wx_active
                ,if(ifcollect = 1 and unix_timestamp(a.collect_time)-unix_timestamp(a.wx_add_time) <= 3600,1,0) collect_active
                ,case   when a.platform_name = '非标' and a.pos not in ('花螺直播','KOL直播','糖豆信息流') then 50
                        when a.pos in ('花螺直播','KOL直播') then 120
                        when a.pos = '糖豆信息流' then 50
                        when a.platform_name = '小糖私域' then 50
                        else nvl(d.cac,0) end as cac
                ,case   when a.platform_name = '非标' and a.pos not in ('花螺直播','KOL直播','糖豆信息流') then 50
                        when a.pos in ('花螺直播','KOL直播') then 120
                        when a.pos = '糖豆信息流' then 50
                        when a.platform_name = '小糖私域' then 50
                        else nvl(d.cac_real,0) end as cac_real
                ,nvl(case when a.goods_name rlike '八段锦|5天训练营' and e.pay_time is not null
				then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 22
                                        ,e.pay_num,0) -- 改为直播结束后30分钟
			  when a.goods_name not rlike '八段锦|5天训练营' and e.pay_time is not null
			  	then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < if(substr(a.goods_name,2,6)>='240903',21.5,21+1/3)
                                        ,e.pay_num,0)
                          when a.goods_name rlike '晨课' and e.pay_time is not null
				then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 8.5
                                        ,e.pay_num,0) -- 0910起有晨课班,时间节点为早上8.30
			ELSE 0 end,0) as pay_num_D4
		,nvl(case when a.goods_name rlike '八段锦|5天训练营' and e.pay_time is not null
				then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 22
                                        ,e.pay_sum,0)
			  when a.goods_name not rlike '八段锦|5天训练营' and e.pay_time is not null
			  	then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < if(substr(a.goods_name,2,6)>='240903',21.5,21+1/3)
                                        ,e.pay_sum,0)
                          when a.goods_name rlike '晨课' and e.pay_time is not null
				then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-3*24) < 8.5
                                        ,e.pay_sum,0) -- 0910起有晨课班,时间节点为早上8.30
			ELSE 0 end,0) as pay_sum_D4

        ,nvl(case when a.goods_name rlike '八段锦|5天训练营' and e.pay_time is not null
				then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-4*24) < 22
                                        ,e.pay_num,0) -- 改为直播结束后30分钟
			  when a.goods_name not rlike '八段锦|5天训练营' and e.pay_time is not null
			  	then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-4*24) < if(substr(a.goods_name,2,6)>='240903',21.5,21+1/3)
                                        ,e.pay_num,0)
                          when a.goods_name rlike '晨课' and e.pay_time is not null
				then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-4*24) < 8.5
                                        ,e.pay_num,0) -- 0910起有晨课班,时间节点为早上8.30
			ELSE 0 end,0) as pay_num_D5
		,nvl(case when a.goods_name rlike '八段锦|5天训练营' and e.pay_time is not null
				then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-4*24) < 22
                                        ,e.pay_sum,0)
			  when a.goods_name not rlike '八段锦|5天训练营' and e.pay_time is not null
			  	then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-4*24) < if(substr(a.goods_name,2,6)>='240903',21.5,21+1/3)
                                        ,e.pay_sum,0)
                          when a.goods_name rlike '晨课' and e.pay_time is not null
				then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-4*24) < 8.5
                                        ,e.pay_sum,0) -- 0910起有晨课班,时间节点为早上8.30
			ELSE 0 end,0) as pay_sum_D5


                ,nvl(case when a.goods_name rlike '八段锦|5天训练营' and e.pay_time is not null
				then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-5*24) < 22
                                        ,e.pay_num,0) -- 改为直播结束后30分钟
			  when a.goods_name not rlike '八段锦|5天训练营' and e.pay_time is not null
			  	then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-5*24) < if(substr(a.goods_name,2,6)>='240903',21.5,21+1/3)
                                        ,e.pay_num,0)
                          when a.goods_name rlike '晨课' and e.pay_time is not null
				then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-5*24) < 8.5
                                        ,e.pay_num,0) -- 0910起有晨课班,时间节点为早上8.30
			ELSE 0 end,0) as pay_num_D6
		,nvl(case when a.goods_name rlike '八段锦|5天训练营' and e.pay_time is not null
				then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-5*24) < 22
                                        ,e.pay_sum,0)
			  when a.goods_name not rlike '八段锦|5天训练营' and e.pay_time is not null
			  	then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-5*24) < if(substr(a.goods_name,2,6)>='240903',21.5,21+1/3)
                                        ,e.pay_sum,0)
                          when a.goods_name rlike '晨课' and e.pay_time is not null
				then if(e.pay_time > to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))
                                        and ((to_unix_timestamp(e.pay_time)-to_unix_timestamp(to_date(concat_ws('-',concat('20',substr(a.goods_name,2,2)),substr(a.goods_name,4,2),substr(a.goods_name,6,2)))))/3600-5*24) < 8.5
                                        ,e.pay_sum,0) -- 0910起有晨课班,时间节点为早上8.30
			ELSE 0 end,0) as pay_sum_D6


        from users a
        left join buycourse b -- 最终转化数据
        on a.xe_id = b.user_id
        and a.special_id = b.owner_class
        -- and a.cat = b.cat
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
         ) c -- 上课数据
        on c.id = a.member_id
        and c.goods_id = a.special_id
        left join cac d -- 消耗数据
        on d.cost_id = a.cost_id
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
,mid as
( -- 按期次+投放属性聚合用户
        select   to_date(created_at) as d_date
                ,goods_name
                ,department
                ,user_group
                ,sales_name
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


                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,pay_num_D5,0)) as pay_num_D5 -- D5正价课订单数
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,pay_sum_D5,0)) as pay_sum_D5 -- D5正价课GMV
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,pay_num_D6,0)) as pay_num_D6 -- D6正价课订单数
                ,sum(if(member_status = 1 and trade_state in ('SUCCESS','PREPARE') and sales_id > 0,pay_sum_D6,0)) as pay_sum_D6 -- D6正价课GMV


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
                ,goods_name
                ,department
                ,user_group
                ,sales_name
)

, r1 as
(
        select   '${datebuf}' as d_date
                ,goods_name
                ,case GROUPING__ID
                when 7 then '1_期次'
                when 3 then '2_期次x部门'
                when 1 then '3_期次x部门x组'
                when 0 then '4_期次x部门x组x销售'
                end as grouptype
                -- ,GROUPING__ID
                ,nvl(department,'ALL-汇总') as department
                ,nvl(user_group,'ALL-汇总') as user_group
                ,nvl(sales_name,'ALL-汇总') as sales_name
                ,sum(cost) as cost
                ,sum(cost_real) as cost_real
                ,sum(user_num) as user_num
                ,sum(wx_num) as wx_num
                ,sum(collect_num) as collect_num
                ,sum(pay_num_D4) as pay_num_D4
                ,sum(pay_sum_D4) as pay_sum_D4
                ,sum(pay_num_D5) as pay_num_D5
                ,sum(pay_sum_D5) as pay_sum_D5
                ,sum(pay_num_D6) as pay_num_D6
                ,sum(pay_sum_D6) as pay_sum_D6
                ,nvl(sum(pay_sum_D4) / sum(cost_real),0) as roi_D4
                ,nvl(sum(pay_sum_D5) / sum(cost_real),0) as roi_D5
                ,nvl(sum(pay_sum_D6) / sum(cost_real),0) as roi_D6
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
                ,nvl(sum(ifok2) / sum(user_num) * 100,0) ifok2_rate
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
        from mid
        group by goods_name
                ,department
                ,user_group
                ,sales_name
        grouping sets (
                (goods_name)
                ,(goods_name,department)
                ,(goods_name,department,user_group)
                ,(goods_name,department,user_group,sales_name)
                )
)


insert OVERWRITE table app.c_app_course_period_sales_dashboard partition(dt = '${datebuf}')
select  r1.*
        ,concat(
                'yinky@tangdou.com,wangjiao@tangdou.com,wangdonglei@tangdou.com,zhengm@tangdou.com,tangwenqi@tangdou.com,wangying1@tangdou.com,liyifei@tangdou.com,'
                ,case when department = '销售一部' then 'chenghr@tangdou.com'
                      when department = '销售二部' then 'wangzy@tangdou.com'
                      when department = '销售三部' then 'zhangyonggui@tangdou.com'
                 else '' end
        ) as permission
from r1
;