set mapred.job.name="c_app_course_roi_behavior_by_period_add_olduser_v8#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_roi_behavior_by_period_add_olduser_v8
(
    d_date                string comment '日期',
    d_grouptype           string comment '分组类型',
    d_goods_name_period   string comment '期次',
    d_cat                 string comment '品类',
    --d_platform_big      string comment '渠道',
    --h5_id               int comment 'h5_id(预留字段)',--平台隐藏
    --d_linktype          string comment '链路类型',
    d_pos                 string comment '版位',
    -- d_costname     string comment '代理',
    -- d_costid       string comment '账户id',
    -- d_adid         string comment '投放id(计划id)',
    m_cost                float comment '账面支出(元)',
    m_cost_real           float comment '实际支出(元)',
    --m_uv                int comment '表单填写uv',---20231008调整：表单到加v都+老用户例子uv，购课uv和金额加后续12天内转化
    m_uv1yaun             int comment '支付1/0元uv',
    --m_uvsales           int comment '分配销售uv',
    m_uv_real             int comment '前端例子uv=有手机号或加v',
    m_wxuv                int comment '加微信uv',
    m_course_uv           int comment '购买正价课uv',
    m_course_yuan         float comment '购买正价课金额',
    -- m_roi          float comment '账面ROI=购买正价课金额/账面支出', --平台隐藏
    m_roi_real            float comment '实际ROI=购买正价课金额/实际支出',
    --m_cac               float comment '前端例子账面CAC=账面支出/前端例子uv',
    m_cac_real            float comment '前端例子实际CAC=实际支出/前端例子uv',
    -- m_cac_wx float comment '加微信账面CAC=账面支出/加微信uv', --平台隐藏
    --m_cac_wx_real       float comment '加微信实际CAC=实际支出/加微信uv',
    -- m_rate1        float comment '转化率1=ROI/(39.8等/前端例子账面CAC)',--平台隐藏
    m_rate2               float comment '前端人头转化率=正价课UV/前端例子UV(%)',         --2024-03-04修改
    -- m_rate3        float comment '转化率3=ROI/(39.8等/加微信账面CAC)',--平台隐藏
    m_olduv               int comment '老用户例子uv', --20231008调整：新增老用户例子uv和占比
    m_olduv_rate          float comment '老用户例子占比=老用户例子uv/前端例子uv(%)',
    m_wxuv_1              int comment '主动加微信uv',
    m_wxuv_1_real         float comment '主动加微占比=主动加微/加微UV(%)',
    m_ifcollect_uv        int comment '问卷填写UV',
    m_ifcollect_uv_1      int comment '主动填写问卷uv',
    m_ifcollect_uv_1_real float comment '主动问卷填写率=主动问卷填写uv/问卷填写UV(%)',
    platform              string comment '渠道',
	m_uv_roi_real         float comment '前端订单量转化率=正价课订单量/前端例子UV(%)',--2024-03-04新增
	d_linktype            string comment '链路类型'
)
    COMMENT '培训主题数仓-app层-ROI分期次漏斗-汇总&分版位（含老用户）'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_roi_behavior_by_period_add_olduser_v8';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;


