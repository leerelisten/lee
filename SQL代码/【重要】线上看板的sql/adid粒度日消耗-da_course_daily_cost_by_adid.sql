SET mapred.job.name="da_course_daily_cost_by_adid#${datebuf}";
USE da;
CREATE EXTERNAL TABLE IF NOT EXISTS da.da_course_daily_cost_by_adid
(
    d_date          string COMMENT '投放日期',
    cat             string COMMENT '品类',
    platform        string COMMENT '渠道',
    price           string COMMENT '价格',
    mobile          string COMMENT '是否收集手机号',
    link_type_v1    string COMMENT '链路类型(旧)',
    link_type_v2    string COMMENT '链路类型(新)',
    pos             string COMMENT '版位',
    name            string COMMENT '代理名称',
    advertiser_name string COMMENT '账户名称',
    costid          string COMMENT '账户id',
    adid            string COMMENT '计划id',
    type            string COMMENT '投放类型',
    cost            float COMMENT '账面消耗',
    cost_real       float COMMENT '实际消耗',
    show_cnt        int COMMENT '曝光量pv',
    click_cnt       int COMMENT '点击量pv',
    pay_cnt         int COMMENT '付费(支付1元)量pv',
    convert_cnt     int COMMENT '转化(加微)量pv'
)
    COMMENT '培训主题数仓-投放属性-计划id粒度消耗数据'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/da/da_course_daily_cost_by_adid';


SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=2048;
SET mapreduce.reduce.memory.mb=2048;



SET hive.execution.engine=tez;

WITH base AS
(
    SELECT t1.cdate              AS dt
         , t2.d_cat              AS cat
         , t2.d_platform         AS platform
         , t2.price              AS price
         , t2.collect_phone_type AS mobile
         , t2.link_type_v1
         , t2.link_type_v2
         , t2.d_pos              AS pos
         , t2.open_agent         as open_agent
         , t2.operation_agent    AS operation_agent
         , t2.material_agent     as material_agent
         , t1.advertiser_id      AS costid
         , t1.promotion_id       AS adid
         , t1.cost
         , t1.show_cnt           AS dv
         , t1.click_cnt          AS ck
         , t2.ad_method          AS type
         , t2.full_version_name  AS advertiser_name
         , pay_count             AS pay_count
         , convert_cnt           AS convert_cnt
         , douyin_type
    FROM (
            SELECT cdate         --抓取日期
                 , platform      --渠道
                 , advertiser_id --账户id
                 , promotion_id  --计划id
                 , cost          --账户消耗
                 , show_cnt      --曝光pv
                 , click_cnt     --点击pv
                 , pay_count     --付费(支付1元)pv
                 , convert_cnt   --转化(加微)pv
            FROM dw.hd2016_marketing_report --api抓取的原始数据
               -- WHERE cdate <= '${datebuf}' --20240821改为单dt内记录所有数据 -- 兼容导入数据
        ) t1
    LEFT JOIN
        (
            SELECT cost_id                                                             -- 账户id
                 , d_cat                                                               -- 品类
                 , d_platform                                                          -- 渠道
                 , price                                                               -- 价格
                 , collect_phone_type                                                  -- 手机手机号类型
                 , CONCAT(NVL(price, ''), NVL(collect_phone_type, '')) AS link_type_v1 -- 链路类型(旧)
                 , d_linktype                                          AS link_type_v2
                 , d_pos                                                               -- 版位
                 , open_agent                                                          -- 开户代理
                 , operation_agent                                                     -- 运营代理
                 , material_agent                                                      -- 素材代理
                 , ad_method                                                           -- 自投/代投
                 , full_version_name                                                   -- 完整名称
                 , case when cost_id in (
                                         '1799179576207372'
                                        ,'1803724956425216'
                                        ,'1803724878692378'
                                        ,'1803724959689737'
                                        ,'1794472206435465'
                                        )
                            then '二类'
                        when cost_id in (
                                         '1795114277996554'
                                        ,'1795114277379083'
                                        ,'1806789238119435'
                                        ,'1795114278640843'
                                        ,'1810685219322185'
                                        ,'1803725151340634'
                                        ,'1803724874328169'
                                        ,'1797548340880409'
                                        ,'1797548342292778'
                                        ,'1797548338466889'
                                        ,'1797547967001705'
                                        ,'1796114459052043'
                                        ,'1797548147688457'
                                        ,'1796114459692458'
                                        ,'1796114458422619'
                                        ,'1797548148352026'
                                        ,'1800360014353481'
                                        ,'1801820706806851'
                                        ,'1777359559985165'
                                        ,'1801820707617963'
                                        ,'1797547967634441'
                                        ,'1797547969714250'
                                        ,'1801078692791371'
                                        ,'1797548054474859'
                                        ,'1797548147012681'
                                        ,'1797548151372827'
                                        ,'1797548050126858'
                                        ,'1797548052104281'
                                        ,'1797548246566921'
                                        ,'1801820631257290'
                                        ,'1797547969011728'
                                        ,'1797548052759563'
                                        ,'1801078671356970'
                                        ,'1797548247927978'
                                        ,'1787592702212160'
                                        ,'1797548050773066'
                                        ,'1797548149683204'
                                        ,'1797548248638475'
                                        ,'1797548049496076'
                                        ,'1797548053759081'
                                        ,'1797548344045580'
                                        ,'1797548345402457'
                                        )
                            then '六类'
                        else '其他'
                        end  as douyin_type
            FROM (
                    SELECT *
                       , ROW_NUMBER() OVER (PARTITION BY cost_id ORDER BY updated_at DESC) AS rnum
                    FROM dw.tdlive_dim_place_costname
                    WHERE dt = DATE_SUB(CURRENT_DATE, 1)
                    ) tmp
            WHERE rnum = 1
        ) t2
    ON t1.advertiser_id = t2.cost_id
)

