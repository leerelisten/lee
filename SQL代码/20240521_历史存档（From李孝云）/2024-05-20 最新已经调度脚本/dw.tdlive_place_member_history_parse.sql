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
    d_sucai_id          string COMMENT '解析-素材id',
	d_link_type         string  COMMENT '链路类型', --1 -小程序助手 2--获客助手 3--企微活码 4-其他
    d_link_type_v2      string COMMENT '链路类型v2'
	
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
                         when platform in ('wx', 'wxmini', 'wxpcad', 'manual','wxyoulianghui') then --platform=manual 从11月2号开始，归类为“腾讯”渠道，“腾讯视频号直播免费流“版位
                             case
                                 when get_json_object(report_link_json, '$.p_channel') like '%tmk%' then '短信'
                                 when get_json_object(report_link_json, '$.p_channel') like '%piaoquan%' then '票圈'
                                 else '腾讯'
                                 end
                         when platform = 'baidu' then '百度'
                         when platform = 'kuaishou' then '快手'
                         when platform = 'ximalaya' then '喜马拉雅'
                         when platform = 'huawei' then '华为'
						 when platform = 'feibiao' then '非标'
						 when platform = 'tangdouapp' then '糖豆APP'
                         else platform
        end                              d_platform_big
                   , case
                         when platform = 'douyin' then
                             case
                                 when report_link like '%anchor_id%' or report_link like '%live%' then --'头条直播' --20231107新增头条直播免费流版位
                                     case when h5_id in (2, 34,177,178,179,180,181,216,215,244,312) and p_source in ('200','201','202','203','204','205') --20231130-增加34
									 --2024-04-25 新增244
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
                                 when platform = 'wx' and h5_id IN(25,76,293,294) and p_source IN('003','107','007')  then '腾讯公众号'                    --20240226新增h5_id=76  & source=107,007
								                                 --20240514新增 293 294
                                 when platform = 'wx' and h5_id IN(24,76) and report_link like '%form_type=2&%' then '腾讯视频号'                  --20240226新增h5_id=76
                                 when platform = 'wxpcad' and h5_id IN(25,76,126,135,213,231,275,281,282,306)then '腾讯pcad'                                                       --20240226新增h5_id=76
								 --20240507新增275
								 --20240521新增306
                                 when platform in('manual','wx') and h5_id IN(303,313,314)  then '腾讯视频号直播免费流'
                                 when platform = 'wx' and h5_id IN (75,272,325,326,327) then '腾讯视频号直播间付费流'--20240108新增
								 --20240507新增272
                                 when platform = 'wx' and h5_id IN (82,247,248,249,250,251,252,253,254,255,256)  then '腾讯地推'--20240123新增
								                                                                                                --20240425新增247--256 
								 when platform = 'wxyoulianghui' and h5_id IN (302,316) then '腾讯优量汇' --20240522新增版位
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
                         when platform = 'baidu' and h5_id in (296,301,307) then '百度付费直播' --20240516新增百度付费直播 --20240520新增301
						 --20240522新增307
                         -- oppo从11月21开始，增加信息流版位分类。 vivo 增加信息流版位
                         when platform = 'oppo' then 'oppo信息流'
                         when platform = 'vivo' then 'vivo信息流'
                         when platform = 'kuaishou' then case
						 when h5_id=96 and p_source IN('500','600','200','300') then '快手直播'
						 else '快手信息流' end
                         when platform = 'ximalaya' then '喜马拉雅'
                         when platform = 'huawei' then '华为'
						 when platform = 'share' then '前端转介绍'
						 when platform = 'staff_share' then '后端转介绍'
						 when platform = 'feibiao' then case when  h5_id =131 then '百度聚屏'
						                                    when  h5_id IN (162,192,222,223,286) then  '花螺直播' 
															when h5_id =176 and p_source='001' then 'SDK聚合'
															when  h5_id=308 then '短信'
															when  h5_id=309 then '私域'
															when  h5_id IN (323,328,329,330,331,332)   then 'TMK'
															end 
						 when platform ='tangdouapp' then case when h5_id =171 and p_source ='001'  then'糖豆信息流'                                      
						                                       when h5_id =174 and p_source ='101' then'糖豆直播间'
															   when h5_id =258 and p_source ='002'then '糖豆信息流（落地页）'---20240425 新增该版位	
                                                               when h5_id =194 then '糖豆线下推广'	
                                                               end 
                   end d_pos
                   , case
                         when to_date(created_at) >= '2023-09-18' then --20230920增加例子来源
                             case
                                 when platform = 'staff_share' then '海报裂变'
                                 when platform = 'share' then '前端裂变（转介绍）'
                                 else '投放' end
        end                              d_toufang_source
        , case when platform = 'baidu' then get_json_object(report_link_json,'$.bd_vid') end bd_vid --20240108增加百度投放id信息
		, case when platform IN('wx','wxmini','wxpcad','manual') and report_link like '%qz_gdt%' 
		  then get_json_object(report_link_json,'$.qz_gdt') end qz_gdt ---20240401新增腾讯素材ID
              from dw.tdlive_place_member_history --课程用户表-老用户
              where to_date(created_at) <= '${datebuf}'
			  and h5_id<>1)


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
     , case when platform='baidu' then t4.adid 
	        when platform='wxpcad'then t5.tx_adid 
			else t1.d_adid end --20240108增加百度投放id信息
     , nvl(t2.cat, '其他')
     , t2.price
     , case when t2.price = 0 then  0
		      when t2.price = 600 then  6
			  when t2.price = 990 then 9.9--20240425新增9.9元价格
               else 1 end 
     , t1.d_platform_big
     , t1.d_pos
     , t3.goods_name
     , split(split(t3.goods_name, '】')[0], '【')[1] goods_name_period
     , t1.d_toufang_source
     , case when platform IN('wx','wxmini','wxpcad') and report_link like '%qz_gdt%'
	 then t5.tx_sucai_id else t1.d_sucai_id end  d_sucai_id
	 ,case when t2.link_type=1 then '小程序助手'
		      when t2.link_type=2 then '获客助手'
			  when t2.link_type=3 then '企微活码'
 end link_type,
	                case when t2.price = 0 then case 
			                                    when  h5_id in (240,241,242,243,245,246,40,41,42,44,12,43,48,65,66,69,70,71,72,84,92,93,94,95,143,187,220) then '0元有手机号'
								                else '0元无手机号' end 
					when t2.price = 600   then  case 
					                            when  h5_id IN(230,231,304,306,302,320,319) then '6元有手机号' --20240521新增 304 306 20240524 新增 320 319 
												else '6元无手机号' end 
												---20240430 新增6元无手机号链路
					when t2.price = 990 and h5_id IN(247,248,249,250,251,252,282,280,201,207,209) then '9.9元有手机号'--20240425新增9.9元有手机号链路
					--20240510新增282
					--20240521新增201 207 209 
                    when t2.price NOT IN (0,600,990) then case 
					                                      when  h5_id IN (22,133,134,135,136,137,138,139,141,169,170,172,173,175,177,178,179,180,181,193,197,198,199,202,203,204,219,215,216,225,226,227,228,229,234,235,260,261
					,262,263,264,265,267,268,276,299,301,307) then '1元无手机号'	--20240425新增175,在这之前业务并未定义该H5_ID的链路导致数据默认归到有手机号
					--20240522新增307
					--20240428新增262--265 枚举
					--20240429新增267,268
					--20240508新增276
                    --20240518新增299 --20240520新增301
                                                          else '1元有手机号' end 
                      end	link_type_v2