WITH cost AS
    (SELECT d_date         dt
          , d_grouptype
          , d_cat          cat
          , d_platform_big platform
          , h5_id
          , d_linktype
          , d_pos
          , m_cac
          , m_cac_real
          , m_cac_wx_real
     FROM app.c_app_course_roi_behavior_add_olduser
     where dt <= '${datebuf}'
       and d_grouptype IN ('5_分版位（分品类渠道链路类型版位）','5_品类x渠道x旧链路x版位')
	   )


   -- 购买正价课
   , buycourse AS
    (select b.id,sum(xe_id_1) xe_id_1, sum(a.yuan) yuan
                                from (select user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
                                           , COUNT(DISTINCT IF(price>0,xe_id,NULL)) xe_id_1
										   , sum(price - refund_money / 100) yuan
                                      from dw.tdlive_xiaoe_order --小鹅通订单表
                                      where to_date(pay_time) <= '${datebuf}'
                                        --and to_date(pay_time) >= '${datebuf}'
                                        and resource_type IN (6, 8,100008) --正价课
                                        and order_state IN (1, 11)  --支付成功和部分退款
                                      and xiaoe_order_type != '开放API导入订单'
                                      group by user_id) a
                                         join
                                     (select xe_id, id
                                      from dw.tdlive_xiaoe_member
                                      group by xe_id, id) b
                                     on a.user_id = b.xe_id
                                group by b.id)


   , conversion as (select id
                         , max(ifcollect)       ifcollect
                         , max(ifcome0)         ifcome0
                         , max(ifok0)           ifok0
                         , max(ifcome1)         ifcome1
                         , max(ifok1)           ifok1
                         , max(ifwork1)         ifwork1
                         , max(ifcome2)         ifcome2
                         , max(ifok2)           ifok2
                         , max(ifwork2)         ifwork2
                         , max(ifcome3)         ifcome3
                         , max(ifok3)           ifok3
                         , max(ifwork3)         ifwork3
                         , max(ifcome4)         ifcome4
                         , max(ifok4)           ifok4
                         , max(ifwork4)         ifwork4
                         , max(ifcome5)         ifcome5
                         , max(ifok5)           ifok5
                         , max(ifwork5)         ifwork5
                         , max(ifcome6)         ifcome6
                         , max(ifok6)           ifok6
                         , max(ifwork6)         ifwork6
                         , max(ifcome7)         ifcome7
                         , max(ifok7)           ifok7
                         , max(ifwork7)         ifwork7
                         , max(ifbuy)           ifbuy
                         , max(buy_total_price) buy_total_price
                    from da.da_course_user_behavior
                    where dt = date_sub(current_date, 1)
                    group by id)

-- 投放到卖课结束期间的收入明细
   , income_detail as (select t1.dt,
                              t1.cat,
                              t1.platform,
                              d_link_type_v2 d_linktype,
                              t1.d_pos,
                              t1.adid,
                              t1.d_if1yuan,
                              t1.id,
                              t3.ex_unionid,
                              t3.add_way,
                              t3.wx_created_at,
                              t6.ifcollect_v1,
                              t6.collect_time,
							                t4.xe_id_1,
                              t4.yuan,
                              t1.d_if1yuan_order,
                              t1.ifmobile,
                              ifcollect,
                              ifcome0,
                              ifok0,
                              ifcome1,
                              ifok1,
                              ifwork1,
                              ifcome2,
                              ifok2,
                              ifwork2,
                              ifcome3,
                              ifok3,
                              ifwork3,
                              ifcome4,
                              ifok4,
                              ifwork4,
                              ifcome5,
                              ifok5,
                              ifwork5,
                              ifcome6,
                              ifok6,
                              ifwork6,
                              ifcome7,
                              ifok7,
                              ifwork7,
                              ifbuy,
                              buy_total_price,
                              goods_name_period
                       from (select d_created_dt                        dt
                                  , d_platform_big                      platform
                                  , h5_id
                                  , id
                                  , unionid
                                  , d_adid                              adid
                                  , d_cat                               cat
                                  --, d_goods_name_period                 goods_name_period
                                  , trim(d_goods_name)                  goods_name_period --20231018期次改成全称
                                  , d_pricetype
                                  , d_pos
                                  , d_if1yuan
                                  , d_if1yuan_order
								  , d_link_type_v2
                                  , if(length(trim(mobile)) = 11, 1, 0) ifmobile
                             from dw.tdlive_place_member_parse --课程用户解析表
                             where dt = date_sub(current_date, 1)
                               and d_created_dt <= '${datebuf}'
                                -- and platform_id not like '%refunds%' --去除0元挽留

                            ) t1
                                left join
                            (select id, max(ifcollect) ifcollect_v1, min(collect_time) collect_time ---用户是否填写问卷
                             from da.da_course_crm_userinfo
                             where dt = date_sub(current_date, 1)
                             group by id) t6
                            on t1.id = t6.id
                                left join
                            (select ex_unionid
                                  , add_way
                                  , wx_created_at
                             from (select ex_unionid,
                                          add_way,
                                          created_at                                                      wx_created_at,
                                          row_number() OVER (PARTITION BY ex_unionid ORDER BY created_at) row_1
                                   from dw.tdlive_place_contact --加v表
                                   where to_date(created_at) <= '${datebuf}'
                                     and ex_unionid is not null
                                     and trim(ex_unionid) <> ''
                                   group by ex_unionid, add_way, created_at) A
                             where row_1 = 1) t3
                            on t1.unionid = t3.ex_unionid
                                left join
                            buycourse t4
                            on t1.id = t4.id
                                left join conversion t5
                                          on t1.id = t5.id)

