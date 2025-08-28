CREATE TABLE IF NOT EXISTS dim.dim_place_costname_zip
(
    `id`                  bigint,
    `name_type`           string COMMENT '类型 NEW  MODIFIED',
    `main_account`        string COMMENT '主体',
    `open_agent`          string COMMENT '开户代理商',
    `operation_agent`     string COMMENT '运营代理商',
    `material_agent`      string COMMENT '素材代理商',
    `ad_method`           string COMMENT '投放方式',
    `d_cat`               string COMMENT '品类',
    `d_platform`          string COMMENT '渠道',
    `d_pos`               string COMMENT '版位',
    `age`                 string COMMENT '年龄',
    `price`               string COMMENT '价格',
    `collect_phone_type`  string COMMENT '收集手机号类型',
    `d_linktype`          string COMMENT '链路类型: ',
    `sort_number`         string COMMENT '账户序号',
    `full_version_name`   string COMMENT '完整版名称',
    `simple_version_name` string COMMENT '简单版名称',
    `cost_id`             string COMMENT '广告账户id',
    `old_name`            string COMMENT '旧名称',
    `operator_man`        string COMMENT '操作人',
    `area`                string COMMENT '地区：武汉、广州',
    `ad_department`       string COMMENT '投放部门',
    start_date            date COMMENT '开始时间',
    end_date              date COMMENT '结束时间',
    account_type          string COMMENT '账户类型/流转目标' 
) COMMENT 'DIM层投放账户拉链表'
    STORED AS ORC;


-- alter table dim.dim_place_costname_zip add COLUMNs (account_type string comment "账户类型/流转目标");


-- 每个分区中取一个最新纪录，
DROP TABLE IF EXISTS place_costname;
CREATE TEMPORARY TABLE place_costname AS
SELECT *
FROM (SELECT id
           , name_type
           , main_account
           , open_agent
           , operation_agent
           , material_agent
           , ad_method
           , d_cat
           , d_platform
           , d_pos
           , age
           , price
           , collect_phone_type
           , d_linktype
           , sort_number
           , full_version_name
           , simple_version_name
           , cost_id
           , old_name
           , IF(operator_man = '', NULL, operator_man)                    AS operator_man
           , area
           , IF(ad_department = '', NULL, ad_department)                  AS ad_department
           , owner_uid
           ,account_type
           , dt
           , ROW_NUMBER() OVER (PARTITION BY dt,cost_id ORDER BY id DESC) AS rnk
      -- 切片开始计算时间：2025-07-16，之前只有直播一部切片
      FROM ods.ods_dim_place_costname_dt
      WHERE dt >= '2025-07-16') a
WHERE rnk = 1;

INSERT OVERWRITE TABLE dim.dim_place_costname_zip
SELECT b.id
     , name_type
     , main_account
     , open_agent
     , operation_agent
     , material_agent
     , ad_method
     , d_cat
     , if(d_platform='八段锦APP','太极APP',d_platform) as d_platform --250730将八段锦APP强转为太极APP
     , d_pos
     , age
     , price
     , collect_phone_type
     , d_linktype
     , sort_number
     , full_version_name
     , simple_version_name
     , cost_id
     , old_name
     , operator_man
     , area
     , c.name                                                  AS ad_department
     , concat(d.name,'(',d.id,')')                             AS cost_owner_name
     , IF(last_dt IS NULL, '2000-01-01', dt)                   AS start_date
     , IF(next_dt IS NULL, '9999-01-01', DATE_SUB(next_dt, 1)) AS end_date
     ,account_type
FROM (SELECT *
           , LAG(dt, 1) OVER (PARTITION BY cost_id ORDER BY dt ASC)  AS last_dt
           , LEAD(dt, 1) OVER (PARTITION BY cost_id ORDER BY dt ASC) AS next_dt
      FROM (SELECT id
                 , name_type
                 , main_account
                 , open_agent
                 , operation_agent
                 , material_agent
                 , ad_method
                 , d_cat
                 , d_platform
                 , d_pos
                 , age
                 , price
                 , collect_phone_type
                 , d_linktype
                 , sort_number
                 , full_version_name
                 , simple_version_name
                 , cost_id
                 , old_name
                 , operator_man
                 , area
                 , ad_department
                 , owner_uid
                 , MIN(dt) AS dt
                 ,account_type
            FROM place_costname
            GROUP BY id
                   , name_type
                   , main_account
                   , open_agent
                   , operation_agent
                   , material_agent
                   , ad_method
                   , d_cat
                   , d_platform
                   , d_pos
                   , age
                   , price
                   , collect_phone_type
                   , d_linktype
                   , sort_number
                   , full_version_name
                   , simple_version_name
                   , cost_id
                   , old_name
                   , operator_man
                   , area
                   , ad_department
                   , owner_uid
                   , account_type
            UNION ALL
            SELECT id
                 , name_type
                 , main_account
                 , open_agent
                 , operation_agent
                 , material_agent
                 , ad_method
                 , d_cat
                 , d_platform
                 , d_pos
                 , age
                 , price
                 , collect_phone_type
                 , d_linktype
                 , sort_number
                 , full_version_name
                 , simple_version_name
                 , cost_id
                 , old_name
                 , operator_man
                 , area
                 , ad_department
                 , owner_uid
                 , CAST(dt AS string)
                 , account_type
            FROM dim.dim_live1_place_costname_in) a) b
         LEFT JOIN (SELECT id, name FROM ods.ods_crm_department_group WHERE parentid = 700) c
                   ON b.ad_department = c.id
         LEFT JOIN ods.ods_place_sales d
                   ON b.owner_uid = d.id;