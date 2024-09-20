-- drop table app.c_app_course_roi_behavior_add_olduser;
set mapred.job.name="c_app_course_roi_behavior_add_olduser#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_roi_behavior_add_olduser
(
    d_date          string comment '投放日期',
    d_grouptype     string comment '分组类型',
    d_cat           string comment '品类',
    d_platform_big  string comment '渠道',
    h5_id           int comment 'h5_id(预留字段)',--平台隐藏
    d_linktype      string comment '链路类型',
    d_pos           string comment '版位',
    d_costname      string comment '代理',
    d_costid        string comment '账户id',
    d_adid          string comment '投放id(计划id)',
    m_cost          float comment '账面支出(元)',
    m_cost_real     float comment '实际支出(元)',
    m_uv            int comment '表单填写uv',---20231008调整：表单到加v都+老用户例子uv，购课uv和金额加后续12天内转化
    m_uv1yaun       int comment '支付1/0元uv',
    m_uvsales       int comment '分配销售uv',
    m_uv_real       int comment '前端例子uv=有手机号或加v',
    m_wxuv          int comment '加微信uv',
    m_course_uv     int comment '购买正价课uv',
    m_course_yuan   float comment '购买正价课金额',
    -- m_roi          float comment '账面ROI=购买正价课金额/账面支出', --平台隐藏
    m_roi_real      float comment '实际ROI=购买正价课金额/实际支出',
    m_cac           float comment '前端例子账面CAC=账面支出/前端例子uv',
    m_cac_real      float comment '前端例子实际CAC=实际支出/前端例子uv',
    -- m_cac_wx float comment '加微信账面CAC=账面支出/加微信uv', --平台隐藏
    m_cac_wx_real   float comment '加微信实际CAC=实际支出/加微信uv',
    -- m_rate1        float comment '转化率1=ROI/(39.8等/前端例子账面CAC)',--平台隐藏
    m_rate2         float comment '前端订单转化率=ROI/(39点8等/前端例子实际CAC)',
    -- m_rate3        float comment '转化率3=ROI/(39.8等/加微信账面CAC)',--平台隐藏
    m_rate4         float comment '加v订单转化率=ROI/(39点8等/加微信实际CAC)',
    m_rate5         float comment '加v人头转化率=报名正价格uv/加微uv(%)',
    collect_rate    float comment '问卷填写率=问卷填写数/加微uv(%)',
    d0_come_rate    float comment '导学课到课/加微uv(%)',
    d0_ok_rate      float comment '导学课完课/加微uv(%)',
    d1_come_rate    float comment 'd1到课/加微uv(%)',
    d1_ok_rate      float comment 'd1完课/加微uv(%)',
    d1_work_rate    float comment 'd1作业/加微uv(%)',
    d2_come_rate    float comment 'd2到课/加微uv(%)',
    d2_ok_rate      float comment 'd2完课/加微uv(%)',
    d2_work_rate    float comment 'd2作业/加微uv(%)',
    d3_come_rate    float comment 'd3到课/加微uv(%)',
    d3_ok_rate      float comment 'd3完课/加微uv(%)',
    d3_work_rate    float comment 'd3作业/加微uv(%)',
    d4_come_rate    float comment 'd4到课/加微uv(%)',
    d4_ok_rate      float comment 'd4完课/加微uv(%)',
    d4_work_rate    float comment 'd4作业/加微uv(%)',
    d5_come_rate    float comment 'd5到课/加微uv(%)',
    d5_ok_rate      float comment 'd5完课/加微uv(%)',
    d5_work_rate    float comment 'd5作业/加微uv(%)',
    d6_come_rate    float comment 'd6到课/加微uv(%)',
    d6_ok_rate      float comment 'd6完课/加微uv(%)',
    d6_work_rate    float comment 'd6作业/加微uv(%)',
    d7_come_rate    float comment 'd7到课/加微uv(%)',
    d7_ok_rate      float comment 'd7完课/加微uv(%)',
    d7_work_rate    float comment 'd7作业/加微uv(%)',
    conv_rate       float comment 'd6-8转化率=订单数/加微uv(%)',
    buy_total_price float comment 'd6-8总GMV',
	m_olduv int comment '老用户例子uv', --20231008调整：新增老用户例子uv和占比
    m_olduv_rate float comment '老用户例子占比=老用户例子uv/前端例子uv(%)',
    m_wxuv_1       int comment '主动加微信uv',
	m_wxuv_1_real  float comment '主动加微占比=主动加微/加微UV(%)',
	m_ifcollect_uv int comment '问卷填写UV',
	m_ifcollect_uv_1 int comment '主动填写问卷uv',
	m_ifcollect_uv_1_real float comment '主动问卷填写率=主动问卷填写uv/问卷填写UV(%)'
)
    COMMENT '培训主题数仓-app层-ROI漏斗-含老用户'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_roi_behavior_add_olduser';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;


