-- 1、从例子端出发，从report_link中获取 device_id（设备ID）。
-- 2、通过device_id，关联 taji_device（太极APP设备信息），获取OAID
-- 3、MD5(OAID) 加密后关联ocpc_taiji_feedback  广告点击记录，获取点击记录，取成为例子时间最近的一条点击记录为末次归因,取计划ID、素材ID。PS:成为例子后用户还是会有点击广告的操作
-- eg:用户A在，今天有10次点击记录，其成为例子时间为  12：00 ，那么会归因于成为例子最近的一条点击记录 11：59 分，解析其计划ID、素材ID
CREATE TABLE IF NOT EXISTS `dwd.dwd_taji_app_xt_user`(
  `place_order_id` int COMMENT '订单id',
  `member_id` int COMMENT '用户ID',
  `cat` string COMMENT '品类',
  `ad_department` string COMMENT '投放部门' ,
  `platform` string COMMENT '渠道',
  `platform_name` string COMMENT '渠道（中文）',
  `h5_id` int COMMENT 'h5id',
  `h5_owner_name` int COMMENT 'H5归属人',
  `p_source` string COMMENT '渠道编号',
  `pos` string COMMENT '版位',
  `price` string COMMENT '价格',
  `mobile` string COMMENT '收集手机号',
  `link_type_v1` string COMMENT '链路类型-旧',
  `link_type_v2` string COMMENT '链路类型-新',
  `cost_id` string COMMENT '投放账户id',
  `ad_id` string COMMENT '投放计划id',
  `sucai_id` string COMMENT '投放素材id',
  `report_link` string COMMENT '回传链接',
  `openid` string COMMENT '支付小程序的openid',
  `unionid` string COMMENT '微信unionid',
  `phone` string COMMENT '手机号',
  `sales_id` int COMMENT '销售ID',
  `sales_name` string COMMENT '销售名称',
  `sales_sop_type` string COMMENT'销售SOP类型',
  `department` string COMMENT '部门',
  `user_group` string COMMENT '组',
  `created_at` string COMMENT '创建时间',
  `click_date` string COMMENT '点击时间',
  `pay_time` string COMMENT '支付时间',
  `pay_price` string COMMENT '支付金额',
  `transaction_id` string COMMENT '交易单号',
  `out_trade_no` string COMMENT '内部订单号',
  `refund_time` string COMMENT '退款时间',
  `refund_price` string COMMENT '退款金额',
  `updated_at` string COMMENT '更新时间',
  `trade_state` string COMMENT '交易状态',
  `refunds` int COMMENT '退款状态',
  `member_status` int COMMENT '用户状态',
  `ip` string COMMENT '下单IP地址',
  `wx_rel_status` string COMMENT '加微状态',
  `wx_add_time` string COMMENT '加微时间',
  `special_id` string COMMENT '专栏ID',
  `goods_name` string COMMENT '专栏名称',
  `mch_id` string COMMENT '交易商户号',
  `contact_ex_nickname` string COMMENT '用户昵称',
  `is_get_ticket` string COMMENT '是否领券',
  `xe_id` string COMMENT '小鹅通ID',
  `ifcollect` string COMMENT '是否填写问卷',
  `sex` string COMMENT '性别',
  `age` int COMMENT '年龄',
  `age_level` string COMMENT '年龄层',
  `address` string COMMENT '地址',
  `city_level` string COMMENT '城市等级',
  `work` string COMMENT '职业',
  `collect_form_name` string COMMENT '问卷标题',
  `collect_time` string COMMENT '问卷采集时间',
  `extra` string COMMENT '问卷内容json',
  `country_code` string COMMENT '国家编码',
  `device_id` string COMMENT '设备ID',
  `oaid` string COMMENT '设备OAID',
  `cost_id2` string COMMENT '解析后的costid',
  `ad_id2` string COMMENT '解析后计划ID',
  `sucai_id2` string COMMENT '解析后素材ID',
  `country_code_1` string)
    PARTITIONED BY (dt STRING COMMENT '分区字段')
ROW FORMAT SERDE
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe'
STORED AS INPUTFORMAT
  'org.apache.hadoop.mapred.TextInputFormat'
OUTPUTFORMAT
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
;

SET mapred.job.name="dwd_taji_app_xt_user#${datebuf}";
-- 太极APP所有例子，再此解析leads
DROP TABLE IF EXISTS temp.taiji_app_leads;
CREATE TABLE IF NOT EXISTS  temp.taiji_app_leads AS
select
*
FROM  dw.dwd_xt_user
where platform ='taijixuetang'
and cat ='太极'
and dt ='${datebuf}'
;

-- 设备device_id 和OAID对应关系，获取不为空的 MD5的（OAID）,做后续关联
drop table if exists temp.app_xinsi_device_oaid;
CREATE TABLE IF NOT EXISTS temp.app_xinsi_device_oaid AS
SELECT taiji_app_leads.*
      ,REGEXP_EXTRACT(report_link, 'device_id=([^&]+)', 1) AS device_id
      ,device.oaid AS oaid
