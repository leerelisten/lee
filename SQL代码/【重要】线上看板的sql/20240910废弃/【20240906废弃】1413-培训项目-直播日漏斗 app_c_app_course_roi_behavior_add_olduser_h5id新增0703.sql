-- drop table app.c_app_course_roi_behavior_add_olduser_h5id;
set mapred.job.name="c_app_course_roi_behavior_add_olduser_h5id#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_roi_behavior_add_olduser_h5id
(
    d_date                      string  comment '日期',
    d_grouptype                 string  comment '分组',
    d_cat                       string  comment '品类',
    d_linktype                  string  comment '链路类型',
    d_platform_big              string  comment '渠道',
    d_pos                       string  comment '版位',
    h5_id                       string     comment 'H5ID',
    -- h5_id                       int     comment 'h5_id(预留字段)',--平台隐藏
    -- d_linktype                  string  comment '链路类型',
    -- d_pos                       string  comment '版位',
    d_costname                  string  comment '代理',
    d_costid                    string  comment '账户id',
    d_adid                      string  comment '计划id',
    d_sucai_id               string COMMENT '素材id',
    d_sucai_name             string COMMENT '素材名称',
    m_cost                      float   comment '账面支出',
    m_cost_real                 float   comment '实际支出',
    m_uv                        int     comment '表单填写',
    m_uv1yaun                   int     comment '支付',
    -- m_uvsales                   int     comment '分配销售uv',
    m_uv_real                   int     comment '例子数',
    m_wxuv                      int     comment '加V',
    m_course_uv                 int     comment '购买正价课UV',
    m_course_yuan               float   comment '购买正价课金额',
    m_roi_real                  float   comment '实际ROI',
    m_cac                       float   comment '账面CAC',
    m_cac_real                  float   comment '实际CAC',
    -- m_cac_wx_real               float   comment '加微信实际CAC=实际支出/加微信uv',
    m_rate2                     float   comment '前端人头转化率',         --2024-03-04修改
    -- m_rate4                     float   comment '前端订单量转化率=正价课订单量/前端例子UV(%)',   ---2024-03-04修改
    -- m_rate5                     float   comment '加v人头转化率=报名正价格uv/加微uv(%)',
    collect_rate                float   comment '问卷填写率',
    d0_come_rate                float   comment '导学课到课率',
    d0_ok_rate                  float   comment '导学课完课率',
    d1_come_rate                float   comment 'D1到课率',
    d1_ok_rate                  float   comment 'D1完课率',
    d1_work_rate                float   comment 'D1作业率',
    d2_come_rate                float   comment 'D2到课率',
    d2_ok_rate                  float   comment 'D2完课率',
    d2_work_rate                float   comment 'D2作业率',
    d3_come_rate                float   comment 'D3到课率',
    d3_ok_rate                  float   comment 'D3完课率',
    d3_work_rate                float   comment 'D3作业率',
    d4_come_rate                float   comment 'D4到课率',
    d4_ok_rate                  float   comment 'D4完课率',
    d4_work_rate                float   comment 'D4作业率',
    d5_come_rate                float   comment 'D5到课率',
    d5_ok_rate                  float   comment 'D5完课率',
    d5_work_rate                float   comment 'D5作业率',
    d6_come_rate                float   comment 'D6到课率',
    d6_ok_rate                  float   comment 'D6完课率',
    d6_work_rate                float   comment 'D6作业率',
    d7_come_rate                float   comment 'D7到课率',
    d7_ok_rate                  float   comment 'D7完课率',
    d7_work_rate                float   comment 'D7作业率',
    -- conv_rate                   float   comment 'd6-8转化率=订单数/加微uv(%)',
    -- buy_total_price             float   comment 'd6-8总GMV',
    -- m_olduv                     int     comment '老用户例子uv', --20231008调整：新增老用户例子uv和占比
    m_olduv_rate                float   comment '老用户例子占比'
    -- m_wxuv_1                    int     comment '主动加微信uv',
    -- m_wxuv_1_real               float   comment '主动加微占比=主动加微/加微UV(%)',
    -- m_ifcollect_uv              int     comment '问卷填写UV',
    -- m_ifcollect_uv_1            int     comment '主动填写问卷uv',
    -- m_ifcollect_uv_1_real       float   comment '主动问卷填写率=主动问卷填写uv/问卷填写UV(%)',
    -- m_uv_roi_real               float   comment '前端订单量'
)
    COMMENT '培训主题数仓-app层-ROI漏斗-含老用户-h5id'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_roi_behavior_add_olduser_h5id';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine=tez;

