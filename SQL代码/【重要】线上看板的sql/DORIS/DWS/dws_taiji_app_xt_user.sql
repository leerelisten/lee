-- 1、从例子端出发，从report_link中获取 device_id（设备ID）。
-- 2、通过device_id，关联 taji_device（太极APP设备信息），获取OAID
-- 3、MD5(OAID) 加密后关联ocpc_taiji_feedback  广告点击记录，获取点击记录，取成为例子时间最近的一条点击记录为末次归因,取计划ID、素材ID。PS:成为例子后用户还是会有点击广告的操作
-- eg:用户A在，今天有10次点击记录，其成为例子时间为  12：00 ，那么会归因于成为例子最近的一条点击记录 11：59 分，解析其计划ID、素材ID

CREATE TABLE IF NOT EXISTS dws.dws_taji_app_xt_user
(
    id bigint NOT NULL  AUTO_INCREMENT ,
    place_order_id      int COMMENT '订单id',
    member_id           int COMMENT '用户ID',
    ad_department       string COMMENT '投放部门',
    platform            string COMMENT '渠道',
    platform_name       string COMMENT '渠道（中文）',
    h5_id               int COMMENT 'h5id',
    h5_owner_name       STRING COMMENT 'H5归属人',
    pos                 string COMMENT '版位',
    price               string COMMENT '价格',
    cost_id             string COMMENT '投放账户id',
    ad_id               string COMMENT '投放计划id',
    sucai_id            string COMMENT '投放素材id',
    report_link         string COMMENT '回传链接',
    sales_id            int COMMENT '销售ID',

    created_at          string COMMENT '创建时间',
    click_date          string COMMENT '点击时间',
    active_date         string COMMENT '点击时间',
    trade_state         string COMMENT '交易状态',
    member_status       int COMMENT '用户状态',
    special_id          string COMMENT '专栏ID',
    device_id           string COMMENT '设备ID',
    oaid                string COMMENT '设备OAID',
    cost_id2            string COMMENT '解析后的costid',
    ad_id2              string COMMENT '解析后计划ID',
    sucai_id2           string COMMENT '解析后素材ID',
    cost_ad_department  string COMMENT '账号-投放部门',
    goods_name          string COMMENT '期次',
    cat                 string COMMENT '品类',
    process_type        STRING COMMENT  'AI/人工',
    ai_version          STRING  COMMENT 'AI版本'
)
COMMENT '太极APP当天例子解析'
;


-- 太极APP所有例子，以此解析leads
DROP TABLE IF EXISTS tmp.taiji_app_leads;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_leads AS
select place_order_id,
       member_id,
       ad_department,
       platform,
       platform_name,
       h5_id,
       h5_owner_name,
       pos,
       price,
       cost_id,
       ad_id,
       sucai_id,
       vsucai_id,
       sales_id,
       ai_version,
       process_type,
       created_at,
       trade_state,
       member_status,
       special_id,
       report_link
FROM dws.dws_xt_user
where platform_name = '太极APP'
;

-- 设备device_id 和OAID对应关系，获取不为空的 MD5的（OAID）,做后续关联
drop table if exists tmp.taiji_app_device_oaid;
CREATE TABLE IF NOT EXISTS tmp.taiji_app_device_oaid AS
SELECT taiji_app_leads.*
     , REGEXP_EXTRACT(report_link, 'device_id=([^&]+)', 1) AS device_id
     , device.oaid                                         AS oaid
FROM tmp.taiji_app_leads
         LEFT JOIN (SELECT device_id
                         , max(oaid) AS oaid
                    FROM mysql_tdlive.tdlive.taiji_device device
                    WHERE app = 'taijixuetang'
                      and oaid is not null
                      and trim(oaid) <> ''
                    GROUP BY device_id) device
                   on REGEXP_EXTRACT(report_link, 'device_id=([^&]+)', 1) = device.device_id
;


