set mapred.job.name="da_course_daily_cost_by_adid#${datebuf}";
use da;
CREATE EXTERNAL TABLE IF NOT EXISTS da.da_course_daily_cost_by_adid
(
     d_date              string comment '投放日期'
    ,cat                string comment '品类'
    ,platform           string comment '渠道'
    ,price              string comment '价格'
    ,mobile             string comment '是否收集手机号'
    ,link_type_v1       string comment '链路类型(旧)'
    ,link_type_v2       string comment '链路类型(新)'
    ,pos                string comment '版位'
    ,name               string comment '代理名称'
    ,advertiser_name    string comment '账户名称'
    ,costid             string comment '账户id'
    ,adid               string comment '计划id'
    ,type               string comment '投放类型'
    ,cost               float comment '账面消耗'
    ,cost_real          float comment '实际消耗'
    ,show_cnt           int comment '曝光量pv'
    ,click_cnt          int comment '点击量pv'
    ,pay_cnt            int comment '付费(支付1元)量pv'
    ,convert_cnt        int comment '转化(加微)量pv'
)
    COMMENT '培训主题数仓-投放属性-计划id粒度消耗数据'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/da/da_course_daily_cost_by_adid';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;



set hive.execution.engine=tez;

WITH base AS
(
	SELECT  t1.cdate              AS dt
	       ,t2.d_cat              AS cat
	       ,t2.d_platform         AS platform
	       ,t2.price              AS price
	       ,t2.collect_phone_type AS mobile
	       ,t2.link_type_v1
           ,t2.link_type_v2
	       ,t2.d_pos              AS pos
	       ,t2.operation_agent    AS name
	       ,t1.advertiser_id      AS costid
	       ,t1.promotion_id       AS adid
	       ,t1.cost
	       ,t1.show_cnt           AS dv
	       ,t1.click_cnt          AS ck
	       ,t2.ad_method          AS type
	       ,t2.full_version_name  AS advertiser_name
	       ,pay_count             AS pay_count
	       ,convert_cnt           AS convert_cnt
	FROM
	(
		SELECT  cdate --抓取日期
		       ,platform --渠道
		       ,advertiser_id --账户id
		       ,promotion_id --计划id
		       ,cost --账户消耗
		       ,show_cnt --曝光pv
		       ,click_cnt --点击pv
		       ,pay_count --付费(支付1元)pv
		       ,convert_cnt --转化(加微)pv
		FROM dw.hd2016_marketing_report --api抓取的原始数据
		-- WHERE cdate <= '${datebuf}' --20240821改为单dt内记录所有数据 -- 兼容导入数据
	) t1
	LEFT JOIN
	(
		SELECT  cost_id -- 账户id
		       ,d_cat -- 品类
		       ,d_platform -- 渠道
		       ,price -- 价格
		       ,collect_phone_type -- 手机手机号类型
		       ,concat(nvl(price, ''), nvl(collect_phone_type, '')) as link_type_v1 -- 链路类型(旧)
               ,d_linktype as link_type_v2
		       ,d_pos -- 版位
		       ,operation_agent -- 代理
		       ,ad_method -- 自投/代投
		       ,full_version_name -- 完整名称
		FROM
		(
			SELECT  *
			       ,ROW_NUMBER() over(PARTITION BY cost_id ORDER BY  updated_at DESC) AS rnum
			FROM dw.tdlive_dim_place_costname
			WHERE dt = date_sub(current_date,1)
		) tmp
		WHERE rnum = 1
	) t2
	ON t1.advertiser_id = t2.cost_id
)

