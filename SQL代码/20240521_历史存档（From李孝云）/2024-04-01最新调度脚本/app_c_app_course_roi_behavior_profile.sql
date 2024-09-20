set mapred.job.name="c_app_course_roi_behavior_profile#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_roi_behavior_profile
(
    d_date             string comment '投放日期',
    d_grouptype        string comment '分组类型',
    d_cat              string comment '品类',
    d_platform_big     string comment '渠道',
    h5_id              int comment 'h5_id(预留字段)',
    d_linktype         string comment '链路类型',
    d_pos              string comment '版位',
    d_costname         string comment '代理',
    d_costid           string comment '账户id',
    d_adid             string comment '投放id(计划id)',
    collect_age_level  string comment '年龄层',
    collect_city_level string comment '城市等级',
    collect_work       string comment '职业',
    m_cost             float comment '支出(元)=账户消耗数',
    m_uv               int comment '表单填写uv',
    m_uv1yaun          int comment '支付1元uv',
    m_uvsales          int comment '分配销售(=支付1元)',
    m_wxuv             int comment '加微信uv',
    m_course_uv        int comment '购买正价课uv',
    m_course_yuan      float comment '购买正价课金额',
    m_roi              float comment 'ROI=购买正价课金额/支出',
    m_cac              float comment 'CAC=支出/加微信uv',
    m_rate1            float comment '转化率1=ROI/（39.8/CAC）',
    m_rate2            float comment '转化率2=报名正价格uv/加微uv(%)',
    collect_rate       float comment '问卷填写率=问卷填写数/加微uv',
    d0_come_rate       float comment '导学课到课率',
    d0_ok_rate         float comment '导学课完课率',
    d1_come_rate       float comment 'd1到课率',
    d1_ok_rate         float comment 'd1完课率',
    d1_work_rate       float comment 'd1作业率',
    d2_come_rate       float comment 'd2到课率',
    d2_ok_rate         float comment 'd2完课率',
    d2_work_rate       float comment 'd2作业率',
    d3_come_rate       float comment 'd3到课率',
    d3_ok_rate         float comment 'd3完课率',
    d3_work_rate       float comment 'd3作业率',
    d4_come_rate       float comment 'd4到课率',
    d4_ok_rate         float comment 'd4完课率',
    d4_work_rate       float comment 'd4作业率',
    d5_come_rate       float comment 'd5到课率',
    d5_ok_rate         float comment 'd5完课率',
    d5_work_rate       float comment 'd5作业率',
    d6_come_rate       float comment 'd6到课率',
    d6_ok_rate         float comment 'd6完课率',
    d6_work_rate       float comment 'd6作业率',
    d7_come_rate       float comment 'd7到课率',
    d7_ok_rate         float comment 'd7完课率',
    d7_work_rate       float comment 'd7作业率',
    conv_rate          float comment '总转化率',
    full_conv_rate     float comment '转化率-正价课',
    exp_conv_rate      float comment '转化率-体验课',
    buy_total_price    float comment '总GMV'
)
    COMMENT '培训主题数仓-app层-ROI画像漏斗'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_roi_behavior_profile';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;

-- 投放期间的支出(手动上传更新版本)
with collect AS
    (SELECT *
          , row_number() over (partition BY id ORDER BY goods_name_period) rnum
     FROM da.da_course_crm_userinfo
     WHERE dt = date_sub(current_date, 1)
       AND to_date(created_at) = '${datebuf}')


