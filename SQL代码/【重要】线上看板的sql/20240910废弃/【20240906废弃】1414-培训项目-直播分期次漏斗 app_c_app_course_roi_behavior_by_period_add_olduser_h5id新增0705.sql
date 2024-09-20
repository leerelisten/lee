set mapred.job.name="c_app_course_roi_behavior_by_period_add_olduser_h5id#${datebuf}";
use app;
CREATE EXTERNAL TABLE IF NOT EXISTS app.c_app_course_roi_behavior_by_period_add_olduser_h5id
(
    d_date                  string  comment '日期',
    d_grouptype             string  comment '分组',
    d_goods_name_period     string  comment '期次',
    d_cat                       string  comment '品类',
    d_linktype                  string  comment '链路类型',
    d_platform_big              string  comment '渠道',
    d_pos                       string  comment '版位',
    h5_id                       string     comment 'H5ID',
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
    -- m_cac_wx_real           float   comment '加微信实际CAC=实际支出/加微信uv',
    m_rate2                     float   comment '前端人头转化率',         --2024-03-04修改
    -- m_rate4                 float   comment '前端订单量转化率=正价课订单量/前端例子UV(%)',   ---2024-03-04修改
    -- m_rate5                 float   comment '加v人头转化率=报名正价格uv/加微uv(%)',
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
    -- conv_rate               float   comment 'd6-8转化率=订单数/加微uv(%)',
    -- buy_total_price         float   comment 'd6-8总GMV',
    -- m_olduv                 int     comment '老用户例子uv',   --20231008调整：新增老用户例子uv和占比
    m_olduv_rate                float   comment '老用户例子占比'
    -- m_wxuv_1                int     comment '主动加微信uv',---2024-03-11新增
    -- m_wxuv_1_real           float   comment '主动加微占比=主动加微/加微UV(%)',---2024-03-11新增
    -- m_ifcollect_uv          int     comment '问卷填写UV',---2024-03-11新增
    -- m_ifcollect_uv_1        int     comment '主动填写问卷uv',---2024-03-11新增
    -- m_ifcollect_uv_1_real   float   comment '主动问卷填写率=主动问卷填写uv/问卷填写UV(%)'---2024-03-11新增
)
    COMMENT '培训主题数仓-app层-ROI分期次漏斗-含老用户-h5id'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\t'
    STORED AS TEXTFILE
    LOCATION '/dw/app/c_app_course_roi_behavior_by_period_add_olduser_h5id';


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=2048;
set mapreduce.reduce.memory.mb=2048;
set hive.execution.engine = tez;