-- 投放期间的支出(手动上传更新版本)
with cost_row as (
    SELECT   from_unixtime(unix_timestamp(d_date,'yyyy/MM/dd'),'yyyy-MM-dd')    dt
            ,if(trim(cat) = '舞蹈','古典舞',trim(cat)) cat
            ,CASE WHEN platform LIKE '%百度%' THEN '百度'
                  WHEN platform LIKE '%腾讯%' THEN '腾讯'
                  WHEN platform LIKE '%头条%' THEN '头条'
                  ELSE trim(platform) END                                       platform
            ,CASE WHEN platform LIKE '%0元%' THEN '0元无手机号'
                  WHEN platform = '头条1元无手机号' THEN '1元无手机号'
                  ELSE '1元有手机号' END                                         d_linktype
            ,CASE WHEN platform LIKE '%腾讯%' THEN
                    CASE WHEN platform LIKE '%朋友圈%' THEN '腾讯朋友圈'
                         WHEN platform LIKE '%视频号%' THEN '腾讯视频号'
                         WHEN lower(platform) LIKE '%pcad%' THEN '腾讯pcad'
                         WHEN platform LIKE '%公众号%' THEN '腾讯公众号'
                         ELSE '腾讯' END
                  WHEN platform LIKE '%头条直播%' THEN '头条直播'
                  WHEN platform LIKE '%头条%' THEN '头条信息流'
                  ELSE trim(platform) END                                       d_pos
            ,trim(costid)                                                       costid
            ,trim(name)                                                         name
            ,trim(adid)                                                         adid
            ,SUM(cost)                                                          cost
    FROM dim.live_course_cost
    WHERE from_unixtime(unix_timestamp(d_date, 'yyyy/MM/dd'), 'yyyy-MM-dd') = '${datebuf}'
    GROUP BY   from_unixtime(unix_timestamp(d_date,'yyyy/MM/dd'),'yyyy-MM-dd')
              ,if(trim(cat) = '舞蹈','古典舞',trim(cat))
              ,CASE WHEN platform LIKE '%百度%' THEN '百度'
                    WHEN platform LIKE '%腾讯%' THEN '腾讯'
                    WHEN platform LIKE '%头条%' THEN '头条'
                    ELSE trim(platform) END
              ,CASE WHEN platform LIKE '%0元%' THEN '0元无手机号'
                    WHEN platform = '头条1元无手机号' THEN '1元无手机号'
                    ELSE '1元有手机号' END
              ,CASE WHEN platform LIKE '%腾讯%' THEN
                      CASE WHEN platform LIKE '%朋友圈%' THEN '腾讯朋友圈'
                           WHEN platform LIKE '%视频号%' THEN '腾讯视频号'
                           WHEN lower(platform) LIKE '%pcad%' THEN '腾讯pcad'
                           WHEN platform LIKE '%公众号%' THEN '腾讯公众号'
                           ELSE '腾讯' END
                    WHEN platform LIKE '%头条直播%' THEN '头条直播'
                    WHEN platform LIKE '%头条%' THEN '头条信息流'
                    ELSE trim(platform) END
              ,trim(costid)
              ,trim(name)
              ,trim(adid)
)
-- 20230912加实际支出
, cost as (
    select  *
            ,case
                when t1.platform = '头条' and (trim(t1.name) in ('自运营', '自投', '') or t1.name is null)
                    then nvl(cost, 0) / (1 + 0.07)
                when t1.platform = '头条' and
                     (trim(t1.name) not in ('自运营', '自投', '') and t1.name is not null)
                    then nvl(cost, 0) / (1 + 0.03)
                when t1.platform = '腾讯' and (trim(t1.name) in ('自运营', '自投', '') or t1.name is null)
                    then if(dt<'2023-09-10', nvl(cost, 0) / (1 + 0.12), nvl(cost, 0) / (1 + 0.1))
                when t1.platform = '腾讯' and
                     (trim(t1.name) not in ('自运营', '自投', '') and t1.name is not null)
                    then if(dt<'2023-09-10', nvl(cost, 0) / (1 + 0.06), nvl(cost, 0) / (1 + 0.05))
                when t1.platform = '快手' and (trim(t1.name) in ('自运营', '自投', '') or t1.name is null)
                    then nvl(cost, 0) / (1 + 0.1)
                when t1.platform = '快手' and
                     (trim(t1.name) not in ('自运营', '自投', '') and t1.name is not null)
                    then nvl(cost, 0) / (1 + 0.06)
                when t1.platform = '百度' and t1.d_pos = '百度信息流' then nvl(cost, 0) / (1 + 0.4)
                when t1.platform = '百度' and t1.d_pos = '百度搜索' then nvl(cost, 0) / (1 + 0.25)
                else nvl(cost, 0) end m_cost_real
    from cost_row t1
)
-- 投放期间的支出(api版本)
, cost_api as (
    SELECT   dt
            ,d_cat          cat
            ,d_platform_big platform
            ,d_linktype
            ,d_pos
            ,d_costid       costid
            ,d_name         name
            ,d_adid         adid
            ,m_cost         cost
            ,m_cost_real
    FROM da.da_course_adid_cac
    WHERE dt = '${datebuf}'
    GROUP BY  dt
             ,d_cat
             ,d_platform_big
             ,d_linktype
             ,d_pos
             ,d_costid
             ,d_name
             ,d_adid
             ,m_cost
             ,m_cost_real
)
-- 购买正价课
, buycourse as (
    select  b.id,
            sum(xe_id_1) xe_id_1,
            sum(a.yuan) yuan
    from (
            select  user_id, --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段）
                    COUNT(DISTINCT IF(price>0,xe_id,NULL)) xe_id_1,
			        sum(price - refund_money / 100) yuan
            from dw.tdlive_xiaoe_order --小鹅通订单表
            where to_date(pay_time) <= date_sub('${datebuf}', -11)
            and to_date(pay_time) >= '${datebuf}'
            and resource_type IN (6, 8,100008) --正价课
            and order_state IN (1, 11)  --支付成功和部分退款
            and xiaoe_order_type != '开放API导入订单'
            group by user_id
         ) a
    join (
            select   xe_id
                    ,id
            from dw.tdlive_xiaoe_member
            group by xe_id
                    ,id
         ) b
    on a.user_id = b.xe_id
    group by b.id
)
--用户行为，问卷填写、到课完课
,conversion as (
    SELECT   id
            ,MAX(ifcollect) ifcollect
            ,MAX(ifcome0) ifcome0
            ,MAX(ifok0) ifok0
            ,MAX(ifcome1) ifcome1
            ,MAX(ifok1) ifok1
            ,MAX(ifwork1) ifwork1
            ,MAX(ifcome2) ifcome2
            ,MAX(ifok2) ifok2
            ,MAX(ifwork2) ifwork2
            ,MAX(ifcome3) ifcome3
            ,MAX(ifok3) ifok3
            ,MAX(ifwork3) ifwork3
            ,MAX(ifcome4) ifcome4
            ,MAX(ifok4) ifok4
            ,MAX(ifwork4) ifwork4
            ,MAX(ifcome5) ifcome5
            ,MAX(ifok5) ifok5
            ,MAX(ifwork5) ifwork5
            ,MAX(ifcome6) ifcome6
            ,MAX(ifok6) ifok6
            ,MAX(ifwork6) ifwork6
            ,MAX(ifcome7) ifcome7
            ,MAX(ifok7) ifok7
            ,MAX(ifwork7) ifwork7
            ,MAX(ifbuy) ifbuy
            ,MAX(buy_total_price) buy_total_price
    FROM da.da_course_user_behavior
    WHERE dt = date_sub(current_date, 1)
    GROUP BY  id
)
-- 投放到卖课结束期间的收入明细
,income_detail as (
    SELECT   t1.dt
            ,t1.cat
            ,t1.platform
            ,d_link_type_v2 d_linktype
            ,t1.d_pos
            ,t1.h5_id
            ,t1.adid
            ,t1.d_if1yuan
            ,t1.id
            ,t3.ex_unionid
            ,t3.add_way
            ,t3.wx_created_at
            ,t6.ifcollect_v1
            ,t6.collect_time
            ,t4.xe_id_1
            ,t4.yuan
            ,t1.d_if1yuan_order
            ,t1.ifmobile
            ,ifcollect
            ,ifcome0
            ,ifok0
            ,ifcome1
            ,ifok1
            ,ifwork1
            ,ifcome2
            ,ifok2
            ,ifwork2
            ,ifcome3
            ,ifok3
            ,ifwork3
            ,ifcome4
            ,ifok4
            ,ifwork4
            ,ifcome5
            ,ifok5
            ,ifwork5
            ,ifcome6
            ,ifok6
            ,ifwork6
            ,ifcome7
            ,ifok7
            ,ifwork7
            ,ifbuy
            ,buy_total_price
    FROM
    (
        SELECT   d_created_dt dt
                ,d_platform_big platform
                ,h5_id
                ,id
                ,unionid
                ,d_adid adid
                ,d_cat cat
                ,d_pricetype
                ,d_link_type
                ,d_pos
                ,d_if1yuan
                ,d_if1yuan_order
                ,d_link_type_v2
                ,if(length(trim(mobile)) = 11,1,0) ifmobile
        FROM dw.tdlive_place_member_parse --课程用户解析表
        WHERE dt = date_sub(current_date, 1)
        AND d_created_dt = '${datebuf}'
        -- AND platform_id not LIKE '%refunds%' --去除0元挽留
    ) t1
    LEFT JOIN
    (
        SELECT   id
                ,MAX(ifcollect) ifcollect_v1
                ,MIN(collect_time) collect_time ---用户是否填写问卷
        FROM da.da_course_crm_userinfo
        WHERE dt = date_sub(current_date, 1)
        GROUP BY  id
    ) t6
    ON t1.id = t6.id
    LEFT JOIN
    (
        SELECT   ex_unionid
                ,add_way
                ,wx_created_at
        FROM
        (
            SELECT   ex_unionid
                    ,add_way
                    ,created_at wx_created_at
                    ,ROW_NUMBER() OVER (PARTITION BY ex_unionid ORDER BY  created_at) row_1
            FROM dw.tdlive_place_contact --加v表
            WHERE to_date(created_at) <= '${datebuf}'
            AND ex_unionid is not null
            AND trim(ex_unionid) <> ''
            GROUP BY ex_unionid
                    ,add_way
                    ,created_at
        ) A
        WHERE row_1 = 1
    ) t3
    ON t1.unionid = t3.ex_unionid
    LEFT JOIN buycourse t4
    ON t1.id = t4.id
    LEFT JOIN conversion t5
    ON t1.id = t5.id
)
--新老用户标签
, income_detail_new as (
    select   *
            ,'new' usertype
    from income_detail
    union all
    SELECT   dt
            ,cat
            ,platform
            ,d_linktype
            ,d_pos
            ,h5_id
            ,d_adid
            ,d_if1yuan
            ,a.id
            ,ex_unionid
            ,add_way
            ,wx_created_at
            ,ifcollect_v1
            ,collect_time
            ,xe_id_1
            ,yuan
            ,d_if1yuan_order
            ,ifmobile
            ,ifcollect
            ,ifcome0
            ,ifok0
            ,ifcome1
            ,ifok1
            ,ifwork1
            ,ifcome2
            ,ifok2
            ,ifwork2
            ,ifcome3
            ,ifok3
            ,ifwork3
            ,ifcome4
            ,ifok4
            ,ifwork4
            ,ifcome5
            ,ifok5
            ,ifwork5
            ,ifcome6
            ,ifok6
            ,ifwork6
            ,ifcome7
            ,ifok7
            ,ifwork7
            ,ifbuy
            ,buy_total_price
            ,'old' usertype
    from
    (
        SELECT   d_created_dt dt
                ,d_cat cat
                ,d_platform_big platform
                ,unionid
                ,d_link_type_v2 d_linktype
                ,d_pos
                ,h5_id
                ,d_adid
                ,1 d_if1yuan
                ,id
                ,1 d_if1yuan_order
                ,1 ifmobile
        FROM dw.tdlive_place_member_history_parse
        WHERE dt = date_sub(current_date, 1)
        AND d_created_dt = '${datebuf}'
    ) a
    left join buycourse b
    on a.id = b.id
    left join conversion c
    on a.id = c.id
	left join
    (
        SELECT   ex_unionid
                ,add_way
                ,wx_created_at
        FROM
        (
            SELECT   ex_unionid
                    ,add_way
                    ,created_at wx_created_at
                    ,ROW_NUMBER() OVER (PARTITION BY ex_unionid ORDER BY  created_at) row_1
            FROM dw.tdlive_place_contact --加v表
            WHERE to_date(created_at) <= '${datebuf}'
            AND ex_unionid is not null
            AND trim(ex_unionid) <> ''
            GROUP BY  ex_unionid
                     ,add_way
                     ,created_at
        ) A
        WHERE row_1 = 1
    ) d
    on a.unionid = d.ex_unionid
    LEFT JOIN
    (
        SELECT   id
                ,MAX(ifcollect) ifcollect_v1
                ,MIN(collect_time) collect_time ---用户是否填写问卷
        FROM da.da_course_crm_userinfo
        WHERE dt = date_sub(current_date, 1)
        GROUP BY  id
    ) e
    ON a.id = e.id
    GROUP BY  dt
             ,cat
             ,platform
             ,d_linktype
             ,d_pos
             ,h5_id
             ,d_adid
             ,d_if1yuan
             ,a.id
             ,ex_unionid
             ,add_way
             ,wx_created_at
             ,ifcollect_v1
             ,collect_time
             ,xe_id_1
             ,yuan
             ,d_if1yuan_order
             ,ifmobile
             ,ifcollect
             ,ifcome0
             ,ifok0
             ,ifcome1
             ,ifok1
             ,ifwork1
             ,ifcome2
             ,ifok2
             ,ifwork2
             ,ifcome3
             ,ifok3
             ,ifwork3
             ,ifcome4
             ,ifok4
             ,ifwork4
             ,ifcome5
             ,ifok5
             ,ifwork5
             ,ifcome6
             ,ifok6
             ,ifwork6
             ,ifcome7
             ,ifok7
             ,ifwork7
             ,ifbuy
             ,buy_total_price
)



