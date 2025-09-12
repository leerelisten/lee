-- 1、从例子端出发，从report_link中获取 device_id（设备ID）。
-- 2、通过device_id，关联 taji_device（太极APP设备信息），获取OAID
-- 3、MD5(OAID) 加密后关联ocpc_taiji_feedback  广告点击记录，获取点击记录，取成为例子时间最近的一条点击记录为末次归因,取计划ID、素材ID。PS:成为例子后用户还是会有点击广告的操作
-- eg:用户A在，今天有10次点击记录，其成为例子时间为  12：00 ，那么会归因于成为例子最近的一条点击记录 11：59 分，解析其计划ID、素材ID

CREATE TABLE IF NOT EXISTS dwd.dwd_taji_app_xt_user
(
    place_order_id      int COMMENT '订单id',
    member_id           int COMMENT '用户ID',
    cat                 string COMMENT '品类',
    ad_department       string COMMENT '投放部门',
    platform            string COMMENT '渠道',
    platform_name       string COMMENT '渠道（中文）',
    h5_id               int COMMENT 'h5id',
    h5_owner_name       STRING COMMENT 'H5归属人',
    p_source            string COMMENT '渠道编号',
    pos                 string COMMENT '版位',
    price               string COMMENT '价格',
    mobile              string COMMENT '收集手机号',
    link_type_v1        string COMMENT '链路类型-旧',
    link_type_v2        string COMMENT '链路类型-新',
    cost_id             string COMMENT '投放账户id',
    ad_id               string COMMENT '投放计划id',
    sucai_id            string COMMENT '投放素材id',
    report_link         string COMMENT '回传链接',
    openid              string COMMENT '支付小程序的openid',
    unionid             string COMMENT '微信unionid',
    phone               string COMMENT '手机号',
    sales_id            int COMMENT '销售ID',
    sales_name          string COMMENT '销售名称',
    sales_sop_type      string COMMENT '销售SOP类型',
    department          string COMMENT '部门',
    user_group          string COMMENT '组',
    created_at          string COMMENT '创建时间',
    click_date          string COMMENT '点击时间',
    active_date         string COMMENT '点击时间',
    pay_time            string COMMENT '支付时间',
    pay_price           string COMMENT '支付金额',
    transaction_id      string COMMENT '交易单号',
    out_trade_no        string COMMENT '内部订单号',
    refund_time         string COMMENT '退款时间',
    refund_price        string COMMENT '退款金额',
    updated_at          string COMMENT '更新时间',
    trade_state         string COMMENT '交易状态',
    refunds             int COMMENT '退款状态',
    member_status       int COMMENT '用户状态',
    ip                  string COMMENT '下单IP地址',
    wx_rel_status       string COMMENT '加微状态',
    wx_add_time         string COMMENT '加微时间',
    special_id          string COMMENT '专栏ID',
    goods_name          string COMMENT '专栏名称',
    mch_id              string COMMENT '交易商户号',
    contact_ex_nickname string COMMENT '用户昵称',
    is_get_ticket       string COMMENT '是否领券',
    xe_id               string COMMENT '小鹅通ID',
    ifcollect           string COMMENT '是否填写问卷',
    sex                 string COMMENT '性别',
    age                 int COMMENT '年龄',
    age_level           string COMMENT '年龄层',
    address             string COMMENT '地址',
    city_level          string COMMENT '城市等级',
    work                string COMMENT '职业',
    collect_form_name   string COMMENT '问卷标题',
    collect_time        string COMMENT '问卷采集时间',
    extra               string COMMENT '问卷内容json',
    country_code        string COMMENT '国家编码',
    device_id           string COMMENT '设备ID',
    oaid                string COMMENT '设备OAID',
    cost_id2            string COMMENT '解析后的costid',
    ad_id2              string COMMENT '解析后计划ID',
    sucai_id2           string COMMENT '解析后素材ID',
    country_code_1      string,
    cost_ad_department  string COMMENT '账号-投放部门'
)
    ROW FORMAT SERDE
    'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe'
    STORED AS INPUTFORMAT
    'org.apache.hadoop.mapred.TextInputFormat'
    OUTPUTFORMAT
    'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
;

SET
mapred.job.name="dwd_taji_app_xt_user#${datebuf}";
-- 太极APP所有例子，再此解析leads
DROP TABLE IF EXISTS temp.taiji_app_leads;
CREATE TABLE IF NOT EXISTS temp.taiji_app_leads AS
select *
FROM dw.dwd_xt_user
where platform_name IN ('太极APP','八段锦APP')
  and dt = '${datebuf}'
;

-- 设备device_id 和OAID对应关系，获取不为空的 MD5的（OAID）,做后续关联
drop table if exists temp.taiji_app_device_oaid;
CREATE TABLE IF NOT EXISTS temp.taiji_app_device_oaid AS
SELECT taiji_app_leads.*
     , REGEXP_EXTRACT(report_link, 'device_id=([^&]+)', 1) AS device_id
     , device.oaid                                         AS oaid
