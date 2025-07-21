-- 25.7.21 张动预测ROI需求，临时计算当天数据

CREATE TABLE IF NOT EXISTS dwd.dwd_place_order_added_wx
(
    `place_order_id` bigint COMMENT '主键ID',
    member_id        bigint COMMENT 'member_id',
    special_id STRING COMMENT '期次ID',
    created_at       DATETIME COMMENT '创建时间',
    unionid STRING COMMENT '客户union_id',
    corp_userid STRING COMMENT '销售企微user_id',
    wx_rel_status    int COMMENT '微信状态',
    wx_add_time      DATETIME COMMENT '加微时间'
)
    COMMENT 'DWD层训练营加微表';

USE dwd;

DROP TABLE IF EXISTS place_order;
CREATE TABLE place_order AS
SELECT od.id AS place_order_id
     , od.member_id
     , od.special_id
     , pm.unionid
     , ps.corp_userid
     , od.created_at
     , od.wx_rel_status
FROM mysql_tdlive.tdlive.place_order od
         LEFT JOIN
     mysql_tdlive.tdlive.place_member pm
     ON od.member_id = pm.id
         LEFT JOIN
     mysql_tdlive.tdlive.place_sales ps
     ON od.sales_id = ps.id
WHERE DATE(od.created_at) = '${datebuf}';

TRUNCATE TABLE dwd.dwd_place_order_added_wx;
INSERT INTO dwd.dwd_place_order_added_wx
SELECT od.place_order_id
     , od.member_id
     , od.special_id
     , od.created_at
     , od.unionid
     , od.corp_userid
     , od.wx_rel_status                           AS wx_rel_status
     , COALESCE(t2.created_at, t3.created_at, '') AS wx_add_time
FROM place_order od
         LEFT JOIN
     (SELECT ex_unionid
           , userid
           , MIN(created_at) AS created_at -- 取用户微信+销售id的首次加微时间
      FROM mysql_tdlive.tdlive.place_contact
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
      FROM mysql_tdlive.tdlive.place_contact
      WHERE ex_unionid IS NOT NULL
        AND ex_unionid <> ''
      GROUP BY ex_unionid) t3
     ON od.unionid = t3.ex_unionid;