---新老用户标签
   , income_detail_new as (select *, 'new' usertype
                           from income_detail
                           union all
                           select dt,
                                  cat,
                                  platform,
                                  d_linktype,
                                  d_pos,
                                  d_adid,
                                  d_if1yuan,
                                  a.id,
                                  ex_unionid,
                                  add_way,
                                  wx_created_at,
                                  ifcollect_v1,
                                  collect_time,
								  xe_id_1,
                                  yuan,
                                  d_if1yuan_order,
                                  ifmobile,
                                  ifcollect,
                                  ifcome0,
                                  ifok0,
                                  ifcome1,
                                  ifok1,
                                  ifwork1,
                                  ifcome2,
                                  ifok2,
                                  ifwork2,
                                  ifcome3,
                                  ifok3,
                                  ifwork3,
                                  ifcome4,
                                  ifok4,
                                  ifwork4,
                                  ifcome5,
                                  ifok5,
                                  ifwork5,
                                  ifcome6,
                                  ifok6,
                                  ifwork6,
                                  ifcome7,
                                  ifok7,
                                  ifwork7,
                                  ifbuy,
                                  buy_total_price,
                                  goods_name_period,
                                  'old' usertype
                           from (select d_created_dt       dt,
                                        d_cat              cat,
                                        d_platform_big     platform,
                                        unionid,
                                        --d_goods_name_period as goods_name_period,
                                        trim(d_goods_name) goods_name_period, --20231018期次改成全称
                                        							  d_link_type_v2 d_linktype,
                                        d_pos,
                                        d_adid,
                                        1                  d_if1yuan,
                                        id,
                                        1                  d_if1yuan_order,
                                        1                  ifmobile
                                 from dw.tdlive_place_member_history_parse
                                 where dt = date_sub(current_date
                                     , 1)
                                   and d_created_dt <= '${datebuf}') a
                                    left join buycourse b on a.id = b.id
                                    left join conversion c on a.id = c.id
                                    left join
                                (select ex_unionid
                                      , add_way
                                      , wx_created_at
                                 from (select ex_unionid,
                                              add_way,
                                              created_at                                                      wx_created_at,
                                              row_number() OVER (PARTITION BY ex_unionid ORDER BY created_at) row_1
                                       from dw.tdlive_place_contact --加v表
                                       where to_date(created_at) <= '${datebuf}'
                                         and ex_unionid is not null
                                         and trim(ex_unionid) <> ''
                                       group by ex_unionid, add_way, created_at) A
                                 where row_1 = 1) d
                                on a.unionid = d.ex_unionid
                                    left join
                                (select id, max(ifcollect) ifcollect_v1, min(collect_time) collect_time ---用户是否填写问卷
                                 from da.da_course_crm_userinfo
                                 where dt = date_sub(current_date, 1)
                                 group by id) e
                                on a.id = e.id
                           group by dt, cat, platform, d_linktype, d_pos, d_adid, d_if1yuan, a.id, ex_unionid, add_way,
                                    wx_created_at, ifcollect_v1, collect_time,xe_id_1, yuan,
                                    d_if1yuan_order, ifmobile, ifcollect,
                                    ifcome0,
                                    ifok0,
                                    ifcome1,
                                    ifok1,
                                    ifwork1,
                                    ifcome2,
                                    ifok2,
                                    ifwork2,
                                    ifcome3,
                                    ifok3,
                                    ifwork3,
                                    ifcome4,
                                    ifok4,
                                    ifwork4,
                                    ifcome5,
                                    ifok5,
                                    ifwork5,
                                    ifcome6,
                                    ifok6,
                                    ifwork6,
                                    ifcome7,
                                    ifok7,
                                    ifwork7,
                                    ifbuy,
                                    buy_total_price,
                                    goods_name_period)