-- 投放到卖课结束期间的收入明细
   , income_detail as (select t1.dt,
                              t1.cat,
                              t1.platform,
                              case
                                  when t1.d_pricetype = 0 then '0元无手机号'
                                  when t1.d_pricetype = 1 and h5_id <> 22 then '1元有手机号'
                                  when t1.d_pricetype = 1 and h5_id = 22 then '1元无手机号'
                                  end                                                                 d_linktype,
                              t1.d_pos,
                              t1.adid,
                              t1.d_if1yuan,
                              t1.id,
                              t3.ex_unionid,
                              t4.yuan
                               ,
                              t5.ifcollect,
                              t5.ifcome0,
                              t5.ifok0,
                              t5.ifcome1,
                              t5.ifok1,
                              t5.ifwork1,
                              t5.ifcome2,
                              t5.ifok2,
                              t5.ifwork2,
                              t5.ifcome3,
                              t5.ifok3,
                              t5.ifwork3
                               ,
                              t5.ifcome4,
                              t5.ifok4,
                              t5.ifwork4,
                              t5.ifcome5,
                              t5.ifok5,
                              t5.ifwork5,
                              t5.ifcome6,
                              t5.ifok6,
                              t5.ifwork6,
                              t5.ifcome7,
                              t5.ifok7,
                              t5.ifwork7,
                              t5.ifbuy,
                              t5.buy_total_price
                              --  ,
                              -- t2.collect_age_level,
                              -- t2.collect_city_level,
                              -- t2.collect_work
                               ,
                              case
                                  when trim(t2.collect_age_level) = '' then null
                                  else t2.collect_age_level end                                       collect_age_level
                               ,
                              case
                                  when trim(t2.collect_city_level) = '' then null
                                  else t2.collect_city_level end                                      collect_city_level
                               ,
                              case when trim(t2.collect_work) = '' then null else t2.collect_work end collect_work

                       from (select d_created_dt   dt
                                  , d_platform_big platform
                                  , h5_id
                                  , id
                                  , unionid
                                  , d_adid         adid
                                  , d_cat          cat
                                  , d_pricetype
                                  , d_pos
                                  , d_if1yuan
                             from dw.tdlive_place_member_parse --课程用户解析表
                             where dt = date_sub(current_date, 1)
                               and d_created_dt = '${datebuf}'
                               and platform_id not like '%refunds%' --去除0元挽留

                            ) t1
                                LEFT JOIN
                            (SELECT id
                                  , collect_age_level
                                  , collect_city_level
                                  , collect_work
                             FROM collect
                             WHERE rnum = 1) t2
                            ON t2.id = t1.id
                                left join
                            (select ex_unionid
                             from dw.tdlive_place_contact --加v表
                             where to_date(created_at) >= '${datebuf}'
                               and to_date(created_at) <= date_add('${datebuf}', 11)
                             group by ex_unionid) t3
                            on t1.unionid = t3.ex_unionid
                                left join
                            (
                                -- 购买正价课
                                select b.id, a.yuan
                                from (select user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
                                           , sum(price - refund_money / 100) yuan
                                      from dw.tdlive_xiaoe_order --小鹅通订单表
                                      where to_date(pay_time) >= '${datebuf}'
                                        and to_date(pay_time) <= date_add('${datebuf}', 11)
                                        and resource_type IN (6, 8) --正价课
                                        and order_state IN (1, 11)  --支付成功和部分退款
                                      and xiaoe_order_type != '开放API导入订单'
                                      group by user_id) a
                                         join
                                     (select xe_id, id
                                      from dw.tdlive_xiaoe_member
                                      group by xe_id, id) b
                                     on a.user_id = b.xe_id
                                group by b.id, a.yuan) t4
                            on t1.id = t4.id
                                left join (select id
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
                                           ) t5
                                          on t1.id = t5.id)


insert
OVERWRITE
table
app.c_app_course_roi_behavior_profile
PARTITION
(
dt = '${datebuf}'
)

select dt
     ,