INSERT OVERWRITE table da.da_course_daily_cost_by_adid PARTITION(dt = '${datebuf}')
SELECT  dt
       ,cat
       ,platform
       ,price
       ,mobile
       ,link_type_v1
       ,link_type_v2
       ,pos
       ,name
       ,advertiser_name
       ,costid
       ,adid
       ,type
       ,cost
       ,case
       -- 20240222调整
        WHEN costid = '30999549'
            THEN 0 --20240527快手该账户实际消耗为0
        WHEN platform = '抖音' AND pos = '头条信息流' AND costid IN ('1780084400875661','1783239915216971')
            THEN if(dt <= '2024-02-29',nvl(cost,0) / (1 + 0.02),nvl(cost,0) / (1 + 0.045))
        WHEN platform = '抖音' AND type = '自投'
            THEN CASE WHEN dt < '2024-01-01' THEN nvl(cost,0) / (1 + 0.07)
                      else CASE WHEN nvl(cat,'') = '太极' AND (name LIKE '%创彩%' OR name LIKE '%迈科%')
                                    THEN nvl(cost,0) / (1 + 0.02)
       --20240513新增
                                WHEN name LIKE '%创研%'
                                    THEN nvl(cost,0) / (1 + 0.045)
                                else nvl(cost,0) / (1 + 0.06)
                                end
                      end
       --20240308调整
        WHEN platform = '腾讯' AND type = '代投' AND name LIKE '%京雅%'
            THEN nvl(cost,0) / (1 + 0.04)
        WHEN platform = '腾讯' AND type = '自投' AND name LIKE '%京雅%'
            THEN nvl(cost,0) / (1 + 0.05)
        WHEN platform = '抖音' AND type = '代投' AND name LIKE '%万韬%'
            THEN nvl(cost,0) / (1 + 0.03) --20240522新增 代投新代理
        WHEN platform = '抖音' AND type = '代投'
            THEN if(dt < '2024-01-01',nvl(cost,0) / (1 + 0.03),nvl(cost,0) / (1 + 0.02))
        WHEN platform = '腾讯' AND type = '自投'
            THEN CASE WHEN dt < '2023-09-10'
                        THEN nvl(cost,0) / (1 + 0.12)
                      WHEN dt < '2024-06-01'
                        THEN nvl(cost,0) / (1 + 0.1)
                    else nvl(cost,0) / (1 + 0.08)
                    end --20240627腾讯自投返点自240601起改为8%(不含京雅自投，京雅只提供素材不开户)
        WHEN platform = '腾讯' AND type = '代投'
            THEN if(dt < '2023-09-10',nvl(cost,0) / (1 + 0.06),if(dt < '2024-01-01',nvl(cost,0) / (1 + 0.05),nvl(cost,0) / (1 + 0.04)))
        WHEN platform = '快手' AND type = '自投'
            THEN if(dt < '2024-01-01',nvl(cost,0) / (1 + 0.1),nvl(cost,0) / (1 + 0.08))
        WHEN platform = '快手' AND type = '代投'
            THEN if(dt < '2023-11-07',nvl(cost,0) / (1 + 0.06),if(dt < '2024-01-01',nvl(cost,0) / (1 + 0.05),nvl(cost,0) / (1 + 0.02)))
        WHEN platform = '百度' AND pos = '百度信息流' AND name LIKE '%新慧%'
            THEN nvl(cost,0) / (1 + 0.45) --20231110调整
        WHEN platform = '百度' AND pos = '百度搜索' AND name LIKE '%新慧%'
            THEN nvl(cost,0) / (1 + 0.2)
        WHEN platform = '百度' AND pos = '百度信息流' AND name LIKE '%君子%'
            THEN nvl(cost,0) / (1 + 0.45) --20231213调整
        WHEN platform = '百度' AND pos = '百度搜索' AND name LIKE '%君子%'
            THEN nvl(cost,0) / (1 + 0.2)
        WHEN platform = '百度' AND pos = '百度信息流' AND name LIKE '%海河%'
            THEN nvl(cost,0) / (1 + 0.5)
        WHEN platform = '百度' AND pos = '百度搜索' AND name LIKE '%海河%'
            THEN nvl(cost,0) / (1 + 0.3)
        WHEN platform = '百度' AND pos = '百度信息流' AND name LIKE '%一周%'
            THEN nvl(cost,0) / (1 + 0.5)
        WHEN platform = '百度' AND pos = '百度搜索' AND name LIKE '%一周%'
            THEN nvl(cost,0) / (1 + 0.3)
        WHEN platform = '百度' AND pos = '百度信息流' AND name LIKE '%鑫鼎润宏%'
            THEN nvl(cost,0) / (1 + 0.5) --20240105调整
        WHEN platform = '百度' AND pos = '百度搜索' AND name LIKE '%鑫鼎润宏%'
            THEN nvl(cost,0) / (1 + 0.3)
        WHEN platform = '百度' AND pos = '百度信息流' AND name LIKE '%星选%'
            THEN nvl(cost,0) / (1 + 0.45) --20240122调整
        WHEN platform = '百度' AND pos = '百度搜索' AND name LIKE '%星选%'
            THEN nvl(cost,0) / (1 + 0.2)
        WHEN platform = '百度' AND pos = '百度信息流' AND name LIKE '%赢宝%'
            THEN nvl(cost,0) / (1 + 0.45) --20240123调整
        WHEN platform = '百度' AND pos = '百度搜索' AND name LIKE '%赢宝%'
            THEN nvl(cost,0) / (1 + 0.2)
        WHEN platform = '百度' AND pos = '百度信息流' AND name LIKE '%掌聚%'
            THEN nvl(cost,0) / (1 + 0.5) --20240223调整
        WHEN platform = '百度' AND pos = '百度搜索' AND name LIKE '%掌聚%'
            THEN nvl(cost,0) / (1 + 0.25)
        WHEN platform = '百度' AND pos = '百度信息流' AND name LIKE '%原生泸州%'
            THEN nvl(cost,0) / (1 + 0.5) --20240313调整
        WHEN platform = '百度' AND pos = '百度信息流' AND (name LIKE '%聚胜%' OR name LIKE '%优矩%')
            THEN CASE WHEN type = '代投'
                        THEN nvl(cost,0) / (1 + 0.35)
                      WHEN type = '自投'
                        THEN nvl(cost,0) / (1 + 0.41)
                      end
        WHEN platform = '百度' AND pos = '百度搜索' AND (name LIKE '%聚胜%' OR name LIKE '%优矩%')
            THEN CASE WHEN type = '代投'
                        THEN nvl(cost,0) / (1 + 0.26)
                      WHEN type = '自投'
                        THEN nvl(cost,0) / (1 + 0.32)
                      end
        WHEN platform = '百度' AND pos = '百度信息流'
            THEN nvl(cost,0) / (1 + 0.4)
        WHEN platform = '百度' AND pos = '百度搜索'
            THEN nvl(cost,0) / (1 + 0.25)
        WHEN platform = '百度' AND pos = '百度直播付费流'
            THEN nvl(cost,0) / (1 + 0.35)
        WHEN platform IN ('oppp','vivo') AND type = '代投'
            THEN nvl(cost,0) / (1 + 0.12)
        WHEN platform = '喜马拉雅' AND type = '代投'
            THEN nvl(cost,0) / (1 + 0.12) ---20240328 喜马拉雅渠道可以抓取到消耗，新增对应的渠道以及版位以及返点定义
        when platform = '腾讯公众号关注' and type = '自投' 
            then nvl(cost,0) / (1 + 0.03)
        when platform = '腾讯公众号关注' and type = '代投' 
            then nvl(cost,0) / (1 + 0.08) -- 20240813 新增腾讯公众号关注的返点
        else nvl(cost,0)
        end as cost_real
       ,dv
       ,ck
       ,pay_count
       ,convert_cnt
from base
;