set hive.execution.engine=tez;
-- 投放期间的支出(手动上传更新版本)
with cost_row as (--dt,cat,platform,d_linktype,d_pos,costid,name,adid,cost

    select from_unixtime(unix_timestamp(d_date, 'yyyy/MM/dd'), 'yyyy-MM-dd') dt,
           if(trim(cat) = '舞蹈', '古典舞', trim(cat))                       cat,
           case
               when platform like '%百度%' then '百度'
               when platform like '%腾讯%' then '腾讯'
               when platform like '%头条%' then '头条'
               else trim(platform)
               end                                                           platform,

           case
               when platform like '%0元%' then '0元无手机号'
               when platform = '头条1元无手机号' then '1元无手机号'
               else '1元有手机号'
               end                                                           d_linktype,

           -- case when platform like '%腾讯%' then '腾讯'
           case
               when platform like '%腾讯%' then
                   case
                       when platform like '%朋友圈%' then '腾讯朋友圈'
                       when platform like '%视频号%' then '腾讯视频号'
                       when lower(platform) like '%pcad%' then '腾讯pcad'
					   when platform like '%公众号%' then '腾讯公众号'
                       else '腾讯'
                       end
               when platform like '%头条直播%' then '头条直播'
               when platform like '%头条%' then '头条信息流'
               else trim(platform)
               end                                                           d_pos,

           trim(costid)                                                      costid,
           trim(name)                                                        name,
           trim(adid)                                                        adid,
           sum(cost)                                                         cost
    from dim.live_course_cost
    where from_unixtime(unix_timestamp(d_date, 'yyyy/MM/dd'), 'yyyy-MM-dd') = '${datebuf}'
    group by from_unixtime(unix_timestamp(d_date, 'yyyy/MM/dd'), 'yyyy-MM-dd'),
             if(trim(cat) = '舞蹈', '古典舞', trim(cat)),
             -- trim(platform) platform,
             case
                 when platform like '%百度%' then '百度'
                 when platform like '%腾讯%' then '腾讯'
                 when platform like '%头条%' then '头条'
                 else trim(platform)
                 end,

             case
                 when platform like '%0元%' then '0元无手机号'
                 when platform = '头条1元无手机号' then '1元无手机号'
                 else '1元有手机号'
                 end,

             -- case when platform like '%腾讯%' then '腾讯'
             case
                 when platform like '%腾讯%' then
                     case
                         when platform like '%朋友圈%' then '腾讯朋友圈'
                         when platform like '%视频号%' then '腾讯视频号'
                         when lower(platform) like '%pcad%' then '腾讯pcad'
						 when platform like '%公众号%' then '腾讯公众号'
                         else '腾讯'
                         end
                 when platform like '%头条直播%' then '头条直播'
                 when platform like '%头条%' then '头条信息流'
                 else trim(platform)
                 end,
             trim(costid),
             trim(name), trim(adid))

