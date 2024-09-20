-- alter table dw.tdlive_place_member_parse change column col1 d_platform_big	string	comment	 '扩展-聚合渠道(头条、腾讯、百度、快手)';
-- alter table dw.tdlive_place_member_parse add columns (d_ifwx_alldays int COMMENT '扩展-是否加v(1是、0否),unionid匹配加v表') cascade;
-- alter table dw.tdlive_place_member_parse add columns (d_trade_state string comment '扩展-支付状态，place_order表') cascade;
CREATE EXTERNAL TABLE IF NOT EXISTS dw.tdlive_place_member_parse
(
    id                  int COMMENT 'ID自增',
    platform            string COMMENT '平台',
    platform_id         string COMMENT '平台用户id',
    aid                 string COMMENT '投放计划id',
    cid                 string COMMENT '投放素材id',
    p_source            string COMMENT '渠道编号',
    openid              string COMMENT '微信openid',
    unionid             string COMMENT '微信unionid',
    mobile              string COMMENT '手机号',
    age                 string COMMENT '年龄',
    sales_id            int COMMENT '绑定销售id',
    h5_id               int COMMENT 'h5素材id',
    sms_pay             int COMMENT '发送支付成功短信',
    report_link         string COMMENT '转化回传',

    created_at          string COMMENT '创建时间',
    updated_at          string COMMENT '更新时间',

    intention_level     int COMMENT '意向等级 1无 2甲、3已、4丙、',
    home_work_num       int COMMENT '作业完成次数',
    max_sale_status     int COMMENT '最大销售状态 1无转化，2待付款,3已关闭 ,4已付款-直播,5已付款-追单',

    d_created_dt        string COMMENT '扩展-创建日期',
    d_platform          string COMMENT '扩展-渠道(头条、头条直播、百度搜索、百度信息流等)',
    d_adid              string COMMENT '解析-投放id(广告计划id)',
    d_if1yuan           int COMMENT '扩展-是否支付1元(1是、0否)，sales_id>0表示支付1元并分配销售的)',
    d_ifwx              int COMMENT '扩展-当天是否加v(1是、0否),unionid匹配加v表',

    d_cat               string COMMENT '扩展-品类(古典舞、形体、太极、其他)',
    d_price             string COMMENT '扩展-h5id价格',
    d_pricetype         int COMMENT '扩展-h5id价格类型(0、1)，=0为0元链接，<>0为1元链接',

    d_if1yuan_order     int COMMENT '扩展-是否支付1元(1是、0否)，place_order表判定',--20230915改成12天内支付
    d_price_order       int COMMENT '扩展-支付金额，place_order表',
    d_ifrefunds_order   int COMMENT '扩展-是否退款，place_order表',
    d_platform_big      string comment '扩展-聚合渠道(头条、腾讯、百度、快手)',
    d_pos               string COMMENT '扩展-版位(头条直播、头条信息流、百度搜索、百度信息流、腾讯视频号、腾讯朋友圈等（腾讯从20230801开始区分）)',
    d_platform_old      string COMMENT '归因前渠道',
    d_report_link_old   string COMMENT '归因前link',

    xe_id               string COMMENT '小鹅通ID',--20230914:近1月新增
    is_get_ticket       string COMMENT '是否领卷 1 否 2是',--20230914:近1月新增
    special_id          string COMMENT '专栏ID',--20230914:近1月新增
    corpid              string COMMENT '企业微信id',--20230914:近1月新增
    d_goods_name        string comment '专栏',--20230914:近1月新增
    d_goods_name_period string comment '期次',--20230914:近1月新增
    d_toufang_source    string comment '扩展-前端例子来源,20230918开始',
    d_ifwx_12days       int COMMENT '扩展-近12天内是否加v(1是、0否),unionid匹配加v表',
    d_ifwx_alldays      int COMMENT '扩展-是否加v(1是、0否),unionid匹配加v表',
    d_trade_state       string comment '扩展-支付状态，place_order表',
    d_sales_name        string comment '扩展-销售姓名，place_sales表',--20231009新增
    d_department        string comment '扩展-部门，place_sales表',
    d_user_group        string comment '扩展-组，place_sales表',
    d_sucai_id          string COMMENT '解析-素材id',
	d_link_type         string COMMENT '链路类型',--1 -小程序助手 2--获客助手 3--企微活码 4-其他
	d_link_type_v2        string COMMENT '链路类型v2'

)
    COMMENT '直播舞蹈大单课训练营用户表解析扩展(全量表)'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE                                                 
    LOCATION '/olap/db/tdlive_place_member_parse/';

