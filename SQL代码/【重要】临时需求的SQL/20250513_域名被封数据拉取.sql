-- 获取受影响的用户数据
DROP TABLE temp.domain_banned_influence_20250513;
CREATE TABLE temp.domain_banned_influence_20250513 AS
SELECT c.member_id, c.goods_name
FROM (SELECT cc.id AS member_id
      FROM (SELECT customerexternaluserid
            FROM dw.lexue_message_all_platform a
            WHERE a.dt >= '2025-05-01'
              AND a.imbotid LIKE '1688%'
              AND a.c_platform IN ('juzi', 'wxb', 'qiwei')
              AND ((a.payload REGEXP 'm[1-9]\.xiaotanglexue\.com'
                AND a.timestamp_date <= '2025-05-09 18:25:00') OR
                   (a.payload RLIKE 'kt.ycfun.cn'
                       AND a.timestamp_date BETWEEN '2025-05-07 10:04:00' AND '2025-05-07 10:25:59')
                OR (a.payload RLIKE 'kt.ycfun.cn'
                    AND a.timestamp_date BETWEEN '2025-05-07 16:24:00' AND '2025-05-07 16:29:59')
                OR (a.payload RLIKE 'kt.ycfun.cn'
                    AND a.timestamp_date BETWEEN '2025-05-02 13:15:00' AND '2025-05-02 13:30:59')
                )
              AND roomwecomchatid = ''
            UNION ALL
            SELECT bb.userid AS customerexternaluserid
            FROM (SELECT chatid
                       , externaluserid
                       , roomwecomchatid
                       , roomtopic
                       , c_corpid
                       , timestamp_date
                       , customerexternaluserid
                  FROM dw.lexue_message_all_platform a
                  WHERE a.dt >= '2025-05-01'
                    AND a.imbotid LIKE '1688%'
                    AND a.c_platform IN ('juzi', 'wxb', 'qiwei')
                    AND ((a.payload REGEXP 'm[1-9]\.xiaotanglexue\.com'
                      AND a.timestamp_date >= '2025-05-09 18:25:00') OR
                         (a.payload RLIKE 'kt.ycfun.cn'
                             AND a.timestamp_date BETWEEN '2025-05-07 10:04:00' AND '2025-05-07 10:25:59')
                      OR (a.payload RLIKE 'kt.ycfun.cn'
                          AND a.timestamp_date BETWEEN '2025-05-07 16:24:00' AND '2025-05-07 16:29:00')
                      )
                    AND roomwecomchatid != '') aa
                     LEFT JOIN
                 ods.ods_crm_qw_group_member bb
                 ON aa.roomwecomchatid = bb.chat_id) bb
               LEFT JOIN ods.ods_xiaoe_member cc
                         ON bb.customerexternaluserid = cc.contact_ex_userid
      GROUP BY cc.id) b
         LEFT JOIN
     (SELECT * FROM dw.dws_sale_camping_user_day WHERE dt = '2025-05-12' AND SUBSTR(goods_name, 2, 6) >= '250424') c
     ON b.member_id = c.member_id
where c.member_id is not null;


-- 获取汇总级数据

SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8192;
SET mapreduce.reduce.memory.mb=8192;


-- 改用账户日CAC进行计算
CREATE TEMPORARY TABLE cost AS
    (SELECT cost_id
          , d_date
          , SUM(cost)      AS cost
          , SUM(cost_real) AS cost_real
     FROM da.da_course_daily_cost_by_adid
     WHERE dt = '2025-05-13'
     GROUP BY cost_id
            , d_date);