-- 	case when GROUPING__ID=	255	then	 '0_全部'
-- when GROUPING__ID=	127	then	 '1_分品类'
-- when GROUPING__ID=	191	then	 '2_分渠道'
-- when GROUPING__ID=	63	then	 '3_分品类渠道'
-- when GROUPING__ID=	47	then	 '4_分品类渠道链路类型'
-- when GROUPING__ID=	39	then	 '5_分版位（分品类渠道链路类型版位）'
-- when GROUPING__ID=	35	then	 '6_分代理（分品类渠道链路类型版位代理）'
-- when GROUPING__ID=	33	then	 '7_分账户（分品类渠道链路类型版位代理账户）'
-- when GROUPING__ID=	32	then	 '8_分投放（分品类渠道链路类型版位代理账户投放id）'
-- 	end grouptype,
     -- GROUPING__ID as                                               grouptype

    case
        when GROUPING__ID = 2043 then '11_分年龄'
        when GROUPING__ID = 1019 then '12_分品类年龄'
        when GROUPING__ID = 507 then '13_分品类渠道年龄'
        when GROUPING__ID = 443 then '14_分品类渠道版位年龄'
        when GROUPING__ID = 435 then '15_分品类渠道版位投放id年龄'
        when GROUPING__ID = 2045 then '21_分城市'
        when GROUPING__ID = 1021 then '22_分品类城市'
        when GROUPING__ID = 509 then '23_分品类渠道城市'
        when GROUPING__ID = 445 then '24_分品类渠道版位城市'
        when GROUPING__ID = 437 then '25_分品类渠道版位投放id城市'
        when GROUPING__ID = 2046 then '31_分工作'
        when GROUPING__ID = 1022 then '32_分品类工作'
        when GROUPING__ID = 510 then '33_分品类渠道工作'
        when GROUPING__ID = 446 then '34_分品类渠道版位工作'
        when GROUPING__ID = 438 then '35_分品类渠道版位投放id工作'
        end                                     grouptype
     , cat
     , platform
     , h5_id
     , d_linktype
     , d_pos
     , name
     , concat("id_",costid) costid
     , concat("id_",adid) adid
     , collect_age_level
     , collect_city_level
     , collect_work
     , sum(cost)                                cost
     , sum(uv)                                  uv
     , sum(uv1yuan)                             uv1yuan
     , sum(uvsales)                             uvsales
     , sum(wxuv)                                wxuv
     , sum(yuanuv)                              yuanuv
     , sum(yuan)                                yuan
     , sum(yuan) / sum(cost)                    roi
     , sum(cost) / sum(wxuv)                    cac_wx
     -- , (sum(yuan) / sum(cost)) / (39.8 / (sum(cost) / sum(wxuv))) rate1
     , case
           when cat = '形体' then (sum(yuan) / sum(cost)) / (18.8 / (sum(cost) / sum(wxuv)))
           when cat = '太极' then (sum(yuan) / sum(cost)) / (19.8 / (sum(cost) / sum(wxuv)))
           else (sum(yuan) / sum(cost)) / (39.8 / (sum(cost) / sum(wxuv)))
    end                                         rate1
     , sum(yuanuv) * 100 / sum(wxuv)            rate2 --百分比形式
     , sum(user_collect_num) * 100 / sum(wxuv)  collect_rate
     , sum(user_come0_num) * 100 / sum(wxuv)    d0_come_rate
     , sum(user_ok0_num) * 100 / sum(wxuv)      d0_ok_rate
     , sum(user_come1_num) * 100 / sum(wxuv)    d1_come_rate
     , sum(user_ok1_num) * 100 / sum(wxuv)      d1_ok_rate
     , sum(user_work1_num) * 100 / sum(wxuv)    d1_work_rate
     , sum(user_come2_num) * 100 / sum(wxuv)    d2_come_rate
     , sum(user_ok2_num) * 100 / sum(wxuv)      d2_ok_rate
     , sum(user_work2_num) * 100 / sum(wxuv)    d2_work_rate
     , sum(user_come3_num) * 100 / sum(wxuv)    d3_come_rate
     , sum(user_ok3_num) * 100 / sum(wxuv)      d3_ok_rate
     , sum(user_work3_num) * 100 / sum(wxuv)    d3_work_rate
     , sum(user_come4_num) * 100 / sum(wxuv)    d4_come_rate
     , sum(user_ok4_num) * 100 / sum(wxuv)      d4_ok_rate
     , sum(user_work4_num) * 100 / sum(wxuv)    d4_work_rate
     , sum(user_come5_num) * 100 / sum(wxuv)    d5_come_rate
     , sum(user_ok5_num) * 100 / sum(wxuv)      d5_ok_rate
     , sum(user_work5_num) * 100 / sum(wxuv)    d5_work_rate
     , sum(user_come6_num) * 100 / sum(wxuv)    d6_come_rate
     , sum(user_ok6_num) * 100 / sum(wxuv)      d6_ok_rate
     , sum(user_work6_num) * 100 / sum(wxuv)    d6_work_rate
     , sum(user_come7_num) * 100 / sum(wxuv)    d7_come_rate
     , sum(user_ok7_num) * 100 / sum(wxuv)      d7_ok_rate
     , sum(user_work7_num) * 100 / sum(wxuv)    d7_work_rate
     , sum(user_buy_num) * 100 / sum(wxuv)      conv_rate
     , sum(user_full_buy_num) * 100 / sum(wxuv) full_conv_rate
     , sum(user_exp_buy_num) * 100 / sum(wxuv)  exp_conv_rate
     , sum(buy_total_price)                     buy_total_price
