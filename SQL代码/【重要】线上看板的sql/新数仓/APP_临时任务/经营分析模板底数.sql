CREATE TABLE IF NOT EXISTS app.app_goods_analysis_frame
(
    d_date                    STRING COMMENT '日期',
    goods_name                STRING COMMENT '商品期次',
    grouptype                 STRING COMMENT '分组类型',
    cat                       STRING COMMENT '品类"',
    ad_department             STRING COMMENT '投放部门',
    link_type_v2              string COMMENT '链路类型(新)',
    platform_name             STRING COMMENT '平台名称',
    pos                       STRING COMMENT '版位',
    pos_1                     STRING COMMENT '版位1',
    h5_id                     STRING COMMENT 'H5ID',
    app_name                  STRING COMMENT '流量APP',
    ai_type                   STRING COMMENT 'AI类型 AI/人工',
    sales_sop_type            STRING COMMENT '销售SOP类型 A/B/其他',
    d4_coupon_type            string COMMENT '劵类型',
    add_way                   string COMMENT '添加客户来源',
    wx_type                   string COMMENT '加微方式',
    cost_real                 DECIMAL(18, 4) COMMENT '实际消耗金额',
    user_num                  BIGINT COMMENT '例子数量',
    cac                       DECIMAL(18, 4) COMMENT 'cac',
    roi_D4                    DECIMAL(18, 4) COMMENT 'D4ROI',
    roi_D8                    DECIMAL(18, 4) COMMENT 'D8ROI',
    roi                       DECIMAL(18, 4) COMMENT 'ROI',
    pay_sum_D4                DECIMAL(18, 4) COMMENT 'D4gmv',
    pay_sum_D8                DECIMAL(18, 4) COMMENT 'D8GMV',
    pay_sum                   DECIMAL(18, 4) COMMENT '总GMV',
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
    D1_homework               int COMMENT 'D1是否交作业',
    D2_homework               int COMMENT 'D2是否交作业',
    D3_homework               int COMMENT 'D3是否交作业',
    D4_homework               int COMMENT 'D4是否交作业',
    interest_rate             DECIMAL(10, 2) COMMENT '太极兴趣度(%)',
    influence_rate            DECIMAL(10, 2) COMMENT '太极紧迫度(%)',
    sex_rate                  DECIMAL(10, 2) COMMENT '太极女性占比(%)',
    age_rate                  DECIMAL(10, 2) COMMENT '太极45+年龄占比(%)',
    city_rate                 DECIMAL(10, 2) COMMENT '太极二线+城市占比(%)'
)
    COMMENT '经营分析底表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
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
          , d.pos_1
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
          , a.ad_department
          , a.is_old_user
          , a.is_old_user_30
          , a.is_get_ticket
--           , if(a.is_get_ticket = '2是',b.pay_user_num_d4,0) as is_get_ticket_order --领劵d4成单数
          , a.D4_all_homework
          , a.D7_all_homework
          , a.app_name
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
             , COALESCE(a.cac, d.cac, 0)                                             AS cac
             , COALESCE(a.cac_real, d.cac_real, 0)                                   AS cac_real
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
        where a.goods_name rlike '武当秘传太极养生功•5天训练营'
    )
;


-- SELECT
--  count(*) --2355034
-- FROM user_info
-- ;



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
    )
;