-- 20230912加实际支出
   , cost as (select *,
                     case
                         when t1.platform = '头条' and (trim(t1.name) in ('自运营', '自投', '') or t1.name is null)
                             then nvl(cost, 0) / (1 + 0.07)
                         when t1.platform = '头条' and
                              (trim(t1.name) not in ('自运营', '自投', '') and t1.name is not null)
                             then nvl(cost, 0) / (1 + 0.03)
                         when t1.platform = '腾讯' and (trim(t1.name) in ('自运营', '自投', '') or t1.name is null)
                             --then nvl(cost, 0) / (1 + 0.12)
                             then if(dt<'2023-09-10', nvl(cost, 0) / (1 + 0.12), nvl(cost, 0) / (1 + 0.1))
                         when t1.platform = '腾讯' and
                              (trim(t1.name) not in ('自运营', '自投', '') and t1.name is not null)
                             --then nvl(cost, 0) / (1 + 0.06)
                             then if(dt<'2023-09-10', nvl(cost, 0) / (1 + 0.06), nvl(cost, 0) / (1 + 0.05))
                         when t1.platform = '快手' and (trim(t1.name) in ('自运营', '自投', '') or t1.name is null)
                             then nvl(cost, 0) / (1 + 0.1)
                         when t1.platform = '快手' and
                              (trim(t1.name) not in ('自运营', '自投', '') and t1.name is not null)
                             then nvl(cost, 0) / (1 + 0.06)
                         when t1.platform = '百度' and t1.d_pos = '百度信息流' then nvl(cost, 0) / (1 + 0.4)
                         when t1.platform = '百度' and t1.d_pos = '百度搜索' then nvl(cost, 0) / (1 + 0.25)
                         else nvl(cost, 0)
                         end m_cost_real
              from cost_row t1 --dt,cat,platform,d_linktype,d_pos,costid,name,adid,cost

)


-- 投放期间的支出(api版本)
   , cost_api as (select dt,
                         d_cat          cat,
                         d_platform_big platform,
                         d_linktype,
                         d_pos,
                         d_costid       costid,
                         d_name         name,
                         d_adid         adid,
                         m_cost         cost,
                         m_cost_real
                  from da.da_course_adid_cac
                  where dt = '${datebuf}'
                  group by dt, d_cat, d_platform_big, d_linktype, d_pos,
                           d_costid, d_name,
                           d_adid, m_cost, m_cost_real)

-- 购买正价课
, buycourse as (

                                select b.id, a.yuan
                                from (select user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
                                           , sum(price - refund_money / 100) yuan
                                      from dw.tdlive_xiaoe_order --小鹅通订单表
                                      where to_date(pay_time) <= date_sub('${datebuf}', -11)
                                        and to_date(pay_time) >= '${datebuf}'
                                        and resource_type IN (6, 8) --正价课
                                        and order_state IN (1, 11)  --支付成功和部分退款
                                      and xiaoe_order_type != '开放API导入订单'
                                      group by user_id) a
                                         join
                                     (select xe_id, id
                                      from dw.tdlive_xiaoe_member
                                      group by xe_id, id) b
                                     on a.user_id = b.xe_id
                                group by b.id, a.yuan


)


,conversion as (
                                           select id
                                                         , max(ifcollect) ifcollect
                                                         , max(ifcome0) ifcome0
                                                         , max(ifok0) ifok0
                                                         , max(ifcome1) ifcome1
                                                         , max(ifok1) ifok1
                                                         , max(ifwork1) ifwork1
                                                         , max(ifcome2) ifcome2
                                                         , max(ifok2) ifok2
                                                         , max(ifwork2) ifwork2
                                                         , max(ifcome3) ifcome3
                                                         , max(ifok3) ifok3
                                                         , max(ifwork3) ifwork3
                                                         , max(ifcome4) ifcome4
                                                         , max(ifok4) ifok4
                                                         , max(ifwork4) ifwork4
                                                         , max(ifcome5) ifcome5
                                                         , max(ifok5) ifok5
                                                         , max(ifwork5) ifwork5
                                                         , max(ifcome6) ifcome6
                                                         , max(ifok6) ifok6
                                                         , max(ifwork6) ifwork6
                                                         , max(ifcome7) ifcome7
                                                         , max(ifok7) ifok7
                                                         , max(ifwork7) ifwork7
                                                         , max(ifbuy) ifbuy
                                                         , max(buy_total_price) buy_total_price
                                           from da.da_course_user_behavior
                                           where dt = date_sub(current_date, 1)
                                           group by id
										   )

