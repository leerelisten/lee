
CREATE TABLE IF NOT EXISTS dim.dim_place_h5_zip
(
    h5_id            bigint,
    title            STRING COMMENT '标题',
    bussiness_line   STRING COMMENT 'appkphtrc9e6132 培训-舞蹈 appgxppmvex5184 培训-钢琴 2会员',
    price            bigint COMMENT '价格(分)',
    isdel            int COMMENT '是否删除',
    age_show         int COMMENT '年龄是否显示 1 显示 0 不显示',
    mobile_show      int COMMENT '是否收集手机号',
    gender_show      int COMMENT '是否显示性别',
    platform         string COMMENT '渠道',
    remark           STRING COMMENT '备注',
    link_type        int COMMENT '链路类型 1 小程序加微 2获客肋手',
    platform_section string COMMENT '版位',
    category         string COMMENT '品类',
    corpid           string COMMENT '企业微信id',
    creator_id       bigint COMMENT '创建人',
    updator_id       bigint COMMENT '更新人',
    area             STRING COMMENT '地区：武汉、广州',
    email_show       int COMMENT '是否收集email',
    ad_department    string COMMENT '投放部门',
    owner_uid        int COMMENT '归属人',
    advertiser_id        int COMMENT '账户ID',
    start_date       date COMMENT '开始时间',
    end_date         date COMMENT '结束时间'
) COMMENT '历史H5维表'
    STORED AS ORC;

-- 数据清洗，取2025-07-16为切片起点
DROP TABLE IF EXISTS place_h5;
CREATE TEMPORARY TABLE place_h5 AS
SELECT id                                                                                AS h5_id
     , title
     , IF(special_id = '', NULL, special_id)                                             AS special_id
     , bussiness_line
     , main_pics
     , IF(bottom_pic = '', NULL, bottom_pic)                                             AS bottom_pic
     , IF(hold_pic = '', NULL, hold_pic)                                                 AS hold_pic
     , price
     , IF(sales = '', NULL, sales)                                                       AS sales
     , sales_group
     , isdel
     , begin_time
     , wxapp
     , IF(form_title = '', NULL, form_title)                                             AS form_title
     , IF(form_pic = '', NULL, form_pic)                                                 AS form_pic
     , IF(redeem = '', NULL, redeem)                                                     AS redeem
     , IF(pay_notify_action = '', NULL, pay_notify_action)                               AS pay_notify_action
     , hide_confirm
     , created_at
     , updated_at
     , age_show
     , mobile_show
     , gender_show
     , IF(sales_gender = '', NULL, sales_gender)                                         AS sales_gender
     , IF(platform = '', NULL, platform)                                                 AS platform
     , IF(remark = '' OR remark = 'NULL', NULL, remark)                                  AS remark
     , link_type
     , countdown_second
     , IF(config_id = '', NULL, config_id)                                               AS config_id
     , IF(platform_section = '', NULL, platform_section)                                 AS platform_section
     , IF(category = '', NULL, category)                                                 AS category
     , IF(corpid = '', NULL, corpid)                                                     AS corpid
     , creator_id
     , updator_id
     , report_type
     , IF(ext_form_config = '' OR ext_form_config = 'NULL', NULL, ext_form_config)       AS ext_form_config
     , is_refund
     , plan_id
     , IF(wxshop_id = '' OR wxshop_id = 'NULL', NULL, wxshop_id)                         AS wxshop_id
     , IF(wxshop_goods_id = '' OR wxshop_goods_id = 'NULL', NULL, wxshop_goods_id)       AS wxshop_goods_id
     , pop_jiav
     , IF(advertiser_id = '' OR advertiser_id = 'NULL', NULL, advertiser_id)             AS advertiser_id
     , IF(instance_id = '' OR instance_id = 'NULL', NULL, instance_id)                   AS instance_id
     , IF(special_sale_data = '' OR special_sale_data = 'NULL', NULL, special_sale_data) AS special_sale_data
     , period_id
     , area
     , email_show
     , IF(ad_department = '' OR ad_department = 'NULL', NULL, ad_department)             AS ad_department
     , IF(refund_minutes_limit = '' OR refund_minutes_limit = 'NULL', NULL,
          refund_minutes_limit)                                                          AS refund_minutes_limit
     , IF(has_ori = '' OR has_ori = 'NULL', NULL, has_ori)                               AS has_ori
     , IF(ori_price = '' OR ori_price = 'NULL', NULL, ori_price)                         AS ori_price
     , IF(ori_bottom_pic = '' OR ori_bottom_pic = 'NULL', NULL, ori_bottom_pic)          AS ori_bottom_pic
     , IF(mp_show = '' OR mp_show = 'NULL', NULL, mp_show)                               AS mp_show
     , IF(owner_uid = '' OR owner_uid = 'NULL', NULL, owner_uid)                         AS owner_uid
     , dt
FROM ods.ods_place_h5_dt
WHERE dt >= '2025-07-16';


-- 拉链
INSERT OVERWRITE TABLE dim.dim_place_h5_zip
SELECT h5_id
     , title
     , bussiness_line
     , price
     , isdel
     , age_show
     , mobile_show
     , gender_show
     , if(platform='lexuebaduanjing','taijixuetang',platform) as platform --250730将八段锦APP强转为太极APP
     , remark
     , link_type
     , platform_section
     , category
     , corpid
     , creator_id
     , updator_id
     , area
     , email_show
     , c.name                                                  AS ad_department
     , owner_uid
     , advertiser_id
     , IF(last_dt IS NULL, '2000-01-01 ', dt)                  AS start_date
     , IF(next_dt IS NULL, '9999-01-01', DATE_SUB(next_dt, 1)) AS end_date
FROM (SELECT *
           , LAG(dt, 1) OVER (PARTITION BY h5_id ORDER BY dt ASC)  AS last_dt
           , LEAD(dt, 1) OVER (PARTITION BY h5_id ORDER BY dt ASC) AS next_dt
      FROM (SELECT h5_id
                 , title
                 , bussiness_line
                 , price
                 , isdel
                 , age_show
                 , mobile_show
                 , gender_show
                 , platform
                 , remark
                 , link_type
                 , platform_section
                 , category
                 , corpid
                 , creator_id
                 , updator_id
                 , area
                 , email_show
                 , ad_department
                 , owner_uid
                 ,advertiser_id
                 , MIN(dt) AS dt
            FROM place_h5
            GROUP BY h5_id
                   , title
                   , bussiness_line
                   , price
                   , isdel
                   , age_show
                   , mobile_show
                   , gender_show
                   , platform
                   , remark
                   , link_type
                   , platform_section
                   , category
                   , corpid
                   , creator_id
                   , updator_id
                   , area
                   , email_show
                   , ad_department
                   , owner_uid
                   ,advertiser_id
            UNION ALL
            SELECT h5_id
                 , title
                 , bussiness_line
                 , price
                 , isdel
                 , age_show
                 , mobile_show
                 , gender_show
                 , platform
                 , remark
                 , link_type
                 , platform_section
                 , category
                 , corpid
                 , creator_id
                 , updator_id
                 , area
                 , email_show
                 , ad_department
                 , owner_uid
                 , null as advertiser_id
                 , CAST(dt AS string) AS dt
            FROM dim.dim_live1_place_h5_in) a) b
         LEFT JOIN (SELECT id, name FROM ods.ods_crm_department_group WHERE parentid = 700) c
                   ON b.ad_department = c.id;