from base t1
         left join
     (
         -- 品类
         select id
              , case
                    when bussiness_line = 'appkphtrc9e6132' then '古典舞'--原 舞蹈
                    when bussiness_line = 'appgxppmvex5184' then '形体'
                    when bussiness_line = 'appcafhwq5q8671' then case  
					                                              when id IN(81,140,233,300,310) then '养生'--20240523新增 300 310
					                                              when id IN( 195,196,201,207,208,209,238,239,281,282,278,279,280) then '瑜伽'
																  else '太极' end 
                    else '其他'
             end cat
              , price -- =0为0元链接，<>0为1元链接
              , link_type			  
         from dw.tdlive_place_h5 --落地页表
		 where id <> 1
         group by id,
                  case
                      when bussiness_line = 'appkphtrc9e6132' then '古典舞'--原 舞蹈
                      when bussiness_line = 'appgxppmvex5184' then '形体'
                      when bussiness_line = 'appcafhwq5q8671' then  case  when id IN(81,140,233,300,310) then '养生'
					                                              when id IN( 195,196,201,207,208,209,238,239,281,282,278,279,280) then '瑜伽'
																else '太极' end 
                      else '其他'
                      end, price,link_type) t2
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
	   left join 
		 (select *
          from (select click_id,
                       get_json_object(report_link_json, '$.dynamic_creative_id')       tx_sucai_id,
					   get_json_object(report_link_json, '$.adgroup_id')    tx_adid,
                       row_number() over (partition by click_id order by created_at desc) rank
                from dw.hd2016_marketing_ad_click--一个click_id仅对应一条记录，防止存在脏数据取最新记录
                where click_id is not null
                  and get_json_object(report_link_json, '$.dynamic_creative_id') is not null
				  and platform='tencent') temp
          where rank = 1) t5
		  on t1.qz_gdt=t5.click_id and t1.platform IN('wx','wxmini','wxpcad','manual')
;


dfs -touchz /olap/db/tdlive_place_member_history_parse/dt=${datebuf}/_SUCCESS;
