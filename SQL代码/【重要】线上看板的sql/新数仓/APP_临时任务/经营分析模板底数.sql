CREATE TABLE IF NOT EXISTS app.app_goods_analysis_frame
(
    d_date                    STRING COMMENT '日期',
    goods_name                STRING COMMENT '商品期次',
    grouptype                 STRING COMMENT '分组类型',
    grouptype2                STRING COMMENT '分组类型(简称)',
    cat                       STRING COMMENT '品类"',
    ad_department             STRING COMMENT '投放部门',
    link_type_v2              string COMMENT '链路类型(新)',
    platform_name             STRING COMMENT '平台名称',
    pos                       STRING COMMENT '版位',
    pos_1                     STRING COMMENT '版位1',
    app_name                  STRING COMMENT '流量APP',
    ai_type                   STRING COMMENT 'AI类型 AI/人工',
    sales_sop_type            STRING COMMENT '销售SOP类型 A/B/其他',
    d4_coupon_type            string COMMENT '劵类型',
    add_way                   string COMMENT '添加客户来源',
    wx_type                   string COMMENT '加微方式',
    if_sz                     string COMMENT '是否深转',
    mobile_type               string COMMENT '手机类型',
    is_repeat                 string COMMENT '是否重复例子',
    cost_real                 DECIMAL(18, 4) COMMENT '实际消耗金额',
    user_num                  BIGINT COMMENT '例子数量',
    cac                       DECIMAL(18, 4) COMMENT 'cac',
    roi_D4                    DECIMAL(18, 4) COMMENT 'D4ROI',
    roi_D8                    DECIMAL(18, 4) COMMENT 'D8ROI',
    roi                       DECIMAL(18, 4) COMMENT 'ROI',
    conv_rate_d4              DECIMAL(18, 4) COMMENT 'D4转化率 (%) ',
    conv_rate_d8              DECIMAL(18, 4) COMMENT 'D8转化率 (%) ',
    conv_rate                 DECIMAL(18, 4) COMMENT '总转化率 (%)',
    wx_rate_d4                DECIMAL(18, 4) COMMENT 'D4加微率 (%)',
    wx_rate_d8                DECIMAL(18, 4) COMMENT 'D8加微率 (%)',
    wx_rate                   DECIMAL(18, 4) COMMENT '总加微率 (%)',
    wx_active_rate_d4         DECIMAL(18, 4) COMMENT 'D4主动加微率 (%)',
    wx_active_rate_d8         DECIMAL(18, 4) COMMENT 'D8主动加微率 (%)',
    wx_active_rate            DECIMAL(18, 4) COMMENT '总主动加微率 (%)',
    collect_rate_d4           DECIMAL(18, 4) COMMENT 'D4问卷率 (%)',
    collect_rate_d8           DECIMAL(18, 4) COMMENT 'D8问卷率 (%)',
    collect_rate              DECIMAL(18, 4) COMMENT '总问卷率 (%)',
    collect_active_rate_d4    DECIMAL(18, 4) COMMENT 'D4主动问卷率 (%)',
    collect_active_rate_d8    DECIMAL(18, 4) COMMENT 'D8主动问卷率 (%)',
    collect_active_rate       DECIMAL(18, 4) COMMENT '主动总问卷率 (%)',
    is_get_ticket_rate_d4     DECIMAL(18, 4) COMMENT 'D4领券率 (%)',
    is_get_ticket_rate_d8     DECIMAL(18, 4) COMMENT 'D8领券率 (%)',
    is_get_ticket_rate        DECIMAL(18, 4) COMMENT '总领券率 (%)',
    is_get_ticket_cov_rate_d4 DECIMAL(18, 4) COMMENT 'D4领劵转化率 (%)',
    is_get_ticket_cov_rate_d8 DECIMAL(18, 4) COMMENT 'D8领劵转化率 (%)',
    is_get_ticket_cov_rate    DECIMAL(18, 4) COMMENT '总领劵转化率 (%)',
    m_olduv_rate              DECIMAL(18, 4) COMMENT '老用户比例 (%)',
    m_olduv_rate30            DECIMAL(18, 4) COMMENT '30天老用户比例 (%)',
    ifcome0_rate              DECIMAL(10, 2) COMMENT '导学课-到课率(%)',
    ifok0_rate                DECIMAL(10, 2) COMMENT '导学课-完课率(%)',
    ifcome1_rate              DECIMAL(10, 2) COMMENT 'D1-到课率(%)',
    ifok1_rate                DECIMAL(10, 2) COMMENT 'D1-完课率(%)',
    ifcome2_rate              DECIMAL(10, 2) COMMENT 'D2-到课率(%)',
    ifok2_rate                DECIMAL(10, 2) COMMENT 'D2-完课率(%)',
    ifcome3_rate              DECIMAL(10, 2) COMMENT 'D3-到课率(%)',
    ifok3_rate                DECIMAL(10, 2) COMMENT 'D3-完课率(%)',
    ifcome4_rate              DECIMAL(10, 2) COMMENT 'D4-到课率(%)',
    ifok4_rate                DECIMAL(10, 2) COMMENT 'D4-完课率(%)',
    D1_homework               DECIMAL(10, 2) COMMENT 'D1是否交作业',
    D2_homework               DECIMAL(10, 2) COMMENT 'D2是否交作业',
    D3_homework               DECIMAL(10, 2) COMMENT 'D3是否交作业',
    D4_homework               DECIMAL(10, 2) COMMENT 'D4是否交作业',
    interest_rate             DECIMAL(10, 2) COMMENT '太极兴趣度(%)',
    influence_rate            DECIMAL(10, 2) COMMENT '太极紧迫度(%)',
    sex_rate                  DECIMAL(10, 2) COMMENT '太极女性占比(%)',
    age_rate                  DECIMAL(10, 2) COMMENT '太极45+年龄占比(%)',
    city_rate                 DECIMAL(10, 2) COMMENT '太极二线+城市占比(%)',
    -- 详细计数指标
    pay_sum_D4                DECIMAL(18, 4) COMMENT 'D4日正价课支付金额',
    pay_sum_D8                DECIMAL(18, 4) COMMENT 'D8日正价课支付金额',
    pay_sum                   DECIMAL(18, 4) COMMENT '总正价课支付金额',
    pay_num_d4                float COMMENT 'D4日正价课订单数',
    pay_num_d8                float COMMENT 'D8日正价课订单数',
    pay_num                   float COMMENT '总正价课订单数',
    wx_num_d4                 BIGINT COMMENT 'D4日加微数',
    wx_num_d8                 BIGINT COMMENT 'D8日加微数',
    wx_num                    BIGINT COMMENT '总加微数',
    wx_active_num_d4          BIGINT COMMENT 'D4日主动加微数',
    wx_active_num_d8          BIGINT COMMENT 'D8日主动加微数',
    wx_active_num             BIGINT COMMENT '总主动加微数',
    collect_num_d4            BIGINT COMMENT 'D4日填问卷例子数',
    collect_num_d8            BIGINT COMMENT 'D8日填问卷例子数',
    collect_num               BIGINT COMMENT '总填问卷例子数',
    collect_active_num_d4     BIGINT COMMENT 'D4日主动填问卷例子数',
    collect_active_num_d8     BIGINT COMMENT 'D8日主动填问卷例子数',
    collect_active_num        BIGINT COMMENT '总主动填问卷例子数',
    is_get_ticket_d4          BIGINT COMMENT 'D4日领券例子数',
    is_get_ticket_d8          BIGINT COMMENT 'D8日领券例子数',
    is_get_ticket             BIGINT COMMENT '总领券例子数',
    is_get_ticket_order_d4    BIGINT COMMENT 'D4日领券成单数',
    is_get_ticket_order_d8    BIGINT COMMENT 'D8日领券成单数',
    is_get_ticket_order       BIGINT COMMENT '总领券成单数',
    olduser_num               BIGINT COMMENT '重复例子数',
    olduser_num30             BIGINT COMMENT '30天重复例子数',
    ifcome0_cnt               BIGINT COMMENT '导学课到课数',
    ifok0_cnt                 BIGINT COMMENT '导学课完课数',
    ifcome1_cnt               BIGINT COMMENT 'D1到课数',
    ifok1_cnt                 BIGINT COMMENT 'D1完课数',
    ifcome2_cnt               BIGINT COMMENT 'D2到课数',
    ifok2_cnt                 BIGINT COMMENT 'D2完课数',
    ifcome3_cnt               BIGINT COMMENT 'D3到课数',
    ifok3_cnt                 BIGINT COMMENT 'D3完课数',
    ifcome4_cnt               BIGINT COMMENT 'D4到课数',
    ifok4_cnt                 BIGINT COMMENT 'D4完课数',
    D1_homework_cnt           BIGINT COMMENT 'D1作业数',
    D2_homework_cnt           BIGINT COMMENT 'D2作业数',
    D3_homework_cnt           BIGINT COMMENT 'D3作业数',
    D4_homework_cnt           BIGINT COMMENT 'D4作业数',
    interest_num              BIGINT COMMENT '太极兴趣度例子数',
    influence_num             BIGINT COMMENT '太极紧迫度例子数',
    sex_num                   BIGINT COMMENT '太极女性例子数',
    age_num                   BIGINT COMMENT '太极45岁以上例子数',
    city_num                  BIGINT COMMENT '太极二线及以上城市例子数'
)
    COMMENT '经营分析底表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