set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=4096;
set mapreduce.reduce.memory.mb=4096;
set hive.execution.engine = tez;

with place_order as (select to_date(created_at) dt
                          , member_id
                          , price
                          , refunds --退款大概24小时窗口，所以会有延迟
                          , trade_state
                     from dw.tdlive_place_order--存在单用户出现多次
                     where trade_state is not null
                       and trim(trade_state) <> ''
                     group by to_date(created_at), member_id, price, refunds
                            , trade_state)


-- 20230908渠道归因
   , log as (select cast(trim(member_id) as int) member_id
                  , platform
                  , report_link
                  , to_date(created_at)          dt
             --                   , channel
--                   , source
             from (select member_id,
                          platform,
                          report_link,
                          created_at,

--                           get_json_object(param_json, '$.p_channel')                     channel,--20230918wx非常规投放渠道和版位兼容
--                           get_json_object(param_json, '$.p_source')                      source,

                          row_number() over (partition by member_id order by created_at) rank
                   from dw.tdlive_place_report_log
                   where to_date(created_at) >= '2023-09-07'
                     and event_type = 'EVENT_PAY'
                     and cast(trim(member_id) as int) > 0) a
             where rank = 1)
   , refunds as (select dt, member_id
                 from place_order
                 where refunds = 1)
   , log_choose as (select t1.member_id, t1.platform, t1.report_link
                    from log t1
                             left join refunds t2
                                       on t1.dt = t2.dt and t1.member_id = t2.member_id
                    where t2.member_id is null
                    group by t1.member_id, t1.platform, t1.report_link)

   , base as (select t1.id,
                     nvl(t2.platform, t1.platform)               platform,
                     t1.platform_id,
                     t1.aid,
                     t1.cid,
                     t1.p_source,
                     t1.openid,
                     t1.unionid,
                     t1.mobile,
                     t1.age,
                     t1.sales_id,
                     t1.h5_id,
                     t1.sms_pay,
                     nvl(t2.report_link, t1.report_link)         report_link,
                     t1.created_at,
                     t1.updated_at,
                     t1.intention_level,
                     t1.home_work_num,
                     t1.max_sale_status,
                     t1.platform                                 platform_old,
                     t1.report_link                              report_link_old,
                     t1.xe_id,
                     t1.is_get_ticket,
                     t1.special_id,
                     t1.corpid,
                     t3.goods_name,
                     split(split(t3.goods_name, '】')[0], '【')[1] goods_name_period
--                       ,
--                      t2.channel
--                       ,
--                      t2.source
                     -- 20230919调整：新渠道没进入归因log表，改用member表
                      ,
                     case
                         when nvl(t2.report_link, t1.report_link) like '%p_channel%' and
                              nvl(t2.report_link, t1.report_link) like '%tmk%' then 'tmk'
                         when nvl(t2.report_link, t1.report_link) like '%p_channel%' and
                              nvl(t2.report_link, t1.report_link) like '%piaoquan%' then 'piaoquan'
                         end                                     channel,
                     t1.p_source                                 source,
					 ''                                          tx_sucai_id

              from (select *
                    from dw.tdlive_place_member --课程用户表
                    where to_date(created_at) <= '${datebuf}'
					and h5_id <>1) t1
                       left join log_choose t2
                                 on t1.id = t2.member_id
                       left join
                   (select xe_id, goods_name
                    from dw.tdlive_xiaoe_special
                    group by xe_id, goods_name) t3
                   on t1.special_id = t3.xe_id)

   , addwx as ( --单用户出现多次的，天域抽取部分核验为销售
    select ex_unionid, to_date(created_at) dt
    from dw.tdlive_place_contact --加v表
    where length(trim(ex_unionid)) > 1 --排除空
    group by ex_unionid, to_date(created_at))

   , base_add_baidu_aid as (--20240108增加百度投放id信息,放置到aid字段中
-- base:
-- id,platform,platform_id,aid,cid,p_source,openid,unionid,mobile,age,
-- sales_id,h5_id,sms_pay,report_link,created_at,updated_at,intention_level,
-- home_work_num,max_sale_status,platform_old,report_link_old,xe_id,is_get_ticket,
-- special_id,corpid,goods_name,goods_name_period,channel,source




    select *
    from base
    where platform not in ('baidu','wx','wxmini','wxpcad','manual')

    union all

    select id,
           platform,
           platform_id,
           case when t1.platform='wxpcad' then t3.tx_adid else t2.adid end  aid,
           cid,
           p_source,
           openid,
           unionid,
           mobile,
           age,
           sales_id,
           h5_id,
           sms_pay,
           report_link,
           created_at,
           updated_at,
           intention_level,
           home_work_num,
           max_sale_status,
           platform_old,
           report_link_old,
           xe_id,
           is_get_ticket,
           special_id,
           corpid,
           goods_name,
           goods_name_period,
           channel,
           source,
		   t3.tx_sucai_id
    from (select *
	,split(report_link, 'bd_vid=')[1] bd_vid
	--,substr(report_link, instr(report_link, 'qz_gdt') + 7, 20) qz_gdt
	--,SUBSTRING_INDEX(SUBSTRING_INDEX(SUBSTRING_INDEX(report_link, 'qz_gdt=', -1), '&', 1),'=',-1) qz_gdt 
    ,regexp_extract(report_link,'qz_gdt=([a-zA-Z0-9]+)',1) qz_gdt
          from base
          where platform IN('baidu','wx','wxmini','wxpcad','manual')) t1
             left join
         (select *
          from (select click_id,
                       get_json_object(report_link_json, '$.pid')                         adid,
                       row_number() over (partition by click_id order by created_at desc) rank
                from dw.hd2016_marketing_ad_click--一个click_id仅对应一条记录，防止存在脏数据取最新记录
                where click_id is not null
                  and get_json_object(report_link_json, '$.pid') is not null
				  and platform='baidu') temp
          where rank = 1) t2
         on t1.bd_vid = t2.click_id
		 left join 
		 (select *
          from (select click_id,
                       get_json_object(report_link_json, '$.dynamic_creative_id')                         tx_sucai_id,
					   get_json_object(report_link_json, '$.adgroup_id')    tx_adid,
                       row_number() over (partition by click_id order by created_at desc) rank
                from dw.hd2016_marketing_ad_click--一个click_id仅对应一条记录，防止存在脏数据取最新记录
                where click_id is not null
                  and get_json_object(report_link_json, '$.dynamic_creative_id') is not null
				  --and get_json_object(report_link_json, '$.account_id') <>'-'
				  and platform='tencent') temp
          where rank = 1) t3
		  on t1.qz_gdt=t3.click_id
		 ) 

   , mid as (select *,
                    to_date(created_at)    d_created_dt,
                    case
                        when platform = 'douyin' then
                            case
                                when report_link like '%anchor_id%' or report_link like '%live%' then '头条直播'
                                else '头条'
                                end
                        -- when platform in ('wx', 'wxmini', 'wxpcad') then '腾讯'--20230918wx非常规投放渠道和版位兼容
                        when platform in ('wx', 'wxmini', 'wxpcad','manual') then
                            case
                                when channel like '%tmk%' then '短信'
                                when channel like '%piaoquan%' then '票圈'
                                else '腾讯'
                                end
                        when platform = 'baidu' and report_link like '%a_id%' then
                            case
                                when substr(report_link, instr(report_link, 'a_id') + 5, 5) like '%ss%' then '百度搜索'
                                when substr(report_link, instr(report_link, 'a_id') + 5, 5) like '%xxl%' then '百度信息流'
                                end
                        when platform = 'kuaishou' then '快手'
						when platform IN ('feibiao','sdkjuhe') then '非标'
						when platform ='tangdouapp' then '糖豆APP'
                        end                d_platform,


                    -- 头条优先link中取promotionid、值不合规时取adid；
                    -- 腾讯取weixinadinfo和wx_aid
                    case
                        when platform = 'douyin' and report_link like '%promotionid%'
                            then
                            case
                                when substr(report_link, instr(report_link, 'promotionid') + 12, 19) rlike '^\\d+$'--数字
                                    and
                                     length(substr(report_link, instr(report_link, 'promotionid') + 12, 19)) = 19 --19位
                                    then substr(report_link, instr(report_link, 'promotionid') + 12, 19)
                                else
                                    case
                                        when report_link like '%adid%'
                                            and substr(report_link, instr(report_link, 'adid') + 5, 16) rlike '^\\d+$'--数字
                                            and length(substr(report_link, instr(report_link, 'adid') + 5, 16)) = 16
                                            then substr(report_link, instr(report_link, 'adid') + 5, 16) end
                                end
                        when platform = 'douyin' and report_link like '%adid%'
                            and substr(report_link, instr(report_link, 'adid') + 5, 16) rlike '^\\d+$'--数字
                            and length(substr(report_link, instr(report_link, 'adid') + 5, 16)) = 16
                            then substr(report_link, instr(report_link, 'adid') + 5, 16)
                        when platform = 'wx'
                            and substr(report_link, instr(report_link, 'wx_aid') + 7, 11) rlike '^\\d+$'--数字
                            and length(substr(report_link, instr(report_link, 'wx_aid') + 7, 11)) = 11
                            then substr(report_link, instr(report_link, 'wx_aid') + 7, 11)
                        when platform = 'wx' --20230908兼容10位
                            and substr(report_link, instr(report_link, 'wx_aid') + 7, 10) rlike '^\\d+$'--数字
                            and length(substr(report_link, instr(report_link, 'wx_aid') + 7, 10)) = 10
                            then substr(report_link, instr(report_link, 'wx_aid') + 7, 10)
                        when platform = 'wxmini'
                            and substr(report_link, instr(report_link, 'weixinadinfo') + 13, 11) rlike '^\\d+$'--数字
                            and length(substr(report_link, instr(report_link, 'weixinadinfo') + 13, 11)) = 11
                            then substr(report_link, instr(report_link, 'weixinadinfo') + 13, 11)
                        when platform = 'wxmini' --20230908兼容10位
                            and substr(report_link, instr(report_link, 'weixinadinfo') + 13, 10) rlike '^\\d+$'--数字
                            and length(substr(report_link, instr(report_link, 'weixinadinfo') + 13, 10)) = 10
                            then substr(report_link, instr(report_link, 'weixinadinfo') + 13, 10)
                        when platform = 'kuaishou' --20231221新增快手
                            and substr(report_link, instr(report_link, 'aid') + 4, 10) rlike '^\\d+$'--数字
                            and length(substr(report_link, instr(report_link, 'aid') + 4, 10)) = 10
                            then substr(report_link, instr(report_link, 'aid') + 4, 10)
					    when platform = 'oppo' --20240315新增oppo
                            and substr(report_link, instr(report_link, 'mastplanid') + 11, 9) rlike '^\\d+$'--数字
                            and length(substr(report_link, instr(report_link, 'mastplanid') + 11, 9)) = 9
                            then substr(report_link, instr(report_link, 'mastplanid') + 11, 9)
						when platform ='wxpcad' then aid
                        when platform = 'baidu' --20240108新增百度
                            and aid rlike '^\\d+$'--数字
                            and length(aid) = 9
                            then aid
                        else 'other' end   d_adid,

                    case
                        when platform = 'douyin' and report_link like '%promotionid%'--20231225增加头条2.0素材id
                            then
                            case
                                when substr(report_link, instr(report_link, 'material_id') + 12, 19) rlike '^\\d+$'--数字
                                    and
                                     length(substr(report_link, instr(report_link, 'material_id') + 12, 19)) = 19 --19位
                                    then substr(report_link, instr(report_link, 'material_id') + 12, 19)
                                end
						when platform IN ('wx','wxmini','wxpcad','manual') and  report_link like '%qz_gdt%'
						and tx_sucai_id is not null then tx_sucai_id
                        end                d_sucai_id,


                    if(sales_id > 0, 1, 0) d_if1yuan

                    -- ,mobile
                    -- ,platform_id --无手机号：mobile为空，且排除platform_id开头是refunds:的用户

                     ,
                    case
                        when platform = 'douyin' then '头条'
                        -- when platform in ('wx', 'wxmini', 'wxpcad') then '腾讯'--20230918wx非常规投放渠道和版位兼容
                        when platform in ('wx', 'wxmini', 'wxpcad', 'manual')
                            then --platform=manual 从11月2号开始，归类为“腾讯”渠道，“腾讯视频号直播免费流“版位
                            case
                                when channel like '%tmk%' then '短信'
                                when channel like '%piaoquan%' then '票圈'
                                else '腾讯'
                                end
                        when platform = 'baidu' then '百度'
                        when platform = 'kuaishou' then '快手'
                        when platform = 'ximalaya' then '喜马拉雅'
                        when platform = 'huawei' then '华为'
						when platform IN ('feibiao','sdkjuhe') then '非标'
						when platform ='tangdouapp' then '糖豆APP'
                        else platform
                        end                d_platform_big
                     ,
                    case
                        when platform = 'douyin' then
                            case
                                when report_link like '%anchor_id%' or report_link like '%live%'
                                    then --'头条直播' --20231107新增头条直播免费流版位
                                    case
                                        when h5_id in (2, 34,177,178,179,180,181,215,216,244) and  --20231130-新增 34
										                                                           --20240425-新增 244
                                             source in ('200', '201', '202', '203', '204','205') 
                                            and report_link like '%halfpage=1&%' then '头条直播免费流'
                                        else '头条直播' end
                                else '头条信息流'
                                end
                        when platform in ('wx', 'wxmini', 'wxpcad', 'manual') then --'腾讯'--20230918wx非常规投放渠道和版位兼容
                            case
                                when channel like '%tmk%' or channel like '%piaoquan%' then source
                                else
                                    case
                                        when to_date(created_at) >= '2023-08-01' and platform = 'wx' and
                                             h5_id IN (9, 106)
                                            and report_link not like '%form_type=2&%' then '腾讯朋友圈'

                                        when to_date(created_at) >= '2023-08-01' and platform = 'wx' and
                                             h5_id IN (9, 106)
                                            and report_link like '%form_type=2&%' then --'腾讯视频号'
                                            case
                                                when source in ('501', '103', '004') then '腾讯公众号'--20231103新增古典舞品类腾讯视频号版位，---20240226新增h5_id=106,source=004
                                                else '腾讯视频号' end ---20240226新增h5_id=106

                                        when to_date(created_at) >= '2023-08-01' and platform = 'wxpcad' and
                                             h5_id IN (9, 106)
                                            then '腾讯pcad'

                                        when to_date(created_at) >= '2023-10-26' and platform = 'wx' and h5_id = 46
                                            then '腾讯视频号直播'
                                        when to_date(created_at) >= '2024-02-19' and platform = 'wx' and h5_id = 89 --新增链接：弃用46，新增89
                                            then '腾讯视频号直播'
                                        -- 20231030新增太极品类腾讯版位区分
                                        when platform = 'wx' and h5_id IN (25, 76) and source in ('001', '100')
                                            then '腾讯朋友圈' --20240126新增soure=100
                                    --20240226新增h5_id=76
                                        when platform = 'wx' and h5_id IN (25,76,293,294) and source IN ('003', '107', '007')
                                            then '腾讯公众号' --20240226新增h5_id=76 & source=107,007
                                                              --20240514新增 293 294
                                        when platform = 'wx' and h5_id IN (24, 76) and report_link like '%form_type=2&%'
                                            then '腾讯视频号' --20240226新增h5_id=76

                                        when platform = 'wxpcad' and h5_id IN (25,76,126,135,213,231,275,281,282)
                                            then '腾讯pcad' --20240226新增h5_id=76
											                 --20240321新增h5_id=126，,135
															 --20240417新增h5_id=213
															 --20240507新增275
															 --20240510新增281,282

                                        when platform = 'manual' then '腾讯视频号直播免费流'
                                        when platform = 'wx' and h5_id IN (75,272) then '腾讯视频号直播间付费流'--20240108新增
										--20240507新增272
                                        when platform = 'wx' and h5_id IN (82,247,248,249,250,251,252,253,254,255,256) then '腾讯地推'--20240123新增 82
										                                                                                              --20240425新增247---256
                                        else '腾讯'
                                        end
                                end
                        when platform = 'baidu' and report_link like '%a_id%' then
                            --                      case
--                          when substr(report_link, instr(report_link, 'a_id') + 5, 5) like '%ss%' then '百度搜索'
--                          when substr(report_link, instr(report_link, 'a_id') + 5, 5) like '%xxl%' then '百度信息流'
--                          end
                            case
                                when report_link like '%a_id=xxl%' then '百度信息流'--20231214 部分代理配置异常，xxl优先
                                when report_link like '%a_id=ss%' then '百度搜索'
                                end

                        -- oppo从11月21开始，增加信息流版位分类。 vivo 增加信息流版位
                        when platform = 'oppo' then'oppo信息流'
 
                        when platform = 'vivo' then'vivo信息流'

                        when platform = 'kuaishou' then case
						 when h5_id=96 and source IN('500','600','200','300') then '快手直播'
						 else '快手信息流' end
                        when platform = 'ximalaya' then '喜马拉雅'
                        when platform = 'huawei' then '华为'
						when platform IN ('feibiao','sdkjuhe') then case 
						                                    when  h5_id =163  then '百度聚屏'
						                                    when  h5_id IN (162,192,222,223,286)  then  '花螺直播'
                                                            when  h5_id= 176 and source = '001' then 'SDK聚合'
															end
                        when platform ='tangdouapp' then case when h5_id =171 and source ='001'  then'糖豆信息流'                                      
						                                      when h5_id =174 and source ='101' then'糖豆直播间'
															  when h5_id =258 and source ='002'then '糖豆信息流（落地页）'	---20240425新增该版位 
                                                              when h5_id =194 then '糖豆线下推广'													  
                                                              end 															  
						
                        end                d_pos
                     ,
                    case
                        when to_date(created_at) >= '2023-09-18' then --20230920增加例子来源
                            case
                                when platform = 'staff_share' then '海报裂变'
                                when platform = 'share' then '前端裂变（转介绍）'
                                else '投放' end
                        end                d_toufang_source

             -- from dw.tdlive_place_member --课程用户表
             -- where to_date(created_at) <= '${datebuf}'
             --from base)
             from base_add_baidu_aid)


   , department as (--id,name,department,user_group

    select id,
           name,
           -- department,
           case
               when department = 100 then '其他'
               when department = 200 then '教学服务部'
               when department = 300 then '北京内容'
               when department = 400 then '销售一部'
               when department = 500 then '销售二部'
               when department = 600 then '武汉内容'
               else '其他'
               end department,
           -- user_group,
           case
               when user_group = 401 then '杨烨A组'
               when user_group = 402 then '叶建民B组'
               when user_group = 403 then '李普球C组'
               when user_group = 404 then '刘坤D组'
               when user_group = 405 then '陈桑榆E组'
               when user_group = 406 then '赵子豪F组'
               when user_group = 407 then '尉中哲G组'
               when user_group = 408 then '夏栋粱H组'
               when user_group = 409 then '黄凯芬I组'
               when user_group = 410 then '金科J组'
               when user_group = 413 then '李京K组(离职)'
               when user_group = 412 then '龙星明L组'
               when user_group = 414 then '向怡M组'
               when user_group = 415 then '尼加提N组'
               when user_group = 416 then '朱宇航P组'
               when user_group = 417 then '鞠超O组'
               when user_group = 418 then '形体组'
               when user_group = 419 then '宋少波Q组'
               when user_group = 420 then '何平R组'
               when user_group = 421 then '王闯S组'
               when user_group = 422 then '吴迎港T组'
               when user_group = 423 then '付世伟U组'
               when user_group = 424 then '红美Y组'
               when user_group = 425 then '李媛V组'
               when user_group = 426 then '许浩X组'
               when user_group = 427 then '艾文佳W组'
               when user_group = 428 then '成冠Z组'
               when user_group = 429 then '曹玉飞A2组'
               when user_group = 501 then '舞蹈组'
               when user_group = 502 then '钢琴组'
               when user_group = 503 then '张勇小组'
               when user_group = 504 then '余华谦小组'
               when user_group = 505 then '危立聪小组'
               when user_group = 506 then '康鑫组'
               when user_group = 507 then '李树慧组'
               when user_group = 508 then '王文一组'
               when user_group = 509 then '杨西跃组'
               when user_group = 510 then '蒋鹏组'
               when user_group = 511 then '黄家安组'
               when user_group = 512 then '刘洋组'
               when user_group = 513 then '廖成组'
               when user_group = 514 then '孙万军组'
               when user_group = 515 then '周卫组'
               when user_group = 516 then '范铭劲组'
               when user_group = 517 then '聂羽组'
               when user_group = 518 then '沈倩文组'
               when user_group = 519 then '龙泽林组'
               when user_group = 520 then '李铭组'
               when user_group = 521 then '杨俊峰组'
               when user_group = 522 then '吴昊小组'
               when user_group = 523 then '章其明组'
               when user_group = 430 then '陈靖彪Z组'--20231208新增
               when user_group = 431 then '刘闯A6组'
               when user_group = 432 then '邹娣AA组'
               when user_group = 524 then '杨小浒小组'
               when user_group = 525 then '郑巍槐组'
               else '其他'
               end user_group

    from dw.tdlive_place_sales
    -- where status=1??
)