FROM temp.taiji_app_leads
         LEFT JOIN (SELECT device_id
                         , max(oaid) AS oaid
                    FROM ods.ods_taiji_device device
                    WHERE app = 'taijixuetang'
                    and oaid is not null
                    and trim(oaid) <> ''
                    GROUP BY device_id
                    ) device
    on  REGEXP_EXTRACT(report_link, 'device_id=([^&]+)', 1) = device.device_id
;

drop table if exists temp.app_xinsi_device_click;
CREATE TABLE IF NOT EXISTS temp.app_xinsi_device_click AS
SELECT
       oaid_md5
     , platform AS from_platform
     , contents
     ,CASE WHEN platform  RLIKE 'gdt'      THEN get_json_object(contents, '$.adgroup_id')
           WHEN platform  RLIKE 'toutiao'  THEN get_json_object(contents, '$.promotionid')
           WHEN platform  = 'huawei_ads'   THEN get_json_object(contents, '$.campaign_id')
           WHEN platform  = 'huawei_ocpx'  THEN get_json_object(contents, '$.ad_id')
           WHEN platform  = 'kuaishou'     THEN get_json_object(contents, '$.campaignid')
           WHEN platform  RLIKE 'vivo'     THEN get_json_object(contents, '$.plan_id')
           WHEN platform  RLIKE 'oppo'     THEN get_json_object(contents, '$.plan_id')
           WHEN platform  RLIKE 'baidu'    THEN get_json_object(contents, '$.pid')
           ELSE COALESCE(
                    CAST(get_json_object(contents, '$.promotionid') AS STRING),
                    CAST(get_json_object(contents, '$.ad_id') AS STRING),
                    CAST(get_json_object(contents, '$.campaign_id') AS STRING),
                    CAST(get_json_object(contents, '$.campaignid') AS STRING),
                    CAST(get_json_object(contents, '$.plan_id') AS STRING),
                    CAST(get_json_object(contents, '$.pid') AS STRING)
                        )
     END  AS promotionid
     ,get_json_object(contents, '$.material_id') AS material_id
     ,created_at
FROM ods.ods_ocpc_taiji_feedback

;
drop TABLE if exists temp.xinsi_app_add_adid;
create TABLE if not exists temp.xinsi_app_add_adid AS
SELECT place_order_id,
       member_id,
       cat,
       ad_department,
       platform,
       platform_name,
       h5_id,
       h5_owner_name,
       p_source,
       pos,
       price,
       mobile,
       link_type_v1,
       link_type_v2,
       cost_id,
       NVL(b.promotionid,a.ad_id) AS ad_id,
       NVL(b.material_id,a.sucai_id) AS sucai_id,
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
       b.created_at AS click_date,
       pay_time,
       pay_price,
       transaction_id,
       out_trade_no,
       refund_time,
       refund_price,
       updated_at,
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
       city_level,
       work,
       collect_form_name,
       collect_time,
       extra,
       country_code,
       device_id,
       oaid
FROM temp.app_xinsi_device_oaid a
left join temp.app_xinsi_device_click b
on MD5(a.oaid) = b.oaid_md5
-- 卡成为例子最新的记录
and b.created_at <= a.created_at
;

-- 拿成为例子最新的一点点击记录的账号
DROP TABLE IF EXISTS temp.result_base;
CREATE table if not exists temp.result_base AS
SELECT
    *
    FROM (
SELECT
    *,row_number() OVER (PARTITION BY place_order_id,member_id,goods_name,oaid ORDER BY click_date DESC) AS rn -- place_order_id 主键
FROM temp.xinsi_app_add_adid ) T
where   rn = 1
;

--DROP TABLE IF EXISTS temp.xinsi_app_add_costid;
INSERT OVERWRITE TABLE dwd.dwd_taji_app_xt_user PARTITION (dt = '${datebuf}')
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
     , CASE
           WHEN b.cost_id IN (
               --24.12.03 添加 51842463 51842455  51829940 51829945 51829951 51829957 51829964
               -- 24.11.23添加46500701
               -- 25.3.18 添加57563973 57563977 57563982 57563985 57563991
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
               ) THEN 'ADQ账户不解析'
           ELSE NVL(b.cost_id, a.cost_id) --20250312 汤文奇 如果计划id无法解析直接取reportlink里的zh_id
    END                                        cost_id2
     , CASE
           WHEN b.cost_id IN (
               --24.12.03 添加 51842463 51842455  51829940 51829945 51829951 51829957 51829964
               -- 24.11.23添加46500701
               -- 24.12.18 张惠晶：一颗豆子主体不能用了，更换成乐岁精彩
               -- 25.3.18 添加57563973 57563977 57563982 57563985 57563991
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
               ) THEN 'ADQ账户不解析'
           ELSE  NVL(b.ad_id, a.ad_id) END                    ad_id2
     , CASE
           WHEN b.cost_id IN (
               --24.12.03 添加 51842463 51842455  51829940 51829945 51829951 51829957 51829964
               -- 24.11.23添加46500701
               -- 24.12.18 张惠晶：一颗豆子主体不能用了，更换成乐岁精彩
               -- 25.3.18 添加57563973 57563977 57563982 57563985 57563991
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
               ) THEN 'ADQ账户不解析'
           ELSE a.sucai_id END                 sucai_id2
     , COALESCE(a.country_code, c.areacode) AS country_code_1
FROM temp.result_base a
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
                   ON a.place_order_id = c.place_order_id;