;

-- 在 Hive 查询前添加资源设置
SET mapreduce.map.memory.mb=4096;
SET mapreduce.reduce.memory.mb=8192;
SET mapreduce.map.java.opts=-Xmx3072m;
SET mapreduce.reduce.java.opts=-Xmx6144m;


--深转账户信息
DROP TABLE IF EXISTS sz_cost_info;
CREATE TEMPORARY TABLE sz_cost_info AS
SELECT account_id as cost_id
     , DATE_ADD(CONCAT(SUBSTR(CONCAT('20', start_date), 1, 4), '-', SUBSTR(CONCAT('20', start_date), 5, 2), '-',
                       SUBSTR(CONCAT('20', start_date), 7, 2)), -3) AS start_date
     , ad_department
FROM (
         SELECT split(account_id,'_') [1] as account_id
              , start_date
              , '信息流四部' AS ad_department
         FROM ods.ods_ad_account_convert_info
         WHERE dt = DATE_SUB(CURRENT_DATE, 1)
           AND conversion_goal = '深转'
         GROUP BY split(account_id,'_') [1]
                , start_date
         UNION ALL
         SELECT  account_id,
                 MAX(period_start_date)    AS start_date,
                 '直播一部'                    AS ad_department
         FROM ods.ods_douyin_live_cost_id
         WHERE dt = DATE_SUB(CURRENT_DATE, 1)
           AND is_dp_transfer = '是'
           AND period_start_date <> ''
         GROUP BY  account_id

     ) a
;



--加微来源
drop TABLE IF EXISTS add_relation_data;
CREATE TEMPORARY TABLE add_relation_data as
SELECT
    corpid
     ,userid
     ,ex_unionid
     ,CASE
          WHEN add_way = 0 THEN '未知来源'
          WHEN add_way = 1 THEN '扫描二维码'
          WHEN add_way = 2 THEN '搜索手机号'
          WHEN add_way = 3 THEN '名片分享'
          WHEN add_way = 4 THEN '群聊'
          WHEN add_way = 5 THEN '手机通讯录'
          WHEN add_way = 6 THEN '微信联系人'
          WHEN add_way = 8 THEN '安装第三方应用时自动添加的客服人员'
          WHEN add_way = 9 THEN '搜索邮箱'
          WHEN add_way = 10 THEN '视频号添加'
          WHEN add_way = 11 THEN '通过日程参与人添加'
          WHEN add_way = 12 THEN '通过会议参与人添加'
          WHEN add_way = 13 THEN '添加微信好友对应的企业微信'
          WHEN add_way = 14 THEN '通过智慧硬件专属客服添加'
          WHEN add_way = 15 THEN '通过上门服务客服添加'
          WHEN add_way = 16 THEN '通过获客链接添加'
          WHEN add_way = 17 THEN '通过定制开发添加'
          WHEN add_way = 18 THEN '通过需求回复添加'
          WHEN add_way = 21 THEN '通过第三方售前客服添加'
          WHEN add_way = 22 THEN '通过可能的商务伙伴添加'
          WHEN add_way = 24 THEN '通过接受微信账号收到的好友申请添加'
          WHEN add_way = 201 THEN '内部成员共享'
          WHEN add_way = 202 THEN '管理员/负责人分配'
          ELSE '未知方式'
    END AS add_way
FROM ods.ods_place_contact
;


DROP TABLE IF EXISTS add_way_data;
CREATE TEMPORARY TABLE add_way_data AS
SELECT
    place_order_id
     ,member_id
     , goods_name
     , unionid
     , sales_id
     , wx_rel_status
     , NVL(c.add_way, '未知来源') AS add_way