insert
OVERWRITE
table
dw.tdlive_place_member_parse
PARTITION
(
dt = '${datebuf}'
)

select --t1.*,
       t1.id,
       t1.platform,
       t1.platform_id,
       t1.aid,
       t1.cid,
       t1.p_source,
       t1.openid,
       t1.unionid,
       t1.mobile,
       t1.age,
       t1.sales_id,
       t1.h5_id,
       t1.sms_pay,
       t1.report_link,
       t1.created_at,
       t1.updated_at,
       t1.intention_level,
       t1.home_work_num,
       t1.max_sale_status,
       t1.d_created_dt,
       t1.d_platform,
       t1.d_adid,
       t1.d_if1yuan,

       max(if(t3.ex_unionid is not null, 1, 0))   d_ifwx,
       nvl(t2.cat, '其他')                        cat,
       t2.price,
       case when t2.price = 0 then  0
		      when t2.price = 600 then 6
			  when t2.price = 990 then 9.9 --20240425新增9.9元价格
               else 1 end                      pricetype
        ,
       max(if(t4.member_id is not null, 1, 0))    d_if1yuan_order
        ,
       t4.price                                   d_price_order
        ,
       t4.refunds                                 d_ifrefunds_order
        ,
       t1.d_platform_big,
       t1.d_pos,
       t1.platform_old,
       t1.report_link_old,
       t1.xe_id,
       t1.is_get_ticket,
       t1.special_id,
       t1.corpid,
       t1.goods_name,
       t1.goods_name_period,
       t1.d_toufang_source,
       max(if(t3_2.ex_unionid is not null, 1, 0)) d_ifwx_12days,
       max(if(t3_3.ex_unionid is not null, 1, 0)) d_ifwx_alldays,
       t4.trade_state,
       t5.name,
       t5.department,
       t5.user_group,
       t1.d_sucai_id,
       case when t2.link_type=1 then '小程序助手'
		      when t2.link_type=2 then '获客助手'
			  when t2.link_type=3 then '企微活码'
			  end link_type,
			  case when t2.price = 0 then  case 
			                               when  h5_id in (12,43,48,65,66,69,70,71,72,84,92,93,94,95,143,187,220) then '0元有手机号'
										   else '0元无手机号' end 
				   when t2.price = 600 then case  
					                       when  h5_id IN(230,231) then '6元有手机号'
					                       else '6元无手机号' end 
										   --20240430新增 6元无手机号链路
				   when t2.price = 990 and h5_id IN(247,248,249,250,251,252,282,280) then '9.9元有手机号'--20240425新增9.9元有手机号链路
																								     --20240510新增282
                   when t2.price NOT IN (0,600,990) then case 
				                                         when  h5_id IN (22,133,134,135,136,137,138,139,141,169,170,172,173,175,177,178,179,180,181,193,197,198,199,202,203,204,219,215,216,225,226,227,228,229,234,235,260,261,262,263,264,265,267,268,276) then '1元无手机号'	
														 --20240425新增 h5_id 175,该ID上线时未清晰标明链路类型,导致默认归到1元有手机号，于今天修改调整到1元无手机号。
					                                      --20240426新增 260,261
														  --20240428新增 262--265 枚举
														  --20240429新增267 268 
														  --20240508新增276
                                                         else '1元有手机号' end 
                      end	link_type_v2
 from mid t1
         left join
     (
         -- 品类
         select id
              ,case
                    when bussiness_line = 'appkphtrc9e6132' then '古典舞'--原 舞蹈
                    when bussiness_line = 'appgxppmvex5184' then '形体'
                    when bussiness_line = 'appcafhwq5q8671' then case  when id IN(81,140,233) then '养生'
					                                              when id IN( 195,196,201,207,208,209,238,239,281,282,278,279,280) then '瑜伽'
																else '太极' end 
                    else '其他'
             end cat
              ,price  -- =0为0元链接，<>0为1元链接
              ,link_type	--		 
         from dw.tdlive_place_h5 --落地页表
		 where id<>1
         group by id,
                  case
                      when bussiness_line = 'appkphtrc9e6132' then '古典舞'--原 舞蹈
                      when bussiness_line = 'appgxppmvex5184' then '形体'
                      when bussiness_line = 'appcafhwq5q8671' then case  when id IN(81,140,233) then '养生'
					                                              when id IN( 195,196,201,207,208,209,238,239,281,282,278,279,280) then '瑜伽'
																else '太极' end 
                      else '其他'
                      end
					  ,price
					  ,link_type) t2
     on t1.h5_id = t2.id
         left join addwx t3--当天加v
                   on t1.unionid = t3.ex_unionid and t1.d_created_dt = t3.dt

         left join addwx t3_2--12天内加v
                   on t1.unionid = t3_2.ex_unionid and t3_2.dt >= t1.d_created_dt and
                      t3_2.dt <= date_add(t1.d_created_dt, 11)

         left join addwx t3_3--后续加v
                   on t1.unionid = t3_3.ex_unionid

         left join place_order t4
