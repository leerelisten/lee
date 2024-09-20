set mapred.job.name="c_app_course_roi_add_olduser_v8#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_roi_add_olduser_v8
(
    d_date                string comment '投放日期',
    d_grouptype           string comment '分组类型',
    d_cat                 string comment '品类',
    --d_platform_big string comment '渠道',
    --h5_id          int comment 'h5_id(预留字段)',--平台隐藏
    --d_linktype     string comment '链路类型',
    d_pos                 string comment '版位',
    --d_costname     string comment '代理',
    --d_costid       string comment '账户id',
    --d_adid         string comment '投放id(计划id)',
    m_cost                float comment '账面支出(元)',
    m_cost_real           float comment '实际支出(元)',
    --m_uv           int comment '表单填写uv',--20231007调整：表单到加v都+老用户例子uv，购课uv和金额加后续12天内转化
    m_uv1yaun             int comment '支付1/0元uv',
    --m_uvsales      int comment '分配销售uv',
    m_uv_real             int comment '前端例子uv=有手机号或加v',
    m_wxuv                int comment '加微信uv',
    m_course_uv           int comment '购买正价课uv',
    m_course_yuan         float comment '购买正价课金额',
    -- m_roi          float comment '账面ROI=购买正价课金额/账面支出', --平台隐藏
    m_roi_real            float comment '实际ROI=购买正价课金额/实际支出',
    --m_cac          float comment '前端例子账面CAC=账面支出/前端例子uv',
    m_cac_real            float comment '前端例子实际CAC=实际支出/前端例子uv',
    -- m_cac_wx float comment '加微信账面CAC=账面支出/加微信uv', --平台隐藏
    --m_cac_wx_real  float comment '加微信实际CAC=实际支出/加微信uv',
    -- m_rate1        float comment '转化率1=ROI/(39点8等/前端例子账面CAC)',--平台隐藏
    m_rate2               float comment '前端人头转化率=正价课UV/前端例子UV(%)',         --2024-03-04修改
    -- m_rate3        float comment '转化率3=ROI/(39点8等/加微信账面CAC)',--平台隐藏
    --m_rate4        float comment '加v订单转化率=ROI/(39.8等/加微信实际CAC)',
    --m_rate5        float comment '加v人头转化率=报名正价格uv/加微uv(%)',
    m_olduv               int comment '老用户例子uv', --20231007调整：新增老用户例子uv和占比
    m_olduv_rate          float comment '老用户例子占比=老用户例子uv/前端例子uv(%)',
    m_wxuv_1              int comment '主动加微信uv',
    m_wxuv_1_real         float comment '主动加微占比=主动加微/加微UV(%)',
    m_ifcollect_uv        int comment '问卷填写UV',
    m_ifcollect_uv_1      int comment '主动填写问卷uv',
    m_ifcollect_uv_1_real float comment '主动问卷填写率=主动问卷填写uv/问卷填写UV(%)',
    platform              string comment '渠道',
	m_uv_roi_real         float  comment '前端订单量转化率=正价课订单量/前端例子UV(%)' --2024-03-04新增
)
    COMMENT '培训主题数仓-app层-ROI数据-汇总&分版位(含老用户)'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_roi_add_olduser_v8';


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
   -- 购买正价课
   , buycourse as (select b.id,sum(xe_id_1) xe_id_1, sum(a.yuan) yuan
                                from (select user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
                                           , COUNT(DISTINCT IF(price>0,xe_id,NULL)) xe_id_1
										   , sum(price - refund_money / 100) yuan
                                      from dw.tdlive_xiaoe_order --小鹅通订单表
                                      where to_date(pay_time) <= date_sub('${datebuf}', -11)
                                        and to_date(pay_time) >= '${datebuf}'
                                        and resource_type IN (6, 8) --正价课
                                        and order_state IN (1, 11)  --支付成功和部分退款
                                      and xiaoe_order_type != '开放API导入订单'
                                      group by user_id,xe_id) a
                                         join
                                     (select xe_id, id
                                      from dw.tdlive_xiaoe_member
                                      group by xe_id, id) b
                                     on a.user_id = b.xe_id
                                group by b.id)

-- 投放到卖课结束期间的收入明细
   , income_detail_new as (select t1.dt,
                                  t1.cat,
                                  t1.platform,
                                  case
                                      when t1.d_pricetype = 0 then '0元无手机号'
                                      when t1.d_pricetype = 1 and h5_id not in (22,134,135,133) then '1元有手机号'
                                      when t1.d_pricetype = 1 and h5_id IN (22,134,135,133) then '1元无手机号'
                                      end d_linktype,
                                  t1.d_pos,
                                  t1.adid,
                                  t1.d_if1yuan,
                                  t1.id,
                                  t3.ex_unionid,
                                  t3.add_way,
                                  t3.wx_created_at,
                                  t6.ifcollect,
                                  t6.collect_time,
								  t4.xe_id_1,
                                  t4.yuan,
                                  t1.d_if1yuan_order
                                   ,
                                  t1.ifmobile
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
                                (select id, ifcollect, min(collect_time) collect_time ---用户是否填写问卷
                                 from da.da_course_crm_userinfo
                                 where dt = date_sub(current_date, 1)
                                 group by id, ifcollect) t6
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
                                on t1.id = t4.id)


   , income_detail as (select *, 'new' usertype
                       from income_detail_new
                       union all
                       select dt
                            , cat
                            , platform
                            , d_linktype
                            , d_pos
                            , d_adid
                            , d_if1yuan
                            , a.id
                            , ex_unionid
                            , add_way
                            , wx_created_at
                            , ifcollect
                            , collect_time
							, xe_id_1
                            , yuan
                            , d_if1yuan_order
                            , ifmobile
                            , 'old'
                       from (select d_created_dt   dt,
                                    d_cat          cat,
                                    d_platform_big platform,
                                    case
                                        when d_pricetype = 0 then '0元无手机号'
                                        when d_pricetype = 1 and h5_id not in (22,134,135,133) then '1元有手机号'
                                        when d_pricetype = 1 and h5_id IN (22,134,135,133) then '1元无手机号'
                                        end        d_linktype,
                                    d_pos,
                                    d_adid,
                                    unionid,
                                    1              d_if1yuan,
                                    id,
                                    1              d_if1yuan_order,
                                    1              ifmobile
                             from dw.tdlive_place_member_history_parse
                             where dt = date_sub(current_date, 1)
                               and d_created_dt = '${datebuf}') a
                                left join buycourse b on a.id = b.id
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
                             where row_1 = 1) c
                            on a.unionid = c.ex_unionid
                                left join
                            (select id, ifcollect, min(collect_time) collect_time ---用户是否填写问卷
                             from da.da_course_crm_userinfo
                             where dt = date_sub(current_date, 1)
                             group by id, ifcollect) d
                            on a.id = d.id
                       group by dt, cat, platform, d_linktype, d_pos, d_adid, d_if1yuan,
                                a.id, ex_unionid, add_way, wx_created_at, ifcollect, collect_time,xe_id_1, yuan,
                                d_if1yuan_order, ifmobile)