drop TABLE if exists tmp.taiji_app_add_adid;
create TABLE if not exists tmp.taiji_app_add_adid AS
SELECT place_order_id,
       member_id,
       ad_department,
       a.platform,
       platform_name,
       h5_id,
       h5_owner_name,
       pos,
       price,
       NVL(b.cost_id, a.cost_id)      AS cost_id,
       NVL(b.promotion_id, a.ad_id)   AS ad_id,
       NVL(b.material_id, a.sucai_id) AS sucai_id,
       b.real_active_cac              AS cac,
       report_link,
       sales_id,
       ai_version,
       process_type,
       a.created_at,

       b.cdate                        AS click_date,
       substr(b.created_at, 1, 10)    AS active_date,

       trade_state,
       member_status,
       special_id,
        device_id, oaid
FROM tmp.taiji_app_device_oaid a
    left join dwd.dwd_taiji_app_active_cac
 b
on MD5(a.oaid) = b.oaid_md5
-- 卡成为例子最新的记录
;

DROP TABLE IF EXISTS tmp.dwd_taji_app_xt_user_parse;
CREATE TABLE IF NOT EXISTS tmp.dwd_taji_app_xt_user_parse AS
SELECT a.place_order_id
     , a.member_id
     , a.ad_department
     , a.platform
     , a.platform_name
     , a.h5_id
     , a.h5_owner_name
     , a.pos
     , a.price
     , a.cost_id
     , a.ad_id
     , a.sucai_id
     , a.report_link
     , a.sales_id
     , a.ai_version
     , a.process_type
     , a.click_date
     , a.active_date
     , a.cac
     , a.trade_state
     , a.member_status
     , a.special_id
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
     , a.created_at AS created_at

FROM tmp.taiji_app_add_adid a
         LEFT JOIN (SELECT advertiser_id AS cost_id
                         , promotion_id  AS ad_id
                    FROM mysql_2016hd.2016hd.marketing_report -- 当前通过历史所有的api消耗数据聚合得出, 截止240722，聚合后有约20万条数据, 后续需要优化
                    WHERE cdate <= '${datebuf}'
                      AND promotion_id <> 0 --异常数据
                      AND TRIM(promotion_id) <> ''
                      AND promotion_id IS NOT NULL
                    GROUP BY advertiser_id
                           , promotion_id) b
                   ON a.ad_id = b.ad_id
;

TRUNCATE TABLE dws.dws_taji_app_xt_user;
INSERT INTO dws.dws_taji_app_xt_user ( place_order_id, member_id, ad_department, platform,
                                     platform_name, h5_id, h5_owner_name,
                                     pos, price,
                                     cost_id, ad_id, sucai_id, report_link, sales_id, created_at, click_date
                                    , active_date, trade_state, member_status, special_id,   device_id, oaid, cost_id2, ad_id2, sucai_id2,
                                      cost_ad_department,goods_name,cat,process_type,ai_version)
SELECT a.place_order_id,
       a.member_id,
       a.ad_department,
       a.platform,
       a.platform_name,
       a.h5_id,
       a.h5_owner_name,
       a.pos,
       a.price,
       a.cost_id,
       a.ad_id,
       a.sucai_id,
       a.report_link,
       a.sales_id,

       a.created_at,
       a.click_date,
       a.active_date,
       a.trade_state,
       a.member_status,
       a.special_id,
       a.device_id,
       a.oaid,
       a.cost_id2,
       a.ad_id2,
       a.sucai_id2,
       NVL(b.ad_department,a.ad_department) as cost_ad_department,
       sp.goods_name,
       sp.cat,
       a.process_type,
       a.ai_version
FROm tmp.dwd_taji_app_xt_user_parse a
    LEFT JOIN (SELECT * FROM wuhan_hive.dwd.dwd_xiaoe_special) sp
                         ON a.special_id = sp.special_id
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
                    FROM wuhan_hive.dim.dim_place_costname_zip tmp
                    WHERE  cost_id <> '') b
                   on a.cost_id2 = b.cost_id
                   AND to_date('${datebuf}')  between b.start_date and b.end_date
order by click_date desc
;