--日CAC消耗
WITH cost AS
(
    SELECT  d_date         dt
           ,d_grouptype
           ,d_cat          cat
           ,d_platform_big platform
           ,h5_id
           ,d_linktype
           ,d_pos
           ,d_costname
           ,d_costid
           ,d_adid
           ,d_sucai_id 
           ,d_sucai_name
           ,m_cac
           ,m_cac_real
           -- ,m_cac_wx_real
    FROM app.c_app_course_roi_behavior_add_olduser_h5id
    where dt <= '${datebuf}'
    -- and d_grouptype IN ('5_分版位（分品类渠道链路类型版位）','5_品类x渠道x旧链路x版位')
)
-- 购买正价课
, buycourse AS
(
    SELECT  b.id
           ,SUM(xe_id_1) xe_id_1
           ,SUM(a.yuan) yuan
    FROM
        (
            SELECT  user_id --匹配 xiaoe_member表的xe_id 获取id字段（就是place_member的id字段 ）
                   ,COUNT(DISTINCT IF(price > 0,xe_id,NULL)) xe_id_1
                   ,SUM(price - refund_money / 100) yuan
            FROM dw.tdlive_xiaoe_order --小鹅通订单表
            WHERE to_date(pay_time) <= '${datebuf}'
            --and to_date(pay_time) >= '${datebuf}'
            AND resource_type IN (6, 8, 100008) --正价课
            AND order_state IN (1, 11) --支付成功和部分退款
            AND xiaoe_order_type != '开放API导入订单'
            GROUP BY  user_id
        ) a
    JOIN
        (
            SELECT  xe_id
                   ,id
            FROM dw.tdlive_xiaoe_member
            GROUP BY  xe_id
                     ,id
        ) b
    ON a.user_id = b.xe_id
    GROUP BY  b.id
)
--用户行为
,conversion as
(
    SELECT  id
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
,income_detail as
(
    SELECT  t1.dt
            ,t1.cat
            ,t1.platform
            ,d_link_type_v2 d_linktype
            ,t1.d_pos
            ,t1.h5_id
            -- ,t1.d_costname
            -- ,t1.d_costid
            ,t1.d_adid
            ,t1.d_sucai_id  
            -- ,t1.d_sucai_name
            ,t1.d_if1yuan
            ,t1.id
            ,t3.ex_unionid
            ,t3.add_way
            ,t3.wx_created_at
            ,t2.ifcollect_v1
            ,t2.collect_time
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
            ,goods_name_period
    FROM
    (
        SELECT   d_created_dt dt
                ,d_platform_big platform
                ,h5_id
                ,id
                ,unionid
                ,d_adid --adid
                ,d_cat cat
                --,d_goods_name_period goods_name_period
                ,trim(d_goods_name) goods_name_period --20231018期次改成全称
                ,d_pricetype
                ,d_pos
                -- ,d_costname
                -- ,d_costid
                -- ,d_adid
                ,d_sucai_id
                -- ,d_sucai_name
                ,d_if1yuan
                ,d_if1yuan_order
                ,d_link_type_v2
                ,if(length(trim(mobile)) = 11,1,0) ifmobile
        FROM dw.tdlive_place_member_parse --课程用户解析表
        WHERE dt = date_sub(current_date, 1)
        AND d_created_dt <= '${datebuf}'
        -- AND platform_id not LIKE '%refunds%' --去除0元挽留

    ) t1
    LEFT JOIN
    (
        SELECT   id
                ,MAX(ifcollect) ifcollect_v1
                ,MIN(collect_time) collect_time ---用户是否填写问 卷
        FROM da.da_course_crm_userinfo
        WHERE dt = date_sub(current_date, 1)
        GROUP BY  id
    ) t2
    ON t1.id = t2.id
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

---新老用户标签
,income_detail_new as
(
    SELECT   *
            ,'new' usertype
    FROM income_detail
    UNION ALL
    SELECT   dt
            ,cat
            ,platform
            ,d_linktype
            ,d_pos
            ,h5_id
            -- ,d_costname
            -- ,d_costid
            ,d_adid
            ,d_sucai_id
            -- ,d_sucai_name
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
            ,goods_name_period
            ,'old' usertype
    FROM
    (
        SELECT   d_created_dt dt
                ,d_cat cat
                ,d_platform_big platform
                ,unionid
                ,trim(d_goods_name) goods_name_period --20231018期次改成全称
                ,d_link_type_v2 d_linktype
                ,d_pos
                ,h5_id
                -- ,d_costname
                -- ,d_costid
                ,d_adid
                ,d_sucai_id
                -- ,d_sucai_name
                ,1 d_if1yuan
                ,id
                ,1 d_if1yuan_order
                ,1 ifmobile
        FROM dw.tdlive_place_member_history_parse
        WHERE dt = date_sub(current_date , 1)
        AND d_created_dt <= '${datebuf}'
    ) a
    LEFT JOIN buycourse b
    ON a.id = b.id
    LEFT JOIN conversion c
    ON a.id = c.id
    LEFT JOIN
    (
        SELECT   ex_unionid
                ,add_way
                ,wx_created_at
        FROM
        (
            SELECT  ex_unionid
                ,add_way
                ,created_at wx_created_at
                ,ROW_NUMBER() OVER (PARTITION BY ex_unionid ORDER BY created_at) row_1
            FROM dw.tdlive_place_contact --加v表
            WHERE to_date(created_at) <= '${datebuf}'
            AND ex_unionid is not null
            AND trim(ex_unionid) <> ''
            GROUP BY ex_unionid
                    ,add_way
                    ,created_at
        ) A
        WHERE row_1 = 1
    ) d
    ON a.unionid = d.ex_unionid
    LEFT JOIN
    (
        SELECT   id
                ,MAX(ifcollect) ifcollect_v1
                ,MIN(collect_time) collect_time ---用户是否填写问 卷
        FROM da.da_course_crm_userinfo
        WHERE dt = date_sub(current_date, 1)
        GROUP BY id
    ) e
    ON a.id = e.id
    GROUP BY dt
            ,cat
            ,platform
            ,d_linktype
            ,d_pos
            ,h5_id
            ,d_adid
            ,d_sucai_id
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
            ,goods_name_period
)




, result_h5id as (
SELECT  '${datebuf}' dt
       ,'0_H5ID' grouptype
       ,regexp_replace(goods_name_period,'【2024','【24')  goods_name_period
       ,cat
       ,d_linktype
       ,platform
       ,d_pos
       ,h5_id
       ,d_costname
       ,d_costid
       ,d_adid
       ,d_sucai_id
       ,d_sucai_name
       ,SUM(cost) cost
       ,SUM(m_cost_real) m_cost_real
       ,SUM(uv) uv
       ,SUM(uv1yuan) uv1yuan
       -- ,SUM(uvsales) uvsales
       ,SUM(m_uv_real) m_uv_real
       ,SUM(wxuv) wxuv
       ,SUM(yuanuv) yuanuv
       ,SUM(yuan) yuan
       ,SUM(yuan) / SUM(m_cost_real) m_roi_real
       ,SUM(cost) / SUM(m_uv_real) m_cac
       ,SUM(m_cost_real) / SUM(m_uv_real) m_cac_real
       -- ,SUM(m_cost_real) / SUM(wxuv) m_cac_wx_real
       ,SUM(yuanuv)*100/SUM(m_uv_real) rate2
       -- ,SUM(xe_id_1)*100/SUM(m_uv_real) rate4
       -- ,SUM(yuanuv) * 100 / SUM(wxuv) rate5 --百分比形式
       ,SUM(user_collect_num) * 100 / SUM(wxuv) collect_rate
       ,SUM(user_come0_num) * 100 / SUM(wxuv) d0_come_rate
       ,SUM(user_ok0_num) * 100 / SUM(wxuv) d0_ok_rate
       ,SUM(user_come1_num) * 100 / SUM(wxuv) d1_come_rate
       ,SUM(user_ok1_num) * 100 / SUM(wxuv) d1_ok_rate
       ,SUM(user_work1_num) * 100 / SUM(wxuv) d1_work_rate
       ,SUM(user_come2_num) * 100 / SUM(wxuv) d2_come_rate
       ,SUM(user_ok2_num) * 100 / SUM(wxuv) d2_ok_rate
       ,SUM(user_work2_num) * 100 / SUM(wxuv) d2_work_rate
       ,SUM(user_come3_num) * 100 / SUM(wxuv) d3_come_rate
       ,SUM(user_ok3_num) * 100 / SUM(wxuv) d3_ok_rate
       ,SUM(user_work3_num) * 100 / SUM(wxuv) d3_work_rate
       ,SUM(user_come4_num) * 100 / SUM(wxuv) d4_come_rate
       ,SUM(user_ok4_num) * 100 / SUM(wxuv) d4_ok_rate
       ,SUM(user_work4_num) * 100 / SUM(wxuv) d4_work_rate
       ,SUM(user_come5_num) * 100 / SUM(wxuv) d5_come_rate
       ,SUM(user_ok5_num) * 100 / SUM(wxuv) d5_ok_rate
       ,SUM(user_work5_num) * 100 / SUM(wxuv) d5_work_rate
       ,SUM(user_come6_num) * 100 / SUM(wxuv) d6_come_rate
       ,SUM(user_ok6_num) * 100 / SUM(wxuv) d6_ok_rate
       ,SUM(user_work6_num) * 100 / SUM(wxuv) d6_work_rate
       ,SUM(user_come7_num) * 100 / SUM(wxuv) d7_come_rate
       ,SUM(user_ok7_num) * 100 / SUM(wxuv) d7_ok_rate
       ,SUM(user_work7_num) * 100 / SUM(wxuv) d7_work_rate
       -- ,SUM(user_buy_num) * 100 / SUM(wxuv) conv_rate
       -- ,SUM(buy_total_price) buy_total_price
       -- ,SUM(m_olduv) m_olduv ----2023-10-08 老用户UV
       ,SUM(m_olduv) * 100 / SUM(m_uv_real) m_olduv_rate ----2023-10-08 老用户占比
       -- ,SUM(wxuv_1) wxuv_1
       -- ,SUM(wxuv_1) * 100 / SUM(wxuv) wxuv_1_real
       -- ,SUM(ifcollect_uv) ifcollect_uv
       -- ,SUM(ifcollect_uv_1) ifcollect_uv_1
       -- ,SUM(ifcollect_uv_1) * 100 / SUM(ifcollect_uv) ifcollect_uv_1_real
from
(
    SELECT   distinct nvl(t1.dt,t2.dt) dt
            ,nvl(nvl(t1.cat,t2.cat),'未知') cat
            ----转译存量数据中的渠道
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
                  else nvl(nvl(t1.platform,t2.platform),'未知')
             end as platform
            ,nvl(nvl(t1.h5_id,t2.h5_id),'未知') h5_id
            ----转译存量数据中的链路
            ,case when nvl(t1.d_linktype,t2.d_linktype) in ('','无') then '无'
                  else nvl(nvl(t1.d_linktype,t2.d_linktype),'未知') end as d_linktype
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
                  else nvl(nvl(t1.d_pos,t2.d_pos),'未知')
             end as d_pos
            ,'ALL-汇总' d_costname
            ,'ALL-汇总' d_costid
            ,'ALL-汇总' d_adid
            ,'ALL-汇总' d_sucai_id
            ,'ALL-汇总' d_sucai_name
            ,m_cac * m_uv_real cost
            ,m_cac_real * m_uv_real m_cost_real
            ,uv
            ,uv1yuan
            ,uvsales
            ,wxuv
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
            ,goods_name_period
            ,m_olduv
            ,wxuv_1
            ,ifcollect_uv
            ,ifcollect_uv_1
    FROM (select * from cost where d_grouptype='0_H5ID') t1
    FULL JOIN (

        SELECT   dt
                ,cat
                ,platform
                ,d_linktype
                ,d_pos
                ,h5_id
                -- ,d_adid  
                -- ,d_sucai_id
                ,goods_name_period
                ,COUNT(distinct id) uv
                ,COUNT(distinct if(d_if1yuan_order = 1,id,null)) uv1yuan
                ,COUNT(distinct if(d_if1yuan_order = 1 AND d_if1yuan = 1,id,null)) uvsales
                ,COUNT(distinct if(d_if1yuan_order = 1 AND ex_unionid is not null,id,null)) wxuv
                ,COUNT(distinct if(d_if1yuan_order = 1 AND yuan > 0,id,null)) yuanuv
                ,SUM(if(d_if1yuan_order = 1,xe_id_1,0)) xe_id_1
                ,SUM(if(d_if1yuan_order = 1,yuan,0)) yuan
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
                ,COUNT(distinct if(d_if1yuan_order = 1 AND ex_unionid is not null AND add_way IN(1,16),id,null)) wxuv_1
                ,COUNT(distinct if(d_if1yuan_order = 1 AND ifcollect_v1 = 1,id,null)) ifcollect_uv
                ,COUNT(distinct if(d_if1yuan_order = 1 AND ifcollect_v1 = 1 AND collect_time <= from_unixtime(unix_timestamp(wx_created_at) + 1200),id,null)) ifcollect_uv_1
        FROM income_detail_new
        WHERE cat is not null
        AND trim(cat) <> ''
        AND platform is not null
        AND trim(platform) <> ''
        GROUP BY 
                dt
                ,cat
                ,platform
                ,d_linktype
                ,d_pos
                ,h5_id
                -- ,d_adid  
                -- ,d_sucai_id
                ,goods_name_period
        ) t2
    ON t1.dt = t2.dt
    AND t1.cat = t2.cat
    AND t1.platform = t2.platform
    AND t1.d_linktype = t2.d_linktype
    AND t1.d_pos = t2.d_pos
    and t1.h5_id=t2.h5_id
    -- GROUP BY nvl(t1.dt,t2.dt)
    --         ,nvl(t1.cat,t2.cat)
    --         ,case when nvl(t1.platform,t2.platform) = 'tencent' then '腾讯'
    --               when nvl(t1.platform,t2.platform) = 'wx@' then '腾讯'
    --               when nvl(t1.platform,t2.platform) = 'siyu' then '小糖私域'
    --               when nvl(t1.platform,t2.platform) = 'share' then '前端转介绍'
    --               when nvl(t1.platform,t2.platform) = 'baidu#p_source' then '其他'
    --               when nvl(t1.platform,t2.platform) = 'crm_h5' then '其他'
    --               when nvl(t1.platform,t2.platform) = 'crm_lite' then '其他'
    --               when nvl(t1.platform,t2.platform) = 'devtools' then '其他'
    --               when nvl(t1.platform,t2.platform) = 'huoma' then '其他'
    --               when nvl(t1.platform,t2.platform) = 'other' then '其他'
    --               when nvl(t1.platform,t2.platform) = 'robot' then '其他'
    --               when nvl(t1.platform,t2.platform) = 'undefined' then '其他'
    --               when nvl(t1.platform,t2.platform) = 'huawei' then '华为'
    --               when nvl(t1.platform,t2.platform) like 'staff%' then '后端转介绍'
    --               when nvl(t1.platform,t2.platform) = 'tmk' then '非标'
    --               when nvl(t1.platform,t2.platform) = 'sdkjuhe' then 'SDK聚合'
    --               else nvl(t1.platform,t2.platform)
    --          end
    --         ,case when nvl(t1.d_linktype,t2.d_linktype) in ('','无') then '无'
    --               else nvl(t1.d_linktype,t2.d_linktype) end
    --         ,case when nvl(t1.d_pos,t2.d_pos) = 'TMK(外呼)' then 'TMK（外呼）'
    --               when nvl(t1.d_pos,t2.d_pos) = 'oppo' then 'oppo信息流'
    --               when nvl(t1.d_pos,t2.d_pos) = 'vivo' then 'vivo信息流'
    --               when nvl(t1.d_pos,t2.d_pos) = '头条直播' then '头条直播付费流'
    --               when nvl(t1.d_pos,t2.d_pos) = '快手' then '快手信息流'
    --               when nvl(t1.d_pos,t2.d_pos) = '快手直播' then '快手直播付费流'
    --               when nvl(t1.d_pos,t2.d_pos) = '百度搜素' then '百度搜索'
    --               when nvl(t1.d_pos,t2.d_pos) = '腾讯' then '其他'
    --               when nvl(t1.d_pos,t2.d_pos) = '腾讯视频号' then '腾讯视频号信息流'
    --               when nvl(t1.d_pos,t2.d_pos) = '腾讯视频号直播' then '腾讯视频号直播付费流'
    --               when nvl(t1.d_pos,t2.d_pos) = '腾讯视频号直播间付费流' then '腾讯视频号直播付费流'
    --               else nvl(t1.d_pos,t2.d_pos) end
    --         ,m_cac * m_uv_real
    --         ,m_cac_real * m_uv_real
    --         ,uv
    --         ,uv1yuan
    --         ,uvsales
    --         ,wxuv
    --         ,wxuv_1
    --         ,ifcollect_uv
    --         ,ifcollect_uv_1
    --         ,yuanuv
    --         ,xe_id_1
    --         ,yuan
    --         ,m_uv_real
    --         ,user_collect_num
    --         ,user_come0_num
    --         ,user_ok0_num
    --         ,user_come1_num
    --         ,user_ok1_num
    --         ,user_work1_num
    --         ,user_come2_num
    --         ,user_ok2_num
    --         ,user_work2_num
    --         ,user_come3_num
    --         ,user_ok3_num
    --         ,user_work3_num
    --         ,user_come4_num
    --         ,user_ok4_num
    --         ,user_work4_num
    --         ,user_come5_num
    --         ,user_ok5_num
    --         ,user_work5_num
    --         ,user_come6_num
    --         ,user_ok6_num
    --         ,user_work6_num
    --         ,user_come7_num
    --         ,user_ok7_num
    --         ,user_work7_num
    --         ,user_buy_num
    --         ,buy_total_price
    --         ,goods_name_period
    --         ,m_olduv
) temp
-- where goods_name_period not like '%测试%' ----剔除测试数据
-- and goods_name_period like '【%期】%' ----剔除异常数据
-- and cat not in ('01','01（广场舞）','02（健身操）','03（驻颜）','04（广场舞）','05（美食）','09（广场舞）','10（广场舞）','11（太极拳）','15','16','1元','1元10节','1户','2户','2户（加V）','5','信息流','其他','太极课','朋友圈','直播','老歌') ----剔除无数据的品类
-- and platform <> '' ----剔除渠道为空的部分
-- and d_pos not in ('001','002','003','008','010','0元无手机号','1元有手机号','201','') ----剔除版位异常和空的部分
GROUP BY 
        regexp_replace(goods_name_period,'【2024','【24')
       ,cat
       ,d_linktype
       ,platform
       ,d_pos
       ,h5_id
       ,d_costname
       ,d_costid
       ,d_adid
       ,d_sucai_id
       ,d_sucai_name


)





, result_costid as (
SELECT  '${datebuf}' dt
       ,'1_账户' grouptype
       ,regexp_replace(goods_name_period,'【2024','【24')  goods_name_period
       ,cat
       ,d_linktype
       ,platform
       ,d_pos
       ,h5_id
       ,d_costname
       ,d_costid
       ,'ALL-汇总' d_adid
       ,'ALL-汇总' d_sucai_id
       ,'ALL-汇总' d_sucai_name
       ,SUM(cost) cost
       ,SUM(m_cost_real) m_cost_real
       ,SUM(uv) uv
       ,SUM(uv1yuan) uv1yuan
       -- ,SUM(uvsales) uvsales
       ,SUM(m_uv_real) m_uv_real
       ,SUM(wxuv) wxuv
       ,SUM(yuanuv) yuanuv
       ,SUM(yuan) yuan
       ,SUM(yuan) / SUM(m_cost_real) m_roi_real
       ,SUM(cost) / SUM(m_uv_real) m_cac
       ,SUM(m_cost_real) / SUM(m_uv_real) m_cac_real
       -- ,SUM(m_cost_real) / SUM(wxuv) m_cac_wx_real
       ,SUM(yuanuv)*100/SUM(m_uv_real) rate2
       -- ,SUM(xe_id_1)*100/SUM(m_uv_real) rate4
       -- ,SUM(yuanuv) * 100 / SUM(wxuv) rate5 --百分比形式
       ,SUM(user_collect_num) * 100 / SUM(wxuv) collect_rate
       ,SUM(user_come0_num) * 100 / SUM(wxuv) d0_come_rate
       ,SUM(user_ok0_num) * 100 / SUM(wxuv) d0_ok_rate
       ,SUM(user_come1_num) * 100 / SUM(wxuv) d1_come_rate
       ,SUM(user_ok1_num) * 100 / SUM(wxuv) d1_ok_rate
       ,SUM(user_work1_num) * 100 / SUM(wxuv) d1_work_rate
       ,SUM(user_come2_num) * 100 / SUM(wxuv) d2_come_rate
       ,SUM(user_ok2_num) * 100 / SUM(wxuv) d2_ok_rate
       ,SUM(user_work2_num) * 100 / SUM(wxuv) d2_work_rate
       ,SUM(user_come3_num) * 100 / SUM(wxuv) d3_come_rate
       ,SUM(user_ok3_num) * 100 / SUM(wxuv) d3_ok_rate
       ,SUM(user_work3_num) * 100 / SUM(wxuv) d3_work_rate
       ,SUM(user_come4_num) * 100 / SUM(wxuv) d4_come_rate
       ,SUM(user_ok4_num) * 100 / SUM(wxuv) d4_ok_rate
       ,SUM(user_work4_num) * 100 / SUM(wxuv) d4_work_rate
       ,SUM(user_come5_num) * 100 / SUM(wxuv) d5_come_rate
       ,SUM(user_ok5_num) * 100 / SUM(wxuv) d5_ok_rate
       ,SUM(user_work5_num) * 100 / SUM(wxuv) d5_work_rate
       ,SUM(user_come6_num) * 100 / SUM(wxuv) d6_come_rate
       ,SUM(user_ok6_num) * 100 / SUM(wxuv) d6_ok_rate
       ,SUM(user_work6_num) * 100 / SUM(wxuv) d6_work_rate
       ,SUM(user_come7_num) * 100 / SUM(wxuv) d7_come_rate
       ,SUM(user_ok7_num) * 100 / SUM(wxuv) d7_ok_rate
       ,SUM(user_work7_num) * 100 / SUM(wxuv) d7_work_rate
       -- ,SUM(user_buy_num) * 100 / SUM(wxuv) conv_rate
       -- ,SUM(buy_total_price) buy_total_price
       -- ,SUM(m_olduv) m_olduv ----2023-10-08 老用户UV
       ,SUM(m_olduv) * 100 / SUM(m_uv_real) m_olduv_rate ----2023-10-08 老用户占比
       -- ,SUM(wxuv_1) wxuv_1
       -- ,SUM(wxuv_1) * 100 / SUM(wxuv) wxuv_1_real
       -- ,SUM(ifcollect_uv) ifcollect_uv
       -- ,SUM(ifcollect_uv_1) ifcollect_uv_1
       -- ,SUM(ifcollect_uv_1) * 100 / SUM(ifcollect_uv) ifcollect_uv_1_real
from
(
    SELECT   distinct nvl(t1.dt,t2.dt) dt
            ,nvl(nvl(t1.cat,t2.cat),'未知') cat
            ----转译存量数据中的渠道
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
                  else nvl(nvl(t1.platform,t2.platform),'未知')
             end as platform
            ,nvl(nvl(t1.h5_id,t2.h5_id),'未知') h5_id
            ----转译存量数据中的链路
            ,case when nvl(t1.d_linktype,t2.d_linktype) in ('','无') then '无'
                  else nvl(nvl(t1.d_linktype,t2.d_linktype),'未知') end as d_linktype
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
                  else nvl(nvl(t1.d_pos,t2.d_pos),'未知')
             end as d_pos
            ,nvl(t1.d_costname,'未知') d_costname
            ,nvl(t1.d_costid,'id_未知') d_costid
            ,nvl(nvl(t1.d_adid,t2.d_adid),'id_未知') d_adid --***
            ,nvl(t1.d_sucai_id,'未知') d_sucai_id
            ,nvl(t1.d_sucai_name,'未知') d_sucai_name
            ,m_cac * m_uv_real cost
            ,m_cac_real * m_uv_real m_cost_real
            ,uv
            ,uv1yuan
            ,uvsales
            ,wxuv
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
            ,goods_name_period
            ,m_olduv
            ,wxuv_1
            ,ifcollect_uv
            ,ifcollect_uv_1
    FROM (select * from cost where d_grouptype='2_计划') t1
    FULL JOIN
    (
        SELECT   dt
                ,cat
                ,platform
                ,d_linktype
                ,d_pos
                ,h5_id
                ,concat("id_",d_adid) d_adid  
                -- ,d_sucai_id
                ,goods_name_period
                ,COUNT(distinct id) uv
                ,COUNT(distinct if(d_if1yuan_order = 1,id,null)) uv1yuan
                ,COUNT(distinct if(d_if1yuan_order = 1 AND d_if1yuan = 1,id,null)) uvsales
                ,COUNT(distinct if(d_if1yuan_order = 1 AND ex_unionid is not null,id,null)) wxuv
                ,COUNT(distinct if(d_if1yuan_order = 1 AND yuan > 0,id,null)) yuanuv
                ,SUM(if(d_if1yuan_order = 1,xe_id_1,0)) xe_id_1
                ,SUM(if(d_if1yuan_order = 1,yuan,0)) yuan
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
                ,COUNT(distinct if(d_if1yuan_order = 1 AND ex_unionid is not null AND add_way IN(1,16),id,null)) wxuv_1
                ,COUNT(distinct if(d_if1yuan_order = 1 AND ifcollect_v1 = 1,id,null)) ifcollect_uv
                ,COUNT(distinct if(d_if1yuan_order = 1 AND ifcollect_v1 = 1 AND collect_time <= from_unixtime(unix_timestamp(wx_created_at) + 1200),id,null)) ifcollect_uv_1
        FROM income_detail_new
        WHERE cat is not null
        AND trim(cat) <> ''
        AND platform is not null
        AND trim(platform) <> ''
        GROUP BY 
                dt
                ,cat
                ,platform
                ,d_linktype
                ,d_pos
                ,h5_id
                ,concat("id_",d_adid)  
                -- ,d_sucai_id
                ,goods_name_period

    ) t2
    ON t1.dt = t2.dt
    AND t1.cat = t2.cat
    AND t1.platform = t2.platform
    AND t1.d_linktype = t2.d_linktype
    AND t1.d_pos = t2.d_pos
    and t1.h5_id=t2.h5_id
    and t1.d_adid=t2.d_adid
    
) temp
GROUP BY 
        regexp_replace(goods_name_period,'【2024','【24')
       ,cat
       ,d_linktype
       ,platform
       ,d_pos
       ,h5_id
       ,d_costname
       ,d_costid
       -- ,d_adid
       -- ,d_sucai_id
       -- ,d_sucai_name
)



, result_adid as (
SELECT  '${datebuf}' dt
       ,'2_计划' grouptype
       ,regexp_replace(goods_name_period,'【2024','【24')  goods_name_period
       ,cat
       ,d_linktype
       ,platform
       ,d_pos
       ,h5_id
       ,d_costname
       ,d_costid
       ,d_adid
       ,'ALL-汇总' d_sucai_id
       ,'ALL-汇总' d_sucai_name
       ,SUM(cost) cost
       ,SUM(m_cost_real) m_cost_real
       ,SUM(uv) uv
       ,SUM(uv1yuan) uv1yuan
       -- ,SUM(uvsales) uvsales
       ,SUM(m_uv_real) m_uv_real
       ,SUM(wxuv) wxuv
       ,SUM(yuanuv) yuanuv
       ,SUM(yuan) yuan
       ,SUM(yuan) / SUM(m_cost_real) m_roi_real
       ,SUM(cost) / SUM(m_uv_real) m_cac
       ,SUM(m_cost_real) / SUM(m_uv_real) m_cac_real
       -- ,SUM(m_cost_real) / SUM(wxuv) m_cac_wx_real
       ,SUM(yuanuv)*100/SUM(m_uv_real) rate2
       -- ,SUM(xe_id_1)*100/SUM(m_uv_real) rate4
       -- ,SUM(yuanuv) * 100 / SUM(wxuv) rate5 --百分比形式
       ,SUM(user_collect_num) * 100 / SUM(wxuv) collect_rate
       ,SUM(user_come0_num) * 100 / SUM(wxuv) d0_come_rate
       ,SUM(user_ok0_num) * 100 / SUM(wxuv) d0_ok_rate
       ,SUM(user_come1_num) * 100 / SUM(wxuv) d1_come_rate
       ,SUM(user_ok1_num) * 100 / SUM(wxuv) d1_ok_rate
       ,SUM(user_work1_num) * 100 / SUM(wxuv) d1_work_rate
       ,SUM(user_come2_num) * 100 / SUM(wxuv) d2_come_rate
       ,SUM(user_ok2_num) * 100 / SUM(wxuv) d2_ok_rate
       ,SUM(user_work2_num) * 100 / SUM(wxuv) d2_work_rate
       ,SUM(user_come3_num) * 100 / SUM(wxuv) d3_come_rate
       ,SUM(user_ok3_num) * 100 / SUM(wxuv) d3_ok_rate
       ,SUM(user_work3_num) * 100 / SUM(wxuv) d3_work_rate
       ,SUM(user_come4_num) * 100 / SUM(wxuv) d4_come_rate
       ,SUM(user_ok4_num) * 100 / SUM(wxuv) d4_ok_rate
       ,SUM(user_work4_num) * 100 / SUM(wxuv) d4_work_rate
       ,SUM(user_come5_num) * 100 / SUM(wxuv) d5_come_rate
       ,SUM(user_ok5_num) * 100 / SUM(wxuv) d5_ok_rate
       ,SUM(user_work5_num) * 100 / SUM(wxuv) d5_work_rate
       ,SUM(user_come6_num) * 100 / SUM(wxuv) d6_come_rate
       ,SUM(user_ok6_num) * 100 / SUM(wxuv) d6_ok_rate
       ,SUM(user_work6_num) * 100 / SUM(wxuv) d6_work_rate
       ,SUM(user_come7_num) * 100 / SUM(wxuv) d7_come_rate
       ,SUM(user_ok7_num) * 100 / SUM(wxuv) d7_ok_rate
       ,SUM(user_work7_num) * 100 / SUM(wxuv) d7_work_rate
       -- ,SUM(user_buy_num) * 100 / SUM(wxuv) conv_rate
       -- ,SUM(buy_total_price) buy_total_price
       -- ,SUM(m_olduv) m_olduv ----2023-10-08 老用户UV
       ,SUM(m_olduv) * 100 / SUM(m_uv_real) m_olduv_rate ----2023-10-08 老用户占比
       -- ,SUM(wxuv_1) wxuv_1
       -- ,SUM(wxuv_1) * 100 / SUM(wxuv) wxuv_1_real
       -- ,SUM(ifcollect_uv) ifcollect_uv
       -- ,SUM(ifcollect_uv_1) ifcollect_uv_1
       -- ,SUM(ifcollect_uv_1) * 100 / SUM(ifcollect_uv) ifcollect_uv_1_real
from
(
    SELECT   distinct nvl(t1.dt,t2.dt) dt
            ,nvl(nvl(t1.cat,t2.cat),'未知') cat
            ----转译存量数据中的渠道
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
                  else nvl(nvl(t1.platform,t2.platform),'未知')
             end as platform
            ,nvl(nvl(t1.h5_id,t2.h5_id),'未知') h5_id
            ----转译存量数据中的链路
            ,case when nvl(t1.d_linktype,t2.d_linktype) in ('','无') then '无'
                  else nvl(nvl(t1.d_linktype,t2.d_linktype),'未知') end as d_linktype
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
                  else nvl(nvl(t1.d_pos,t2.d_pos),'未知')
             end as d_pos
            ,nvl(t1.d_costname,'未知') d_costname
            ,nvl(t1.d_costid,'id_未知') d_costid
            ,nvl(nvl(t1.d_adid,t2.d_adid),'id_未知') d_adid --***
            ,nvl(t1.d_sucai_id,'未知') d_sucai_id
            ,nvl(t1.d_sucai_name,'未知') d_sucai_name
            ,m_cac * m_uv_real cost
            ,m_cac_real * m_uv_real m_cost_real
            ,uv
            ,uv1yuan
            ,uvsales
            ,wxuv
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
            ,goods_name_period
            ,m_olduv
            ,wxuv_1
            ,ifcollect_uv
            ,ifcollect_uv_1
    FROM (select * from cost where d_grouptype='2_计划') t1
    FULL JOIN
    (
        SELECT   dt
                ,cat
                ,platform
                ,d_linktype
                ,d_pos
                ,h5_id
                ,concat("id_",d_adid) d_adid  
                -- ,d_sucai_id
                ,goods_name_period
                ,COUNT(distinct id) uv
                ,COUNT(distinct if(d_if1yuan_order = 1,id,null)) uv1yuan
                ,COUNT(distinct if(d_if1yuan_order = 1 AND d_if1yuan = 1,id,null)) uvsales
                ,COUNT(distinct if(d_if1yuan_order = 1 AND ex_unionid is not null,id,null)) wxuv
                ,COUNT(distinct if(d_if1yuan_order = 1 AND yuan > 0,id,null)) yuanuv
                ,SUM(if(d_if1yuan_order = 1,xe_id_1,0)) xe_id_1
                ,SUM(if(d_if1yuan_order = 1,yuan,0)) yuan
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
                ,COUNT(distinct if(d_if1yuan_order = 1 AND ex_unionid is not null AND add_way IN(1,16),id,null)) wxuv_1
                ,COUNT(distinct if(d_if1yuan_order = 1 AND ifcollect_v1 = 1,id,null)) ifcollect_uv
                ,COUNT(distinct if(d_if1yuan_order = 1 AND ifcollect_v1 = 1 AND collect_time <= from_unixtime(unix_timestamp(wx_created_at) + 1200),id,null)) ifcollect_uv_1
        FROM income_detail_new
        WHERE cat is not null
        AND trim(cat) <> ''
        AND platform is not null
        AND trim(platform) <> ''
        GROUP BY 
                dt
                ,cat
                ,platform
                ,d_linktype
                ,d_pos
                ,h5_id
                ,concat("id_",d_adid)  
                -- ,d_sucai_id
                ,goods_name_period

    ) t2
    ON t1.dt = t2.dt
    AND t1.cat = t2.cat
    AND t1.platform = t2.platform
    AND t1.d_linktype = t2.d_linktype
    AND t1.d_pos = t2.d_pos
    and t1.h5_id=t2.h5_id
    and t1.d_adid=t2.d_adid
    
) temp
GROUP BY 
        regexp_replace(goods_name_period,'【2024','【24')
       ,cat
       ,d_linktype
       ,platform
       ,d_pos
       ,h5_id
       ,d_costname
       ,d_costid
       ,d_adid
       -- ,d_sucai_id
       -- ,d_sucai_name
)

, result_merge as (
    select *
    from result_h5id
    union all
    select *
    from result_costid
    union all
    select *
    from result_adid
)

INSERT OVERWRITE TABLE app.c_app_course_roi_behavior_by_period_add_olduser_h5id PARTITION ( dt = '${datebuf}' )
select *
from result_merge
where goods_name_period not like '%测试%' ----剔除测试数据
and goods_name_period like '【%期】%' ----剔除异常数据
and cat not in ('01','01（广场舞）','02（健身操）','03（驻颜）','04（广场舞）','05（美食）','09（广场舞）','10（广场舞）','11（太极拳）','15','16','1元','1元10节','1户','2户','2户（加V）','5','信息流','其他','太极课','朋友圈','直播','老歌') ----剔除无数据的品类
and platform <> '' ----剔除渠道为空的部分
and d_pos not in ('001','002','003','008','010','0元无手机号','1元有手机号','201','') ----剔除版位异常和空的部分
-- 20240704新增条件：
and concat('20',substr(split(split(goods_name_period, '】')[0], '【')[1],0,2),'-',substr(split(split(goods_name_period, '】')[0], '【')[1],3,2),'-',substr(split(split(goods_name_period, '】')[0], '【')[1],5,2))>='2024-06-01'
and platform='抖音' and d_pos like '%直播%'
    -- and d_linktype!='无'
    -- and h5_id!='未知'
ORDER BY grouptype
        ,goods_name_period
        ,cat
        ,d_linktype
        ,platform
        ,d_pos
        ,h5_id
        ,d_costname
        ,d_costid
        ,d_adid
        ,d_sucai_id
        ,d_sucai_name
;



dfs -touchz /dw/app/c_app_course_roi_behavior_by_period_add_olduser_h5id/dt=${datebuf}/_SUCCESS;