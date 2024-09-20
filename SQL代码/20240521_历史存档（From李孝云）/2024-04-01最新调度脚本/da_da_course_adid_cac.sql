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
with base as (
select t3.cdate                                 dt,
                     nvl(split(advertiser_name, '-')[3], '-') cat,
                     case
                         when t3.platform = 1 then '头条'
                         when t3.platform = 2 then '百度'
                         when t3.platform = 3 then '腾讯'
                         when t3.platform = 4 then '快手'
						 when t3.platform = 5 then 'oppo'
						 when t3.platform = 6 then 'vivo'
						 when t3.platform = 7 then '华为'
						 when t3.platform = 8 then '喜马拉雅'
                         else '其他' end                      platform,

                     case
                         when advertiser_name like '%1元%' then '1元'
                         when advertiser_name like '%0元%' then '0元'
						 when advertiser_name like '%6元%' then '6元'
                         else '未标记价格' end                price,
                     case
					     when advertiser_name like '%0元%' and 
						      advertiser_name like '%有号%' then '有手机号'
						 when 
							  (advertiser_name like '%1元新链接%'
                             or advertiser_name like '%0元%'
                             or advertiser_name like '%无手机号%'
                             or advertiser_name like '%无号%') then '无手机号'
                         else '有手机号' end                  mobile,
				    case
                         when advertiser_name like '%小程序助手%' then '小程序助手'
						 when advertiser_name like '%获客助手%' then '获客助手'
						 when advertiser_name like '%活码%' then '活码'
                         end              d_link_type,

                     case
                         when t3.platform = 1 then
                             case
                                 when advertiser_name like '%直播%' then '头条直播'
                                 else '头条信息流' end
                         when t3.platform = 2 then
                             case
                                 when advertiser_name like '%搜索%' then '百度搜索'
                                 when advertiser_name like '%信息流%' then '百度信息流'
                                 else '百度' end
                         when t3.platform = 3 then
                             case
                                 when advertiser_name like '%朋友圈%' then '腾讯朋友圈'
                                 when advertiser_name like '%视频号%' then '腾讯视频号'
                                 when lower(advertiser_name) like '%pcad%' then '腾讯pcad'
                                 when advertiser_name like '%公众号%' then '腾讯公众号'
                                 else '腾讯' end
                         when t3.platform = 4 then  case
						                                when advertiser_name like '%信息流%' then '快手信息流'
														when advertiser_name like '%直播%'then '快手直播'
														else '快手' end
						when t3.platform = 5 then  case
						                             when advertiser_name like '%信息流%' then 'oppo信息流'
											    else 'oppo' end	
						when t3.platform = 6 then  case
						                                when advertiser_name like '%信息流%' then 'vivo信息流'
													    else 'vivo' end	
                        when  t3.platform = 8 then 	 case
						                                when advertiser_name like '%信息流%' then '喜马拉雅'	
														end 												

                         end                                  pos,


                     nvl(split(advertiser_name, '-')[1], '-') name,
                     t3.advertiser_id                         costid,
                     t3.promotion_id                          adid,
                     cost,
                     show_cnt                                 dv,
                     click_cnt                                ck,


                     case
                         when advertiser_name like '%代投%' then '代投'
                         when advertiser_name like '%自投%' then '自投'
                         else '-' end                         type
                      ,
                     advertiser_name
                      ,
                     pay_count
                      ,
                     convert_cnt
               from (select
                      t1.cdate,t1.platform,t1.advertiser_id,t1.promotion_id,t1.cost,t1.show_cnt
                      ,t1.pay_count,t1.convert_cnt,t1.click_cnt
                      ,case when cast(t1.advertiser_id as string)='1795852043951107' and t1.cdate >='2024-04-20' and t1.cdate <='2024-04-28' 
                                                                                  then '乐学-YY-代投-太极-直播-40-1元无号-8户-获客助手'
                      	  when cast(t1.advertiser_id as string)='1795852044730459' and t1.cdate >='2024-04-20' and t1.cdate <='2024-04-28' 
                                                                                  then '乐学-YY-代投-太极-直播-40-1元无号-9户-获客助手'
                      	  when cast(t1.advertiser_id as string)='1795852045362252' and t1.cdate >='2024-04-20' and t1.cdate <='2024-04-28' 
                                                                                  then '乐学-云漾-代投-太极-直播-40-1元无号-3户-获客助手'
                      	  when cast(t1.advertiser_id as string)='1795852046145548' and t1.cdate >='2024-04-20' and t1.cdate <='2024-04-28' 
                                                                                  then '乐学-云漾-代投-太极-直播-46-1元无号-3户-获客助手'
                      	  when cast(t1.advertiser_id as string)='1795852046946330' and t1.cdate >='2024-04-20' and t1.cdate <='2024-04-28' 
                                                                                  then '乐学-云漾-代投-太极-直播-46-1元无号-2户-获客助手'
                                                                                 else  t2.advertiser_name end advertiser_name
                      from (
                    select cdate,
                           platform,
                           advertiser_id,
                           promotion_id,
                           cost,
                           show_cnt,
                           click_cnt,
                           pay_count,
                           convert_cnt
                    from dw.hd2016_marketing_report
                    where cdate = '${datebuf}'
                    ) t1
                       left join (
					   select advertiser_id,platform
					          ,case when cast(advertiser_id as string)='28728806' and dt >='2024-04-16' and dt <='2024-04-18' 
							                                                      then'乐学-速及-代投-太极-信息流-40+-1元5节有号-7户-获客-站内'	
																				  else 	advertiser_name end  as advertiser_name	  --该账户2024-04-17和18日内对应的账户名称为空
																				  from dw.hd2016_marketing_advertiser  
					   where dt=case when '${datebuf}'<='2024-04-16' then '2024-04-16'
					                else '${datebuf}' end 
								 ) t2
                                 on t1.advertiser_id = t2.advertiser_id and t1.platform = t2.platform
                                  ) t3
)


								  
								 

   , server as (select d_created_dt                                                                           dt,
                       d_cat                                                                                  cat,
                       d_platform_big                                                                         platform,
                       d_pos                                                                                  pos,
                       d_adid                                                                                 adid,
                       count(distinct if(d_if1yuan = 1 and platform_id not like '%refunds%', id, null))       m_uv1yuan,
                       count(distinct
                             if(d_if1yuan = 1 and platform_id not like '%refunds%' and d_ifwx = 1, id, null)) m_wxuv,

                       count(distinct if(d_if1yuan_order = 1, id, null))                                      m_uv1yuan_server,
                       count(distinct if(d_if1yuan_order = 1 and d_ifwx = 1, id, null))                       m_wxuv_server,
                       count(distinct
                             if(d_if1yuan_order = 1 and d_ifrefunds_order = 1, id, null))                     m_uv1yuan_server_refunds
                from dw.tdlive_place_member_parse
                where dt = date_sub(current_date, 1)
                  and d_created_dt = '${datebuf}'
                group by d_created_dt, d_cat, d_platform_big, d_pos, d_adid)