FROM temp.taiji_app_leads
         LEFT JOIN (SELECT device_id
                         ,  `if`(app ='lexuebaduanjin','道门八段锦','太极') as app_flag
                         , max(oaid) AS oaid
                    FROM ods.ods_taiji_device device
                    WHERE app In ( 'taijixuetang','lexuebaduanjin')
                      and oaid is not null
                      and trim(oaid) <> ''
                    GROUP BY device_id,app) device
                   on REGEXP_EXTRACT(report_link, 'device_id=([^&]+)', 1) = device.device_id
                   and taiji_app_leads.cat = device.app_flag
;


drop TABLE if exists temp.taiji_app_add_adid;
create TABLE if not exists temp.taiji_app_add_adid AS
WITH max_dt AS (
    SELECT max(dt) AS max_dt FROM dwd.dwd_taiji_app_active_cac_dt)
SELECT place_order_id,
       member_id,
       cat,
       ad_department,
       a.platform,
       platform_name,
       h5_id,
       h5_owner_name,
       p_source,
       pos,
       price,
       mobile,
       link_type_v1,
       link_type_v2,
       NVL(b.cost_id, a.cost_id)      AS cost_id,
       NVL(b.promotion_id, a.ad_id)   AS ad_id,
       NVL(b.material_id, a.sucai_id) AS sucai_id,
       b.real_active_cac              AS cac,
       report_link,
       openid,
       unionid,
       phone,
       sales_id,
       sales_name,
       sales_sop_type,
       department,
       user_group,
       a.created_at,
       b.cdate                        AS click_date,
       substr(b.created_at, 1, 10)    AS active_date,
       pay_time,
       pay_price,
       transaction_id,
       out_trade_no,
       refund_time,
       refund_price,
       a.updated_at,
       trade_state,
       refunds,
       member_status,
       ip,
       wx_rel_status,
       wx_add_time,
       special_id,
       goods_name,
       mch_id,
       contact_ex_nickname,
       is_get_ticket,
       xe_id,
       ifcollect,
       sex,
       age,
       age_level,
       address,
       city_level, work, collect_form_name, collect_time, extra, country_code, device_id, oaid
FROM temp.taiji_app_device_oaid a
    left join (SELECT *
    FROM dwd.dwd_taiji_app_active_cac_dt
    where dt in (select max_dt from max_dt)
    ) b
on MD5(a.oaid) = b.oaid_md5
and  a.cat = b.app_flag
-- 卡成为例子最新的记录
;

DROP TABLE IF EXISTS temp.dwd_taji_app_xt_user_parse;
CREATE TABLE IF NOT EXISTS temp.dwd_taji_app_xt_user_parse AS
SELECT a.place_order_id
     , a.member_id
     , a.cat
     , a.ad_department
     , a.platform
     , a.platform_name
     , a.h5_id
     , a.h5_owner_name
     , a.p_source
     , a.pos
     , a.price
     , a.mobile
     , a.link_type_v1
     , a.link_type_v2
     , a.cost_id
     , a.ad_id
     , a.sucai_id
     , a.report_link
     , a.openid
     , a.unionid
     , a.phone
     , a.sales_id
     , a.sales_name
     , a.sales_sop_type
     , a.department
     , a.user_group
     , a.created_at
     , a.click_date
     , a.active_date
     , a.cac
     , a.pay_time
     , a.pay_price
     , a.transaction_id
     , a.out_trade_no
     , a.refund_time
     , a.refund_price
     , a.updated_at
     , a.trade_state
     , a.refunds
     , a.member_status
     , a.ip
     , a.wx_rel_status
     , a.wx_add_time
     , a.special_id
     , a.goods_name
     , a.mch_id
     , a.contact_ex_nickname
     , a.is_get_ticket
     , a.xe_id
     , a.ifcollect
     , a.sex
     , a.age
     , a.age_level
     , a.address
     , a.city_level
     , a.work
     , a.collect_form_name
     , a.collect_time
     , a.extra
     , a.country_code
     , a.device_id
     , a.oaid
     , IF(b.cost_id IN (
                        '51240623',
                        '51240618',
                        '49187018',
                        '49187023',
                        '49187033',
                        '49187044',
                        '49187048',
                        '49187055',
                        '49187063',
                        '58028438',
                        '58028429',
                        '58028422',
                        '56517598',
                        '56517590',
                        '58028413',
                        '58028405',
                        '57563973',
                        '57563977',
                        '57563982',
                        '57563985',
                        '57563991',
                        '46500712',
                        '46500718',
                        '46500701',
                        '51842463',
                        '51842455',
                        '49203184',
                        '50841483',
                        '50841487',
                        '51829940',
                        '51829945',
                        '51829951',
                        '51829957',
                        '51829964',
                        '49187070',
                        '49187077',
                        '49187087'
    ), 'ADQ账户不解析', NVL(b.cost_id, a.cost_id)) cost_id2
     , IF(b.cost_id IN (
                        '51240623',
                        '51240618',
                        '49187018',
                        '49187023',
                        '49187033',
                        '49187044',
                        '49187048',
                        '49187055',
                        '49187063',
                        '58028438',
                        '58028429',
                        '58028422',
                        '56517598',
                        '56517590',
                        '58028413',
                        '58028405',
                        '57563973',
                        '57563977',
                        '57563982',
                        '57563985',
                        '57563991',
                        '46500712',
                        '46500718',
                        '46500701',
                        '51842463',
                        '51842455',
                        '49203184',
                        '50841483',
                        '50841487',
                        '51829940',
                        '51829945',
                        '51829951',
                        '51829957',
                        '51829964',
                        '49187070',
                        '49187077',
                        '49187087'
    ), 'ADQ账户不解析', NVL(b.ad_id, a.ad_id))     ad_id2
     , IF(b.cost_id IN (
                        '51240623',
                        '51240618',
                        '49187018',
                        '49187023',
                        '49187033',
                        '49187044',
                        '49187048',
                        '49187055',
                        '49187063',
                        '58028438',
                        '58028429',
                        '58028422',
                        '56517598',
                        '56517590',
                        '58028413',
                        '58028405',
                        '57563973',
                        '57563977',
                        '57563982',
                        '57563985',
                        '57563991',
                        '46500712',
                        '46500718',
                        '46500701',
                        '51842463',
                        '51842455',
                        '49203184',
                        '50841483',
                        '50841487',
                        '51829940',
                        '51829945',
                        '51829951',
                        '51829957',
                        '51829964',
                        '49187070',
                        '49187077',
                        '49187087'
    ), 'ADQ账户不解析', a.sucai_id)                sucai_id2
     , COALESCE(a.country_code, c.areacode) AS     country_code_1
