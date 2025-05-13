CREATE TEMPORARY TABLE temp.domain_banned_influence AS
SELECT c.member_id, c.goods_name
FROM (SELECT cc.id AS member_id
      FROM (SELECT customerexternaluserid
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
     (SELECT * FROM dw.dws_sale_camping_user_day WHERE dt = '2025-05-12' AND SUBSTR(goods_name, 2, 6) >= '250502') c
     ON b.member_id = c.member_id;

select goods_name,count(1) from temp.domain_banned_influence where member_id is not null GROUP BY  goods_name;

create TABLE temp.domain_banned_influence_20250513 as select * From temp.domain_banned_influence where member_id is not null;