insert
OVERWRITE
table
da.da_course_adid_cac
PARTITION
(
dt = '${datebuf}'
)

select nvl(t1.dt, '${datebuf}')                                       dt,
       nvl(t1.cat, t2.cat)                                            cat,
       nvl(t1.platform, t2.platform)                                  platform,
	   concat(nvl(t1.price, ''), nvl(t1.mobile, ''))                  linktype,
       --concat(nvl(t1.price, ''), nvl(t1.mobile, ''),nvl(t1.d_link_type,''))    linktype,
       nvl(t1.pos, t2.pos)                                            pos,
       -- nvl(t1.name,'-') name,
       nvl(concat(nvl(t1.type, ''), '-', nvl(t1.name, '')), '-')      name,
       nvl(t1.costid, '-')                                            costid,
       nvl(t1.adid, t2.adid)                                          adid,
       nvl(cost, 0)                                                   cost,
       case
--            when t1.platform = '头条' and t1.type = '自投' then nvl(cost, 0) / (1 + 0.07)
--            when t1.platform = '头条' and t1.type = '代投' then nvl(cost, 0) / (1 + 0.03)
--            when t1.platform = '腾讯' and t1.type = '自投' then if(t1.dt<'2023-09-10', nvl(cost, 0) / (1 + 0.12), nvl(cost, 0) / (1 + 0.1))
--            when t1.platform = '腾讯' and t1.type = '代投' then if(t1.dt<'2023-09-10', nvl(cost, 0) / (1 + 0.06), nvl(cost, 0) / (1 + 0.05))
--            when t1.platform = '快手' and t1.type = '自投' then nvl(cost, 0) / (1 + 0.1)
--            when t1.platform = '快手' and t1.type = '代投' then if(t1.dt<'2023-11-07', nvl(cost, 0) / (1 + 0.06), nvl(cost, 0) / (1 + 0.05))

           -- when t1.platform = '头条' and t1.type = '自投' then if(t1.dt<'2024-01-01',nvl(cost, 0) / (1 + 0.07),nvl(cost, 0) / (1 + 0.065))
           -- 20240222调整
		   when t1.platform = '头条' and t1.pos = '头条信息流' and t1.costid IN('1780084400875661','1783239915216971')
		   then if(t1.dt <= '2024-02-29',nvl(cost, 0) / (1 + 0.02),nvl(cost, 0) / (1 + 0.045))

           when t1.platform = '头条' and t1.type = '自投' 
					then
                        case when t1.dt<'2024-01-01' then nvl(cost, 0) / (1 + 0.07)
                      else
                         case when nvl(t1.cat, t2.cat) = '太极'  and t1.name like '%创彩%' then nvl(cost, 0) / (1 + 0.02) 
						 --20240513新增
						      when t1.name like '%创研%' then nvl(cost, 0) / (1 + 0.045) 
							  else nvl(cost, 0) / (1 + 0.06) 
							end
						 end 
		   --20240308调整
           when t1.platform = '腾讯' and t1.type = '代投' and t1.name like '%京雅%' then nvl(cost, 0) / (1 + 0.04)
		   when t1.platform = '腾讯' and t1.type = '自投' and t1.name like '%京雅%' then nvl(cost, 0) / (1 + 0.05)
           when t1.platform = '头条' and t1.type = '代投' then if(t1.dt<'2024-01-01',nvl(cost, 0) / (1 + 0.03),nvl(cost, 0) / (1 + 0.02))
           when t1.platform = '腾讯' and t1.type = '自投' then if(t1.dt<'2023-09-10', nvl(cost, 0) / (1 + 0.12),nvl(cost, 0) / (1 + 0.1))
           when t1.platform = '腾讯' and t1.type = '代投' then
		   if(t1.dt<'2023-09-10', nvl(cost, 0) / (1 + 0.06)
		   , if(t1.dt<'2024-01-01',nvl(cost, 0) / (1 + 0.05),nvl(cost, 0) / (1 + 0.04)))
           when t1.platform = '快手' and t1.type = '自投' then if(t1.dt<'2024-01-01',nvl(cost, 0) / (1 + 0.1),nvl(cost, 0) / (1 + 0.08))
           when t1.platform = '快手' and t1.type = '代投' then
		   if(t1.dt<'2023-11-07', nvl(cost, 0) / (1 + 0.06)
		    ,if(t1.dt<'2024-01-01',nvl(cost, 0) / (1 + 0.05),nvl(cost, 0) / (1 + 0.02)))

		   when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%新慧%' then nvl(cost, 0) / (1 + 0.45)--20231110调整
		   when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%新慧%' then nvl(cost, 0) / (1 + 0.2)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%君子%' then nvl(cost, 0) / (1 + 0.45)--20231213调整
		   when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%君子%' then nvl(cost, 0) / (1 + 0.2)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%海河%' then nvl(cost, 0) / (1 + 0.5)
		   when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%海河%' then nvl(cost, 0) / (1 + 0.3)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%一周%' then nvl(cost, 0) / (1 + 0.5)
		   when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%一周%' then nvl(cost, 0) / (1 + 0.3)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%鑫鼎润宏%' then nvl(cost, 0) / (1 + 0.5)--20240105调整
		   when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%鑫鼎润宏%' then nvl(cost, 0) / (1 + 0.3)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%星选%' then nvl(cost, 0) / (1 + 0.45)--20240122调整
		   when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%星选%' then nvl(cost, 0) / (1 + 0.2)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%赢宝%' then nvl(cost, 0) / (1 + 0.45)--20240123调整
		   when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%赢宝%' then nvl(cost, 0) / (1 + 0.2)
           when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%掌聚%' then nvl(cost, 0) / (1 + 0.5)--20240223调整
		   when t1.platform = '百度' and t1.pos = '百度搜索' and t1.name like '%掌聚%' then nvl(cost, 0) / (1 + 0.25)
		   when t1.platform = '百度' and t1.pos = '百度信息流' and t1.name like '%原生泸州%' then nvl(cost, 0) / (1 + 0.5)--20240313调整
		   when t1.platform = '百度' and t1.pos = '百度信息流' and (t1.name like '%聚胜%' OR t1.name like '%优矩%') 
		                                                               then case when t1.type = '代投' then nvl(cost, 0) / (1 + 0.35)
																	             when t1.type = '自投' then nvl(cost, 0) / (1 + 0.41)
																				 end 
		   when t1.platform = '百度' and t1.pos = '百度搜索' and (t1.name like '%聚胜%' OR t1.name like  '%优矩%') 
		                                                               then case when t1.type = '代投' then nvl(cost, 0) / (1 + 0.26)
																	             when t1.type = '自投' then nvl(cost, 0) / (1 + 0.32)
																				 end 																	 
           when t1.platform = '百度' and t1.pos = '百度信息流' then nvl(cost, 0) / (1 + 0.4)
           when t1.platform = '百度' and t1.pos = '百度搜索' then nvl(cost, 0) / (1 + 0.25)
		   when t1.platform IN ('oppp','vivo') and t1.type = '代投'then nvl(cost, 0) / (1 + 0.12)
		   when t1.platform ='喜马拉雅' and t1.type ='代投' then nvl(cost, 0) / (1 + 0.12) ---20240328 喜马拉雅渠道可以抓取到消耗，新增对应的渠道以及版位以及返点定义

           else nvl(cost, 0)
           end                                                        cost2,
       nvl(dv, 0)                                                     dv,
       nvl(ck, 0)                                                     ck,

       nvl(t2.m_uv1yuan, 0)                                           m_uv1yuan,
       nvl(t2.m_wxuv, 0)                                              m_wxuv,
       nvl(cost / t2.m_uv1yuan, -1)                                   m_cac,
       nvl(cost / t2.m_wxuv, -1)                                      m_cac_wx,

       nvl(pay_count, 0)                                              m_uv1yuan_third,
       nvl(convert_cnt, 0)                                            m_wxuv_third,
       nvl(cost / pay_count, -1)                                      m_cac_third,
       nvl(cost / convert_cnt, -1)                                    m_cac_wx_third,

       nvl(t2.m_uv1yuan_server, 0)                                    m_uv1yuan_server,
       nvl(t2.m_wxuv_server, 0)                                       m_wxuv_server,
       nvl(cost / t2.m_uv1yuan_server, -1)                            m_cac_server,
       nvl(cost / t2.m_wxuv_server, -1)                               m_cac_wx_server,
       nvl(m_uv1yuan_server_refunds, 0)                               m_uv1yuan_server_refunds,
       nvl(t2.m_uv1yuan_server, 0) - nvl(m_uv1yuan_server_refunds, 0) m_uv1yuan_server_real,
       advertiser_name,
       ''                                                             col1,
       ''                                                             col2,
       ''                                                             col3,
       '',
       '',
       '',
       '',
       '',
       '',
       ''

from base t1 --dt,cat,platform,price,mobile,pos,name,costid,adid,cost,dv,ck,type,advertiser_name,pay_count,convert_cnt
         full join server t2 -- dt,cat,platform,pos,adid,m_uv1yuan,m_wxuv,m_uv1yuan_server,m_wxuv_server,m_uv1yuan_server_refunds
                   on t1.dt = t2.dt
                       and t1.cat = t2.cat
                       and t1.platform = t2.platform
                       and t1.pos = t2.pos
                       and t1.adid = t2.adid;
					   
					   
					   
					   
					   

					   