CREATE TEMPORARY TABLE users AS -- 20240914 本地推直播:直播一组,腾讯视频号直播付费流:直播二组,千川直播:直播三组
    (SELECT a.member_id
          , a.cat
          , a.ad_department
          , a.platform
          , a.platform_name
          , a.department
          , a.user_group
          , a.h5_id
          , a.pos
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
          , a.ifcollect
          , a.trade_state
          , a.member_status
          , a.sales_id
          , a.sales_name
          , a.ifbuy
          , a.first_pay_time
          , a.pay_num
          , a.pay_sum
          , a.pay_num_D4
          , a.pay_sum_D4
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
          , a.pay_num_D9
          , a.pay_sum_D9
          , a.pay_num_D14
          , a.pay_sum_D14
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
          , a.is_get_ticket
          , a.is_abroad
          , a.pay_num_D1
          , a.pay_sum_D1
          , a.pay_num_D2
          , a.pay_sum_D2
          , a.pay_num_D3
          , a.pay_sum_D3
          , a.pay_num_D10
          , a.pay_sum_D10
     FROM dws.dws_sale_camping_user_day a
     WHERE a.dt = '2025-05-13'
       AND TO_DATE(CONCAT('20', SUBSTR(a.goods_name, 2, 2), '-', SUBSTR(a.goods_name, 4, 2), '-',
                          SUBSTR(a.goods_name, 6, 2))) >= '2024-05-01'
       AND a.created_at >= '2024-05-01'
       --这里先注释掉 背景：20250403 发现业务方有 期次包含“测试”二字 但是数据是需要的
--        AND a.goods_name NOT LIKE '%测试%'
       AND (a.platform_name != '小糖私域' OR a.pos != '私域群活码') -- 20241113 剔除私域群活码
    );


CREATE TEMPORARY TABLE
    user_num AS
    (SELECT cost_id2
          , d_date
          , COUNT(*) num
     FROM users
     WHERE dt = '2025-05-13'
       AND member_status = 1
       AND trade_state IN ('SUCCESS', 'PREPARE')
       AND sales_id > 0
     -- and to_date(created_at) >= '2024-07-01'
     GROUP BY cost_id2
            , d_date);



CREATE TEMPORARY TABLE cac AS
    (SELECT a.cost_id
          , a.d_date
          , NVL(a.cost / b.num, 0)      AS cac
          , NVL(a.cost_real / b.num, 0) AS cac_real
     FROM cost a
              LEFT JOIN user_num b
                        ON a.cost_id = b.cost_id2
                            AND a.d_date = b.d_date);



CREATE TEMPORARY TABLE user_info AS
    ( -- 所有例子的投放属性&加微、问卷状态&购买正价课状态
        SELECT a.member_id
             , a.cat
             , a.ad_department
             , a.platform_name
             , a.h5_id
             , a.pos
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
             , a.cost_id2                                                                    AS cost_id -- 20240828新增账户粒度 20240914 使用转译后账户id避免误解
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
             -- 人为定义非标等渠道的消耗
             , COALESCE(a.cac, d.cac, 0)                                                     AS cac
             , COALESCE(a.cac_real, d.cac_real, 0)                                           AS cac_real
             , a.pay_num_D4
             , a.pay_sum_D4
             , a.pay_num_D5
             , a.pay_sum_D5
             , a.pay_num_D7
             , a.pay_sum_D7
             , a.pay_num_D8
             , a.pay_sum_D8
             , a.pay_num_D9
             , a.pay_sum_D9
             , a.pay_num_D14
             , a.pay_sum_D14
             , a.is_get_ticket
             , a.is_abroad
             , a.pay_num_D1
             , a.pay_sum_D1
             , a.pay_num_D2
             , a.pay_sum_D2
             , a.pay_num_D3
             , a.pay_sum_D3
             , a.pay_num_D6
             , a.pay_sum_D6
             , a.pay_num_D10
             , a.pay_sum_D10
        FROM users a
                 LEFT JOIN cac d -- 消耗数据
                           ON d.cost_id = a.cost_id2
                               AND d.d_date = a.d_date);


-- 25.04.14，新增重复用户选项，口径：太极和八段锦一起剃重。
CREATE TEMPORARY TABLE olduser AS
    (SELECT member_id AS oldid
          , goods_name
     FROM (SELECT member_id
                , goods_name
                , created_at
                , cat
                , LAG(created_at)
                      OVER (PARTITION BY member_id,IF(cat = '道门八段锦', '太极', cat) ORDER BY created_at ASC) AS lasttime
           FROM dw.dwd_xt_user
           WHERE dt = '2025-05-13'
             AND TO_DATE(created_at) <= '2025-05-13'
             AND member_status = 1
             AND trade_state IN ('SUCCESS', 'PREPARE')
             AND sales_id > 0) t
     WHERE lasttime IS NOT NULL
     GROUP BY member_id, goods_name);