-- 投放到卖课结束期间的收入明细
   , income_detail as (select t1.dt,
                              t1.cat,
                              t1.platform,
                              case
                                  when t1.d_pricetype = 0 then '0元无手机号'
                                  when t1.d_pricetype = 1 and h5_id <> 22 then '1元有手机号'
                                  when t1.d_pricetype = 1 and h5_id = 22 then '1元无手机号'
                                  end d_linktype,
                              t1.d_pos,
                              t1.adid,
                              t1.d_if1yuan,
                              t1.id,
                              t3.ex_unionid,
							  t3.add_way,
                              t3.wx_created_at,
                              t6.ifcollect_v1,
                              t6.collect_time,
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
                              buy_total_price
                       from (select d_created_dt                        dt
                                  , d_platform_big                      platform
                                  , h5_id
                                  , id
                                  , unionid
                                  , d_adid                              adid
                                  , d_cat                               cat
                                  , d_pricetype
                                  , d_pos
                                  , d_if1yuan
                                  , d_if1yuan_order
                                  , if(length(trim(mobile)) = 11, 1, 0) ifmobile
                             from dw.tdlive_place_member_parse --课程用户解析表
                             where dt = date_sub(current_date, 1)
                               and d_created_dt = '${datebuf}'
                                -- and platform_id not like '%refunds%' --去除0元挽留

                            ) t1
							left  join
                            (select id,max(ifcollect) ifcollect_v1,min(collect_time) collect_time  ---用户是否填写问卷
                            from da.da_course_crm_userinfo
							where dt = date_sub(current_date, 1)
                            group by id ) t6
                            on t1.id =t6.id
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
                                left join  conversion t5
                                          on t1.id = t5.id)
--新老用户标签
, income_detail_new as (
    select *,'new' usertype from income_detail
    union all
    select dt,cat,platform,d_linktype,d_pos,d_adid,d_if1yuan,a.id,ex_unionid, add_way,
                                  wx_created_at,
                                  ifcollect_v1,
                                  collect_time,
							yuan,d_if1yuan_order,ifmobile,ifcollect,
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
	                          'old' usertype
    from
    (
    select d_created_dt dt,d_cat cat,d_platform_big platform,unionid,
        case when d_pricetype = 0 then '0元无手机号'
                                  when d_pricetype = 1 and h5_id <> 22 then '1元有手机号'
                                  when d_pricetype = 1 and h5_id = 22 then '1元无手机号'
                                  end d_linktype,
        d_pos,d_adid, 1 d_if1yuan,id,
        1 d_if1yuan_order,1 ifmobile
    from dw.tdlive_place_member_history_parse
    where dt = date_sub(current_date, 1)
        and d_created_dt = '${datebuf}'
    ) a left join buycourse b on a.id = b.id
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
    group by dt,cat,platform,d_linktype,d_pos,d_adid,d_if1yuan,a.id,ex_unionid, add_way,
                                    wx_created_at, ifcollect_v1, collect_time,yuan,d_if1yuan_order,ifmobile,ifcollect,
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
                              buy_total_price

)


INSERT
OVERWRITE
TABLE
app.c_app_course_roi_behavior_add_olduser
PARTITION
(
dt = '${datebuf}'
)