DROP TABLE IF EXISTS r1;
CREATE TEMPORARY TABLE r1 AS
    (SELECT '${datebuf}'                                                   AS d_date
          , SUBSTR(goods_name, 2, 7)                                       AS goods_name
          , CASE
                WHEN GROUPING__ID = 2047  THEN '1_期次x品类'
                WHEN GROUPING__ID = 1023  THEN '2_期次x品类x投放部门'
                WHEN GROUPING__ID = 959   THEN '3_期次x品类x投放部门x版位1'
                WHEN GROUPING__ID = 2015  THEN '4_期次x品类xapp_name'
                WHEN GROUPING__ID = 991   THEN '5_期次x品类x投放部门xapp_name'
                WHEN GROUPING__ID = 927   THEN '6_期次x品类x投放部门x版位1xapp_name'
                WHEN GROUPING__ID = 1535  THEN '7_期次x品类x链路类型'
                WHEN GROUPING__ID = 2031  THEN '8_期次x品类xAI&人工'
                WHEN GROUPING__ID = 2023  THEN '9_期次x品类xAI&人工xSOP'
                WHEN GROUPING__ID = 2043  THEN '10_期次x品类x劵类型'
                WHEN GROUPING__ID = 2045  THEN '11_期次x品类x添加客户来源'
                WHEN GROUPING__ID = 2046  THEN '12_期次x品类x加微方式'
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
          , SUM(cost_real)                                                 AS cost_real
          , SUM(user_num)                                                  AS user_num
          , NVL(SUM(cost_real) / SUM(user_num), 0)                         AS cac
          , NVL(SUM(pay_sum_D4) / SUM(cost_real), 0)                       AS roi_D4
          , NVL(SUM(pay_sum_D8) / SUM(cost_real), 0)                       AS roi_D8
          , NVL(SUM(pay_sum) / SUM(cost_real), 0)                          AS roi
          , SUM(pay_sum_D4)                                                AS pay_sum_D4
          , SUM(pay_sum_D8)                                                AS pay_sum_D8
          , SUM(pay_sum)                                                   AS pay_sum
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
          , NVL(SUM(is_get_ticket_order_d4) / SUM(is_get_ticket) * 100, 0) AS is_get_ticket_cov_rate_d4 --领劵转化率
          , NVL(SUM(is_get_ticket_order_d8) / SUM(is_get_ticket) * 100, 0) AS is_get_ticket_cov_rate_d8 --领劵转化率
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
         GROUPING SETS (
            (SUBSTR(goods_name, 2, 7), cat)                                   --0011111111111 2047
            , (SUBSTR(goods_name, 2, 7), cat, ad_department)                    --0001111111111 1023
            , ( SUBSTR(goods_name, 2, 7), cat, ad_department, pos_1)            --0001110111111 959
            , ( SUBSTR(goods_name, 2, 7), cat, app_name)                        --0011111011111 2015
            , ( SUBSTR(goods_name, 2, 7), cat, ad_department, app_name)         --0001111011111 991
            , ( SUBSTR(goods_name, 2, 7), cat, ad_department, pos_1, app_name)  --0001110011111 927
            , ( SUBSTR(goods_name, 2, 7), cat, link_type_v2)                    --0010111111111 1535
            , ( SUBSTR(goods_name, 2, 7), cat, ai_type)                         --0011111101111 2031
            , ( SUBSTR(goods_name, 2, 7), cat, ai_type, sales_sop_type)         --0011111100111 2023
            , ( SUBSTR(goods_name, 2, 7), cat, d4_coupon_type)                  --0011111111011 2043
            , ( SUBSTR(goods_name, 2, 7), cat, add_way)                         --0011111111101 2045
            , ( SUBSTR(goods_name, 2, 7), cat, wx_type)                         --0011111111110 2046

         )
    )
;

INSERT OVERWRITE TABLE app.app_goods_analysis_frame PARTITION (dt = '${datebuf}')
SELECT
     d_date
     ,goods_name
     ,grouptype
     ,cat
     ,ad_department
     ,link_type_v2
     ,platform_name
     ,pos
     ,pos_1
     ,app_name
     ,ai_type
     ,sales_sop_type
     ,d4_coupon_type
     ,add_way
     ,wx_type
     ,cost_real
     ,user_num
     ,cac
     ,roi_D4
     ,roi_D8
     ,roi
     ,pay_sum_D4
     ,pay_sum_D8
     ,pay_sum
     ,conv_rate_d4
     ,conv_rate_d8
     ,conv_rate
     ,wx_rate_d4
     ,wx_rate_d8
     ,wx_rate
     ,wx_active_rate_d4
     ,wx_active_rate_d8
     ,wx_active_rate
     ,collect_rate_d4
     ,collect_rate_d8
     ,collect_rate
     ,collect_active_rate_d4
     ,collect_active_rate_d8
     ,collect_active_rate
     ,is_get_ticket_rate_d4
     ,is_get_ticket_rate_d8
     ,is_get_ticket_rate
     ,is_get_ticket_cov_rate_d4
     ,is_get_ticket_cov_rate_d8
     ,is_get_ticket_cov_rate
     ,m_olduv_rate
     ,m_olduv_rate30
     ,ifcome0_rate
     ,ifok0_rate
     ,ifcome1_rate
     ,ifok1_rate
     ,ifcome2_rate
     ,ifok2_rate
     ,ifcome3_rate
     ,ifok3_rate
     ,ifcome4_rate
     ,ifok4_rate
     ,D1_homework
     ,D2_homework
     ,D3_homework
     ,D4_homework
     ,interest_rate
     ,influence_rate
     ,sex_rate
     ,age_rate
     ,city_rate
FROM r1
;