CREATE TEMPORARY TABLE olduser30 AS
    (SELECT member_id AS oldid
          , goods_name
     FROM (SELECT member_id
                , goods_name
                , created_at
                , cat
                , UNIX_TIMESTAMP(created_at) -
                  UNIX_TIMESTAMP(LAG(created_at)
                                     OVER (PARTITION BY member_id,IF(cat = '道门八段锦', '太极', cat) ORDER BY created_at ASC)) AS timediff
           FROM dw.dwd_xt_user
           WHERE dt = '2025-05-13'
             AND TO_DATE(created_at) <= '2025-05-13'
             AND member_status = 1
             AND trade_state IN ('SUCCESS', 'PREPARE')
             AND sales_id > 0) t
     WHERE timediff <= 30 * 24 * 3600
     GROUP BY member_id, goods_name);



CREATE TEMPORARY TABLE mid AS
    ( -- 按期次+投放属性聚合用户
        SELECT TO_DATE(user_info.created_at)                                                      AS d_date
             , user_info.is_abroad
             , user_info.goods_name
             , user_info.cat
             , user_info.ad_department
             , user_info.platform_name
             , user_info.price
             , user_info.link_type_v2
             , user_info.mobile
             , user_info.pos
             , user_info.h5_id
             , CONCAT('id_', cost_id)                                                             AS cost_id
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac,
                      0))                                                                         AS cost
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, cac_real,
                      0))                                                                         AS cost_real
             , COUNT(user_info.member_id)                                                                   AS submit_num
             , COUNT(IF(trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, user_info.member_id, NULL)) AS payment_num
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, user_info.member_id,
                        NULL))                                                                    AS user_num           -- 例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4),user_info. member_id,
                        NULL))                                                                    AS wx_num             -- 加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND
                        wx_rel_status IN (2, 3, 4) AND wx_active = 1, user_info.member_id,
                        NULL))                                                                    AS wx_active_num      -- 主动加微uv
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1,
                        user_info.member_id,
                        NULL))                                                                    AS collect_num        -- 填问卷uv
             , COUNT(IF(
                member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND ifcollect = 1 AND
                collect_active = 1, user_info.member_id,
                NULL))                                                                            AS collect_active_num -- 主动问卷uv
             , COUNT(IF(
                member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND is_get_ticket = '2是',
                user_info.member_id,
                NULL))                                                                            AS get_ticket_num     -- 领券uv

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifbuy,
                      0))                                                                         AS pay_user_num       -- 购买正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND pay_num = 0.5,
                      ifbuy,
                      0))                                                                         AS pay999_user_num    -- 购买999正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND pay_num = 1,
                      ifbuy,
                      0))                                                                         AS pay1980_user_num   -- 购买1980正价课uv
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num,
                      0))                                                                         AS pay_num            -- 正价课订单数
             , SUM(IF(
                member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0 AND is_get_ticket = '2是',
                pay_num,
                0))                                                                               AS get_ticket_pay_num -- 领券订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum,
                      0))                                                                         AS pay_sum            -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D4,
                      0))                                                                         AS pay_num_D4         -- 正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D4,
                      0))                                                                         AS pay_sum_D4         -- 正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D5,
                      0))                                                                         AS pay_num_D5         -- D5正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D5,
                      0))                                                                         AS pay_sum_D5         -- D5正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D7,
                      0))                                                                         AS pay_num_D7         -- D7正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D7,
                      0))                                                                         AS pay_sum_D7         -- D7正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D8,
                      0))                                                                         AS pay_num_D8         -- D8正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D8,
                      0))                                                                         AS pay_sum_D8         -- D8正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D9,
                      0))                                                                         AS pay_num_D9         -- D9正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D9,
                      0))                                                                         AS pay_sum_D9         -- D9正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D14,
                      0))                                                                         AS pay_num_D14        -- D14正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D14,
                      0))                                                                         AS pay_sum_D14        -- D14正价课GMV

             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome0,
                      0))                                                                         AS ifcome0            -- 导学课到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok0,
                      0))                                                                         AS ifok0              -- 导学课完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome1,
                      0))                                                                         AS ifcome1            -- D1到课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok1,
                      0))                                                                         AS ifok1              -- D1完课
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome2,
                      0))                                                                         AS ifcome2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok2,
                      0))                                                                         AS ifok2
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome3,
                      0))                                                                         AS ifcome3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok3,
                      0))                                                                         AS ifok3
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome4,
                      0))                                                                         AS ifcome4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok4,
                      0))                                                                         AS ifok4
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifcome5,
                      0))                                                                         AS ifcome5
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, ifok5,
                      0))                                                                         AS ifok5

             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, olduser.oldid,
                        NULL))                                                                    AS olduser_num        -- 老用户例子数
             , COUNT(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, olduser30.oldid,
                        NULL))                                                                    AS olduser_num30      -- 老用户例子数30
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D3,
                      0))                                                                         AS pay_num_D3         -- D3正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D3,
                      0))                                                                         AS pay_sum_D3         -- D3正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D6,
                      0))                                                                         AS pay_num_D6         -- D6正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D6,
                      0))                                                                         AS pay_sum_D6         -- D6正价课GMV
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_num_D10,
                      0))                                                                         AS pay_num_D10        -- D10正价课订单数
             , SUM(IF(member_status = 1 AND trade_state IN ('SUCCESS', 'PREPARE') AND sales_id > 0, pay_sum_D10,
                      0))                                                                         AS pay_sum_D10        -- D10正价课GMV
        FROM user_info
                 LEFT JOIN olduser
                           ON user_info.member_id = olduser.oldid AND user_info.goods_name = olduser.goods_name
                 LEFT JOIN olduser30
                           ON user_info.member_id = olduser30.oldid AND user_info.goods_name = olduser30.goods_name
                 LEFT JOIN temp.domain_banned_influence_20250513 do
                           ON user_info.member_id = do.member_id AND user_info.goods_name = do.goods_name
        WHERE do.member_id IS  NULL
        GROUP BY TO_DATE(user_info.created_at)
               , user_info.is_abroad
               , user_info.goods_name
               , user_info.cat
               , user_info.ad_department
               , user_info.platform_name
               , user_info.price
               , user_info.link_type_v2
               , user_info.mobile
               , user_info.pos
               , user_info.h5_id
               , CONCAT('id_', cost_id));