INSERT
OVERWRITE
TABLE
app.c_app_course_roi_behavior_by_period_add_olduser_v8
PARTITION
(
dt = '${datebuf}'
)

select '${datebuf}'
     , CASE
          WHEN GROUPING__ID = 30 THEN '0_期次x品类'
          WHEN GROUPING__ID = 14 THEN '1_期次x品类x渠道'
          WHEN GROUPING__ID = 12 THEN '2_期次x品类x渠道x版位'
		  --WHEN GROUPING__ID = 8 THEN '分期次&品类&渠道&版位&链路'
    end                                              grouptype
     , regexp_replace(goods_name_period,'【2024','【24')  goods_name_period
     , cat
     , d_pos
     , sum(cost)                                     cost
     , sum(m_cost_real)                              m_cost_real
     --, sum(uv)                                 uv
     , sum(uv1yuan)                                  uv1yuan
     --, sum(uvsales)                            uvsales
     , sum(m_uv_real)                                m_uv_real
     , sum(wxuv)                                     wxuv
     , sum(yuanuv)                                   yuanuv
     , sum(yuan)                                     yuan
     -- , sum(yuan) / sum(cost)                                      roi
     , sum(yuan) / sum(m_cost_real)                  m_roi_real
     --, sum(cost) / sum(m_uv_real)              m_cac
     , sum(m_cost_real) / sum(m_uv_real)             m_cac_real
     -- ,sum(cost)/sum(wxuv) m_cac_wx
     --, sum(m_cost_real) / sum(wxuv)            m_cac_wx_real


     , sum(yuanuv)*100/sum(m_uv_real)              rate2 --2024-03-04 修改
     , sum(m_olduv)                                  m_olduv     ----2023-10-08 老用户UV
     , sum(m_olduv) * 100 / sum(m_uv_real)           m_olduv_rate----2023-10-08 老用户占比
     , sum(wxuv_1)                                   wxuv_1
     , sum(wxuv_1) * 100 / sum(wxuv)                 wxuv_1_real
     , sum(ifcollect_uv)                             ifcollect_uv
     , sum(ifcollect_uv_1)                           ifcollect_uv_1
     , sum(ifcollect_uv_1) * 100 / sum(ifcollect_uv) ifcollect_uv_1_real
     , platform
	 , sum(xe_id_1)*100/sum(m_uv_real)                m_uv_roi_real --2024-03-04新增
	 , d_linktype