FROM (
         SELECT
             place_order_id
              , member_id
              , goods_name
              , unionid
              , sales_id
              , wx_rel_status
         FROM dws.dws_sale_camping_user_day
         WHERE dt = '${datebuf}'
           AND member_status = 1
           AND trade_state IN ('SUCCESS', 'PREPARE')
           AND sales_id > 0
           AND goods_name RLIKE '武当秘传太极养生功•5天训练营'
           and unionid <> ''
     ) a
         LEFT JOIN
     (
         SELECT id
              , corpid
              , corp_userid
         FROM ods.ods_place_sales
     ) b
     ON a.sales_id = b.id
         LEFT JOIN add_relation_data c
                   ON a.unionid = c.ex_unionid
                       AND b.corpid = c.corpid
                       AND b.corp_userid = c.userid
GROUP BY
    place_order_id
       , member_id
       , goods_name
       , unionid
       , sales_id
       , wx_rel_status
       , c.add_way
;


-- 用账户日CAC进行计算

drop TABLE IF EXISTS cost;
CREATE TEMPORARY TABLE  cost as
SELECT cost_id
     , d_date
     , SUM(cost)      AS cost
     , SUM(cost_real) AS cost_real
FROM da.da_course_daily_cost_by_adid
WHERE dt = '${datebuf}'
GROUP BY cost_id
       , d_date
;

drop TABLE IF EXISTS users;
CREATE TEMPORARY TABLE users as
    -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT a.member_id
          , a.cat
          , a.platform
          , a.platform_name
          , a.department
          , a.user_group
          , a.h5_id
          , a.pos
          , CASE
                    WHEN a.platform_name = 'TMK' AND d.pos_1 = '小糖私域' THEN 'TMK'
                    WHEN a.pos = '百度搜索' AND a.ad_department = '信息流二部' THEN '百度搜索或信息流(北京)'
                    WHEN a.pos = '百度信息流' AND a.ad_department = '信息流二部' THEN '百度搜索或信息流(北京)'
                    WHEN a.pos = '腾讯视频号' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    WHEN a.pos = '腾讯视频号信息流' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    WHEN a.pos = '腾讯公众号' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    WHEN a.pos = '腾讯朋友圈' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    WHEN a.pos = '腾讯pcad' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    WHEN a.pos = '腾讯公众号关注' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    WHEN a.pos = '头条信息流' AND a.ad_department = '信息流二部' THEN '抖音信息流(北京)'
                    WHEN a.pos = '腾讯信息流通投' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    WHEN a.pos = '百度轻舸搜索' AND a.ad_department = '信息流二部' THEN '百度搜索或信息流(北京)'
                    WHEN a.pos = '本地推信息流' AND a.ad_department = '信息流二部' THEN '抖音信息流(北京)'
                    WHEN a.pos = '腾讯优量汇' AND a.ad_department = '信息流二部' THEN '腾讯信息流(北京)'
                    ELSE d.pos_1 END   as pos_1
          , a.price
          , a.mobile
          , a.link_type_v1
          , a.link_type_v2
          , a.cost_id
          , a.cost_id2
          , a.ad_id
          , a.sucai_id
          , a.created_at
          , a.wx_rel_status
          , a.goods_name
          , a.xe_id
          , a.unionid
          , a.ifcollect
          , a.trade_state
          , a.member_status
          , a.sales_id
          , a.sales_name
          , a.sales_sop_type
          , a.ifbuy
          , a.first_pay_time
          , a.pay_num
          , a.pay_sum
          , b.pay_num_D4
          , b.pay_sum_D4
          , a.pay_num_D4_24h
          , a.pay_sum_D4_24h
          , a.pay_num_D5
          , a.pay_sum_D5
          , a.pay_num_D6
          , a.pay_sum_D6
          , a.pay_num_D7
          , a.pay_sum_D7
          , c.pay_num_D8
          , c.pay_sum_D8
          , a.pay_num_D14
          , a.pay_sum_D14
          , a.pay_user_num_d4
          , a.ifcome0
          , a.ifok0
          , a.ifcome1
          , a.ifok1
          , a.ifcome2
          , a.ifok2
          , a.ifcome3
          , a.ifok3
          , a.ifcome4
          , a.ifok4
          , a.ifcome5
          , a.ifok5
          , a.wx_active
          , a.collect_active
          , a.cac
          , a.cac_real
          , a.d_date
          , a.dt
          , a.is_abroad
          , SPLIT(a.ad_department, '-')[0] as ad_department
          , a.is_old_user
          , a.is_old_user_30
          , a.is_get_ticket
--           , if(a.is_get_ticket = '2是',b.pay_user_num_d4,0) as is_get_ticket_order --领劵d4成单数
          , a.D4_all_homework
          , a.D7_all_homework
          , if(trim(a.app_name) = '' or a.app_name is null or a.app_name ='未知','其他',app_name) as app_name
          , a.d4_coupon_type
          , b.wx_rel_status as wx_rel_status_d4
          , b.ifcollect as ifcollect_d4
          , b.wx_active as wx_active_d4
          , b.collect_active as collect_active_d4
          , b.is_get_ticket as is_get_ticket_d4
          , c.wx_rel_status as wx_rel_status_d8
          , c.ifcollect as ifcollect_d8
          , c.wx_active as wx_active_d8
          , c.collect_active as collect_active_d8
          , c.is_get_ticket as is_get_ticket_d8
          , nvl(f.add_way,'未知来源') as add_way
          , if(D1_homework=1,1,0) as  D1_homework
          , if(D2_homework=1,1,0) as  D2_homework
          , if(D3_homework=1,1,0) as  D3_homework
          , if(D4_homework=1,1,0) as  D4_homework
           ,if(a.mobile_type rlike 'iPhone' , 'iPhone',if(a.mobile_type not rlike 'iPhone' and a.mobile_type <> '未知' and a.mobile_type <> '','安卓','未知')) as mobile_type
          ,if(a.is_old_user = 1 ,'重复用户','非重复用户') as is_repeat
     FROM dws.dws_sale_camping_user_day a
              LEFT JOIN dws.mid_sale_camping_user_four b
                        ON a.place_order_id=b.place_order_id
              LEFT JOIN dws.mid_sale_camping_user_eight c
                        ON a.place_order_id=c.place_order_id
              LEFT JOIN
          (
              SELECT pos
                   , pos_1
              FROM ods.ods_pos_transform
              WHERE dt = DATE_SUB(CURRENT_DATE, 1)
              GROUP BY pos, pos_1
          ) d
          ON a.pos = d.pos
              left join add_way_data f
                        on a.place_order_id = f.place_order_id
     WHERE a.dt = '${datebuf}'
       AND a.is_abroad = '国内'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       --这里先注释掉 背景：20250403 发现业务方有 期次包含“测试”二字 但是数据是需要的