CREATE  TABLE temp.temp_20250514 AS
    (SELECT '2025-05-13'                                                AS d_date
          , is_abroad
          , goods_name
          , CASE GROUPING__ID
                WHEN 255 THEN '1_海内外x期次x品类'
                WHEN 127 THEN '2_海内外x期次x品类X投放部门'
                WHEN 63 THEN '3_海内外x期次x品类x投放部门x渠道'
                WHEN 31 THEN '4_海内外x期次x品类x投放部门x渠道x版位'
                WHEN 15 THEN '5_海内外x期次x品类x投放部门x渠道x版位xh5_id'
                WHEN 247 THEN '6_海内外x期次x品类x价格'
                WHEN 23 THEN '7_海内外x期次x品类x投放部门x渠道x版位x价格'
                WHEN 19 THEN '8_海内外x期次x品类x投放部门x渠道x版位x价格x新链路'
                WHEN 17 THEN '9_海内外x期次x品类x投放部门x渠道x版位x价格x新链路x手机号'
                WHEN 16 THEN '10_海内外x期次x品类x投放部门x渠道x版位x价格x新链路x手机号x账户'
                WHEN 0 THEN '11_海内外x期次x品类x投放部门x渠道x版位x价格x新链路x手机号x账户xh5_id'
            END                                                         AS grouptype
          , NVL(cat, 'ALL-汇总')                                        AS cat           --20241125新增品类
          , NVL(ad_department, 'ALL-汇总')                              AS ad_department
          , NVL(platform_name, 'ALL-汇总')                              AS platform_name
          , NVL(pos, 'ALL-汇总')                                        AS pos
          , NVL(h5_id, 'ALL-汇总')                                      AS h5_id
          , NVL(price, 'ALL-汇总')                                      AS price
          , NVL(link_type_v2, 'ALL-汇总')                               AS link_type_v2
          , NVL(mobile, 'ALL-汇总')                                     AS mobile
          , NVL(cost_id, 'ALL-汇总')                                    AS cost_id
          , SUM(cost)                                                   AS cost
          , SUM(cost_real)                                              AS cost_real
          , SUM(submit_num)                                             AS submit_num
          , SUM(payment_num)                                            AS payment_num
          , SUM(user_num)                                               AS user_num
          , SUM(wx_num)                                                 AS wx_num
          , SUM(collect_num)                                            AS collect_num
          , SUM(get_ticket_num)                                         AS get_ticket_num
          , SUM(pay_num_D3)                                             AS pay_num_D3
          , SUM(pay_sum_D3)                                             AS pay_sum_D3
          , SUM(pay_num_D4)                                             AS pay_num_D4
          , SUM(pay_sum_D4)                                             AS pay_sum_D4
          , NVL(SUM(pay_sum_D4) / SUM(cost_real), 0)                    AS roi_D4
          , SUM(pay_num_D5)                                             AS pay_num_D5
          , SUM(pay_sum_D5)                                             AS pay_sum_D5
          , SUM(pay_num_D6)                                             AS pay_num_D6
          , SUM(pay_sum_D6)                                             AS pay_sum_D6
          , SUM(pay_num_D7)                                             AS pay_num_D7
          , SUM(pay_sum_D7)                                             AS pay_sum_D7
          , SUM(pay_num_D8)                                             AS pay_num_D8
          , SUM(pay_sum_D8)                                             AS pay_sum_D8
          , SUM(pay_num_D9)                                             AS pay_num_D9
          , SUM(pay_sum_D9)                                             AS pay_sum_D9
          , SUM(pay_num_D10)                                            AS pay_num_D10
          , SUM(pay_sum_D10)                                            AS pay_sum_D10
          , SUM(pay_num_D14)                                            AS pay_num_D14
          , SUM(pay_sum_D14)                                            AS pay_sum_D14
          , SUM(pay_user_num)                                           AS pay_user_num
          , SUM(pay999_user_num)                                        AS pay999_user_num
          , SUM(pay1980_user_num)                                       AS pay1980_user_num
          , SUM(pay_num)                                                AS pay_num
          , SUM(pay_sum)                                                AS pay_sum
          , NVL(SUM(pay_sum_D3) / SUM(cost_real), 0)                    AS roi_D3
          , NVL(SUM(pay_sum_D5) / SUM(cost_real), 0)                    AS roi_D5
          , NVL(SUM(pay_sum_D6) / SUM(cost_real), 0)                    AS roi_D6

          , NVL(SUM(pay_sum_D7) / SUM(cost_real), 0)                    AS roi_D7
          , NVL(SUM(pay_sum_D8) / SUM(cost_real), 0)                    AS roi_D8
          , NVL(SUM(pay_sum_D9) / SUM(cost_real), 0)                    AS roi_D9

          , NVL(SUM(pay_sum_D10) / SUM(cost_real), 0)                   AS roi_D10
          , NVL(SUM(pay_sum_D14) / SUM(cost_real), 0)                   AS roi_D14
          , NVL(SUM(pay_sum) / SUM(cost_real), 0)                       AS roi
          , NVL(SUM(pay_num) / SUM(user_num) * 100, 0)                  AS conv_rate
          , NVL(SUM(cost_real) / SUM(user_num), 0)                      AS cac
          , NVL(SUM(wx_num) / SUM(payment_num) * 100, 0)                AS wx_rate
          , NVL(SUM(wx_active_num) / SUM(payment_num) * 100, 0)         AS wx_active_rate
          , NVL(SUM(collect_num) / SUM(user_num) * 100, 0)              AS collect_rate
          , NVL(SUM(collect_active_num) / SUM(user_num) * 100, 0)       AS collect_active_rate
          , NVL(SUM(get_ticket_num) / SUM(user_num) * 100, 0)           AS get_ticket_rate
          , NVL(SUM(get_ticket_pay_num) / SUM(get_ticket_num) * 100, 0) AS get_ticket_conv_rate
          , NVL(SUM(ifcome0) / SUM(user_num) * 100, 0)                  AS ifcome0_rate
          , NVL(SUM(ifok0) / SUM(user_num) * 100, 0)                    AS ifok0_rate
          , NVL(SUM(ifcome1) / SUM(user_num) * 100, 0)                  AS ifcome1_rate
          , NVL(SUM(ifok1) / SUM(user_num) * 100, 0)                    AS ifok1_rate
          , NVL(SUM(ifcome2) / SUM(user_num) * 100, 0)                  AS ifcome2_rate
          , NVL(SUM(ifok2) / SUM(user_num) * 100, 0)                    AS ifok2_rate
          , NVL(SUM(ifcome3) / SUM(user_num) * 100, 0)                  AS ifcome3_rate
          , NVL(SUM(ifok3) / SUM(user_num) * 100, 0)                    AS ifok3_rate
          , NVL(SUM(ifcome4) / SUM(user_num) * 100, 0)                  AS ifcome4_rate
          , NVL(SUM(ifok4) / SUM(user_num) * 100, 0)                    AS ifok4_rate
          , NVL(SUM(ifcome5) / SUM(user_num) * 100, 0)                  AS ifcome5_rate
          , NVL(SUM(ifok5) / SUM(user_num) * 100, 0)                    AS ifok5_rate
          , SUM(wx_active_num)                                          AS wx_active_num
          , SUM(collect_active_num)                                     AS collect_active_num
          , SUM(ifcome0)                                                AS ifcome0
          , SUM(ifok0)                                                  AS ifok0
          , SUM(ifcome1)                                                AS ifcome1
          , SUM(ifok1)                                                  AS ifok1
          , SUM(ifcome2)                                                AS ifcome2
          , SUM(ifok2)                                                  AS ifok2
          , SUM(ifcome3)                                                AS ifcome3
          , SUM(ifok3)                                                  AS ifok3
          , SUM(ifcome4)                                                AS ifcome4
          , SUM(ifok4)                                                  AS ifok4
          , SUM(ifcome5)                                                AS ifcome5
          , SUM(ifok5)                                                  AS ifok5
          , NVL(SUM(olduser_num) / SUM(user_num) * 100, 0)              AS m_olduv_rate-- 老用户例子占比
          , NVL(SUM(olduser_num30) / SUM(user_num) * 100, 0)            AS m_olduv_rate30-- 老用户例子占比30
     FROM mid
     GROUP BY is_abroad
            , goods_name
            , cat
            , ad_department
            , platform_name
            , pos
            , h5_id
            , price
            , link_type_v2
            , mobile
            , cost_id
         GROUPING SETS (
            (is_abroad, goods_name, cat)                                                           -- 00011111111
            , (is_abroad, goods_name, cat, ad_department)                                          -- 00001111111
            , (is_abroad, goods_name, cat, ad_department, platform_name)                           -- 00000111111
            , (is_abroad, goods_name, cat, ad_department, platform_name, pos)                      -- 00000011111
            , (is_abroad, goods_name, cat, ad_department, platform_name, pos, h5_id)               -- 00000001111
            , (is_abroad, goods_name, cat, price)                                                  -- 00011110111
            , (is_abroad, goods_name, cat, ad_department, platform_name, pos, price)               -- 00000010111
            , (is_abroad, goods_name, cat, ad_department, platform_name, pos, price, link_type_v2) -- 00000010011
            , (is_abroad, goods_name, cat, ad_department, platform_name, pos, price, link_type_v2
            , mobile)                                                                              -- 00000010001
            , (is_abroad, goods_name, cat, ad_department, platform_name, pos, price, link_type_v2, mobile
            , cost_id)                                                                             -- 00000010000
            , (is_abroad, goods_name, cat, ad_department, platform_name, pos, price, link_type_v2, mobile
            , cost_id, h5_id)                                                                      -- 00000000000
         ));

select * From temp.temp_20250514 where substr(goods_name,2,6) >= '250422';