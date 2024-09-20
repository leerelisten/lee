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

                   , case when p_source =''
			              OR p_source is null
			              then '无'
				          else p_source
			         end p_source_1
			--为匹配手工h5维表中的p_source为空的定义为“无”的情况

				    ,case when platform ='douyin'
						  and report_link like '%live%'
						  then 'live'
						  else '无'
			         end live
			--为匹配手工h5维表中头条渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”

		           ,case when platform ='baidu'
						 then
						   case when report_link like '%a_id=ss%'
				                then 'a_id=ss'
		                        when report_link like '%a_id=xxl%'
							    then 'a_id=xxl'
                                else '无'
						   end
                         else '无'
					end a_id
			--为匹配手工h5维表中百度渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”

			       ,case when platform ='wx'
			             and report_link like '%form_type=2%'
			             then 'form_type=2'
				         else '无'
			        end form_type
			--为匹配手工h5维表中腾讯渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”

                   -- 头条优先link中取promotionid、值不合规时取adid；
                   -- 腾讯取weixinadinfo和wx_aid
                  ,case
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
                         when to_date(created_at) >= '2023-09-18' then --20230920增加例子来源
                             case
                                 when platform = 'staff_share' then '海报裂变'
                                 when platform = 'share' then '前端裂变（转介绍）'
                                 else '投放' end
        end                              d_toufang_source
        , case when platform = 'baidu' then get_json_object(report_link_json,'$.bd_vid') end bd_vid --20240108增加百度投放id信息
		, case when platform IN('wx','wxmini','wxpcad','manual') and report_link like '%qz_gdt%'
		  then get_json_object(report_link_json,'$.qz_gdt') end qz_gdt ---20240401新增腾讯素材ID
		, case when platform = 'douyin' then regexp_extract(report_link,'clickid=([a-zA-Z0-9.]+)',1) end clickid --20240702增加抖音(直播)投放id
              from dw.tdlive_place_member_history --课程用户表-老用户
              where to_date(created_at) <= '${datebuf}'
			  and h5_id<>1)



, base_v1 as (
              select
			        t1.id
                   ,t1.platform
                   ,t1.platform_id
                   ,t1.p_source
                   ,t1.unionid
                   ,t1.mobile
                   ,t1.sales_id
                   ,t1.h5_id
                   ,t1.report_link
                   ,t1.report_link_json
                   ,t1.special_id
                   ,t1.created_at
                   ,t1.d_created_dt
				   ,t1.d_adid
				   ,t1.d_sucai_id
				   ,t1.d_toufang_source
				   ,t1.bd_vid
				   ,t1.qz_gdt
				   ,t2.d_cat
				   ,t2.platform_type
				   ,t2.d_pos
				   ,t2.link_type
				   ,t1.clickid
              from (select *
			        ,concat(live,'-',a_id,'-',form_type) dbt_live_aid_formtype ---组合参数，为了匹配h5手工维表
			  from base
			  )t1

			  left join

			  (select
			  platform 								--渠道参数
		     ,h5_id
		     ,dbt_live_aid_formtype 				--组合参数
		     ,platform_type 						--渠道信息
		     ,d_pos 								--版位信息
		     ,d_cat 								--品类信息
		     ,link_type 							--链路类型
		 ,CASE WHEN p_source ='1' THEN '001'
		       WHEN p_source ='2' THEN '002'
			   WHEN p_source ='3' THEN '003'
			   WHEN p_source ='4' THEN '004'
			   WHEN p_source ='5' THEN '005'
			   WHEN p_source ='6' THEN '006'
			   WHEN p_source ='7' THEN '007'
			   WHEN p_source ='8' THEN '008'
			   WHEN p_source ='9' THEN '009'
               ELSE p_source END 	p_source_1
			  from  dim.tdlive_place_h5_history
			   where  from_unixtime(unix_timestamp(updated_at,'yyyy/MM/dd'),'yyyy-MM-dd')='2024-05-15'
			   ) t2
			  on t1.platform=t2.platform
			  and t1.h5_id=t2.h5_id
			  and t1.p_source_1=t2.p_source_1
              and t1.dbt_live_aid_formtype=t2.dbt_live_aid_formtype
			 )