--        AND a.goods_name NOT LIKE '%测试%'
       --11.13日新增剔除小糖私域-私域群活码链路
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码'))
;





drop TABLE IF EXISTS user_num;
CREATE TEMPORARY TABLE  user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '${datebuf}'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
       -- and to_date(created_at) >= '2024-07-01'
     GROUP BY cost_id2
            , d_date)
;


drop TABLE IF EXISTS cac;
CREATE TEMPORARY TABLE cac AS
    (SELECT a.cost_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2
                            AND a.d_date = b.d_date)
;

drop TABLE IF EXISTS user_info;
CREATE TEMPORARY TABLE user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id
             , a.cat
             , a.ad_department
             , a.platform_name
             , CASE
                   WHEN (a.platform_name RLIKE '腾讯' OR (a.platform_name RLIKE '太极APP' AND a.pos = '腾讯信息流下载')) THEN '腾讯'
                   WHEN (a.platform_name RLIKE '抖音|头条' OR (a.platform_name RLIKE '太极APP' AND a.pos = '抖音信息流下载'))
                       THEN '抖音'
                   ELSE '其他' END platform_type
             , a.h5_id
             , a.pos
             , a.pos_1
             , a.mobile
             , a.price
             , CASE WHEN a.link_type_v2 = '新一键' THEN '新一键授权' ELSE a.link_type_v2 END AS link_type_v2
             , a.created_at
             , a.wx_rel_status
             , a.goods_name
             , a.xe_id
             , a.ifcollect
             , a.trade_state
             , a.member_status
             , a.sales_id
             , a.department
             , a.user_group
             , SPLIT(REGEXP_REPLACE(TRIM(a.sales_name), '[0-9]号|[0-9]', ''), '（')[0] AS sales_name
             , a.sales_sop_type
             , a.cost_id2                                                            AS cost_id -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
             , a.ifbuy
             , a.pay_num
             , a.pay_sum
             , a.ifcome0
             , a.ifok0
             , a.ifcome1
             , a.ifok1
             , a.ifcome2
             , a.ifok2
             , a.ifcome3
             , a.ifok3
             , a.ifcome4
             , a.ifok4
             , a.ifcome5
             , a.ifok5
             , a.wx_active
             , a.collect_active
             , case when platform_name = '小糖私域' then 30 else COALESCE(a.cac, d.cac, 0) end                        AS cac
             , case when platform_name = '小糖私域' then 30 else COALESCE(a.cac_real, d.cac_real, 0) end             AS cac_real
             , a.pay_num_D4
             , a.pay_sum_D4
             -- 24.09.25汪娇需求新增截止到D4，24点的数据
             , a.pay_num_D4_24h
             , a.pay_sum_D4_24h
             , a.pay_num_D5
             , a.pay_sum_D5
             , a.pay_num_D6
             , a.pay_sum_D6
             , a.pay_num_D7
             , a.pay_sum_D7
             , a.pay_num_D8
             , a.pay_sum_D8
             , a.pay_num_D14
             , a.pay_sum_D14
             , a.pay_user_num_d4
             , a.is_abroad
             , a.is_old_user
             , a.is_old_user_30
             , a.is_get_ticket
             , nvl(g.interest,0) as interest
             , nvl(g.influence,0) as influence
             , nvl(g.sex,0) as sex
             , nvl(g.age,0) as age
             , nvl(g.city,0) as city
             , a.D4_all_homework
             , a.D7_all_homework
             , a.app_name
             , a.wx_rel_status_d4
             , a.ifcollect_d4
             , a.wx_active_d4
             , a.collect_active_d4
             , a.is_get_ticket_d4
             , a.wx_rel_status_d8
             , a.ifcollect_d8
             , a.wx_active_d8
             , a.collect_active_d8
             , a.is_get_ticket_d8
             , nvl(a.d4_coupon_type,'未发劵&未匹配') as d4_coupon_type
             , a.add_way
             , CASE
                   WHEN a.wx_rel_status = 2 THEN '添加微信'
                   WHEN a.wx_rel_status = 3 THEN '用户单删'
                   WHEN a.wx_rel_status = 4 THEN '销售单删'
                   else '其他'
            END                         AS wx_type
             ,D1_homework
             ,D2_homework
             ,D3_homework
             ,D4_homework
             ,IF(a.ad_department IN ('直播一部', '信息流四部'), IF(a.d_date >= h.start_date, '深转', '非深转'), 'all') AS if_sz
             , a.mobile_type
             , a.is_repeat
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date
                 LEFT JOIN (
            -- 新增画像数据 添加去重
            SELECT member_id
                 , goods_name
                 , IF(
                        taiji_interest IN ('曾经线上或线下学习过太极，计划提高',
                                           '知道太极养生对健康的帮助，想学习太极'), 1,
                        0)                                                          interest
                 , IF(taiji_influence IN ('有时影响生活，需要调理改善', '影响不大，或已经找到改善方式'), 1, 0) influence
                 , IF(sex = '女', 1, 0)                                              sex
                 , IF(age_level IN
                      ('46-50岁', '56-60岁', '66-70岁', '71岁及以上', '51-55岁', '61-65岁'),
                      1, 0)                                                         age
                 , IF(city_level IN ('一线城市', '新一线城市', '二线城市'), 1, 0)                city
            FROM app.c_app_course_xt_user_profile
            WHERE dt = '${datebuf}'
            GROUP BY member_id
                   , goods_name
                   , IF(
                        taiji_interest IN
                        ('曾经线上或线下学习过太极，计划提高',
                         '知道太极养生对健康的帮助，想学习太极'), 1,
                        0)
                   , IF(taiji_influence IN ('有时影响生活，需要调理改善', '影响不大，或已经找到改善方式'), 1, 0)
                   , IF(sex = '女', 1, 0)
                   , IF(age_level IN
                        ('46-50岁', '56-60岁', '66-70岁', '71岁及以上', '51-55岁', '61-65岁'),
                        1, 0)
                   , IF(city_level IN ('一线城市', '新一线城市', '二线城市'), 1, 0)
        ) g
                           ON a.goods_name = g.goods_name
                               AND a.member_id = g.member_id
                 left join sz_cost_info h
                           on a.ad_department = h.ad_department
                               and a.cost_id = h.cost_id

--         where a.goods_name rlike '武当秘传太极养生功•5天训练营'
    )
