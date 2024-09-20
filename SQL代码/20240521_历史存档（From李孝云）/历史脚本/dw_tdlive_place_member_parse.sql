-- alter table dw.tdlive_place_member_parse change column col1 d_platform_big	string	comment	 '扩展-聚合渠道(头条、腾讯、百度、快手)';
-- alter table dw.tdlive_place_member_parse add columns (d_ifwx_alldays int COMMENT '扩展-是否加v(1是、0否),unionid匹配加v表') cascade;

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
    d_toufang_source string comment '扩展-前端例子来源,20230918开始',
    d_ifwx_12days              int COMMENT '扩展-近12天内是否加v(1是、0否),unionid匹配加v表',
    d_ifwx_alldays              int COMMENT '扩展-是否加v(1是、0否),unionid匹配加v表'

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

with place_order as (select to_date(created_at) dt, member_id, price, refunds --退款大概24小时窗口，所以会有延迟
                     from dw.tdlive_place_order--存在单用户出现多次
                     where trade_state is not null
                       and trim(trade_state) <> ''
                     group by to_date(created_at), member_id, price, refunds)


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
                     ,case when nvl(t2.report_link, t1.report_link) like '%p_channel%' and nvl(t2.report_link, t1.report_link) like '%tmk%' then 'tmk'
                            when nvl(t2.report_link, t1.report_link) like '%p_channel%' and nvl(t2.report_link, t1.report_link) like '%piaoquan%' then 'piaoquan'
                    end channel,
                  t1.p_source source

              from (select *
                    from dw.tdlive_place_member --课程用户表
                    where to_date(created_at) <= '${datebuf}') t1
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
      group by ex_unionid, to_date(created_at)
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
                 when platform in ('wx', 'wxmini', 'wxpcad') then
                     case
                         when channel like '%tmk%' then '短信'
                         when channel like '%piaoquan%' then '票券'
                         else '腾讯'
                         end
                 when platform = 'baidu' and report_link like '%a_id%' then
                     case
                         when substr(report_link, instr(report_link, 'a_id') + 5, 5) like '%ss%' then '百度搜索'
                         when substr(report_link, instr(report_link, 'a_id') + 5, 5) like '%xxl%' then '百度信息流'
                         end
                 when platform = 'kuaishou' then '快手'
                 end                d_platform,


             -- 头条优先link中取promotionid、值不合规时取adid；
             -- 腾讯取weixinadinfo和wx_aid
             case
                 when platform = 'douyin' and report_link like '%promotionid%'
                     then
                     case
                         when substr(report_link, instr(report_link, 'promotionid') + 12, 19) rlike '^\\d+$'--数字
                             and length(substr(report_link, instr(report_link, 'promotionid') + 12, 19)) = 19 --19位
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
                 else 'other' end   d_adid,


             if(sales_id > 0, 1, 0) d_if1yuan

             -- ,mobile
             -- ,platform_id --无手机号：mobile为空，且排除platform_id开头是refunds:的用户

              ,
             case
                 when platform = 'douyin' then '头条'
                 -- when platform in ('wx', 'wxmini', 'wxpcad') then '腾讯'--20230918wx非常规投放渠道和版位兼容
                 when platform in ('wx', 'wxmini', 'wxpcad') then
                     case
                         when channel like '%tmk%' then '短信'
                         when channel like '%piaoquan%' then '票券'
                         else '腾讯'
                         end
                 when platform = 'baidu' then '百度'
                 when platform = 'kuaishou' then '快手'
                 else platform
                 end                d_platform_big
              ,
             case
                 when platform = 'douyin' then
                     case
                         when report_link like '%anchor_id%' or report_link like '%live%' then '头条直播'
                         else '头条信息流'
                         end
                 when platform in ('wx', 'wxmini', 'wxpcad') then --'腾讯'--20230918wx非常规投放渠道和版位兼容
                     case
                         when channel like '%tmk%' or channel like '%piaoquan%' then source
                         else
                             case
                                 when to_date(created_at) >= '2023-08-01' and platform = 'wx' and h5_id = 9
                                     and report_link not like '%form_type=2&%' then '腾讯朋友圈'
                                 when to_date(created_at) >= '2023-08-01' and platform = 'wx' and h5_id = 9
                                     and report_link like '%form_type=2&%' then '腾讯视频号'
                                 when to_date(created_at) >= '2023-08-01' and platform = 'wxpcad' and h5_id = 9
                                     then '腾讯pcad'
                                 else '腾讯'
                                 end
                         end
                 when platform = 'baidu' and report_link like '%a_id%' then
                     case
                         when substr(report_link, instr(report_link, 'a_id') + 5, 5) like '%ss%' then '百度搜索'
                         when substr(report_link, instr(report_link, 'a_id') + 5, 5) like '%xxl%' then '百度信息流'
                         end
                 when platform = 'kuaishou' then '快手'
                 end                d_pos
      ,case when to_date(created_at)>='2023-09-18' then --20230920增加例子来源
            case when platform='staff_share' then '海报裂变'
                    when platform='share' then '前端裂变（转介绍）'
                else '投放' end
      end d_toufang_source

             -- from dw.tdlive_place_member --课程用户表
             -- where to_date(created_at) <= '${datebuf}'
      from base)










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

       max(if(t3.ex_unionid is not null, 1, 0)) d_ifwx,
       nvl(t2.cat, '其他') cat,
       t2.price,
       if(t2.price = 0, 0, 1) pricetype
        ,
       max(if(t4.member_id is not null, 1, 0))  d_if1yuan_order
        ,
       t4.price                            d_price_order
        ,
       t4.refunds                          d_ifrefunds_order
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
       max(if(t3_3.ex_unionid is not null, 1, 0)) d_ifwx_alldays

from mid t1
         left join
     (
         -- 品类
         select id
              , case
                    when bussiness_line = 'appkphtrc9e6132' then '古典舞'--原 舞蹈
                    when bussiness_line = 'appgxppmvex5184' then '形体'
                    when bussiness_line = 'appcafhwq5q8671' then '太极'
                    else '其他'
             end cat
              , price -- =0为0元链接，<>0为1元链接
         from dw.tdlive_place_h5 --落地页表
         group by id,
                  case
                      when bussiness_line = 'appkphtrc9e6132' then '古典舞'--原 舞蹈
                      when bussiness_line = 'appgxppmvex5184' then '形体'
                      when bussiness_line = 'appcafhwq5q8671' then '太极'
                      else '其他'
                      end, price) t2
     on t1.h5_id = t2.id
         left join addwx t3--当天加v
     on t1.unionid = t3.ex_unionid and t1.d_created_dt = t3.dt

    left join addwx t3_2--12天内加v
     on t1.unionid = t3_2.ex_unionid and t3_2.dt >= t1.d_created_dt and t3_2.dt <= date_add(t1.d_created_dt, 11)

    left join addwx t3_3--后续加v
     on t1.unionid = t3_3.ex_unionid

         left join place_order t4
--                    on t1.d_created_dt = t4.dt and t1.id = t4.member_id;
                   on t4.dt >= t1.d_created_dt
                       and t4.dt <= date_add(t1.d_created_dt, 11)
                       and t1.id = t4.member_id
group by       t1.id,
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
       if(t2.price = 0, 0, 1)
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
       t1.d_toufang_source

;