, base_v2 as (
           select
		    t3.id
		   ,t3.platform
		   ,t3.platform_id
		   ,t3.p_source
		   ,t3.unionid
		   ,t3.mobile
		   ,t3.sales_id
		   ,t3.h5_id
		   ,t3.report_link
		   ,t3.report_link_json
		   ,t3.special_id
		   ,t3.created_at
		   ,t3.d_created_dt
		   ,t3.d_adid
		   ,t3.d_sucai_id
		   ,t3.d_toufang_source
		   ,t3.bd_vid
		   ,t3.qz_gdt
		   ,t4.d_cat
		   ,t4.platform_type
		   ,t4.d_pos
		   ,t4.link_type
		   ,t3.clickid
		   from base t3
		   left join
		   (select
						h5_id
						,category            d_cat                   	--品类信息
						,platform            platform_type              --渠道信息
						,platform_section    d_pos      				--版位信息
						,link_type                						--链路类型
			     from (select
			            h5_id
						,category
						,case when platform ='douyin' then '抖音'
    						  when platform IN ('wx','wxpcad','wxyoulianghui') then '腾讯'
							  when platform = 'baidu' then '百度'
							  when platform = 'oppo'  then 'oppo'
							  when platform = 'vivo'  then 'vivo'
							  when platform = 'kuaishou' then '快手'
							  when platform = 'ximalaya' then '喜马拉雅'
							  when platform = 'huawei' then '华为'
							  when platform = 'feibiao' then '非标'
							  when platform = 'sdkjuhe' then 'SDK聚合'
							  when platform = 'tangdouapp' then '糖豆'
							  when platform = 'share' then '前段转介绍'
							  when platform = 'staff_share' then '后端转介绍'
							  when platform = 'other' then '其他'
							  when platform = 'manual' then '导入'
							  else platform  end  platform
						,case when platform_section = '腾讯视频号付费流'  then '腾讯视频号直播付费流'
        					  when platform_section = '腾讯视频号免费流'  then '腾讯视频号直播免费流'
							  when platform_section = '腾讯视频号直播'    then '腾讯视频号直播免费流'
                              when platform_section = '腾讯视频号'        then '腾讯视频号信息流'
							  else platform_section
						 end platform_section
						,concat(cast(CASE WHEN pmod(price,100)=0
										  THEN cast(round(price/100,0) AS int)
										  ELSE cast(round(price/100,2) AS string)
                                     END as string),'元',if(mobile_show IN(1,2),'有手机号','无手机号')) link_type
			            ,ROW_NUMBER() OVER (PARTITION BY h5_id ORDER BY updated_at desc) row_1 --取更新后的最新一条
			  from dw.tdlive_dim_place_h5
			  where to_date(created_at)>='2024-05-15'
              group by
			  h5_id
			  ,category
			  ,platform
			  ,platform_section
			  ,concat(cast(CASE WHEN pmod(price,100)=0
										  THEN cast(round(price/100,0) AS int)
										  ELSE cast(round(price/100,2) AS string)
                                     END as string),'元',if(mobile_show IN(1,2),'有手机号','无手机号'))
			  ,updated_at
			  )tt
			  where row_1=1
			  )t4
			  on t3.h5_id=t4.h5_id
)





, base_v3 as (
           select *
		   from
				(
				select *
				from base_v1

				union all

				select *
				from  base_v2
				) tt
		   where d_cat <>''
		    OR   d_cat  is not null
)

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
	        when platform='douyin' and t1.d_adid='other' then t6.adid
			else t1.d_adid end --20240108增加百度投放id信息
     , nvl(t1.d_cat, '其他')
     , t2.price
     , case when t2.price = 0 then  0
		      when t2.price = 600 then  6
			  when t2.price = 990 then 9.9--20240425新增9.9元价格
               else 1 end
     , t1.platform_type
     , t1.d_pos
     , t3.goods_name
     , split(split(t3.goods_name, '】')[0], '【')[1] goods_name_period
     , t1.d_toufang_source
     , case when platform IN('wx','wxmini','wxpcad') and report_link like '%qz_gdt%'
	 then t5.tx_sucai_id else t1.d_sucai_id end  d_sucai_id
	 ,case when t2.link_type=1 then '小程序'
		      when t2.link_type=2 then '获客助手'
			  when t2.link_type=3 then '活码'
			  when t2.link_type=4 then '新一键授权'
 end link_type
	 ,t1.link_type	link_type_v2
from base_v3 t1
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
		left join --20240702增加抖音(直播)投放id
       (
              select * from
              (
                     select click_id,get_json_object(report_link_json,'$.promotion_id') adid,
                            row_number() over(partition by click_id order by created_at desc) rank
                     from dw.hd2016_marketing_ad_click--一个click_id仅对应一条记录，防止存在脏数据取最新记录
                     where click_id is not null and get_json_object(report_link_json,'$.promotion_id') is not null
              ) temp
              where rank=1
                and adid rlike '^\\d+$'--数字
                and length(adid) = 19
       ) t6
       on t1.clickid=t6.click_id and t1.platform='douyin'
;


dfs -touchz /olap/db/tdlive_place_member_history_parse/dt=${datebuf}/_SUCCESS;