select dt
     , case
           when GROUPING__ID = 255 then '0_全部'
           when GROUPING__ID = 127 then '1_分品类'
           when GROUPING__ID = 191 then '2_分渠道'
           when GROUPING__ID = 63 then '3_分品类渠道'
           when GROUPING__ID = 47 then '4_分品类渠道链路类型'
           when GROUPING__ID = 39 then '5_分版位（分品类渠道链路类型版位）'
           when GROUPING__ID = 35 then '6_分代理（分品类渠道链路类型版位代理）'
           when GROUPING__ID = 33 then '7_分账户（分品类渠道链路类型版位代理账户）'
           when GROUPING__ID = 32 then '8_分投放（分品类渠道链路类型版位代理账户投放id）'
    end                                        grouptype
     , cat
     , platform
     , h5_id
     , d_linktype
     , d_pos
     , name
     , concat("id_",costid) costid
     , concat("id_",adid) adid
     , sum(cost)                               cost
     , sum(m_cost_real)                        m_cost_real
     , sum(uv)                                 uv
     , sum(uv1yuan)                            uv1yuan
     , sum(uvsales)                            uvsales
     , sum(m_uv_real)                          m_uv_real
     , sum(wxuv)                               wxuv
     , sum(yuanuv)                             yuanuv
     , sum(yuan)                               yuan
     -- , sum(yuan) / sum(cost)                                      roi
     , sum(yuan) / sum(m_cost_real)            m_roi_real

     -- , sum(cost) / sum(wxuv)                                      cac_wx
     -- , sum(m_cost_real) / sum(m_uv_real) m_cac_real
     -- -- , (sum(yuan) / sum(cost)) / (39.8 / (sum(cost) / sum(wxuv))) rate1
     -- , case when cat='形体' then (sum(yuan) / sum(cost)) / (18.8 / (sum(cost) / sum(wxuv)))
     --    when cat='太极' then (sum(yuan) / sum(cost)) / (19.8 / (sum(cost) / sum(wxuv)))
     --    else (sum(yuan) / sum(cost)) / (39.8 / (sum(cost) / sum(wxuv)))
     --   end rate1
     -- , sum(yuanuv) * 100 / sum(wxuv)                              rate2 --百分比形式

     -- m_cac          float comment '前端例子账面CAC=账面支出/前端例子uv',
     -- m_cac_real float comment '前端例子实际CAC=实际支出/前端例子uv',
     -- -- m_cac_wx float comment '加微信账面CAC=账面支出/加微信uv', --平台隐藏
     -- m_cac_wx_real float comment '加微信实际CAC=实际支出/加微信uv',
     -- -- m_rate1        float comment '转化率1=ROI/(39.8等/前端例子账面CAC)',--平台隐藏
     -- m_rate2        float comment '前端订单转化率=ROI/(39.8等/前端例子实际CAC)',
     -- -- m_rate3        float comment '转化率3=ROI/(39.8等/加微信账面CAC)',--平台隐藏
     -- m_rate4        float comment '加v订单转化率=ROI/(39.8等/加微信实际CAC)',
     -- m_rate5        float comment '加v人头转化率=报名正价格uv/加微uv(%)'

     , sum(cost) / sum(m_uv_real)              m_cac
     , sum(m_cost_real) / sum(m_uv_real)       m_cac_real
     -- ,sum(cost)/sum(wxuv) m_cac_wx
     , sum(m_cost_real) / sum(wxuv)            m_cac_wx_real


     , case
           when cat = '形体' then (sum(yuan) / sum(m_cost_real)) / (18.8 / (sum(m_cost_real) / sum(m_uv_real)))
           when cat = '太极' then (sum(yuan) / sum(m_cost_real)) / (19.8 / (sum(m_cost_real) / sum(m_uv_real)))
           else (sum(yuan) / sum(m_cost_real)) / (39.8 / (sum(m_cost_real) / sum(m_uv_real)))
    end                                        rate2

     , case
           when cat = '形体' then (sum(yuan) / sum(m_cost_real)) / (18.8 / (sum(m_cost_real) / sum(wxuv)))
           when cat = '太极' then (sum(yuan) / sum(m_cost_real)) / (19.8 / (sum(m_cost_real) / sum(wxuv)))
           else (sum(yuan) / sum(m_cost_real)) / (39.8 / (sum(m_cost_real) / sum(wxuv)))
    end                                        rate4

     , sum(yuanuv) * 100 / sum(wxuv)           rate5 --百分比形式
     , sum(user_collect_num) * 100 / sum(wxuv) collect_rate
     , sum(user_come0_num) * 100 / sum(wxuv)   d0_come_rate
     , sum(user_ok0_num) * 100 / sum(wxuv)     d0_ok_rate
     , sum(user_come1_num) * 100 / sum(wxuv)   d1_come_rate
     , sum(user_ok1_num) * 100 / sum(wxuv)     d1_ok_rate
     , sum(user_work1_num) * 100 / sum(wxuv)   d1_work_rate
     , sum(user_come2_num) * 100 / sum(wxuv)   d2_come_rate
     , sum(user_ok2_num) * 100 / sum(wxuv)     d2_ok_rate
     , sum(user_work2_num) * 100 / sum(wxuv)   d2_work_rate
     , sum(user_come3_num) * 100 / sum(wxuv)   d3_come_rate
     , sum(user_ok3_num) * 100 / sum(wxuv)     d3_ok_rate
     , sum(user_work3_num) * 100 / sum(wxuv)   d3_work_rate
     , sum(user_come4_num) * 100 / sum(wxuv)   d4_come_rate
     , sum(user_ok4_num) * 100 / sum(wxuv)     d4_ok_rate
     , sum(user_work4_num) * 100 / sum(wxuv)   d4_work_rate
     , sum(user_come5_num) * 100 / sum(wxuv)   d5_come_rate
     , sum(user_ok5_num) * 100 / sum(wxuv)     d5_ok_rate
     , sum(user_work5_num) * 100 / sum(wxuv)   d5_work_rate
     , sum(user_come6_num) * 100 / sum(wxuv)   d6_come_rate
     , sum(user_ok6_num) * 100 / sum(wxuv)     d6_ok_rate
     , sum(user_work6_num) * 100 / sum(wxuv)   d6_work_rate
     , sum(user_come7_num) * 100 / sum(wxuv)   d7_come_rate
     , sum(user_ok7_num) * 100 / sum(wxuv)     d7_ok_rate
     , sum(user_work7_num) * 100 / sum(wxuv)   d7_work_rate
     , sum(user_buy_num) * 100 / sum(wxuv)     conv_rate
     , sum(buy_total_price)                    buy_total_price
	 , sum(m_olduv) m_olduv    ----2023-10-08 老用户UV
     , sum(m_olduv) *100 / sum(m_uv_real) m_olduv_rate----2023-10-08 老用户占比
	 , sum(wxuv_1)                                   wxuv_1
     , sum(wxuv_1) * 100 / sum(wxuv)                 wxuv_1_real
     , sum(ifcollect_uv)                             ifcollect_uv
     , sum(ifcollect_uv_1)                           ifcollect_uv_1
     , sum(ifcollect_uv_1) * 100 / sum(ifcollect_uv) ifcollect_uv_1_real