;


drop TABLE IF EXISTS mid ;
CREATE TEMPORARY TABLE mid AS
    ( -- 按期次+投放属性聚合用户
        SELECT TO_DATE(created_at)       AS d_date
             , goods_name
             , app_name
             , cat
             , SPLIT(department, '-')[0] AS ai_type
             , ad_department
             , link_type_v2
             , platform_name
             , pos
             , pos_1
             , sales_sop_type
             , d4_coupon_type
             , add_way
             , wx_type
             , if_sz
             , mobile_type
             , is_repeat
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                AS cost_real
             , COUNT(member_id)          AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))           AS payment_num         --支付成功例子数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, interest,
                      0))                AS interest_num        --太极兴趣度例子数

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, influence,
                      0))                AS influence_num       --太极紧迫度例子数

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, sex,
                      0))                AS sex_num             --太极女性度例子数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, age,
                      0))                AS age_num             --太极45岁以上例子数

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, city,
                      0))                AS city_num            --二线及城市以上数量


             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, member_id,
                        NULL))           AS user_num            -- 例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4), member_id,
                        NULL))           AS wx_num              -- 加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status_d4 IN (2, 3, 4), member_id,
                        NULL))           AS wx_num_d4              -- 加微uv_d4
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status_d8 IN (2, 3, 4), member_id,
                        NULL))           AS wx_num_d8              -- 加微uv_d8
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4) AND wx_active = 1, member_id,
                        NULL))           AS wx_active_num       -- 主动加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status_d4 IN (2, 3, 4) AND wx_active_d4 = 1, member_id,
                        NULL))           AS wx_active_num_d4    -- 主动加微uv_d4
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status_d8 IN (2, 3, 4) AND wx_active_d8 = 1, member_id,
                        NULL))           AS wx_active_num_d8     -- 主动加微uv_d8
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1,
                        member_id,
                        NULL))           AS collect_num         -- 填问卷uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect_d4 = 1,
                        member_id,
                        NULL))           AS collect_num_d4         -- 填问卷uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect_d8 = 1,
                        member_id,
                        NULL))           AS collect_num_d8         -- 填问卷uv
             , COUNT(IF(
                        member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1 AND
                        collect_active = 1, member_id,
                        NULL))               AS collect_active_num  -- 主动问卷uv
             , COUNT(IF(
                        member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect_d4 = 1 AND
                        collect_active_d4 = 1, member_id,
                        NULL))               AS collect_active_num_d4  -- 主动问卷uv
             , COUNT(IF(
                        member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect_d8 = 1 AND
                        collect_active_d8 = 1, member_id,
                        NULL))               AS collect_active_num_d8  -- 主动问卷uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifbuy,
                      0))                AS pay_user_num        -- 购买正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num,
                      0))                AS pay_num             -- 正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                      0))                AS pay_sum             -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D4,
                      0))                AS pay_num_D4          -- 正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_user_num_d4,
                      0))                AS pay_user_num_d4          -- D4转化订单人数


             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D4,
                      0))                AS pay_sum_D4          -- 正价课GMV

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D8,
                      0))                AS pay_num_D8          -- D8正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D8,
                      0))                AS pay_sum_D8          -- D8正价课GMV

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, is_old_user,
                      0))                AS olduser_num         -- 老用户例子数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, is_old_user_30,
                      0))                AS olduser_num30       -- 老用户例子数30

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome0,
                      0))                AS ifcome0             -- 导学课到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok0,
                      0))                AS ifok0               -- 导学课完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome1,
                      0))                AS ifcome1             -- D1到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok1,
                      0))                AS ifok1               -- D1完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome2,
                      0))                AS ifcome2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok2,
                      0))                AS ifok2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome3,
                      0))                AS ifcome3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok3,
                      0))                AS ifok3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome4,
                      0))                AS ifcome4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok4,
                      0))                AS ifok4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome5,
                      0))                AS ifcome5
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok5,
                      0))                AS ifok5

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                      is_get_ticket = '2是', 1,
                      0))                AS is_get_ticket       --领劵人数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                      is_get_ticket_d4 = '2是', 1,
                      0))                AS is_get_ticket_d4       --领劵人数_d4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                      is_get_ticket_d8 = '2是', 1,
                      0))                AS is_get_ticket_d8       --领劵人数_d8

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                      is_get_ticket = '2是', pay_num,
                      0))                AS is_get_ticket_order --领劵购买订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                      is_get_ticket_d4 = '2是', pay_num_d4,
                      0))                AS is_get_ticket_order_d4 --领劵购买订单数_d4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                      is_get_ticket_d8 = '2是', pay_num_d8,
                      0))                AS is_get_ticket_order_d8 --领劵购买订单数_d8

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, D1_homework,
                      0))                AS D1_homework
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, D2_homework,
                      0))                AS D2_homework
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, D3_homework,
                      0))                AS D3_homework
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, D4_homework,
                      0))                AS D4_homework
        FROM user_info
        GROUP BY TO_DATE(created_at)
               , app_name
               , goods_name
               , cat
               , ad_department
               , link_type_v2
               , SPLIT(department, '-')[0]
               , platform_name
               , pos
               , pos_1
               , sales_sop_type
               , d4_coupon_type
               , add_way
               , wx_type
               , if_sz
               , mobile_type
               , is_repeat
    )
;


