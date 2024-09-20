-- drop table da.da_course_adid_cac;
set mapred.job.name="da_course_adid_cac#${datebuf}";
use da;
CREATE EXTERNAL TABLE IF NOT EXISTS da.da_course_adid_cac
(
    d_date                   string COMMENT '投放日期',
    d_cat                    string COMMENT '品类',
    d_platform_big           string comment '聚合渠道(头条、腾讯、百度、快手)',
    d_linktype               string COMMENT '链路类型(1元有手机号、1元无手机号、0元无手机号)',
    d_pos                    string COMMENT '版位(头条直播、头条信息流、百度搜索、百度信息流、腾讯视频号、腾讯朋友圈、腾讯pcad)',
    d_name                   string COMMENT '代理(账户名称)',
    d_costid                 string COMMENT '账户id',
    d_adid                   string COMMENT '投放id(计划id)',
    m_cost                   float COMMENT '支出(账户消耗,元)',
    m_cost_real              float COMMENT '实际支出(账户消耗扣除返点)',
    m_dv                     float COMMENT '展示数',
    m_ck                     float COMMENT '点击数',
    m_uv1yuan                int comment '支付1元uv(roi口径)',
    m_wxuv                   int comment '加微信uv(roi口径)',
    m_cac                    float comment '支付1元cac=支出/支付1元uv(roi口径)',
    m_cac_wx                 float comment '加微信cac=支出/加微信uv(roi口径)',
    m_uv1yuan_third          int comment '支付1元uv(第三方口径)',
    m_wxuv_third             int comment '加微信uv(第三方口径)',
    m_cac_third              float comment '支付1元cac=支出/支付1元uv(第三方口径)',
    m_cac_wx_third           float comment '加微信cac=支出/加微信uv(第三方口径)',
    m_uv1yuan_server         int comment '支付1元uv(后端口径)',
    m_wxuv_server            int comment '加微信uv(后端口径)',
    m_cac_server             float comment '支付1元cac=支出/支付1元uv(后端口径)',
    m_cac_wx_server          float comment '加微信cac=支出/加微信uv(后端口径)',
    m_uv1yuan_server_refunds int comment '退款uv(后端口径)',
    m_uv1yuan_server_real    int comment '实际支付uv=支付1元uv-退款uv(后端口径)',
    d_advertiser_name        string comment '代理商名称(第三方全称)',
    col1                     string COMMENT '预留字段1',
    col2                     string COMMENT '预留字段2',
    col3                     string COMMENT '预留字段3',
    col4                     string COMMENT '预留字段4',
    col5                     string COMMENT '预留字段5',
    col6                     string COMMENT '预留字段6',
    col7                     string COMMENT '预留字段7',
    col8                     string COMMENT '预留字段8',
    col9                     string COMMENT '预留字段9',
    col10                    string COMMENT '预留字段10'

)
    COMMENT '培训主题数仓-投放属性-投放id粒度支出和获客成本'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/da/da_course_adid_cac';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;


