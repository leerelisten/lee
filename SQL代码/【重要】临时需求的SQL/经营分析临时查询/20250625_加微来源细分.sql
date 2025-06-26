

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

DROP TABLE IF EXISTS result_v1;
CREATE TEMPORARY TABLE result_v1 AS
SELECT member_id
     , goods_name
     , unionid
     , sales_id
     , wx_rel_status
     , NVL(c.add_way, '未知来源') AS add_way
FROM (
         SELECT member_id
              , goods_name
              , unionid
              , sales_id
              , wx_rel_status
         FROM dws.dws_sale_camping_user_day
         WHERE dt = '2025-06-24'
           AND member_status = 1
           AND trade_state IN ('SUCCESS', 'PREPARE')
           AND sales_id > 0
           AND goods_name RLIKE '武当秘传太极养生功•5天训练营'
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
GROUP BY member_id
       , goods_name
       , unionid
       , sales_id
       , wx_rel_status
       , c.add_way
;


--加微来源细分
SELECT a.goods_period
     , a.add_way
     , ROUND(a.cnt / b.all_cnt, 2) AS rate
FROM (
         SELECT SUBSTR(goods_name, 2, 7) AS goods_period
              , add_way
              , COUNT(member_id)         AS cnt
         FROM result_v1
         WHERE SUBSTR(goods_name, 2, 6) >= '250601'
         GROUP BY SUBSTR(goods_name, 2, 7)
                , add_way
     ) a
         LEFT JOIN
     (
         SELECT SUBSTR(goods_name, 2, 7) AS goods_period
              , COUNT(member_id)         AS all_cnt
         FROM result_v1
         WHERE SUBSTR(goods_name, 2, 6) >= '250601'
         GROUP BY SUBSTR(goods_name, 2, 7)
     ) b
     ON a.goods_period = b.goods_period

;


-- 加微类型细分
SELECT a.goods_period
     , a.wx_type
     , ROUND(a.cnt / b.all_cnt, 2) AS rate
FROM (
         SELECT SUBSTR(goods_name, 2, 7) AS goods_period
              , CASE
                    WHEN wx_rel_status = 2 THEN '添加微信'
                    WHEN wx_rel_status = 3 THEN '用户单删'
                    WHEN wx_rel_status = 4 THEN '销售单删'
             END                         AS wx_type
              , COUNT(member_id)         AS cnt
         FROM result_v1
         WHERE SUBSTR(goods_name, 2, 6) >= '250601'
           AND wx_rel_status IN (2, 3, 4)
         GROUP BY SUBSTR(goods_name, 2, 7)
                , CASE
                      WHEN wx_rel_status = 2 THEN '双向好友'
                      WHEN wx_rel_status = 3 THEN '用户单删'
                      WHEN wx_rel_status = 4 THEN '销售单删'
             END
     ) a
         LEFT JOIN
     (
         SELECT SUBSTR(goods_name, 2, 7) AS goods_period
              , COUNT(member_id)         AS all_cnt
         FROM result_v1
         WHERE SUBSTR(goods_name, 2, 6) >= '250601'
           AND wx_rel_status IN (2, 3, 4)
         GROUP BY SUBSTR(goods_name, 2, 7)
     ) b
     ON a.goods_period = b.goods_period
;