, result_adid as (
SELECT  dt
       ,CASE WHEN GROUPING__ID = 7 THEN '0_H5ID'
             WHEN GROUPING__ID = 1 THEN '1_账户'
             WHEN GROUPING__ID = 0 THEN '2_计划'
             else GROUPING__ID
        END grouptype
       ,cat
       ,d_linktype
       ,platform
       ,d_pos
       ,h5_id
       -- ,d_linktype
       -- ,d_pos
       ,name
       ,concat("id_",costid)                            costid
       ,concat("id_",adid)                              adid
       -- ,COALESCE(name,'ALL-汇总') name
       -- ,COALESCE(concat("id_",costid),'ALL-汇总') costid
       -- ,COALESCE(concat("id_",adid),'ALL-汇总') adid
       ,'ALL-汇总' d_sucai_id
       ,'ALL-汇总' d_sucai_name
       ,SUM(cost)                                       cost
       ,SUM(m_cost_real)                                m_cost_real
       ,SUM(uv)                                         uv
       ,SUM(uv1yuan)                                    uv1yuan
       -- ,SUM(uvsales)                                    uvsales
       ,SUM(m_uv_real)                                  m_uv_real
       ,SUM(wxuv)                                       wxuv
       ,SUM(yuanuv)                                     yuanuv
       ,SUM(yuan)                                       yuan
       ,SUM(yuan) / SUM(m_cost_real)                    m_roi_real
       ,SUM(cost) / SUM(m_uv_real)                      m_cac
       ,SUM(m_cost_real) / SUM(m_uv_real)               m_cac_real
       -- ,SUM(m_cost_real) / SUM(wxuv)                    m_cac_wx_real
       ,SUM(yuanuv)*100/SUM(m_uv_real)                  rate2 ---2024-03-04 修改成前端人头转化率
       -- ,SUM(xe_id_1)*100/SUM(m_uv_real)                 rate4 --2024-03-04 修改成前端订单量转化率
       -- ,SUM(yuanuv) * 100 / SUM(wxuv)                   rate5 --百分比形式
       ,SUM(user_collect_num) * 100 / SUM(wxuv)         collect_rate
       ,SUM(user_come0_num) * 100 / SUM(wxuv)           d0_come_rate
       ,SUM(user_ok0_num) * 100 / SUM(wxuv)             d0_ok_rate
       ,SUM(user_come1_num) * 100 / SUM(wxuv)           d1_come_rate
       ,SUM(user_ok1_num) * 100 / SUM(wxuv)             d1_ok_rate
       ,SUM(user_work1_num) * 100 / SUM(wxuv)           d1_work_rate
       ,SUM(user_come2_num) * 100 / SUM(wxuv)           d2_come_rate
       ,SUM(user_ok2_num) * 100 / SUM(wxuv)             d2_ok_rate
       ,SUM(user_work2_num) * 100 / SUM(wxuv)           d2_work_rate
       ,SUM(user_come3_num) * 100 / SUM(wxuv)           d3_come_rate
       ,SUM(user_ok3_num) * 100 / SUM(wxuv)             d3_ok_rate
       ,SUM(user_work3_num) * 100 / SUM(wxuv)           d3_work_rate
       ,SUM(user_come4_num) * 100 / SUM(wxuv)           d4_come_rate
       ,SUM(user_ok4_num) * 100 / SUM(wxuv)             d4_ok_rate
       ,SUM(user_work4_num) * 100 / SUM(wxuv)           d4_work_rate
       ,SUM(user_come5_num) * 100 / SUM(wxuv)           d5_come_rate
       ,SUM(user_ok5_num) * 100 / SUM(wxuv)             d5_ok_rate
       ,SUM(user_work5_num) * 100 / SUM(wxuv)           d5_work_rate
       ,SUM(user_come6_num) * 100 / SUM(wxuv)           d6_come_rate
       ,SUM(user_ok6_num) * 100 / SUM(wxuv)             d6_ok_rate
       ,SUM(user_work6_num) * 100 / SUM(wxuv)           d6_work_rate
       ,SUM(user_come7_num) * 100 / SUM(wxuv)           d7_come_rate
       ,SUM(user_ok7_num) * 100 / SUM(wxuv)             d7_ok_rate
       ,SUM(user_work7_num) * 100 / SUM(wxuv)           d7_work_rate
       -- ,SUM(user_buy_num) * 100 / SUM(wxuv)             conv_rate
       -- ,SUM(buy_total_price)                            buy_total_price
       -- ,SUM(m_olduv)                                    m_olduv ----2023-10-08 老用户UV
       ,SUM(m_olduv) *100 / SUM(m_uv_real)              m_olduv_rate ----2023-10-08 老用户占比
       -- ,SUM(wxuv_1)                                     wxuv_1
       -- ,SUM(wxuv_1) * 100 / SUM(wxuv)                   wxuv_1_real
       -- ,SUM(ifcollect_uv)                               ifcollect_uv
       -- ,SUM(ifcollect_uv_1)                             ifcollect_uv_1
       -- ,SUM(ifcollect_uv_1) * 100 / SUM(ifcollect_uv)   ifcollect_uv_1_real
       -- ,SUM(xe_id_1)                                    xe_id_1
from
(
    SELECT   nvl(t1.dt,t2.dt) dt
            ,nvl(nvl(t1.cat,t2.cat),'未知') cat
            ,nvl(nvl(t1.platform,t2.platform),'未知') platform
            ,nvl(t2.h5_id,'未知') h5_id
            ,case when nvl(t1.d_linktype,t2.d_linktype) in ('','无') then '无'
                  else nvl(nvl(t1.d_linktype,t2.d_linktype),'未知') end as d_linktype
            ----将链路为空和无的部分转为‘无’
            ,nvl(nvl(t1.d_pos,t2.d_pos),'未知') d_pos
            ,nvl(t1.name,'未知') name
            ,nvl(t1.costid,'未知') costid
            ,nvl(nvl(t1.adid,t2.adid),'未知') adid
            ,cost
            ,m_cost_real
            ,uv
            ,uv1yuan
            ,uvsales
            ,wxuv
            ,wxuv_1
            ,ifcollect_uv
            ,ifcollect_uv_1
            ,yuanuv
            ,xe_id_1
            ,yuan
            ,m_uv_real
            ,user_collect_num
            ,user_come0_num
            ,user_ok0_num
            ,user_come1_num
            ,user_ok1_num
            ,user_work1_num
            ,user_come2_num
            ,user_ok2_num
            ,user_work2_num
            ,user_come3_num
            ,user_ok3_num
            ,user_work3_num
            ,user_come4_num
            ,user_ok4_num
            ,user_work4_num
            ,user_come5_num
            ,user_ok5_num
            ,user_work5_num
            ,user_come6_num
            ,user_ok6_num
            ,user_work6_num
            ,user_come7_num
            ,user_ok7_num
            ,user_work7_num
            ,user_buy_num
            ,buy_total_price
            ,m_olduv
    from
        (
        SELECT   dt
                ,cat
                ,platform
                ,d_linktype
                ,d_pos
                ,costid
                ,name
                ,adid
                ,SUM(cost) cost
                ,SUM(m_cost_real) m_cost_real
        FROM cost --手工录入数据
        WHERE CASE WHEN dt < '2023-09-11' THEN platform NOT IN ('头条')
                   WHEN dt < '2023-09-18' THEN platform NOT IN ('头条', '快手', '百度')
                   else 1 = 0 end
        GROUP BY  dt
                 ,cat
                 ,platform
                 ,d_linktype
                 ,d_pos
                 ,costid
                 ,name
                 ,adid
        UNION ALL
        SELECT   dt
                ,cat
                ,platform
                ,d_linktype
                ,d_pos
                ,costid
                ,name
                ,adid
                ,SUM(cost) cost
                ,SUM(m_cost_real) m_cost_real
        FROM cost_api
        WHERE CASE WHEN dt < '2023-09-11' THEN platform IN ('头条')
                   WHEN dt < '2023-09-18' THEN platform IN ('头条', '快手', '百度')
                   else 1 = 1 end
        GROUP BY  dt
                 ,cat
                 ,platform
                 ,d_linktype
                 ,d_pos
                 ,costid
                 ,name
                 ,adid
        ) t1
        full join
        (
            SELECT   dt
                    ,cat
                    ,platform
                    ,d_linktype
                    ,d_pos
                    ,h5_id
                    ,adid
                    ,COUNT(distinct id) uv
                    ,COUNT(distinct if(d_if1yuan_order = 1,id,null)) uv1yuan
                    ,COUNT(distinct if(d_if1yuan_order = 1 AND d_if1yuan = 1,id,null)) uvsales
                    ,COUNT(distinct if(d_if1yuan_order = 1 AND ex_unionid is not null,id,null)) wxuv
                    ,COUNT(distinct if(d_if1yuan_order = 1 AND ex_unionid is not null AND add_way IN(1,16),id,null)) wxuv_1
                    ,COUNT(distinct if(d_if1yuan_order = 1 AND ifcollect_v1 = 1,id,null)) ifcollect_uv
                    ,COUNT(distinct if(d_if1yuan_order = 1 AND ifcollect_v1 = 1 AND collect_time <= from_unixtime(unix_timestamp(wx_created_at) + 1200),id,null)) ifcollect_uv_1
                    ,COUNT(distinct if(d_if1yuan_order = 1 AND yuan > 0,id,null)) yuanuv
                    ,SUM(if(d_if1yuan_order = 1,xe_id_1,0)) xe_id_1
                    ,SUM(if(d_if1yuan_order = 1,yuan,0)) yuan
                    -- , count(distinct if(d_if1yuan_order = 1,
                    -- CASE WHEN d_linktype LIKE '%0元%' THEN
                    -- CASE WHEN ex_unionid is not null THEN id else null end
                    -- else
                    -- CASE WHEN ifmobile = 1 THEN id else null end
                    -- end
                    -- , null)) m_uv_real --20230912新增前端例子(前端例子uv = 1元有手机号+0元加v)，调整前边uv口径
                    ,COUNT(distinct if(d_if1yuan_order = 1 AND (ex_unionid is not null or ifmobile = 1) ,id,null)) m_uv_real
                    ,COUNT(distinct if(ifcollect = 1,id,null)) user_collect_num
                    ,COUNT(distinct if(ifcome0 = 1,id,null)) user_come0_num
                    ,COUNT(distinct if(ifok0 = 1,id,null)) user_ok0_num
                    ,COUNT(distinct if(ifcome1 = 1,id,null)) user_come1_num
                    ,COUNT(distinct if(ifok1 = 1,id,null)) user_ok1_num
                    ,COUNT(distinct if(ifwork1 = 1,id,null)) user_work1_num
                    ,COUNT(distinct if(ifcome2 = 1,id,null)) user_come2_num
                    ,COUNT(distinct if(ifok2 = 1,id,null)) user_ok2_num
                    ,COUNT(distinct if(ifwork2 = 1,id,null)) user_work2_num
                    ,COUNT(distinct if(ifcome3 = 1,id,null)) user_come3_num
                    ,COUNT(distinct if(ifok3 = 1,id,null)) user_ok3_num
                    ,COUNT(distinct if(ifwork3 = 1,id,null)) user_work3_num
                    ,COUNT(distinct if(ifcome4 = 1,id,null)) user_come4_num
                    ,COUNT(distinct if(ifok4 = 1,id,null)) user_ok4_num
                    ,COUNT(distinct if(ifwork4 = 1,id,null)) user_work4_num
                    ,COUNT(distinct if(ifcome5 = 1,id,null)) user_come5_num
                    ,COUNT(distinct if(ifok5 = 1,id,null)) user_ok5_num
                    ,COUNT(distinct if(ifwork5 = 1,id,null)) user_work5_num
                    ,COUNT(distinct if(ifcome6 = 1,id,null)) user_come6_num
                    ,COUNT(distinct if(ifok6 = 1,id,null)) user_ok6_num
                    ,COUNT(distinct if(ifwork6 = 1,id,null)) user_work6_num
                    ,COUNT(distinct if(ifcome7 = 1,id,null)) user_come7_num
                    ,COUNT(distinct if(ifok7 = 1,id,null)) user_ok7_num
                    ,COUNT(distinct if(ifwork7 = 1,id,null)) user_work7_num
                    ,(COUNT(distinct if(ifbuy = 1 AND buy_total_price = 999,id,null)) / 4 + COUNT(distinct if(ifbuy = 1 AND buy_total_price > 999,id,null))) user_buy_num
                    ,SUM(buy_total_price) buy_total_price
                    ,COUNT(distinct if(usertype = 'old',id,null)) m_olduv
            FROM income_detail_new
            WHERE cat is not null
            AND trim(cat) <> ''
            AND platform is not null
            AND trim(platform) <> ''
            GROUP BY  dt
                     ,cat
                     ,platform
                     ,d_linktype
                     ,d_pos
                     ,h5_id
                     ,adid
        ) t2
        ON t1.dt = t2.dt
        AND t1.cat = t2.cat
        AND t1.platform = t2.platform
        AND t1.d_linktype = t2.d_linktype
        AND t1.d_pos = t2.d_pos
        AND t1.adid = t2.adid
        GROUP BY  nvl(t1.dt,t2.dt) 
            ,nvl(nvl(t1.cat,t2.cat),'未知') 
            ,nvl(nvl(t1.platform,t2.platform),'未知') 
            ,nvl(t2.h5_id,'未知') 
            ,case when nvl(t1.d_linktype,t2.d_linktype) in ('','无') then '无'
                  else nvl(nvl(t1.d_linktype,t2.d_linktype),'未知') end 
            ----将链路为空和无的部分转为‘无’
            ,nvl(nvl(t1.d_pos,t2.d_pos),'未知') 
            ,nvl(t1.name,'未知')
            ,nvl(t1.costid,'未知')
            ,nvl(nvl(t1.adid,t2.adid),'未知')
                 ,cost
                 ,m_cost_real
                 ,uv
                 ,uv1yuan
                 ,uvsales
                 ,wxuv
                 ,wxuv_1
                 ,ifcollect_uv
                 ,ifcollect_uv_1
                 ,yuanuv
                 ,xe_id_1
                 ,yuan
                 ,m_uv_real
                 ,user_collect_num
                 ,user_come0_num
                 ,user_ok0_num
                 ,user_come1_num
                 ,user_ok1_num
                 ,user_work1_num
                 ,user_come2_num
                 ,user_ok2_num
                 ,user_work2_num
                 ,user_come3_num
                 ,user_ok3_num
                 ,user_work3_num
                 ,user_come4_num
                 ,user_ok4_num
                 ,user_work4_num
                 ,user_come5_num
                 ,user_ok5_num
                 ,user_work5_num
                 ,user_come6_num
                 ,user_ok6_num
                 ,user_work6_num
                 ,user_come7_num
                 ,user_ok7_num
                 ,user_work7_num
                 ,user_buy_num
                 ,buy_total_price
                 ,m_olduv
) temp
GROUP BY  
        dt
         ,cat
         ,d_linktype
         ,platform
         ,d_pos
         ,h5_id
         -- ,d_linktype
         -- ,d_pos
         ,name
         ,concat("id_",costid)
         ,concat("id_",adid)
GROUPING sets ( 
                (dt, cat, d_linktype, platform, d_pos, h5_id)
                ,(dt, cat, d_linktype, platform, d_pos, h5_id, name, concat("id_",costid))
                ,(dt, cat, d_linktype, platform, d_pos, h5_id, name, concat("id_",costid), concat("id_",adid))
                
              )
)

