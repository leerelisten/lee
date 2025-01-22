-- 25.1.22日新增is_abroad字段，区分海内外期次，所有权限按照海内外进行分组。

CREATE TABLE IF NOT EXISTS dws.dws_report_permission_day
(
    `report_id`       bigint COMMENT '报表id',
    `permission_type` varchar(100) COMMENT '权限类型',
    `is_abroad`       varchar(20) COMMENT '海内外',
    `platform_name`   string COMMENT '权限-渠道',
    `pos`             string COMMENT '权限-版位',
    `platform_pos`    string COMMENT '权限-渠道_版位',
    `department`      string COMMENT '权限-部门',
    `cat`             string COMMENT '权限-品类',
    `emails`          string COMMENT 'emails'
)
    COMMENT 'DWS层BI权限表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/olap/db/dws_report_permission_day';


ALTER TABLE dws.dws_report_permission_day
    DROP IF EXISTS PARTITION (dt = '${datebuf}');
ALTER TABLE dws.dws_report_permission_day
    ADD IF NOT EXISTS PARTITION (dt = '${datebuf}');


-- 分渠道版位权限part1：列转行
DROP TABLE permission_by_platformpos_1;
CREATE TEMPORARY TABLE permission_by_platformpos_1 AS
SELECT report_id
     , email
     , is_abroad
     , platform_pos
     -- 炸开后前面有个空格，需去掉
     , TRIM(plat_pos) AS plat_pos
FROM (SELECT *
      FROM dwd.dwd_report_permission_day
      WHERE dt = '${datebuf}'
        AND all_permission != 1
        AND platform_pos IS NOT NULL) a
         LATERAL VIEW EXPLODE(SPLIT(platform_pos, ',')) exploded_table AS plat_pos;

-- 分渠道版位权限part2：行转列关联维表
DROP TABLE permission_by_platformpos_2;
CREATE TEMPORARY TABLE permission_by_platformpos_2 AS
SELECT pp.report_id
     , pp.is_abroad
     , b.platform_name
     , b.pos
     , b.platform_pos
     , pp.emails
FROM (SELECT report_id
           , is_abroad
           , plat_pos
           , CONCAT_WS(',', COLLECT_SET(email)) AS emails
      FROM permission_by_platformpos_1
      GROUP BY report_id, is_abroad, plat_pos) pp
         LEFT JOIN
     dim.dim_permission_platform_pos b
     ON pp.plat_pos = b.record_id;


-- 2.分部门权限part1:列传行
DROP TABLE permission_by_department_1;
CREATE TEMPORARY TABLE permission_by_department_1 AS
SELECT report_id
     , email
     , is_abroad
     -- 炸开后前面有个空格，需去掉
     , TRIM(dept) AS dept
FROM (SELECT *
      FROM dwd.dwd_report_permission_day
      WHERE dt = '${datebuf}'
        AND all_permission != 1
        AND department IS NOT NULL) a
         LATERAL VIEW EXPLODE(SPLIT(department, ',')) exploded_table AS dept;


-- 2.分部门权限part2：行转列关联维表
DROP TABLE permission_by_department_2;
CREATE TEMPORARY TABLE permission_by_department_2 AS
SELECT pp.report_id
     , pp.is_abroad
     , b.department
     , pp.emails
FROM (SELECT report_id
           , is_abroad
           , dept
           , CONCAT_WS(',', COLLECT_SET(email)) AS emails
      FROM permission_by_department_1
      GROUP BY report_id
             , is_abroad
             , dept) pp
         LEFT JOIN
     dim.dim_permission_department_group b
     ON pp.dept = b.record_id;


-- 3.分品类权限part1：
DROP TABLE permission_by_cat_1;
CREATE TEMPORARY TABLE permission_by_cat_1 AS
SELECT report_id
     , is_abroad
     , email
     -- 炸开后前面有个空格，需去掉
     , TRIM(part_cat) AS cat
FROM (SELECT *
      FROM dwd.dwd_report_permission_day
      WHERE dt = '${datebuf}'
        AND all_permission != 1
        AND cat IS NOT NULL) a
         LATERAL VIEW EXPLODE(SPLIT(cat, ',')) exploded_table AS part_cat;


-- 3.分品类权限part2：行转列关联维表
DROP TABLE permission_by_cat_2;
CREATE TEMPORARY TABLE permission_by_cat_2 AS
SELECT report_id
     , is_abroad
     , cat
     , CONCAT_WS(',', COLLECT_SET(email)) AS emails
FROM permission_by_cat_1
GROUP BY report_id
       , is_abroad
       , cat;


-- 4.全部权限part1：筛选全部权限
DROP TABLE permission_all_1;
CREATE TEMPORARY TABLE permission_all_1 AS
SELECT report_id
     , email
     , is_abroad
FROM dwd.dwd_report_permission_day
WHERE dt = '${datebuf}'
  AND all_permission = 1;


-- 4.全部权限part2：行转列
DROP TABLE permission_all_2;
CREATE TEMPORARY TABLE permission_all_2 AS
SELECT report_id
     , is_abroad
     , CONCAT_WS(',', COLLECT_SET(email)) AS emails
FROM permission_all_1
GROUP BY report_id, is_abroad;


-- 汇总统计
INSERT INTO dws.dws_report_permission_day PARTITION (dt = '${datebuf}')
SELECT report_id
     , 'platform_pos'       AS permission_type
     , is_abroad
     , platform_name
     , pos
     , platform_pos
     , CAST(NULL AS string) AS department
     , CAST(NULL AS string) AS cat
     , emails
FROM permission_by_platformpos_2
UNION ALL
SELECT report_id
     , 'department'         AS permission_type
     , is_abroad
     , CAST(NULL AS string) AS platform_name
     , CAST(NULL AS string) AS pos
     , CAST(NULL AS string) AS platform_pos
     , department
     , CAST(NULL AS string) AS cat
     , emails
FROM permission_by_department_2
UNION ALL
SELECT report_id
     , 'cat'                AS permission_type
     , is_abroad
     , CAST(NULL AS string) AS platform_name
     , CAST(NULL AS string) AS pos
     , CAST(NULL AS string) AS platform_pos
     , CAST(NULL AS string) AS department
     , cat
     , emails
FROM permission_by_cat_2
UNION ALL
SELECT report_id
     , 'all'                AS permission_type
     , is_abroad
     , CAST(NULL AS string) AS platform_name
     , CAST(NULL AS string) AS pos
     , CAST(NULL AS string) AS platform_pos
     , CAST(NULL AS string) AS department
     , CAST(NULL AS string) AS cat
     , emails
FROM permission_all_2;


select * from dws.dws_report_permission_day  where dt='${datebuf}'