DROP TABLE IF EXISTS r1;
CREATE TEMPORARY TABLE r1 AS
    (SELECT '${datebuf}'                                                   AS d_date
          , SUBSTR(goods_name, 2, 7)                                       AS goods_name
          , case   WHEN GROUPING__ID = 16383   THEN '1_期次x品类'
                WHEN GROUPING__ID = 8191       THEN '2_期次x品类x投放部门'
                WHEN GROUPING__ID = 7679       THEN '3_期次x品类x投放部门x版位1'
                WHEN GROUPING__ID = 7675       THEN '4_期次x品类x投放部门x版位1x是否深转'
                WHEN GROUPING__ID = 16127      THEN '5_期次x品类xapp_name'
                WHEN GROUPING__ID = 7935       THEN '6_期次x品类x投放部门xapp_name'
                WHEN GROUPING__ID = 7423       THEN '7_期次x品类x投放部门x版位1xapp_name'
                WHEN GROUPING__ID = 12287      THEN '8_期次x品类x链路类型'
                WHEN GROUPING__ID = 16255      THEN '9_期次x品类xAI&人工'
                WHEN GROUPING__ID = 16191      THEN '10_期次x品类xAI&人工xSOP'
                WHEN GROUPING__ID = 16351      THEN '11_期次x品类x劵类型'
                WHEN GROUPING__ID = 16367      THEN '12_期次x品类x加微方式'
                WHEN GROUPING__ID = 16375      THEN '13_期次x品类x加微状态'
                WHEN GROUPING__ID = 3583       THEN '14_期次x品类x投放部门x版位1x链路类型'
                WHEN GROUPING__ID = 7647       THEN '15_期次x品类x投放部门x版位1x劵类型'
                WHEN GROUPING__ID = 7663       THEN '16_期次x品类x投放部门x版位1x加微方式'
                WHEN GROUPING__ID = 7671       THEN '17_期次x品类x投放部门x版位1x加微状态'
                WHEN GROUPING__ID = 16381      THEN '18_期次x品类x手机类型'
                WHEN GROUPING__ID = 16253      THEN '19_期次x品类xAI&人工x手机类型'
                WHEN GROUPING__ID = 16382      THEN '20_期次x品类x是否重复例子'

            END                                                            AS grouptype
          -- ,GROUPING__ID
          , NVL(cat, 'ALL-汇总')                                             AS cat                       --20241125新增品类
          , NVL(ad_department, 'ALL-汇总')                                   AS ad_department
          , NVL(link_type_v2, 'ALL-汇总')                                    AS link_type_v2
          , NVL(platform_name, 'ALL-汇总')                                   AS platform_name
          , NVL(pos, 'ALL-汇总')                                             AS pos
          , NVL(pos_1, 'ALL-汇总')                                           AS pos_1
          , NVL(app_name, 'ALL-汇总')                                        AS app_name
          , NVL(ai_type, 'ALL-汇总')                                         AS ai_type
          , NVL(sales_sop_type, 'ALL-汇总')                                  AS sales_sop_type
          , NVL(d4_coupon_type, 'ALL-汇总')                                  AS d4_coupon_type
          , NVL(add_way, 'ALL-汇总')                                         AS add_way
          , NVL(wx_type, 'ALL-汇总')                                         AS wx_type
          , NVL(if_sz, 'ALL-汇总')                                          AS if_sz
         , NVL(mobile_type, 'ALL-汇总')                                    AS mobile_type
          , NVL(is_repeat, 'ALL-汇总')                                      AS is_repeat
          , SUM(cost_real)                                                 AS cost_real
          , SUM(user_num)                                                  AS user_num
          , NVL(SUM(cost_real) / SUM(user_num), 0)                         AS cac
          , NVL(SUM(pay_sum_D4) / SUM(cost_real), 0)                       AS roi_D4
          , NVL(SUM(pay_sum_D8) / SUM(cost_real), 0)                       AS roi_D8
          , NVL(SUM(pay_sum) / SUM(cost_real), 0)                          AS roi
          , NVL(SUM(pay_num_d4) / SUM(user_num) * 100, 0)                  AS conv_rate_d4
          , NVL(SUM(pay_num_d8) / SUM(user_num) * 100, 0)                  AS conv_rate_d8
          , NVL(SUM(pay_num) / SUM(user_num) * 100, 0)                     AS conv_rate
          , NVL(SUM(wx_num_d4) / SUM(payment_num) * 100, 0)                AS wx_rate_d4
          , NVL(SUM(wx_num_d8) / SUM(payment_num) * 100, 0)                AS wx_rate_d8
          , NVL(SUM(wx_num) / SUM(payment_num) * 100, 0)                   AS wx_rate
          , NVL(SUM(wx_active_num_d4) / SUM(payment_num) * 100, 0)         AS wx_active_rate_d4
          , NVL(SUM(wx_active_num_d8) / SUM(payment_num) * 100, 0)         AS wx_active_rate_d8
          , NVL(SUM(wx_active_num) / SUM(payment_num) * 100, 0)            AS wx_active_rate
          , NVL(SUM(collect_num_d4) / SUM(user_num) * 100, 0)              AS collect_rate_d4
          , NVL(SUM(collect_num_d8) / SUM(user_num) * 100, 0)              AS collect_rate_d8
          , NVL(SUM(collect_num) / SUM(user_num) * 100, 0)                 AS collect_rate
          , NVL(SUM(collect_active_num_d4) / SUM(user_num) * 100, 0)       AS collect_active_rate_d4
          , NVL(SUM(collect_active_num_d8) / SUM(user_num) * 100, 0)       AS collect_active_rate_d8
          , NVL(SUM(collect_active_num) / SUM(user_num) * 100, 0)          AS collect_active_rate
          , NVL(SUM(is_get_ticket_d4) / SUM(user_num) * 100, 0)            AS is_get_ticket_rate_d4
          , NVL(SUM(is_get_ticket_d8) / SUM(user_num) * 100, 0)            AS is_get_ticket_rate_d8
          , NVL(SUM(is_get_ticket) / SUM(user_num) * 100, 0)               AS is_get_ticket_rate
          , NVL(SUM(is_get_ticket_order_d4) / SUM(is_get_ticket_d4) * 100, 0) AS is_get_ticket_cov_rate_d4 --d4领劵转化率
          , NVL(SUM(is_get_ticket_order_d8) / SUM(is_get_ticket_d8) * 100, 0) AS is_get_ticket_cov_rate_d8 --d8领劵转化率
          , NVL(SUM(is_get_ticket_order) / SUM(is_get_ticket) * 100, 0)    AS is_get_ticket_cov_rate    --领劵转化率
          , NVL(SUM(olduser_num) / SUM(user_num) * 100, 0)                 AS m_olduv_rate-- 老用户例子占比
          , NVL(SUM(olduser_num30) / SUM(user_num) * 100, 0)               AS m_olduv_rate30-- 老用户例子占比30
          , NVL(SUM(ifcome0) / SUM(user_num) * 100, 0)                     AS ifcome0_rate
          , NVL(SUM(ifok0) / SUM(user_num) * 100, 0)                       AS ifok0_rate
          , NVL(SUM(ifcome1) / SUM(user_num) * 100, 0)                     AS ifcome1_rate
          , NVL(SUM(ifok1) / SUM(user_num) * 100, 0)                       AS ifok1_rate
          , NVL(SUM(ifcome2) / SUM(user_num) * 100, 0)                     AS ifcome2_rate
          , NVL(SUM(ifok2) / SUM(user_num) * 100, 0)                       AS ifok2_rate
          , NVL(SUM(ifcome3) / SUM(user_num) * 100, 0)                     AS ifcome3_rate
          , NVL(SUM(ifok3) / SUM(user_num) * 100, 0)                       AS ifok3_rate
          , NVL(SUM(ifcome4) / SUM(user_num) * 100, 0)                     AS ifcome4_rate
          , NVL(SUM(ifok4) / SUM(user_num) * 100, 0)                       AS ifok4_rate
          , NVL(SUM(D1_homework) / SUM(user_num) * 100, 0)                 AS D1_homework
          , NVL(SUM(D2_homework) / SUM(user_num) * 100, 0)                 AS D2_homework
          , NVL(SUM(D3_homework) / SUM(user_num) * 100, 0)                 AS D3_homework
          , NVL(SUM(D4_homework) / SUM(user_num) * 100, 0)                 AS D4_homework
          , NVL(SUM(interest_num) / SUM(collect_num) * 100, 0)             AS interest_rate             --太极兴趣度例子数
          , NVL(SUM(influence_num) / SUM(collect_num) * 100, 0)            AS influence_rate            --太极紧迫度例子数
          , NVL(SUM(sex_num) / SUM(collect_num) * 100, 0)                  AS sex_rate                  --太极女性例子数
          , NVL(SUM(age_num) / SUM(collect_num) * 100, 0)                  AS age_rate                  --太极45岁以上例子数
          , NVL(SUM(city_num) / SUM(collect_num) * 100, 0)                 AS city_rate                 --太极二线及以上城市例子数
          --把对应指标展示出来
          , SUM(pay_sum_D4)                                                AS pay_sum_D4
          , SUM(pay_sum_D8)                                                AS pay_sum_D8
          , SUM(pay_sum)                                                   AS pay_sum
          , SUM(pay_num_d4)                                                AS pay_num_d4                --正价课订单D4
          , SUM(pay_num_d8)                                                AS pay_num_d8                --正价课订单D8
          , SUM(pay_num)                                                   AS pay_num                   --正价课订单数
          , SUM(wx_num_d4)                                                 AS wx_num_d4                 --加微数D4
          , SUM(wx_num_d8)                                                 AS wx_num_d8                 --加微数D8
          , SUM(wx_num)                                                    AS wx_num                    --加微数
          , SUM(wx_active_num_d4)                                          AS wx_active_num_d4          --主动加微数D4
          , SUM(wx_active_num_d8)                                          AS wx_active_num_d8          --主动加微数D8
          , SUM(wx_active_num)                                             AS wx_active_num             --主动加微数
          , SUM(collect_num_d4)                                            AS collect_num_d4            --填问卷例子数D4
          , SUM(collect_num_d8)                                            AS collect_num_d8            --填问卷例子数D8
          , SUM(collect_num)                                               AS collect_num               --填问卷例子数
          , SUM(collect_active_num_d4)                                     AS collect_active_num_d4     --主动填问卷例子数D4
          , SUM(collect_active_num_d8)                                     AS collect_active_num_d8     --主动填问卷例子数D8
          , SUM(collect_active_num)                                        AS collect_active_num        --主动填问卷例子数
          , SUM(is_get_ticket_d4)                                          AS is_get_ticket_d4          --领卷例子数 D4
          , SUM(is_get_ticket_d8)                                          AS is_get_ticket_d8          --领劵例子数D8
          , SUM(is_get_ticket)                                             AS is_get_ticket             --领劵例子数
          , SUM(is_get_ticket_order_d4)                                    AS is_get_ticket_order_d4    --领劵成单数D4
          , SUM(is_get_ticket_order_d8)                                    AS is_get_ticket_order_d8    --领劵成单数D8
          , SUM(is_get_ticket_order)                                       AS is_get_ticket_order       --领劵成单数
          , SUM(olduser_num)                                               AS olduser_num               --重复例子数
          , SUM(olduser_num30)                                             AS olduser_num30             --30天重复例子数
          , SUM(ifcome0)                                                   AS ifcome0_cnt                   --导学课到课数
          , SUM(ifok0)                                                     AS ifok0_cnt                     --导学课完课数
          , SUM(ifcome1)                                                   AS ifcome1_cnt                   --D1到课数
          , SUM(ifok1)                                                     AS ifok1_cnt                     --D1完课数
          , SUM(ifcome2)                                                   AS ifcome2_cnt                   --D2到课数
          , SUM(ifok2)                                                     AS ifok2_cnt                     --D2完课数
          , SUM(ifcome3)                                                   AS ifcome3_cnt                   --D3到课数
          , SUM(ifok3)                                                     AS ifok3_cnt                     --D3完课数
          , SUM(ifcome4)                                                   AS ifcome4_cnt                   --D4到课数
          , SUM(ifok4)                                                     AS ifok4_cnt                     --D4完课数
          , SUM(D1_homework)                                               AS D1_homework_cnt               --D1作业数
          , SUM(D2_homework)                                               AS D2_homework_cnt               --D2作业数
          , SUM(D3_homework)                                               AS D3_homework_cnt               --D3作业数
          , SUM(D4_homework)                                               AS D4_homework_cnt               --D4作业数
          , SUM(interest_num)                                              AS interest_num              --兴趣度例子数
          , SUM(influence_num)                                             AS influence_num             --影响度例子数
          , SUM(sex_num)                                                   AS sex_num                   --女性例子数
          , SUM(age_num)                                                   AS age_num                   -- 45岁以上例子数
          , SUM(city_num)                                                  AS city_num                  --二线及以上城市例子数
     FROM mid
     GROUP BY SUBSTR(goods_name, 2, 7)
            , cat
            , ad_department
            , link_type_v2
            , platform_name
            , pos
            , pos_1
            , app_name                                                         --app—name
            , ai_type
            , sales_sop_type
            , d4_coupon_type
            , add_way
            , wx_type
            , if_sz
            , mobile_type
            , is_repeat
         GROUPING SETS (
              (SUBSTR(goods_name, 2, 7), cat)                                       --0011111111111111 16383
            , (SUBSTR(goods_name, 2, 7), cat, ad_department)                        --0001111111111111 8191
            , ( SUBSTR(goods_name, 2, 7), cat, ad_department, pos_1)                --0001110111111111 7679
            , ( SUBSTR(goods_name, 2, 7), cat, ad_department, pos_1,if_sz)          --0001110111111011 7675
            , ( SUBSTR(goods_name, 2, 7), cat, app_name)                            --0011111011111111 16127
            , ( SUBSTR(goods_name, 2, 7), cat, ad_department, app_name)             --0001111011111111 7935
            , ( SUBSTR(goods_name, 2, 7), cat, ad_department, pos_1, app_name)      --0001110011111111 7423
            , ( SUBSTR(goods_name, 2, 7), cat, link_type_v2)                        --0010111111111111 12287
            , ( SUBSTR(goods_name, 2, 7), cat, ai_type)                             --0011111101111111 16255
            , ( SUBSTR(goods_name, 2, 7), cat, ai_type, sales_sop_type)             --0011111100111111 16191
            , ( SUBSTR(goods_name, 2, 7), cat, d4_coupon_type)                      --0011111111011111 16351
            , ( SUBSTR(goods_name, 2, 7), cat, add_way)                             --0011111111101111 16367
            , ( SUBSTR(goods_name, 2, 7), cat, wx_type)                             --0011111111110111 16375
            , ( SUBSTR(goods_name, 2, 7), cat, ad_department,link_type_v2,pos_1 )   --0000110111111111 3583
            , ( SUBSTR(goods_name, 2, 7), cat, ad_department, pos_1, d4_coupon_type)--0001110111011111 7647
            , ( SUBSTR(goods_name, 2, 7), cat, ad_department, pos_1, add_way)       --0001110111101111 7663
            , ( SUBSTR(goods_name, 2, 7), cat, ad_department, pos_1, wx_type)       --0001110111110111 7671
            , ( SUBSTR(goods_name, 2, 7), cat, mobile_type)                         --0011111111111101 16381
            , ( SUBSTR(goods_name, 2, 7), cat, ai_type,mobile_type)                 --0011111101111101 16253
            , ( SUBSTR(goods_name, 2, 7), cat, is_repeat)                           --0011111111111110 16382
         )
    )