from (select nvl(t1.dt, t2.dt)                 dt
           , nvl(t1.cat, t2.cat)               cat
           , nvl(t1.platform, t2.platform)     platform
           , ''                                h5_id
           , nvl(t1.d_linktype, t2.d_linktype) d_linktype
           , nvl(t1.d_pos, t2.d_pos)           d_pos
           , t1.name
           , t1.costid
           , nvl(t1.adid, t2.adid)             adid
           , m_cac * wxuv                      cost
           , uv
           , uv1yuan
           , uvsales
           , wxuv
           , yuanuv
           , yuan
           , user_collect_num
           , user_come0_num
           , user_ok0_num
           , user_come1_num
           , user_ok1_num
           , user_work1_num
           , user_come2_num
           , user_ok2_num
           , user_work2_num
           , user_come3_num
           , user_ok3_num
           , user_work3_num
           , user_come4_num
           , user_ok4_num
           , user_work4_num
           , user_come5_num
           , user_ok5_num
           , user_work5_num
           , user_come6_num
           , user_ok6_num
           , user_work6_num
           , user_come7_num
           , user_ok7_num
           , user_work7_num
           , user_buy_num
           , user_full_buy_num
           , user_exp_buy_num
           , buy_total_price
           , collect_age_level
           , collect_city_level
           , collect_work
      from (select d_date         dt,
                   d_cat          cat,
                   d_platform_big platform,
                   h5_id,
                   d_linktype,
                   d_pos,
                   d_costname     name,
                   d_costid       costid,
                   d_adid         adid,
                   m_cac
            from app.c_app_course_roi_behavior_v3
            where dt = '${datebuf}') t1
               -- dt,cat,platform,d_linktype,d_pos,costid,name,adid,cost
               full join
           (select dt
                 , cat
                 , platform
                 , d_linktype
                 , d_pos
                 , adid
                 , collect_age_level
                 , collect_city_level
                 , collect_work
                 , count(distinct id)                                                     uv
                 , count(distinct if(d_if1yuan = 1, id, null))                            uv1yuan
                 , count(distinct if(d_if1yuan = 1, id, null))                            uvsales
                 , count(distinct if(d_if1yuan = 1 and ex_unionid is not null, id, null)) wxuv
                 , count(distinct if(d_if1yuan = 1 and yuan > 0, id, null))               yuanuv
                 , sum(if(d_if1yuan = 1, yuan, 0))                                        yuan
                 , SUM(if(ifcollect = 1, 1, 0))                                           user_collect_num
                 , SUM(if(ifcome0 = 1, 1, 0))                                             user_come0_num
                 , SUM(if(ifok0 = 1, 1, 0))                                               user_ok0_num
                 , SUM(if(ifcome1 = 1, 1, 0))                                             user_come1_num
                 , SUM(if(ifok1 = 1, 1, 0))                                               user_ok1_num
                 , SUM(if(ifwork1 = 1, 1, 0))                                             user_work1_num
                 , SUM(if(ifcome2 = 1, 1, 0))                                             user_come2_num
                 , SUM(if(ifok2 = 1, 1, 0))                                               user_ok2_num
                 , SUM(if(ifwork2 = 1, 1, 0))                                             user_work2_num
                 , SUM(if(ifcome3 = 1, 1, 0))                                             user_come3_num
                 , SUM(if(ifok3 = 1, 1, 0))                                               user_ok3_num
                 , SUM(if(ifwork3 = 1, 1, 0))                                             user_work3_num
                 , SUM(if(ifcome4 = 1, 1, 0))                                             user_come4_num
                 , SUM(if(ifok4 = 1, 1, 0))                                               user_ok4_num
                 , SUM(if(ifwork4 = 1, 1, 0))                                             user_work4_num
                 , SUM(if(ifcome5 = 1, 1, 0))                                             user_come5_num
                 , SUM(if(ifok5 = 1, 1, 0))                                               user_ok5_num
                 , SUM(if(ifwork5 = 1, 1, 0))                                             user_work5_num
                 , SUM(if(ifcome6 = 1, 1, 0))                                             user_come6_num
                 , SUM(if(ifok6 = 1, 1, 0))                                               user_ok6_num
                 , SUM(if(ifwork6 = 1, 1, 0))                                             user_work6_num
                 , SUM(if(ifcome7 = 1, 1, 0))                                             user_come7_num
                 , SUM(if(ifok7 = 1, 1, 0))                                               user_ok7_num
                 , SUM(if(ifwork7 = 1, 1, 0))                                             user_work7_num
                 , SUM(if(ifbuy > 0, 1, 0))                                               user_buy_num
                 , SUM(if(ifbuy = 1 AND buy_total_price = 3980, 1, 0))                    user_full_buy_num
                 , SUM(if(ifbuy = 1 AND buy_total_price = 999, 1, 0))                     user_exp_buy_num
                 , SUM(buy_total_price)                                                   buy_total_price
            from income_detail
            where cat is not null
              and trim(cat) <> ''
              and platform is not null
              and trim(platform) <> ''
            group by dt, cat, platform, d_linktype, d_pos, adid, collect_age_level, collect_city_level,
                     collect_work) t2 -- dt,cat,platform,d_linktype,d_pos,adid,d_if1yuan,id,ex_unionid,yuan
           on t1.dt = t2.dt and t1.cat = t2.cat and t1.platform = t2.platform
               and t1.d_linktype = t2.d_linktype
               and t1.d_pos = t2.d_pos
               and t1.adid = t2.adid
      group by nvl(t1.dt, t2.dt), nvl(t1.cat, t2.cat), nvl(t1.platform, t2.platform), nvl(t1.d_linktype, t2.d_linktype)
             , nvl(t1.d_pos, t2.d_pos), t1.name, t1.costid, nvl(t1.adid, t2.adid)
             , m_cac * wxuv
             , uv, uv1yuan, uvsales, wxuv, yuanuv, yuan, user_collect_num, user_come0_num, user_ok0_num, user_come1_num
             , user_ok1_num, user_work1_num
             , user_come2_num, user_ok2_num, user_work2_num, user_come3_num, user_ok3_num, user_work3_num
             , user_come4_num, user_ok4_num, user_work4_num
             , user_come5_num, user_ok5_num, user_work5_num, user_come6_num, user_ok6_num, user_work6_num
             , user_come7_num, user_ok7_num, user_work7_num
             , user_buy_num, user_full_buy_num, user_exp_buy_num, buy_total_price
             , collect_age_level, collect_city_level, collect_work) temp
group by dt, cat, platform, h5_id, d_linktype, d_pos, name, concat("id_",costid), concat("id_",adid)
       , collect_age_level, collect_city_level, collect_work
    grouping sets ( (dt, collect_age_level), (dt, cat, collect_age_level), (dt, cat, platform, collect_age_level), (dt
       , cat, platform, d_pos, collect_age_level), (dt, cat, platform, d_pos, concat("id_",adid), collect_age_level)
       , (dt, collect_city_level), (dt, cat, collect_city_level), (dt, cat, platform, collect_city_level), (dt, cat
       , platform, d_pos, collect_city_level), (dt, cat, platform, d_pos, concat("id_",adid), collect_city_level)
       , (dt, collect_work), (dt, cat, collect_work), (dt, cat, platform, collect_work), (dt, cat, platform, d_pos
       , collect_work), (dt, cat, platform, d_pos, concat("id_",adid), collect_work)
    )

order by grouptype, cat, platform, h5_id,
         d_linktype, d_pos, name, costid, adid;