from (select nvl(t1.dt, t2.dt)                 dt,
             nvl(t1.cat, t2.cat)               cat,
             ----转译存量数据中的渠道
            case when nvl(t1.platform,t2.platform) = 'tencent' then '腾讯'
                  when nvl(t1.platform,t2.platform) = 'wx@' then '腾讯'
                  when nvl(t1.platform,t2.platform) = 'siyu' then '小糖私域'
                  when nvl(t1.platform,t2.platform) = 'share' then '前端转介绍'
                  when nvl(t1.platform,t2.platform) = 'baidu#p_source' then '其他'
                  when nvl(t1.platform,t2.platform) = 'crm_h5' then '其他'
                  when nvl(t1.platform,t2.platform) = 'crm_lite' then '其他'
                  when nvl(t1.platform,t2.platform) = 'devtools' then '其他'
                  when nvl(t1.platform,t2.platform) = 'huoma' then '其他'
                  when nvl(t1.platform,t2.platform) = 'other' then '其他'
                  when nvl(t1.platform,t2.platform) = 'robot' then '其他'
                  when nvl(t1.platform,t2.platform) = 'undefined' then '其他'
                  when nvl(t1.platform,t2.platform) = 'huawei' then '华为'
                  when nvl(t1.platform,t2.platform) like 'staff%' then '后端转介绍'
                  when nvl(t1.platform,t2.platform) = 'tmk' then '非标'
                  when nvl(t1.platform,t2.platform) = 'sdkjuhe' then 'SDK聚合'
                  else nvl(t1.platform,t2.platform)  
             end as platform
            ,'' h5_id
            ----转译存量数据中的链路
            ,case when nvl(t1.d_linktype,t2.d_linktype) in ('','无') then '无'
                  else nvl(t1.d_linktype,t2.d_linktype) end as d_linktype
            ----转译存量数据终端链路
            ,case when nvl(t1.d_pos,t2.d_pos) = 'TMK(外呼)' then 'TMK（外呼）'
                  when nvl(t1.d_pos,t2.d_pos) = 'oppo' then 'oppo信息流'
                  when nvl(t1.d_pos,t2.d_pos) = 'vivo' then 'vivo信息流'
                  when nvl(t1.d_pos,t2.d_pos) = '头条直播' then '头条直播付费流'
                  when nvl(t1.d_pos,t2.d_pos) = '快手' then '快手信息流'
                  when nvl(t1.d_pos,t2.d_pos) = '快手直播' then '快手直播付费流'
                  when nvl(t1.d_pos,t2.d_pos) = '百度搜素' then '百度搜索'
                  when nvl(t1.d_pos,t2.d_pos) = '腾讯' then '其他'
                  when nvl(t1.d_pos,t2.d_pos) = '腾讯视频号' then '腾讯视频号信息流'
                  when nvl(t1.d_pos,t2.d_pos) = '腾讯视频号直播' then '腾讯视频号直播付费流'
                  when nvl(t1.d_pos,t2.d_pos) = '腾讯视频号直播间付费流' then '腾讯视频号直播付费流' 
                  else nvl(t1.d_pos,t2.d_pos) 
             end as d_pos,
             --  t1.name,
             --  t1.costid,
             --  nvl(t1.adid, t2.adid)             adid,
             m_cac * m_uv_real                 cost,
             m_cac_real * m_uv_real            m_cost_real,
             uv,
             uv1yuan,
             uvsales,
             wxuv,
             wxuv_1,
             ifcollect_uv,
             ifcollect_uv_1,
             yuanuv,
			       xe_id_1,
             yuan,
             m_uv_real,
             user_collect_num,
             user_come0_num,
             user_ok0_num,
             user_come1_num,
             user_ok1_num,
             user_work1_num,
             user_come2_num,
             user_ok2_num,
             user_work2_num,
             user_come3_num,
             user_ok3_num,
             user_work3_num,
             user_come4_num,
             user_ok4_num,
             user_work4_num,
             user_come5_num,
             user_ok5_num,
             user_work5_num,
             user_come6_num,
             user_ok6_num,
             user_work6_num,
             user_come7_num,
             user_ok7_num,
             user_work7_num,
             user_buy_num,
             buy_total_price,
             goods_name_period,
             m_olduv
      from cost t1 -- dt,cat,platform,d_linktype,d_pos,costid,name,adid,cost
               full join
           (select dt
                 , cat
                 , platform
                 , d_linktype
                 , d_pos
                 --  , adid
                 , goods_name_period
                 , count(distinct id)                                                                           uv
                 , count(distinct if(d_if1yuan_order = 1, id, null))                                            uv1yuan
                 , count(distinct if(d_if1yuan_order = 1 and d_if1yuan = 1, id, null))                          uvsales
                 , count(distinct if(d_if1yuan_order = 1 and ex_unionid is not null, id, null))                 wxuv
                 , count(distinct if(d_if1yuan_order = 1 and ex_unionid is not null and add_way IN(1,16),id, null)) wxuv_1
                 , count(distinct if(d_if1yuan_order = 1 and ifcollect_v1 = 1, id, null))                       ifcollect_uv
                 , count(distinct if(d_if1yuan_order = 1 and ifcollect_v1 = 1
                                         and collect_time <= from_unixtime(unix_timestamp(wx_created_at) + 1200), id,
                                     null))                                                                     ifcollect_uv_1
                 , count(distinct if(d_if1yuan_order = 1 and yuan > 0, id, null))                               yuanuv
				         , sum(if(d_if1yuan_order=1,xe_id_1,0))                                                         xe_id_1
                 , sum(if(d_if1yuan_order = 1, yuan, 0))                                                        yuan
                 , count(distinct if(d_if1yuan_order = 1
                                         and (ex_unionid is not null or ifmobile = 1)
                   , id, null))                                                                                 m_uv_real
                 , count(distinct if(ifcollect = 1, id, null))                                                  user_collect_num
                 , count(distinct if(ifcome0 = 1, id, null))                                                    user_come0_num
                 , count(distinct if(ifok0 = 1, id, null))                                                      user_ok0_num
                 , count(distinct if(ifcome1 = 1, id, null))                                                    user_come1_num
                 , count(distinct if(ifok1 = 1, id, null))                                                      user_ok1_num
                 , count(distinct if(ifwork1 = 1, id, null))                                                    user_work1_num
                 , count(distinct if(ifcome2 = 1, id, null))                                                    user_come2_num
                 , count(distinct if(ifok2 = 1, id, null))                                                      user_ok2_num
                 , count(distinct if(ifwork2 = 1, id, null))                                                    user_work2_num
                 , count(distinct if(ifcome3 = 1, id, null))                                                    user_come3_num
                 , count(distinct if(ifok3 = 1, id, null))                                                      user_ok3_num
                 , count(distinct if(ifwork3 = 1, id, null))                                                    user_work3_num
                 , count(distinct if(ifcome4 = 1, id, null))                                                    user_come4_num
                 , count(distinct if(ifok4 = 1, id, null))                                                      user_ok4_num
                 , count(distinct if(ifwork4 = 1, id, null))                                                    user_work4_num
                 , count(distinct if(ifcome5 = 1, id, null))                                                    user_come5_num
                 , count(distinct if(ifok5 = 1, id, null))                                                      user_ok5_num
                 , count(distinct if(ifwork5 = 1, id, null))                                                    user_work5_num
                 , count(distinct if(ifcome6 = 1, id, null))                                                    user_come6_num
                 , count(distinct if(ifok6 = 1, id, null))                                                      user_ok6_num
                 , count(distinct if(ifwork6 = 1, id, null))                                                    user_work6_num
                 , count(distinct if(ifcome7 = 1, id, null))                                                    user_come7_num
                 , count(distinct if(ifok7 = 1, id, null))                                                      user_ok7_num
                 , count(distinct if(ifwork7 = 1, id, null))                                                    user_work7_num
                 , (count(distinct if(ifbuy = 1 and buy_total_price = 999, id, null)) / 4 +
                    count(distinct if(ifbuy = 1 and buy_total_price > 999, id, null)))                          user_buy_num
                 , SUM(buy_total_price)                                                                         buy_total_price
                 , count(distinct if(usertype = 'old', id, null))                                               m_olduv
            from income_detail_new
            where cat is not null
              and trim(cat) <> ''
              and platform is not null
              and trim(platform) <> ''
            group by dt, cat, platform, d_linktype, d_pos
                   -- , adid
                   , goods_name_period) t2 -- dt,cat,platform,d_linktype,d_pos,adid,d_if1yuan,id,ex_unionid,yuan
           on t1.dt = t2.dt and t1.cat = t2.cat and t1.platform = t2.platform
               and t1.d_linktype = t2.d_linktype
               and t1.d_pos = t2.d_pos
      --    and t1.adid = t2.adid
      group by nvl(t1.dt, t2.dt), nvl(t1.cat, t2.cat)
              ,case when nvl(t1.platform,t2.platform) = 'tencent' then '腾讯'
                    when nvl(t1.platform,t2.platform) = 'wx@' then '腾讯'
                    when nvl(t1.platform,t2.platform) = 'siyu' then '小糖私域'
                    when nvl(t1.platform,t2.platform) = 'share' then '前端转介绍'
                    when nvl(t1.platform,t2.platform) = 'baidu#p_source' then '其他'
                    when nvl(t1.platform,t2.platform) = 'crm_h5' then '其他'
                    when nvl(t1.platform,t2.platform) = 'crm_lite' then '其他'
                    when nvl(t1.platform,t2.platform) = 'devtools' then '其他'
                    when nvl(t1.platform,t2.platform) = 'huoma' then '其他'
                    when nvl(t1.platform,t2.platform) = 'other' then '其他'
                    when nvl(t1.platform,t2.platform) = 'robot' then '其他'
                    when nvl(t1.platform,t2.platform) = 'undefined' then '其他'
                    when nvl(t1.platform,t2.platform) = 'huawei' then '华为'
                    when nvl(t1.platform,t2.platform) like 'staff%' then '后端转介绍'
                    when nvl(t1.platform,t2.platform) = 'tmk' then '非标'
                    when nvl(t1.platform,t2.platform) = 'sdkjuhe' then 'SDK聚合'
                    else nvl(t1.platform,t2.platform)  
               end
              ,case when nvl(t1.d_linktype,t2.d_linktype) in ('','无') then '无'
                    else nvl(t1.d_linktype,t2.d_linktype) end
              ,case when nvl(t1.d_pos,t2.d_pos) = 'TMK(外呼)' then 'TMK（外呼）'
                    when nvl(t1.d_pos,t2.d_pos) = 'oppo' then 'oppo信息流'
                    when nvl(t1.d_pos,t2.d_pos) = 'vivo' then 'vivo信息流'
                    when nvl(t1.d_pos,t2.d_pos) = '头条直播' then '头条直播付费流'
                    when nvl(t1.d_pos,t2.d_pos) = '快手' then '快手信息流'
                    when nvl(t1.d_pos,t2.d_pos) = '快手直播' then '快手直播付费流'
                    when nvl(t1.d_pos,t2.d_pos) = '百度搜素' then '百度搜索'
                    when nvl(t1.d_pos,t2.d_pos) = '腾讯' then '其他'
                    when nvl(t1.d_pos,t2.d_pos) = '腾讯视频号' then '腾讯视频号信息流'
                    when nvl(t1.d_pos,t2.d_pos) = '腾讯视频号直播' then '腾讯视频号直播付费流'
                    when nvl(t1.d_pos,t2.d_pos) = '腾讯视频号直播间付费流' then '腾讯视频号直播付费流' 
                    else nvl(t1.d_pos,t2.d_pos) end
                  , m_cac * m_uv_real, m_cac_real * m_uv_real, uv, uv1yuan, uvsales, wxuv, wxuv_1
             , ifcollect_uv, ifcollect_uv_1, yuanuv
             , xe_id_1, yuan, m_uv_real
             , user_collect_num, user_come0_num, user_ok0_num, user_come1_num, user_ok1_num, user_work1_num
             , user_come2_num, user_ok2_num, user_work2_num, user_come3_num, user_ok3_num, user_work3_num
             , user_come4_num, user_ok4_num, user_work4_num
             , user_come5_num, user_ok5_num, user_work5_num, user_come6_num, user_ok6_num, user_work6_num
             , user_come7_num, user_ok7_num, user_work7_num
             , user_buy_num, buy_total_price
             , goods_name_period, m_olduv) temp
WHERE cat IN ('古典舞', '太极','瑜伽','养生')
and cat is not null 
and cat<>''
  and goods_name_period is not null
  and goods_name_period <> ''
  and platform<>''
  and goods_name_period not like '%测试%' --剔除测试
  and platform is not null
  and d_pos not in ('001','002','003','008','010','0元无手机号','1元有手机号','201','') ----剔除版位异常和空的部分
group by cat, platform, h5_id, d_linktype, d_pos, goods_name_period
    grouping sets ((goods_name_period, cat)
       , (goods_name_period, cat, platform)
	   , (goods_name_period, cat, platform, d_pos))
order by grouptype desc, goods_name_period desc
       , cat desc, platform, d_pos;


dfs -touchz /dw/app/c_app_course_roi_behavior_by_period_add_olduser_v8/dt=${datebuf}/_SUCCESS;