from (select nvl(t1.dt, t2.dt)                 dt,
             nvl(t1.cat, t2.cat)               cat,
             nvl(t1.platform, t2.platform)     platform,
             ''                                h5_id,
             nvl(t1.d_linktype, t2.d_linktype) d_linktype,
             nvl(t1.d_pos, t2.d_pos)           d_pos,
             t1.name,
             t1.costid,
             nvl(t1.adid, t2.adid)             adid,
             cost,
             m_cost_real,
             uv,
             uv1yuan,
             uvsales,
             wxuv,
			 wxuv_1,
             ifcollect_uv,
             ifcollect_uv_1,
             yuanuv,
             yuan,
             m_uv_real,
             user_collect_num,
             user_come0_num,
             user_ok0_num,
             user_come1_num,
             user_ok1_num,
             user_work1_num
              ,
             user_come2_num,
             user_ok2_num,
             user_work2_num,
             user_come3_num,
             user_ok3_num,
             user_work3_num,
             user_come4_num,
             user_ok4_num,
             user_work4_num
              ,
             user_come5_num,
             user_ok5_num,
             user_work5_num,
             user_come6_num,
             user_ok6_num,
             user_work6_num,
             user_come7_num,
             user_ok7_num,
             user_work7_num
              ,
             user_buy_num,
             buy_total_price,
			 m_olduv
      from (select dt,
                   cat,
                   platform,
                   d_linktype,
                   d_pos,
                   costid,
                   name,
                   adid,
                   sum(cost)        cost,
                   sum(m_cost_real) m_cost_real
            from cost
            where case
                      when dt < '2023-09-11' then platform not in ('头条')
                      when dt < '2023-09-18' then platform not in ('头条', '快手', '百度')
                      else 1=0 end
            group by dt, cat, platform, d_linktype, d_pos, costid, name, adid

            union all
            select dt,
                   cat,
                   platform,
                   d_linktype,
                   d_pos,
                   costid,
                   name,
                   adid,
                   sum(cost)        cost,
                   sum(m_cost_real) m_cost_real
            from cost_api
            where case
                      when dt < '2023-09-11' then platform in ('头条')
                      when dt < '2023-09-18' then platform in ('头条', '快手', '百度')
                      else 1=1 end
            group by dt, cat, platform, d_linktype, d_pos, costid, name, adid) t1 -- dt,cat,platform,d_linktype,d_pos,costid,name,adid,cost
               full join
           (select dt
                 , cat
                 , platform
                 , d_linktype
                 , d_pos
                 , adid
                 , count(distinct id)                                                           uv
                 , count(distinct if(d_if1yuan_order = 1, id, null))                            uv1yuan
                 , count(distinct if(d_if1yuan_order = 1 and d_if1yuan = 1, id, null))          uvsales
                 , count(distinct if(d_if1yuan_order = 1 and ex_unionid is not null, id, null)) wxuv
				 , count(distinct if(d_if1yuan_order = 1 and ex_unionid is not null and add_way = 1, id, null)) wxuv_1
				 , count(distinct if(d_if1yuan_order = 1 and ifcollect_v1 = 1, id, null))               ifcollect_uv
                 , count(distinct if(d_if1yuan_order = 1 and ifcollect_v1 = 1
                  and collect_time <= from_unixtime(unix_timestamp(wx_created_at) + 1200), id,
                   null))                                                                     ifcollect_uv_1
                 , count(distinct if(d_if1yuan_order = 1 and yuan > 0, id, null))               yuanuv
                 , sum(if(d_if1yuan_order = 1, yuan, 0))                                        yuan
                 -- ,count(distinct if(d_if1yuan_order = 1,
                 --    case when d_linktype like '%0元%' then
                 --        case when ex_unionid is not null then id else null end
                 --    else
                 --        case when ifmobile=1 then id else null end
                 --    end
                 --    ,null)) m_uv_real --20230912新增前端例子(前端例子uv=1元有手机号+0元加v)，调整前边uv口径
                 , count(distinct if(d_if1yuan_order = 1
                                         and (ex_unionid is not null or ifmobile = 1)
                 , id, null))                                                                   m_uv_real
                 , count(distinct if(ifcollect = 1, id, null))                                  user_collect_num
                 , count(distinct if(ifcome0 = 1, id, null))                                    user_come0_num
                 , count(distinct if(ifok0 = 1, id, null))                                      user_ok0_num
                 , count(distinct if(ifcome1 = 1, id, null))                                    user_come1_num
                 , count(distinct if(ifok1 = 1, id, null))                                      user_ok1_num
                 , count(distinct if(ifwork1 = 1, id, null))                                    user_work1_num
                 , count(distinct if(ifcome2 = 1, id, null))                                    user_come2_num
                 , count(distinct if(ifok2 = 1, id, null))                                      user_ok2_num
                 , count(distinct if(ifwork2 = 1, id, null))                                    user_work2_num
                 , count(distinct if(ifcome3 = 1, id, null))                                    user_come3_num
                 , count(distinct if(ifok3 = 1, id, null))                                      user_ok3_num
                 , count(distinct if(ifwork3 = 1, id, null))                                    user_work3_num
                 , count(distinct if(ifcome4 = 1, id, null))                                    user_come4_num
                 , count(distinct if(ifok4 = 1, id, null))                                      user_ok4_num
                 , count(distinct if(ifwork4 = 1, id, null))                                    user_work4_num
                 , count(distinct if(ifcome5 = 1, id, null))                                    user_come5_num
                 , count(distinct if(ifok5 = 1, id, null))                                      user_ok5_num
                 , count(distinct if(ifwork5 = 1, id, null))                                    user_work5_num
                 , count(distinct if(ifcome6 = 1, id, null))                                    user_come6_num
                 , count(distinct if(ifok6 = 1, id, null))                                      user_ok6_num
                 , count(distinct if(ifwork6 = 1, id, null))                                    user_work6_num
                 , count(distinct if(ifcome7 = 1, id, null))                                    user_come7_num
                 , count(distinct if(ifok7 = 1, id, null))                                      user_ok7_num
                 , count(distinct if(ifwork7 = 1, id, null))                                    user_work7_num
                 , (count(distinct if(ifbuy = 1 and buy_total_price = 999, id, null)) / 4 +
                    count(distinct if(ifbuy = 1 and buy_total_price > 999, id, null)))          user_buy_num
                 , SUM(buy_total_price)                                                         buy_total_price
				 , count(distinct if(usertype='old', id, null))                                 m_olduv
            from income_detail_new
            where cat is not null
              and trim(cat) <> ''
              and platform is not null
              and trim(platform) <> ''
            group by dt, cat, platform, d_linktype, d_pos, adid) t2 -- dt,cat,platform,d_linktype,d_pos,adid,d_if1yuan,id,ex_unionid,yuan
           on t1.dt = t2.dt and t1.cat = t2.cat and t1.platform = t2.platform
               and t1.d_linktype = t2.d_linktype
               and t1.d_pos = t2.d_pos
               and t1.adid = t2.adid
      group by nvl(t1.dt, t2.dt), nvl(t1.cat, t2.cat), nvl(t1.platform, t2.platform), nvl(t1.d_linktype, t2.d_linktype)
             , nvl(t1.d_pos, t2.d_pos), t1.name, t1.costid, nvl(t1.adid, t2.adid)
             , cost, m_cost_real, uv, uv1yuan, uvsales, wxuv,wxuv_1
             , ifcollect_uv, ifcollect_uv_1,  yuanuv, yuan, m_uv_real
             , user_collect_num, user_come0_num, user_ok0_num, user_come1_num, user_ok1_num, user_work1_num
             , user_come2_num, user_ok2_num, user_work2_num, user_come3_num, user_ok3_num, user_work3_num
             , user_come4_num, user_ok4_num, user_work4_num
             , user_come5_num, user_ok5_num, user_work5_num, user_come6_num, user_ok6_num, user_work6_num
             , user_come7_num, user_ok7_num, user_work7_num
             , user_buy_num, buy_total_price,m_olduv) temp
group by dt, cat, platform, h5_id, d_linktype, d_pos, name, concat("id_",costid), concat("id_",adid)
    grouping sets ((dt), (dt, cat), (dt, platform), (dt, cat, platform)
       , (dt, cat, platform, d_linktype)
       , (dt, cat, platform, d_linktype, d_pos)
       , (dt, cat, platform, d_linktype, d_pos, name)
       , (dt, cat, platform, d_linktype, d_pos, name, concat("id_",costid))
       , (dt, cat, platform, d_linktype, d_pos, name, concat("id_",costid), concat("id_",adid)))

order by grouptype, cat, platform, h5_id,
         d_linktype, d_pos, name, costid, adid;

dfs -touchz /dw/app/c_app_course_roi_behavior_add_olduser/dt=${datebuf}/_SUCCESS;