refresh catalog wuhan_hive;

SELECT b.goods_name AS `期次名称`
     , CASE a.event_id
           WHEN 'e_dadan_course_notify_sw' THEN '课前通知页面曝光数'
           WHEN 'e_dadan_course_notify_ck' THEN '绑定手机号数'
    END             AS `事件名称`
     , a.show_cnt   AS `触发次数`
FROM (SELECT special_id, event_id, COUNT(DISTINCT platform_id) AS show_cnt
      FROM wuhan_hive.dwd.dwd_lexue_log_parsed_detail
      WHERE event_id IN (
                         'e_dadan_course_notify_sw',
                         'e_dadan_course_notify_ck'
          )
        AND env IN (
                    'production', 'release'
          )
      GROUP BY special_id, event_id) a
         LEFT JOIN
     mysql_tdlive.tdlive.xiaoe_special b
     ON a.special_id = b.xe_id;