INSERT OVERWRITE TABLE da.da_course_daily_cost_by_adid PARTITION ( dt = '${datebuf}' )
SELECT dt
     , cat
     , platform
     , price
     , mobile
     , link_type_v1
     , link_type_v2
     , pos
     , operation_agent
     , advertiser_name
     , costid
     , adid
     , type
     , cost
     , case when dt <= '2024-10-13' then 
        -- 20241013前数据不再调整
                CASE
                     -- 20240222调整
                    WHEN costid = '30999549'
                        THEN 0 --20240527快手该账户实际消耗为0
                    WHEN platform = '抖音' AND pos = '头条信息流' AND costid IN ('1780084400875661', '1783239915216971')
                        THEN IF(dt <= '2024-02-29', NVL(cost, 0) / (1 + 0.02), NVL(cost, 0) / (1 + 0.045))
                    WHEN platform = '抖音' AND type = '自投'
                        THEN CASE
                                 WHEN dt < '2024-01-01' THEN NVL(cost, 0) / (1 + 0.07)
                                 ELSE CASE
                                          WHEN NVL(cat, '') = '太极' AND (operation_agent LIKE '%创彩%' OR operation_agent LIKE '%迈科%')
                                              THEN NVL(cost, 0) / (1 + 0.02)
                                     --20240513新增
                                          WHEN operation_agent LIKE '%创研%'
                                              THEN NVL(cost, 0) / (1 + 0.045)
                                          ELSE NVL(cost, 0) / (1 + 0.06)
                                     END
                        END
                     --20240308调整
                    WHEN platform = '腾讯' AND type = '代投' AND operation_agent LIKE '%京雅%'
                        THEN NVL(cost, 0) / (1 + 0.04)
                    WHEN platform = '腾讯' AND type = '自投' AND operation_agent LIKE '%京雅%'
                        THEN NVL(cost, 0) / (1 + 0.05)
                    WHEN platform = '抖音' AND type = '代投' AND operation_agent LIKE '%万韬%'
                        THEN NVL(cost, 0) / (1 + 0.03) --20240522新增 代投新代理
                    WHEN platform = '抖音' AND type = '代投'
                        THEN IF(dt < '2024-01-01', NVL(cost, 0) / (1 + 0.03), NVL(cost, 0) / (1 + 0.02))
                    WHEN platform = '腾讯' AND type = '自投'
                        THEN CASE
                                 WHEN dt < '2023-09-10'
                                     THEN NVL(cost, 0) / (1 + 0.12)
                                 WHEN dt < '2024-06-01'
                                     THEN NVL(cost, 0) / (1 + 0.1)
                                 ELSE NVL(cost, 0) / (1 + 0.08)
                        END --20240627腾讯自投返点自240601起改为8%(不含京雅自投，京雅只提供素材不开户)
                    WHEN platform = '腾讯' AND type = '代投'
                        THEN IF(dt < '2023-09-10', NVL(cost, 0) / (1 + 0.06),
                                IF(dt < '2024-01-01', NVL(cost, 0) / (1 + 0.05), NVL(cost, 0) / (1 + 0.04)))
                    WHEN platform = '快手' AND type = '自投'
                        THEN IF(dt < '2024-01-01', NVL(cost, 0) / (1 + 0.1), NVL(cost, 0) / (1 + 0.08))
                    WHEN platform = '快手' AND type = '代投'
                        THEN IF(dt < '2023-11-07', NVL(cost, 0) / (1 + 0.06),
                                IF(dt < '2024-01-01', NVL(cost, 0) / (1 + 0.05), NVL(cost, 0) / (1 + 0.02)))
                    WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%新慧%'
                        THEN NVL(cost, 0) / (1 + 0.45) --20231110调整
                    WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%新慧%'
                        THEN NVL(cost, 0) / (1 + 0.2)
                    WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%君子%'
                        THEN NVL(cost, 0) / (1 + 0.45) --20231213调整
                    WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%君子%'
                        THEN NVL(cost, 0) / (1 + 0.2)
                    WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%海河%'
                        THEN NVL(cost, 0) / (1 + 0.5)
                    WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%海河%'
                        THEN NVL(cost, 0) / (1 + 0.3)
                    WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%一周%'
                        THEN NVL(cost, 0) / (1 + 0.5)
                    WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%一周%'
                        THEN NVL(cost, 0) / (1 + 0.3)
                    WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%鑫鼎润宏%'
                        THEN NVL(cost, 0) / (1 + 0.5) --20240105调整
                    WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%鑫鼎润宏%'
                        THEN NVL(cost, 0) / (1 + 0.3)
                    WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%星选%'
                        THEN NVL(cost, 0) / (1 + 0.45) --20240122调整
                    WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%星选%'
                        THEN NVL(cost, 0) / (1 + 0.2)
                    WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%赢宝%'
                        THEN NVL(cost, 0) / (1 + 0.45) --20240123调整
                    WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%赢宝%'
                        THEN NVL(cost, 0) / (1 + 0.2)
                    WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%掌聚%'
                        THEN NVL(cost, 0) / (1 + 0.5) --20240223调整
                    WHEN platform = '百度' AND pos = '百度搜索' AND operation_agent LIKE '%掌聚%'
                        THEN NVL(cost, 0) / (1 + 0.25)
                    WHEN platform = '百度' AND pos = '百度信息流' AND operation_agent LIKE '%原生泸州%'
                        THEN NVL(cost, 0) / (1 + 0.5) --20240313调整
                    WHEN platform = '百度' AND pos = '百度信息流' AND (operation_agent LIKE '%聚胜%' OR operation_agent LIKE '%优矩%')
                        THEN CASE
                                 WHEN type = '代投'
                                     THEN NVL(cost, 0) / (1 + 0.35)
                                 WHEN type = '自投'
                                     THEN NVL(cost, 0) / (1 + 0.41)
                        END
                    WHEN platform = '百度' AND pos = '百度搜索' AND (operation_agent LIKE '%聚胜%' OR operation_agent LIKE '%优矩%')
                        THEN CASE
                                 WHEN type = '代投'
                                     THEN NVL(cost, 0) / (1 + 0.26)
                                 WHEN type = '自投'
                                     THEN NVL(cost, 0) / (1 + 0.32)
                        END
                    WHEN platform = '百度' AND pos = '百度信息流'
                        THEN NVL(cost, 0) / (1 + 0.4)
                    WHEN platform = '百度' AND pos = '百度搜索'
                        THEN NVL(cost, 0) / (1 + 0.25)
                    WHEN platform = '百度' AND pos = '百度直播付费流'
                        THEN NVL(cost, 0) / (1 + 0.35)
                    WHEN platform IN ('oppp', 'vivo') AND type = '代投'
                        THEN NVL(cost, 0) / (1 + 0.12)
                    WHEN platform = '喜马拉雅' AND type = '代投'
                        THEN NVL(cost, 0) / (1 + 0.12) ---20240328 喜马拉雅渠道可以抓取到消耗，新增对应的渠道以及版位以及返点定义
                    WHEN platform = '腾讯公众号关注' AND type = '自投'
                        THEN NVL(cost, 0) / (1 + 0.03)
                    WHEN platform = '腾讯公众号关注' AND type = '代投'
                        THEN NVL(cost, 0) / (1 + 0.08) -- 20240813 新增腾讯公众号关注的返点
                    ELSE NVL(cost, 0)
                end 
            when dt >= '2024-10-14' then 
            -- 20241014后数据以当天和杨雯文确认的媒体政策为准
                case
                    -- 本地推未接入消耗
                    -- when platform = '抖音' and pos = '本地推' and open_agent rlike '创研' and type = '自投'
                    --    then nvl(cost, 0) / (1 + 0.02)
                    -- when platform = '抖音' and pos = '本地推' and open_agent rlike '成都易视创新' and type = '自投'
                    --    then nvl(cost, 0) / (1 + 0.02)
                    when platform = '抖音' and pos = '千川直播' and open_agent rlike '创研' and type = '自投'
                       then nvl(cost, 0) / (1 + 0.00)
                    when platform = '抖音' and pos = '千川直播' and open_agent rlike '速及' and type = '自投'
                       then nvl(cost, 0) / (1 + 0.01)
                    when platform = '抖音' and pos = '头条直播付费流' and open_agent rlike '云漾' and type = '代投'
                       then nvl(cost, 0) / (1 + 0.02)
                    when platform = '抖音' and pos in ('头条直播付费流','头条信息流','头条信息流(广州)')
                            and open_agent = '鲸鱼' and type = '代投'
                        then  case when douyin_type = '二类' then nvl(cost, 0) / (1 + 0.02)
                                   when douyin_type = '六类' then nvl(cost, 0) / (1 + 0.01) 
                                   else nvl(cost,0) end 
                    when platform = '抖音' and pos in ('头条直播付费流','头条信息流','头条信息流(广州)')
                            and open_agent = '创研' and type = '自投'
                        then  case when douyin_type = '二类' then nvl(cost, 0) / (1 + 0.045)
                                   when douyin_type = '六类' then nvl(cost, 0) / (1 + 0.015)
                                   else nvl(cost,0) end 
                    when platform = '抖音' and pos in ('头条直播付费流','头条信息流','头条信息流(广州)')
                            and open_agent = '速及' and type = '自投'
                        then  case when douyin_type = '二类' then nvl(cost, 0) / (1 + 0.06)
                                   when douyin_type = '六类' then nvl(cost, 0) / (1 + 0.035)
                                   else nvl(cost,0) end 
                    when platform = '快手' and open_agent rlike '速及' and type = '代投'
                       then nvl(cost, 0) / (1 + 0.02)
                    when platform = '快手' and open_agent rlike '微盟' and type = '代投'
                       then nvl(cost, 0) / (1 + 0.05)
                    when platform = '快手' and open_agent rlike '微盟' and type = '自投'
                       then nvl(cost, 0) / (1 + 0.08)
                    when platform = '腾讯' and open_agent rlike '微盟' and type = '自投'
                       then nvl(cost, 0) / (1 + 0.08)
                    when platform = '腾讯' and open_agent rlike '微盟' and type = '代投'
                       then nvl(cost, 0) / (1 + 0.03)
                    when platform = '腾讯' and open_agent rlike '京雅' and material_agent rlike '京雅' and type = '代投'
                       then nvl(cost, 0) / (1 + 0.05)
                    when platform = '腾讯' and open_agent rlike '京雅' and material_agent not rlike '京雅' and type = '代投'
                       then nvl(cost, 0) / (1 + 0.08)
                    when platform = '百度' and type = '代投' and and pos = '百度搜索'
                        then nvl(cost, 0) / (1 + 0.26)
                    when platform = '百度' and type = '自投' and pos = '百度搜索'
                        then nvl(cost, 0) / (1 + 0.35)
                    when platform = '百度' and type = '代投' and pos = '百度信息流'
                        then nvl(cost, 0) / (1 + 0.32)
                    when platform = '百度' and type = '自投' and pos = '百度信息流'
                        then nvl(cost, 0) / (1 + 0.41)
                    else nvl(cost, 0)
                end  
       END AS cost_real
     , dv
     , ck
     , pay_count
     , convert_cnt
FROM base
;