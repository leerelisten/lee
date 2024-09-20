-- drop table app.c_app_course_roi_behavior_v4;
set mapred.job.name="c_app_course_roi_behavior_v4#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_roi_behavior_v4
(
    d_date        string comment '投放日期',
    d_grouptype   string comment '分组类型',
    d_cat         string comment '品类',
    d_pos         string comment '版位',
    d_linktype    string comment '链路类型',
    m_cost_real   float comment '实际支出(元)',
    m_uv1yaun     int comment '支付1/0元uv',
    m_cac         float comment 'cac=实际支出/支付1 OR 0元uv',
    wx_cac        float comment '加微率=加微uv/支付1 OR 0元uv(%)',
    m_ROI         float comment 'ROI=正价课GMV/实际支出(%)',
    m_ROI_1       float comment '转化率-订单转化率=ROI/（39.8/cac)古典舞 39.8 太极19.8(%)',
    m_ROI_2       float comment '加微人头转化率=报名正价课uv/加微uv(%)',
    m_wx_uv       int comment '加微uv',
    m_course_uv   int comment '正价课uv',
    m_course_yuan float comment '正价课GMV'
)
    COMMENT '培训主题数仓-app层-ROI漏斗-聚合指标'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_roi_behavior_v4';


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
                             then if(dt < '2023-09-10', nvl(cost, 0) / (1 + 0.12), nvl(cost, 0) / (1 + 0.1))
                         when t1.platform = '腾讯' and
                              (trim(t1.name) not in ('自运营', '自投', '') and t1.name is not null)
                             --then nvl(cost, 0) / (1 + 0.06)
                             then if(dt < '2023-09-10', nvl(cost, 0) / (1 + 0.06), nvl(cost, 0) / (1 + 0.05))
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
                              t4.yuan
                               ,
                              t1.d_if1yuan_order
                               ,
                              t1.ifmobile
                               ,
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
                              ifwork3
                               ,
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
                                left join
                            (select ex_unionid
                             from dw.tdlive_place_contact --加v表
                             where to_date(created_at) >= '${datebuf}'
                               and to_date(created_at) <= date_add('${datebuf}', 11)
                               and ex_unionid is not null
                               and trim(ex_unionid) <> ''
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
                                           group by id) t5
                                          on t1.id = t5.id)


INSERT
OVERWRITE
TABLE
app.c_app_course_roi_behavior_v4
PARTITION
(
dt = '${datebuf}'
)

select dt
     , case
           when GROUPING__ID = '7' then '天粒度全部聚合'
           when GROUPING__ID = '3' then '每天各品类'
           when GROUPING__ID = '5' then '每天各版位'
           when GROUPING__ID = '6' then '每天各链路'
           when GROUPING__ID = '1' then '每天各品类/版位'
           when GROUPING__ID = '2' then '每天各品类/链路'
           when GROUPING__ID = '4' then '每天各版位/链路'
           else '每天各品类/版位/链路'
    end                                     grouptype
     , cat
     , d_pos
     , d_linktype
     , sum(m_cost_real)                     m_cost_real --实际支出
     , sum(uv1yuan)                         uv1yuan     --支付1元或者0元uv
     , sum(m_cost_real) / sum(uv1yuan)      cac
     , (sum(wxuv) * 100) / sum(uv1yuan)     wx_ctr      --加微率
     , (sum(yuan) * 100) / sum(m_cost_real) roi
     , case
           when cat = '古典舞' then ((sum(yuan) / sum(m_cost_real)) * 100) / (39.8 / (sum(m_cost_real) / sum(uv1yuan)))
           when cat = '太极' then ((sum(yuan) / sum(m_cost_real)) * 100) / (19.8 / (sum(m_cost_real) / sum(uv1yuan)))
    end                                     roi_1       --订单转化率
     , (sum(yuanuv) * 100) / sum(wxuv)      wx_roi      --加微人头转化率
     , sum(wxuv)                            wxuv        --加微uv
     , sum(yuanuv)                          yuanuv      --正课价uv
     , sum(yuan)                            yuan        --正课价GMV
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
             yuanuv,
             yuan,
             m_uv_real
              ,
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
             buy_total_price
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
                      else 1 = 0 end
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
                      else 1 = 1 end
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
                   , id, null))                                                                 m_uv_real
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
            from income_detail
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
             , cost, m_cost_real, uv, uv1yuan, uvsales, wxuv, yuanuv, yuan, m_uv_real
             , user_collect_num, user_come0_num, user_ok0_num, user_come1_num, user_ok1_num, user_work1_num
             , user_come2_num, user_ok2_num, user_work2_num, user_come3_num, user_ok3_num, user_work3_num
             , user_come4_num, user_ok4_num, user_work4_num
             , user_come5_num, user_ok5_num, user_work5_num, user_come6_num, user_ok6_num, user_work6_num
             , user_come7_num, user_ok7_num, user_work7_num
             , user_buy_num, buy_total_price) temp
where cat IN ('古典舞', '太极')
group by dt, cat, d_pos, d_linktype
    grouping sets ((dt), (dt, cat), (dt, d_pos), (dt, d_linktype)
       , (dt, cat, d_pos)
       , (dt, cat, d_linktype)
       , (dt, d_pos, d_linktype)
       , (dt, cat, d_pos, d_linktype))

order by grouptype, cat, d_pos, d_linktype;

dfs -touchz /dw/app/c_app_course_roi_behavior_v4/dt=${datebuf}/_SUCCESS;