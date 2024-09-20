CREATE EXTERNAL TABLE IF NOT EXISTS dw.tdlive_place_member_history_parse
(
    id                  int COMMENT 'ID自增',
    platform            string COMMENT '平台',
    platform_id         string COMMENT '平台用户id',
    p_source            string COMMENT '渠道编号',
    unionid             string COMMENT '微信unionid',
    mobile              string COMMENT '手机号',
    sales_id            int COMMENT '绑定销售id',
    h5_id               int COMMENT 'h5素材id',
    report_link         string COMMENT '转化回传',
    report_link_json    string comment '转化回传json',
    special_id          string COMMENT '专栏ID',
    created_at          string COMMENT '创建时间',
    d_created_dt        string COMMENT '扩展-创建日期',
    d_adid              string COMMENT '解析-投放id(广告计划id)',
    d_cat               string COMMENT '扩展-品类(古典舞、形体、太极、其他)',
    d_price             string COMMENT '扩展-h5id价格',
    d_pricetype         int COMMENT '扩展-h5id价格类型(0、1)，=0为0元链接，<>0为1元链接',
    d_platform_big      string comment '扩展-聚合渠道(头条、腾讯、百度、快手)',
    d_pos               string COMMENT '扩展-版位(头条直播、头条信息流、百度搜索、百度信息流、腾讯视频号、腾讯朋友圈等（腾讯从20230801开始区分）)',
    d_goods_name        string comment '专栏',
    d_goods_name_period string comment '期次',
    d_toufang_source    string comment '扩展-例子来源,20230918开始',
    d_sucai_id          string COMMENT '解析-素材id'
)
    COMMENT '直播舞蹈大单课训练营用户表解析扩展(全量表)-老用户(默认已支付加v)'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/olap/db/tdlive_place_member_history_parse/';

set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;