-- 第三方后台
with base as (SELECT t3.cdate                                 dt

                   , case when advertiser_name like '%糖豆%'
				          then '糖豆APP推广'
				          when advertiser_name like '%太极%'
						  then '太极'
						  when advertiser_name like '%古典%'
						  then '古典舞'
						  when advertiser_name like '%养生%'
						  then '养生'
						  when advertiser_name like '%瑜伽%'
						  then '瑜伽'
						  else '其他'
					 END                      					cat
					 
                   , CASE
                         WHEN t3.platform = 1 THEN '抖音'
                         WHEN t3.platform = 2 THEN '百度'
                         WHEN t3.platform = 3 THEN '腾讯'
                         WHEN t3.platform = 4 THEN '快手'
                         WHEN t3.platform = 5 THEN 'oppo'
                         WHEN t3.platform = 6 THEN 'vivo'
                         WHEN t3.platform = 7 THEN '华为'
                         WHEN t3.platform = 8 THEN '喜马拉雅'
                         ELSE '其他' 
					END                      					platform
					
                   , CASE
                         WHEN advertiser_name LIKE '%1元%' 
						 OR advertiser_name LIKE '%1无%' 
						 OR advertiser_name LIKE '%1收%'
						 OR advertiser_name LIKE '%1授%'
						 THEN '1元'
                         WHEN advertiser_name LIKE '%0元%'
					     OR advertiser_name LIKE '%0无%' 
						 OR advertiser_name LIKE '%0收%'
						 OR advertiser_name LIKE '%0授%'						 
						 THEN '0元'
                         WHEN advertiser_name LIKE '%6元%'
						 OR advertiser_name LIKE '%6无%' 
						 OR advertiser_name LIKE '%6收%'
						 OR advertiser_name LIKE '%6授%'						 
						 THEN '6元'
						 when advertiser_name LIKE '%9.9元%' 
						 OR advertiser_name LIKE '%9.9无%' 
						 OR advertiser_name LIKE '%9.9收%'
						 OR advertiser_name LIKE '%9.9授%'
						 then '9.9元'
                         ELSE '未标记价格' 
					 END                						price
					 
                   , CASE
				         WHEN  advertiser_name LIKE '%有号%'
						 OR advertiser_name LIKE '%收号%'
                         OR advertiser_name LIKE '%授号%'
						 THEN '有手机号'
                         WHEN advertiser_name LIKE '%1元新链接%' OR advertiser_name LIKE '%无号%'
						 THEN '无手机号'
						 WHEN advertiser_name LIKE '%0元%' AND advertiser_name NOT LIKE '%号%'
                         THEN '无手机号'
                         ELSE '有手机号' 
					 END                  						mobile
					 
                   , CASE
                         WHEN advertiser_name LIKE '%小程序%' THEN '小程序'
                         WHEN advertiser_name LIKE '%获客%' THEN '获客助手'
                         WHEN advertiser_name LIKE '%活码%' THEN '活码'
						 WHEN advertiser_name LIKE '%新一键%' THEN '新一键授权'
                     END                                       d_link_type
					 
                   , CASE
                         WHEN t3.platform = 1 THEN
                             CASE
                                 WHEN advertiser_name LIKE '%直播%'
                                     THEN '头条直播付费流'
                                 ELSE '头条信息流' 
							 END
                         WHEN t3.platform = 2 THEN
                             CASE
								 WHEN advertiser_name LIKE '%轻舸搜索%' THEN '百度轻舸搜索'
								 WHEN advertiser_name LIKE '%轻舸信息流%' THEN '百度轻舸信息流'
                                 WHEN advertiser_name LIKE '%搜索%'THEN '百度搜索'
                                 WHEN advertiser_name LIKE '%信息流%' THEN '百度信息流'
                                 WHEN advertiser_name LIKE '%直播%' THEN '百度直播付费流'
                                 ELSE '其他' 
							 END
                         WHEN t3.platform = 3 THEN
                             CASE
                                 WHEN advertiser_name LIKE '%朋友圈%' THEN '腾讯朋友圈'
								 WHEN advertiser_name LIKE '%视频号%' THEN 
								  case when advertiser_name LIKE'%直播%'
								       then '腾讯视频号直播付费流'
									   else '腾讯视频号信息流'
								  end	   
                                 WHEN lower(advertiser_name) LIKE '%pcad%' THEN '腾讯pcad'
                                 WHEN advertiser_name LIKE '%公众号%' THEN '腾讯公众号'
								 WHEN advertiser_name LIKE '%优量汇%' THEN '腾讯优量汇'
								 WHEN advertiser_name LIKE '%通投%' THEN '腾讯信息流通投'
								 WHEN advertiser_name LIKE '%地推%' THEN '腾讯地推'
                                 ELSE '其他'
							 END
                         WHEN t3.platform = 4 THEN
                             CASE
                                 WHEN advertiser_name LIKE '%信息%' THEN '快手信息流'
                                 WHEN advertiser_name LIKE '%直播%' then '快手直播付费流'
                                 ELSE '其他' 
							 END
                         WHEN t3.platform = 5 THEN
                             CASE
                                 WHEN advertiser_name LIKE '%信息%' THEN 'oppo信息流'
                                 ELSE '其他' 
							 END
                         WHEN t3.platform = 6 THEN
                             CASE
                                 WHEN advertiser_name LIKE '%信息%' THEN 'vivo信息流'
                                 ELSE '其他' 
							 END
                         WHEN t3.platform = 8 THEN '喜马拉雅'
						 WHEN 	advertiser_name like '%糖豆%' THEN '糖豆APP推广'
					END                                        pos
					
                   , nvl(split(advertiser_name, '-')[1], '-') name --代理名称
				   -- nvl(CASE WHEN advertiser_name NOT LIKE '%投%'  OR advertiser_name NOT LIKE '%代%'
				   --      THEN SUBSTR(split(advertiser_name, '-')[1],3,2)
				   --      ELSE split(advertiser_name, '-')[1]
				   --      END,'-')                           name  
                   , t3.advertiser_id                         costid --账户ID
                   , t3.promotion_id                          adid --计划ID
                   , cost                                          --账面消耗
                   , show_cnt                                 dv   --曝光PV
                   , click_cnt                                ck   --点击PV
                   , CASE
                         WHEN advertiser_name LIKE '%代投%'THEN '代投'
                         WHEN advertiser_name LIKE '%自投%' 
						  OR advertiser_name LIKE '%自产%'
						  OR SUBSTR(split(advertiser_name, '-')[1],3,2) IN('靖曦','同晖','南晓','硕元','彭凌','海旭','爱玲'
						  ,'成群','春虎','炜怡','浩然','鑫然','汪琦','庆兰','棋深','吴崇','惠晶','沛乐','雨薇','杨阳','学兵','旭新','之娜')
THEN '自投'
                         ELSE '代投' END                       type  --代理和自投形式
                   , advertiser_name                                --账户名称全称
                   , pay_count
                   , convert_cnt
              FROM (SELECT t1.cdate
                         , t1.platform
                         , t1.advertiser_id
                         , t1.promotion_id
                         , t1.cost
                         , t1.show_cnt
                         , t1.pay_count
                         , t1.convert_cnt
                         , t1.click_cnt
                         , CASE
                               WHEN cast(t1.advertiser_id AS string) = '1795852043951107' AND
                                    t1.cdate >= '2024-04-20' AND t1.cdate <= '2024-04-28'
                                   THEN '乐学-YY-代投-太极-直播-40-1元无号-8户-获客助手'
                               WHEN cast(t1.advertiser_id AS string) = '1795852044730459' AND
                                    t1.cdate >= '2024-04-20' AND t1.cdate <= '2024-04-28'
                                   THEN '乐学-YY-代投-太极-直播-40-1元无号-9户-获客助手'
                               WHEN cast(t1.advertiser_id AS string) = '1795852045362252' AND
                                    t1.cdate >= '2024-04-20' AND t1.cdate <= '2024-04-28'
                                   THEN '乐学-云漾-代投-太极-直播-40-1元无号-3户-获客助手'
                               WHEN cast(t1.advertiser_id AS string) = '1795852046145548' AND
                                    t1.cdate >= '2024-04-20' AND t1.cdate <= '2024-04-28'
                                   THEN '乐学-云漾-代投-太极-直播-46-1元无号-3户-获客助手'
                               WHEN cast(t1.advertiser_id AS string) = '1795852046946330' AND
                                    t1.cdate >= '2024-04-20' AND t1.cdate <= '2024-04-28'
                                   THEN '乐学-云漾-代投-太极-直播-46-1元无号-2户-获客助手'
								---以下2024-06-11手动定义
							   WHEN cast(t1.advertiser_id AS string) = '1797547971084378' AND
                                    t1.cdate >= '2024-06-06' AND t1.cdate <= '2024-06-08'
                                   THEN '乐学-旭新-自投-太极-直播-40+-1元无号-9户-获客'
							    WHEN cast(t1.advertiser_id AS string) = '1797547971964106' AND
                                    t1.cdate >= '2024-06-06' AND t1.cdate <= '2024-06-08'
                                   THEN '乐学-旭新-自投-太极-直播-40+-1元无号-8户-获客' 
								WHEN cast(t1.advertiser_id AS string) = '1797548051505172' AND
									t1.cdate >= '2024-06-06' AND t1.cdate <= '2024-06-08'
									THEN '乐学-旭新-自投-太极-直播-40+-1元无号-11户-获客'
								WHEN cast(t1.advertiser_id AS string) = '1797548052104281' AND
									t1.cdate >= '2024-06-06' AND t1.cdate <= '2024-06-08'
									THEN '乐学-旭新-自投-太极-直播-40+-1元无号-10户-获客'
								WHEN cast(t1.advertiser_id AS string) = '1800360014976011' AND
									t1.cdate >= '2024-06-06' AND t1.cdate <= '2024-06-08'
									THEN '乐学-旭新-自投-太极-直播-40+-1元无号-7户-获客'
								WHEN cast(t1.advertiser_id AS string) = '1800360015752219' AND
									t1.cdate >= '2024-06-06' AND t1.cdate <= '2024-06-08'
									THEN '乐学-旭新-自投-太极-直播-40+-1元无号-6户-获客'
								WHEN cast(t1.advertiser_id AS string) = '1797547967001705' AND
									t1.cdate >= '2024-06-06' AND t1.cdate <= '2024-06-08'
									THEN '乐学-旭新-自投-太极-直播-40+-1元无号-3户-获客'
								WHEN cast(t1.advertiser_id AS string) = '1797547967634441' AND
									t1.cdate >= '2024-06-06' AND t1.cdate <= '2024-06-08'
									THEN '乐学-旭新-自投-太极-直播-40+-1元无号-1户-获客'
								WHEN cast(t1.advertiser_id AS string) = '1797547969714250' AND
									t1.cdate >= '2024-06-06' AND t1.cdate <= '2024-06-08'
									THEN '乐学-旭新-自投-太极-直播-40+-1元无号-4户-获客'
								WHEN cast(t1.advertiser_id AS string) = '1797547970383961' AND
									t1.cdate >= '2024-06-06' AND t1.cdate <= '2024-06-08'
									THEN '乐学-旭新-自投-太极-直播-40+-1元无号-5户-获客'
								WHEN cast(t1.advertiser_id AS string) = '1800360014353481' AND
									t1.cdate >= '2024-06-06' AND t1.cdate <= '2024-06-08'
									THEN '乐学-旭新-自投-太极-直播-40+-1元无号-2户-获客' 
                                WHEN cast(t1.advertiser_id AS string) = '55751205' AND
									t1.cdate < '2024-06-06' 
									THEN 'baidu-乐学赛搜聚胜-代投-太极-直播-40-1元5节有号-2户'
                                WHEN cast(t1.advertiser_id AS string) = '55751201' AND
									t1.cdate < '2024-06-06' 
									THEN 'baidu-乐学赛搜聚胜-代投-太极-直播-40-1元5节有号-1户' 
                                WHEN cast(t1.advertiser_id AS string) = '55751204' AND
									t1.cdate < '2024-06-06' 
									THEN 'baidu-乐学赛搜聚胜-代投-太极-直播-40-1元5节有号-3户'  									
                               ELSE t2.advertiser_name END advertiser_name
                    FROM (SELECT cdate         --抓取日期
                               , platform      --渠道
                               , advertiser_id --账户id
                               , promotion_id  --计划id
                               , cost          --账户消耗
                               , show_cnt      --曝光pv
                               , click_cnt     --点击pv
                               , pay_count     --付费(支付1元)pv
                               , convert_cnt   --转化(加微)pv
                          FROM dw.hd2016_marketing_report --api抓取的原始数据
                          WHERE cdate = '${datebuf}') t1
                             LEFT JOIN
                         (SELECT advertiser_id
                               , platform
                               , CASE
                                     WHEN cast(advertiser_id AS string) = '28728806' AND dt >= '2024-04-16' AND
                                          dt <= '2024-04-18'
                                         then '乐学-速及-代投-太极-信息流-40+-1元5节有号-7户-获客-站内'
                                     ELSE advertiser_name END advertiser_name --该账户2024-04-17和18日内对应的账户名称为空
                          FROM dw.hd2016_marketing_advertiser --账户id和名称关系表
                          WHERE dt = case WHEN '${datebuf}' <= '2024-04-16' THEN '2024-04-16' else '${datebuf}' end) t2
                         ON t1.advertiser_id = t2.advertiser_id
                             AND t1.platform = t2.platform) t3)
   , server as
    (SELECT d_created_dt                                                                                    dt
          , d_cat                                                                                           cat
          , d_platform_big                                                                                  platform
          , d_pos                                                                                           pos
          , d_adid                                                                                          adid
          , COUNT(distinct if(d_if1yuan = 1 AND platform_id not LIKE '%refunds%', id, null))                m_uv1yuan
          , COUNT(distinct if(d_if1yuan = 1 AND platform_id not LIKE '%refunds%' AND d_ifwx = 1, id, null)) m_wxuv
          , COUNT(distinct if(d_if1yuan_order = 1, id, null))                                               m_uv1yuan_server
          , COUNT(distinct if(d_if1yuan_order = 1 AND d_ifwx = 1, id, null))                                m_wxuv_server
          , COUNT(distinct if(d_if1yuan_order = 1 AND d_ifrefunds_order = 1, id, null))                     m_uv1yuan_server_refunds
     FROM dw.tdlive_place_member_parse
     WHERE dt = date_sub(current_date, 1)
       AND d_created_dt = '${datebuf}'
     GROUP BY d_created_dt
            , d_cat
            , d_platform_big
            , d_pos
            , d_adid)