insert
OVERWRITE
table
app.c_app_course_roi_add_olduser_v8
PARTITION
(
dt = '${datebuf}'
)

select dt
     , case
           when GROUPING__ID = 127 then '品类分组汇总'
           when GROUPING__ID = 63 then '分品类分渠道汇总'
           when GROUPING__ID = 55 then '分品类分渠道分版位汇总'
    end                                              grouptype
     , cat
     , d_pos
     , sum(cost)                                     cost
     , sum(m_cost_real)                              m_cost_real
     , sum(uv1yuan)                                  uv1yuan
     , sum(m_uv_real)                                m_uv_real
     , sum(wxuv)                                     wxuv
     , sum(yuanuv)                                   yuanuv
     , sum(yuan)                                     yuan
     , sum(yuan) / sum(m_cost_real)                  m_roi_real
     , sum(m_cost_real) / sum(m_uv_real)             m_cac_real
     , sum(yuanuv)*100/sum(m_uv_real)                rate2  ---2024-03-04 修改成前端人头转化率
     , sum(m_olduv)                                  m_olduv
     , sum(m_olduv) * 100 / sum(m_uv_real)           m_olduv_rate
     , sum(wxuv_1)                                   wxuv_1
     , sum(wxuv_1) * 100 / sum(wxuv)                 wxuv_1_real
     , sum(ifcollect_uv)                             ifcollect_uv
     , sum(ifcollect_uv_1)                           ifcollect_uv_1
     , sum(ifcollect_uv_1) * 100 / sum(ifcollect_uv) ifcollect_uv_1_real
     , platform
	 , sum(xe_id_1)*100/sum(m_uv_real)               m_uv_roi_real --2024-03-04 修改成前端订单量转化率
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
			 xe_id_1,
             yuan,
             m_uv_real,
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
                 , count(distinct id)                                                                           uv
                 , count(distinct if(d_if1yuan_order = 1, id, null))                                            uv1yuan
                 , count(distinct if(d_if1yuan_order = 1 and d_if1yuan = 1, id, null))                          uvsales
                 , count(distinct if(d_if1yuan_order = 1 and ex_unionid is not null, id, null))                 wxuv
                 , count(distinct if(d_if1yuan_order = 1 and ex_unionid is not null and add_way = 1, id, null)) wxuv_1
                 , count(distinct if(d_if1yuan_order = 1 and ifcollect = 1, id, null))                          ifcollect_uv
                 , count(distinct if(d_if1yuan_order = 1 and ifcollect = 1
                                         and collect_time <= from_unixtime(unix_timestamp(wx_created_at) + 1200), id,
                                     null))                                                                     ifcollect_uv_1
                 , count(distinct if(d_if1yuan_order = 1 and yuan > 0, id, null))                               yuanuv
				 , sum(if(d_if1yuan_order=1,xe_id_1,0))                                                         xe_id_1
                 , sum(if(d_if1yuan_order = 1, yuan, 0))                                                        yuan
                 , count(distinct if(d_if1yuan_order = 1
                                         and (ex_unionid is not null or ifmobile = 1)
                   , id, null))                                                                                 m_uv_real
                 , count(distinct if(usertype = 'old', id, null))                                               m_olduv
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
      group by nvl(t1.dt, t2.dt), nvl(t1.cat, t2.cat), nvl(t1.platform, t2.platform),
               nvl(t1.d_linktype, t2.d_linktype), nvl(t1.d_pos, t2.d_pos), t1.name, t1.costid, nvl(t1.adid, t2.adid)
              , cost, m_cost_real, uv, uv1yuan, uvsales, wxuv, wxuv_1, ifcollect_uv, ifcollect_uv_1, yuanuv,xe_id_1, yuan,
               m_uv_real, m_olduv) temp
WHERE d_linktype = '1元有手机号'
  and cat IN ('古典舞', '太极')
group by dt, cat, platform, h5_id, d_linktype, d_pos, name, costid, adid
    grouping sets (( dt, cat), ( dt, cat, platform), ( dt, cat, platform, d_pos))
order by dt, cat desc, platform, d_pos;
dfs -touchz /dw/app/c_app_course_roi_add_olduser_v8/dt=${datebuf}/_SUCCESS;