with base as (select member_id           id
                   , platform
                   , platform_id
                   , p_source
                   , unionid
                   , mobile
                   , sales_id
                   , h5_id
                   , report_link
                   , report_link_json
                   , special_id
                   , created_at
                   , to_date(created_at) d_created_dt
                   ,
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
					  when platform = 'oppo' --20240315新增oppo
                            and substr(report_link, instr(report_link, 'mastplanid') + 11, 9) rlike '^\\d+$'--数字
                            and length(substr(report_link, instr(report_link, 'mastplanid') + 11, 9)) = 9
                            then substr(report_link, instr(report_link, 'mastplanid') + 11, 9)
                      when platform = 'kuaishou' --20231221新增快手
                          and substr(report_link, instr(report_link, 'aid') + 4, 10) rlike '^\\d+$'--数字
                          and length(substr(report_link, instr(report_link, 'aid') + 4, 10)) = 10
                          then substr(report_link, instr(report_link, 'aid') + 4, 10)
                      else 'other' end   d_adid

                  ,case
                     when platform = 'douyin' and report_link like '%promotionid%'--20231225增加头条2.0素材id
                     then
                         case
                         when substr(report_link, instr(report_link, 'material_id') + 12, 19) rlike '^\\d+$'--数字
                             and length(substr(report_link, instr(report_link, 'material_id') + 12, 19)) = 19 --19位
                             then substr(report_link, instr(report_link, 'material_id') + 12, 19)
                         end
                  end d_sucai_id

                   , case
                         when platform = 'douyin' then '头条'
                         when platform in ('wx', 'wxmini', 'wxpcad', 'manual') then --platform=manual 从11月2号开始，归类为“腾讯”渠道，“腾讯视频号直播免费流“版位
                             case
                                 when get_json_object(report_link_json, '$.p_channel') like '%tmk%' then '短信'
                                 when get_json_object(report_link_json, '$.p_channel') like '%piaoquan%' then '票圈'
                                 else '腾讯'
                                 end
                         when platform = 'baidu' then '百度'
                         when platform = 'kuaishou' then '快手'
                         when platform = 'ximalaya' then '喜马拉雅'
                         when platform = 'huawei' then '华为'
                         else platform
        end                              d_platform_big
                   , case
                         when platform = 'douyin' then
                             case
                                 when report_link like '%anchor_id%' or report_link like '%live%' then --'头条直播' --20231107新增头条直播免费流版位
                                     case when h5_id in (2, 34) and p_source in ('200','201','202','203','204','205') --20231130-增加34
                                          and report_link like '%halfpage=1&%' then '头条直播免费流'
                                      else '头条直播' end
                                 else '头条信息流'
                                 end
                         when platform in ('wx', 'wxmini', 'wxpcad', 'manual') then --'腾讯'--20230918wx非常规投放渠道和版位兼容
                             case
                                 when get_json_object(report_link_json, '$.p_channel') like '%tmk%' or
                                      get_json_object(report_link_json, '$.p_channel') like '%piaoquan%' then p_source
                                 else
                                     case
                                         when to_date(created_at) >= '2023-08-01' and platform = 'wx' and h5_id IN(9,106)
                                             and report_link not like '%form_type=2&%' then '腾讯朋友圈' ---240226新增h5_id=106
                                         when to_date(created_at) >= '2023-08-01' and platform = 'wx' and h5_id IN(9,106)
                                             and report_link like '%form_type=2&%' then --'腾讯视频号'
                                                      case when p_source in ('501', '103','004') then '腾讯公众号'--20231103新增古典舞品类腾讯视频号版位 ---20240226新增h5_id=106,source=004
                                                      else '腾讯视频号' end ---20240226新增h5_id=106
                                         when to_date(created_at) >= '2023-08-01' and platform = 'wxpcad' and h5_id IN(9,106)
                                             then '腾讯pcad'
                                         when to_date(created_at) >= '2023-10-26' and platform = 'wx' and h5_id = 46
                                             then '腾讯视频号直播'
                                         when to_date(created_at) >= '2024-02-19' and platform = 'wx' and h5_id = 89 --新增链接：弃用46，新增89
                                             then '腾讯视频号直播'
                 -- 20231030新增太极品类腾讯版位区分
                                 when platform = 'wx' and h5_id IN(25,76) and p_source in ('001', '100') then '腾讯朋友圈' --20240126新增soure=100 --20240226新增h5_id=76
                                 when platform = 'wx' and h5_id IN(25,76) and p_source IN('003','107','007')  then '腾讯公众号'                    --20240226新增h5_id=76  & source=107,007
                                 when platform = 'wx' and h5_id IN(24,76) and report_link like '%form_type=2&%' then '腾讯视频号'                  --20240226新增h5_id=76
                                 when platform = 'wxpcad' and h5_id IN(25,76,126,135)then '腾讯pcad'                                                       --20240226新增h5_id=76
                                 when platform = 'manual' then '腾讯视频号直播免费流'
                                 when platform = 'wx' and h5_id = 75 then '腾讯视频号直播间付费流'--20240108新增
                                 when platform = 'wx' and h5_id = 82 then '腾讯地推'--20240123新增
                                         else '腾讯'
                                         end
                                 end
                         when platform = 'baidu' and report_link like '%a_id%' then
--                              case
--                                  when substr(report_link, instr(report_link, 'a_id') + 5, 5) like '%ss%' then '百度搜索'
--                                  when substr(report_link, instr(report_link, 'a_id') + 5, 5) like '%xxl%' then '百度信息流'
--                                  end
                            case when report_link like '%a_id=xxl%' then '百度信息流'--20231214 部分代理配置异常，xxl优先
                                 when report_link like '%a_id=ss%' then '百度搜索'
                            end

                         -- oppo从11月21开始，增加信息流版位分类。 vivo 增加信息流版位
                         when platform = 'oppo' then 'oppo信息流'

                         when platform = 'vivo' then 'vivo信息流'


                         when platform = 'kuaishou' then case
						 when h5_id=96 and p_source IN(500,600,200,300) then '快手直播'
						 else '快手信息流' end
                         when platform = 'ximalaya' then '喜马拉雅'
                         when platform = 'huawei' then '华为'
                   end d_pos
                   , case
                         when to_date(created_at) >= '2023-09-18' then --20230920增加例子来源
                             case
                                 when platform = 'staff_share' then '海报裂变'
                                 when platform = 'share' then '前端裂变（转介绍）'
                                 else '投放' end
        end                              d_toufang_source
        , case when platform = 'baidu' then get_json_object(report_link_json,'$.bd_vid') end bd_vid --20240108增加百度投放id信息
              from dw.tdlive_place_member_history --课程用户表-老用户
              where to_date(created_at) <= '${datebuf}')


insert
OVERWRITE
table
dw.tdlive_place_member_history_parse
PARTITION
(
dt = '${datebuf}'
)


select t1.id
     , platform
     , platform_id
     , p_source
     , unionid
     , mobile
     , sales_id
     , h5_id
     , report_link
     , report_link_json
     , special_id
     , created_at
     , t1.d_created_dt
     --, t1.d_adid
     , case when platform='baidu' then t4.adid else t1.d_adid end --20240108增加百度投放id信息
     , nvl(t2.cat, '其他')
     , t2.price
     , if(t2.price = 0, 0, 1)
     , t1.d_platform_big
     , t1.d_pos
     , t3.goods_name
     , split(split(t3.goods_name, '】')[0], '【')[1] goods_name_period
     , t1.d_toufang_source
     , t1.d_sucai_id
from base t1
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
         left join
     (select xe_id, goods_name
      from dw.tdlive_xiaoe_special
      group by xe_id, goods_name) t3
     on t1.special_id = t3.xe_id
left join --20240108增加百度投放id信息
       (
              select * from
              (
                     select click_id,get_json_object(report_link_json,'$.pid') adid,
                            row_number() over(partition by click_id order by created_at desc) rank
                     from dw.hd2016_marketing_ad_click--一个click_id仅对应一条记录，防止存在脏数据取最新记录
                     where click_id is not null and get_json_object(report_link_json,'$.pid') is not null
              ) temp
              where rank=1
                and adid rlike '^\\d+$'--数字
                and length(adid) = 9
       ) t4
       on t1.bd_vid=t4.click_id and t1.platform='baidu'
;


dfs -touchz /olap/db/tdlive_place_member_history_parse/dt=${datebuf}/_SUCCESS;
