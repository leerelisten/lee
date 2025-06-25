CREATE TABLE IF NOT EXISTS dwd.dwd_place_order_added_wx
(
    place_order_id bigint COMMENT '主键ID',
    member_id      bigint COMMENT 'member_id',
    special_id     string COMMENT '期次ID',
    created_at     timestamp COMMENT '创建时间',
    unionid        string COMMENT '客户union_id',
    corp_userid    string COMMENT '销售企微user_id',
    wx_rel_status  int COMMENT '微信状态',
    wx_add_time    timestamp COMMENT '加微时间'
)
    COMMENT 'DWD层训练营加微表' STORED AS ORC;


DROP TABLE IF EXISTS change_sales;
CREATE TEMPORARY TABLE change_sales AS
SELECT a.ex_unionid
     --, a.sales_id
     , a.special_id
     , MIN(b.created_at) AS created_at
FROM (SELECT ex_unionid, member_id, special_id, sales_id FROM dw.dws_place_order_firstsale) a
         LEFT JOIN
     ods.ods_place_sales c
     ON a.sales_id = c.id
         LEFT JOIN
     (SELECT *
      FROM ods.ods_place_contact
      WHERE ex_unionid IS NOT NULL
        AND ex_unionid <> '') b
     ON a.ex_unionid = b.ex_unionid
         AND c.corp_userid = b.userid
GROUP BY a.ex_unionid
       --, a.sales_id
       , a.special_id;

DROP TABLE IF EXISTS place_order;
CREATE TEMPORARY TABLE place_order AS
SELECT od.id AS place_order_id
     , od.member_id
     , od.special_id
     , pm.unionid
     , ps.corp_userid
     , od.created_at
     , od.wx_rel_status
FROM ods.ods_place_order od
         LEFT JOIN
     ods.ods_place_member pm
     ON od.member_id = pm.id
         LEFT JOIN
     ods.ods_place_sales ps
     ON od.sales_id = ps.id;


INSERT OVERWRITE TABLE dwd.dwd_place_order_added_wx
SELECT od.place_order_id
     , od.member_id
     , od.special_id
     , od.created_at
     , od.unionid
     , od.corp_userid
     -- 20240912 汤文奇 修改两套逻辑分割时间为0805
     , CASE
           WHEN TO_DATE(od.created_at) >= '2024-08-05' THEN od.wx_rel_status
           ELSE IF(t3.ex_unionid IS NOT NULL, t3.wx_rel_status, 1) END AS wx_rel_status
     , COALESCE(t11.created_at, t2.created_at, t3.created_at, '')      AS wx_add_time
FROM place_order od
         LEFT JOIN
     change_sales t11
     ON od.unionid = t11.ex_unionid AND od.special_id = t11.special_id
         LEFT JOIN
     (SELECT ex_unionid
           , userid
           , MIN(created_at) AS created_at -- 取用户微信+销售id的首次加微时间
      FROM ods.ods_place_contact
      WHERE ex_unionid IS NOT NULL
        AND ex_unionid <> ''
      GROUP BY ex_unionid
             , userid) t2
     ON od.unionid = t2.ex_unionid
         AND od.corp_userid = t2.userid
         LEFT JOIN
     (SELECT ex_unionid
           , MAX(wx_relation_status) AS wx_rel_status
           , MIN(created_at)         AS created_at -- 取用户微信的首次加微时间
      FROM ods.ods_place_contact
      WHERE ex_unionid IS NOT NULL
        AND ex_unionid <> ''
      GROUP BY ex_unionid) t3
     ON od.unionid = t3.ex_unionid;