INSERT
OVERWRITE
TABLE
da.da_course_adid_cac
PARTITION
(
dt = '${datebuf}'
)

SELECT nvl(t1.dt, '${datebuf}')                                       dt
     , nvl(t1.cat, t2.cat)                                            cat
     , nvl(t1.platform, t2.platform)                                  platform
     , concat(nvl(t1.price, ''), nvl(t1.mobile, ''))                  linktype
     --,concat(nvl(t1.price, ''), nvl(t1.mobile, ''), nvl(t1.d_link_type, '')) linktype
     , nvl(t1.pos, t2.pos)                                            pos
     --,nvl(t1.name, '-') name
     , nvl(concat(nvl(t1.type, ''), '-', nvl(t1.name, '')), '-')      name
     , nvl(t1.costid, '-')                                            costid
     , nvl(t1.adid, t2.adid)                                          adid
     , nvl(cost, 0)                                                   cost
     , case
    --when t1.platform = '头条' and t1.type = '自投' then nvl(cost, 0) / (1 + 0.07)
    --when t1.platform = '头条' and t1.type = '代投' then nvl(cost, 0) / (1 + 0.03)
    --when t1.platform = '腾讯' and t1.type = '自投' then if(t1.dt<'2023-09-10', nvl(cost, 0) / (1 + 0.12), nvl(cost, 0) / (1 + 0.1))
    --when t1.platform = '腾讯' and t1.type = '代投' then if(t1.dt<'2023-09-10', nvl(cost, 0) / (1 + 0.06), nvl(cost, 0) / (1 + 0.05))
    --when t1.platform = '快手' and t1.type = '自投' then nvl(cost, 0) / (1 + 0.1)
    --when t1.platform = '快手' and t1.type = '代投' then if(t1.dt<'2023-11-07', nvl(cost, 0) / (1 + 0.06), nvl(cost, 0) / (1 + 0.05))
    -- when t1.platform = '头条' and t1.type = '自投' then if(t1.dt<'2024-01-01',nvl(cost, 0) / (1 + 0.07),nvl(cost, 0) / (1 + 0.065))
    -- 20240222调整
	       when t1.costid ='30999549' then 0          --20240527快手该账户实际消耗为0
           when t1.platform = '抖音' and t1.pos = '头条信息流' and t1.costid IN ('1780084400875661', '1783239915216971')
               then if(t1.dt <= '2024-02-29', nvl(cost, 0) / (1 + 0.02), nvl(cost, 0) / (1 + 0.045))
           when t1.platform = '抖音' and t1.type = '自投'
               then case
                        when t1.dt < '2024-01-01' then nvl(cost, 0) / (1 + 0.07)
                        else case
                                 when nvl(t1.cat, t2.cat) = '太极' and (t1.name like '%创彩%'  OR t1.name like '%迈科%')
                                     then nvl(cost, 0) / (1 + 0.02)
                            --20240513新增
                                 when t1.name like '%创研%' then nvl(cost, 0) / (1 + 0.045)
                                 else nvl(cost, 0) / (1 + 0.06) end
               end
    --20240308调整
           when t1.platform = '腾讯' and t1.type = '代投' and t1.name like '%京雅%'
                then nvl(cost, 0) / (1 + 0.04)
           when t1.platform = '腾讯' and t1.type = '自投' and t1.name like '%京雅%'
                then nvl(cost, 0) / (1 + 0.05)
		   when t1.platform = '抖音' and t1.type = '代投' and t1.name like '%万韬%'
				then nvl(cost, 0) / (1 + 0.03) --20240522新增 代投新代理
           when t1.platform = '抖音' and t1.type = '代投'
               then if(t1.dt < '2024-01-01', nvl(cost, 0) / (1 + 0.03), nvl(cost, 0) / (1 + 0.02))
           when t1.platform = '腾讯' and t1.type = '自投'
               then if(t1.dt < '2023-09-10', nvl(cost, 0) / (1 + 0.12), nvl(cost, 0) / (1 + 0.1))
           when t1.platform = '腾讯' and t1.type = '代投'
               then if(t1.dt < '2023-09-10', nvl(cost, 0) / (1 + 0.06),
                       if(t1.dt < '2024-01-01', nvl(cost, 0) / (1 + 0.05), nvl(cost, 0) / (1 + 0.04)))
           when t1.platform = '快手' and t1.type = '自投'
               then if(t1.dt < '2024-01-01', nvl(cost, 0) / (1 + 0.1), nvl(cost, 0) / (1 + 0.08))
           when t1.platform = '快手' and t1.type = '代投'
               then if(t1.dt < '2023-11-07', nvl(cost, 0) / (1 + 0.06),
                       if(t1.dt < '2024-01-01', nvl(cost, 0) / (1 + 0.05), nvl(cost, 0) / (1 + 0.02)))
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%新慧%'
               then nvl(cost, 0) / (1 + 0.45)--20231110调整
           when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%新慧%'
               then nvl(cost, 0) / (1 + 0.2)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%君子%'
               then nvl(cost, 0) / (1 + 0.45)--20231213调整
           when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%君子%'
               then nvl(cost, 0) / (1 + 0.2)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%海河%'
               then nvl(cost, 0) / (1 + 0.5)
           when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%海河%'
               then nvl(cost, 0) / (1 + 0.3)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%一周%'
               then nvl(cost, 0) / (1 + 0.5)
           when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%一周%'
               then nvl(cost, 0) / (1 + 0.3)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%鑫鼎润宏%'
               then nvl(cost, 0) / (1 + 0.5)--20240105调整
           when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%鑫鼎润宏%'
               then nvl(cost, 0) / (1 + 0.3)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%星选%'
               then nvl(cost, 0) / (1 + 0.45)--20240122调整
           when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%星选%'
               then nvl(cost, 0) / (1 + 0.2)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%赢宝%'
               then nvl(cost, 0) / (1 + 0.45)--20240123调整
           when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%赢宝%'
               then nvl(cost, 0) / (1 + 0.2)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%掌聚%'
               then nvl(cost, 0) / (1 + 0.5)--20240223调整
           when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%掌聚%'
               then nvl(cost, 0) / (1 + 0.25)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%原生泸州%'
               then nvl(cost, 0) / (1 + 0.5)--20240313调整
           when t1.platform = '百度' and t1.pos = '百度信息流' and (t1.name like '%聚胜%' OR t1.name like '%优矩%')
               then case
                        when t1.type = '代投' then nvl(cost, 0) / (1 + 0.35)
                        when t1.type = '自投' then nvl(cost, 0) / (1 + 0.41)
               end
           when t1.platform = '百度' and t1.pos = '百度搜索' and (t1.name like '%聚胜%' OR t1.name like '%优矩%')
               then case
                        when t1.type = '代投' then nvl(cost, 0) / (1 + 0.26)
                        when t1.type = '自投' then nvl(cost, 0) / (1 + 0.32)
               end
           when t1.platform = '百度' and t1.pos = '百度信息流'
               then nvl(cost, 0) / (1 + 0.4)
           when t1.platform = '百度' and t1.pos = '百度搜索'
               then nvl(cost, 0) / (1 + 0.25)
		   when t1.platform = '百度' and t1.pos = '百度直播付费流'
               then nvl(cost, 0) / (1 + 0.35)   
           when t1.platform IN ('oppp', 'vivo') and t1.type = '代投'
               then nvl(cost, 0) / (1 + 0.12)
           when t1.platform = '喜马拉雅' and t1.type = '代投'
               then nvl(cost, 0) / (1 + 0.12) ---20240328 喜马拉雅渠道可以抓取到消耗，新增对应的渠道以及版位以及返点定义
           else nvl(cost, 0)
    end                                                               cost2
     , nvl(dv, 0)                                                     dv
     , nvl(ck, 0)                                                     ck
     , nvl(t2.m_uv1yuan, 0)                                           m_uv1yuan
     , nvl(t2.m_wxuv, 0)                                              m_wxuv
     , nvl(cost / t2.m_uv1yuan, -1)                                   m_cac
     , nvl(cost / t2.m_wxuv, -1)                                      m_cac_wx
     , nvl(pay_count, 0)                                              m_uv1yuan_third
     , nvl(convert_cnt, 0)                                            m_wxuv_third
     , nvl(cost / pay_count, -1)                                      m_cac_third
     , nvl(cost / convert_cnt, -1)                                    m_cac_wx_third
     , nvl(t2.m_uv1yuan_server, 0)                                    m_uv1yuan_server
     , nvl(t2.m_wxuv_server, 0)                                       m_wxuv_server
     , nvl(cost / t2.m_uv1yuan_server, -1)                            m_cac_server
     , nvl(cost / t2.m_wxuv_server, -1)                               m_cac_wx_server
     , nvl(m_uv1yuan_server_refunds, 0)                               m_uv1yuan_server_refunds
     , nvl(t2.m_uv1yuan_server, 0) - nvl(m_uv1yuan_server_refunds, 0) m_uv1yuan_server_real
     , advertiser_name
     , ''                                                             col1
     , ''                                                             col2
     , ''                                                             col3
     , ''
     , ''
     , ''
     , ''
     , ''
     , ''
     , ''
from base t1 --dt,cat,platform,price,mobile,pos,name,costid,adid,cost,dv,ck,type,advertiser_name,pay_count,convert_cnt
         full join server t2 -- dt,cat,platform,pos,adid,m_uv1yuan,m_wxuv,m_uv1yuan_server,m_wxuv_server,m_uv1yuan_server_refunds
                   on t1.dt = t2.dt
                       and t1.cat = t2.cat
                       and t1.platform = t2.platform
                       and t1.pos = t2.pos
                       and t1.adid = t2.adid
;