FROM temp.taiji_app_add_adid a
         LEFT JOIN (SELECT advertiser_id AS cost_id
                         , promotion_id  AS ad_id
                    FROM ods.ods_marketing_report --当前通过历史所有的api消耗数据聚合得出, 截止240722，聚合后有约20万条数据, 后续需要优化
                    WHERE cdate <= '${datebuf}'
                      AND promotion_id <> 0 --异常数据
                      AND TRIM(promotion_id) <> ''
                      AND promotion_id IS NOT NULL
                    GROUP BY advertiser_id
                           , promotion_id) b
                   ON a.ad_id = b.ad_id
         LEFT JOIN ods.ods_place_order_detail c
                   ON a.place_order_id = c.place_order_id
;


INSERT OVERWRITE TABLE dwd.dwd_taji_app_xt_user PARTITION (dt='${datebuf}')
SELECT a.place_order_id,
       a.member_id,
       a.cat,
       a.ad_department,
       a.platform,
       a.platform_name,
       a.h5_id,
       a.h5_owner_name,
       a.p_source,
       a.pos,
       a.price,
       a.mobile,
       a.link_type_v1,
       a.link_type_v2,
       a.cost_id,
       a.ad_id,
       a.sucai_id,
       a.report_link,
       a.openid,
       a.unionid,
       a.phone,
       a.sales_id,
       a.sales_name,
       a.sales_sop_type,
       a.department,
       a.user_group,
       a.created_at,
       a.click_date,
       a.active_date,
       a.pay_time,
       a.pay_price,
       a.transaction_id,
       a.out_trade_no,
       a.refund_time,
       a.refund_price,
       a.updated_at,
       a.trade_state,
       a.refunds,
       a.member_status,
       a.ip,
       a.wx_rel_status,
       a.wx_add_time,
       a.special_id,
       a.goods_name,
       a.mch_id,
       a.contact_ex_nickname,
       a.is_get_ticket,
       a.xe_id,
       a.ifcollect,
       a.sex,
       a.age,
       a.age_level,
       a.address,
       a.city_level,
       a.work,
       a.collect_form_name,
       a.collect_time,
       a.extra,
       a.country_code,
       a.device_id,
       a.oaid,
       a.cost_id2,
       a.ad_id2,
       a.sucai_id2,
       a.country_code_1,
       NVL(b.ad_department,a.ad_department) as cost_ad_department
FROm temp.dwd_taji_app_xt_user_parse a
         left join (SELECT cost_id as cost_id -- 账户id
                         , operation_agent    -- 开户代理
                         , ad_method          -- 自投/代投
                         , full_version_name  -- 完整名称
                         , d_cat
                         , d_platform
                         , d_pos
                         , ad_department
                         , start_date
                         , end_date
                    FROM dim.dim_place_costname_zip tmp
                    WHERE  cost_id <> '') b
                   on a.cost_id2 = b.cost_id
                   AND to_date(a.created_at)  between b.start_date and b.end_date
;