INSERT OVERWRITE TABLE app.c_app_course_roi_behavior_add_olduser_h5id PARTITION ( dt = '${datebuf}' )
select dt,grouptype,cat,d_linktype,platform,d_pos,h5_id
       ,COALESCE(name,'ALL-汇总') name
       ,COALESCE(costid,'ALL-汇总') costid
       ,COALESCE(adid,'ALL-汇总') adid
       ,d_sucai_id
       ,d_sucai_name
       ,cost
       ,m_cost_real,uv,uv1yuan,m_uv_real,wxuv,yuanuv,yuan,m_roi_real,m_cac,m_cac_real
       ,rate2,collect_rate,d0_come_rate,d0_ok_rate,d1_come_rate,d1_ok_rate,d1_work_rate
       ,d2_come_rate,d2_ok_rate,d2_work_rate,d3_come_rate,d3_ok_rate,d3_work_rate
       ,d4_come_rate,d4_ok_rate,d4_work_rate,d5_come_rate,d5_ok_rate,d5_work_rate
       ,d6_come_rate,d6_ok_rate,d6_work_rate,d7_come_rate,d7_ok_rate,d7_work_rate
       ,m_olduv_rate            
from result_adid
where platform='抖音' and d_pos like '%直播%'
    and d_linktype!='无'
    and h5_id!='未知'
ORDER BY grouptype
        ,cat
        ,d_linktype
        ,platform
        ,d_pos
        ,h5_id
        ,name
        ,costid
        ,adid;

dfs -touchz /dw/app/c_app_course_roi_behavior_add_olduser_h5id/dt=${datebuf}/_SUCCESS;