;

INSERT OVERWRITE TABLE app.app_goods_analysis_frame PARTITION (dt = '${datebuf}')
SELECT d_date
     , goods_name
     , grouptype
     , CASE
           WHEN grouptype = '1_期次x品类' THEN '1_整体'
           WHEN grouptype = '2_期次x品类x投放部门' THEN '2_投放部门'
           WHEN grouptype = '3_期次x品类x投放部门x版位1' THEN '3_渠道'
           WHEN grouptype = '4_期次x品类x投放部门x版位1x是否深转' THEN '4_渠道_深转'
           WHEN grouptype = '5_期次x品类xapp_name' THEN '5_整体_流量来源'
           WHEN grouptype = '6_期次x品类x投放部门xapp_name' THEN '6_投放部门_流量来源'
           WHEN grouptype = '7_期次x品类x投放部门x版位1xapp_name' THEN '7_渠道_流量来源'
           WHEN grouptype = '8_期次x品类x链路类型' THEN '8_整体_链路'
           WHEN grouptype = '9_期次x品类xAI&人工' THEN '9_整体_销售'
           WHEN grouptype = '10_期次x品类xAI&人工xSOP' THEN '10_整体_SOP'
           WHEN grouptype = '11_期次x品类x劵类型' THEN '11_整体_劵'
           WHEN grouptype = '12_期次x品类x加微方式' THEN '12_整体_加微方式'
           WHEN grouptype = '13_期次x品类x加微状态' THEN '13_整体_加微状态'
           WHEN grouptype = '14_期次x品类x投放部门x版位1x链路类型' THEN '14_渠道_链路'
           WHEN grouptype = '15_期次x品类x投放部门x版位1x劵类型' THEN '15_渠道_券类型'
           WHEN grouptype = '16_期次x品类x投放部门x版位1x加微方式' THEN '16_渠道_加微方式'
           WHEN grouptype = '17_期次x品类x投放部门x版位1x加微状态' THEN '17_渠道_加微状态'
           WHEN grouptype = '18_期次x品类x手机类型' THEN '18_手机类型'
           WHEN grouptype = '19_期次x品类xAI&人工x手机类型' THEN '19_销售_手机类型'
           WHEN grouptype = '20_期次x品类x是否重复例子' THEN '20_整体_重复例子'
           ELSE grouptype
    END AS grouptype2
     , cat
     , ad_department
     , link_type_v2
     , platform_name
     , pos
     , pos_1
     , app_name
     , ai_type
     , sales_sop_type
     , d4_coupon_type
     , add_way
     , wx_type
     , if_sz
     , mobile_type
     , is_repeat
     , cost_real
     , user_num
     , cac
     , roi_D4
     , roi_D8
     , roi
     , conv_rate_d4
     , conv_rate_d8
     , conv_rate
     , wx_rate_d4
     , wx_rate_d8
     , wx_rate
     , wx_active_rate_d4
     , wx_active_rate_d8
     , wx_active_rate
     , collect_rate_d4
     , collect_rate_d8
     , collect_rate
     , collect_active_rate_d4
     , collect_active_rate_d8
     , collect_active_rate
     , is_get_ticket_rate_d4
     , is_get_ticket_rate_d8
     , is_get_ticket_rate
     , is_get_ticket_cov_rate_d4
     , is_get_ticket_cov_rate_d8
     , is_get_ticket_cov_rate
     , m_olduv_rate
     , m_olduv_rate30
     , ifcome0_rate
     , ifok0_rate
     , ifcome1_rate
     , ifok1_rate
     , ifcome2_rate
     , ifok2_rate
     , ifcome3_rate
     , ifok3_rate
     , ifcome4_rate
     , ifok4_rate
     , D1_homework
     , D2_homework
     , D3_homework
     , D4_homework
     , interest_rate
     , influence_rate
     , sex_rate
     , age_rate
     , city_rate
     , pay_sum_D4
     , pay_sum_D8
     , pay_sum
     , pay_num_d4
     , pay_num_d8
     , pay_num
     , wx_num_d4
     , wx_num_d8
     , wx_num
     , wx_active_num_d4
     , wx_active_num_d8
     , wx_active_num
     , collect_num_d4
     , collect_num_d8
     , collect_num
     , collect_active_num_d4
     , collect_active_num_d8
     , collect_active_num
     , is_get_ticket_d4
     , is_get_ticket_d8
     , is_get_ticket
     , is_get_ticket_order_d4
     , is_get_ticket_order_d8
     , is_get_ticket_order
     , olduser_num
     , olduser_num30
     , ifcome0_cnt
     , ifok0_cnt
     , ifcome1_cnt
     , ifok1_cnt
     , ifcome2_cnt
     , ifok2_cnt
     , ifcome3_cnt
     , ifok3_cnt
     , ifcome4_cnt
     , ifok4_cnt
     , D1_homework_cnt
     , D2_homework_cnt
     , D3_homework_cnt
     , D4_homework_cnt
     , interest_num
     , influence_num
     , sex_num
     , age_num
     , city_num
FROM r1
;