--                    on t1.d_created_dt = t4.dt and t1.id = t4.member_id;
                   on t4.dt >= t1.d_created_dt
                       and t4.dt <= date_add(t1.d_created_dt, 11)
                       and t1.id = t4.member_id
         left join (select id, name, department, user_group
                    from department
                    group by id, name, department, user_group) t5
                   on t1.sales_id = t5.id
group by t1.id,
         t1.platform,
         t1.platform_id,
         t1.aid,
         t1.cid,
         t1.p_source,
         t1.openid,
         t1.unionid,
         t1.mobile,
         t1.age,
         t1.sales_id,
         t1.h5_id,
         t1.sms_pay,
         t1.report_link,
         t1.created_at,
         t1.updated_at,
         t1.intention_level,
         t1.home_work_num,
         t1.max_sale_status,
         t1.d_created_dt,
         t1.d_platform,
         t1.d_adid,
         t1.d_if1yuan,

--        max(if(t3.ex_unionid is not null, 1, 0)) d_ifwx,
         nvl(t2.cat, '其他'),
         t2.price,
         case when t2.price = 0 then  0
		      when t2.price = 600 then  6
			  when t2.price = 990 then 9.9
               else 1 end 
        ,
--        max(if(t4.member_id is not null, 1, 0))  d_if1yuan_order
--         ,
         t4.price
        ,
         t4.refunds
        ,
         t1.d_platform_big,
         t1.d_pos,
         t1.platform_old,
         t1.report_link_old,
         t1.xe_id,
         t1.is_get_ticket,
         t1.special_id,
         t1.corpid,
         t1.goods_name,
         t1.goods_name_period,
         t1.d_toufang_source,
         t4.trade_state,
         t5.name, t5.department, t5.user_group,
         t1.d_sucai_id,
		 case when t2.link_type=1 then '小程序助手'
		      when t2.link_type=2 then '获客助手'
			  when t2.link_type=3 then '企微活码'
			  end,
			  case when t2.price = 0 then    case 
			                                 when  h5_id in (12,43,48,65,66,69,70,71,72,84,92,93,94,95,143,187,220) then '0元有手机号'
										     else '0元无手机号' end 
					when t2.price = 600 then case  
					                         when  h5_id IN(230,231) then '6元有手机号'
					                         else '6元无手机号' end 
					when t2.price = 990 and h5_id IN(247,248,249,250,251,252,280) then '9.9元有手机号'
                    when t2.price NOT IN (0,600,990) then case 
					                                      when  h5_id IN (22,133,134,135,136,137,138,139,141,169,170,172,173,175,177,178,179,180,181,193,197,198,199,202,203,204,219,215,216,225,226,227,228,229,234,235,260,261
					,262,263,264,265,267,268,276) then '1元无手机号'	
                                                          else '1元有手机号' end 
                      end;									


dfs -touchz /olap/db/tdlive_place_member_parse/dt=${datebuf}/_SUCCESS;


