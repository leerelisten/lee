-- 1、从例子端出发，从report_link中获取 device_id（设备ID）。
-- 2、通过device_id，关联 taji_device（太极APP设备信息），获取OAID
-- 3、MD5(OAID) 加密后关联ocpc_taiji_feedback  广告点击记录，获取点击记录，取成为例子时间最近的一条点击记录为末次归因,取计划ID、素材ID。PS:成为例子后用户还是会有点击广告的操作
-- eg:用户A在，今天有10次点击记录，其成为例子时间为  12：00 ，那么会归因于成为例子最近的一条点击记录 11：59 分，解析其计划ID、素材ID

CREATE TABLE IF NOT EXISTS dwd.dwd_xt_user_with_cost_ad_department
(
    `place_order_id`      int COMMENT 'place_order_id',
    `member_id`           int COMMENT '用户ID',
    `cat`                 string COMMENT '品类',
    `ad_department`       string COMMENT 'h5-投放部门',
    `platform`            string COMMENT '渠道',
    `platform_name`       string COMMENT '渠道(中文)',
    `h5_id`               int COMMENT 'h5id',
    `h5_owner_name`       string COMMENT 'H5归属人',
    `p_source`            string COMMENT '渠道编号',
    `pos`                 string COMMENT '版位',
    `price`               string COMMENT '价格',
    `mobile`              string COMMENT '收集手机号',
    `link_type_v1`        string COMMENT '链路类型-旧',
    `link_type_v2`        string COMMENT '链路类型-新',
    `cost_id`             string COMMENT '投放账户id',
    `ad_id`               string COMMENT '投放计划id',
    `sucai_id`            string COMMENT '投放素材id',
    `report_link`         string COMMENT '回传链接',
    `openid`              string COMMENT '支付小程序的openid',
    `unionid`             string COMMENT '微信unionid',
    `phone`               string COMMENT '手机号',
    `sales_id`            int COMMENT '销售id',
    `sales_name`          string COMMENT '销售姓名',
    `sales_sop_type`      string COMMENT '销售SOP类型',
    `department`          string COMMENT '部门',
    `user_group`          string COMMENT '组',
    `created_at`          string COMMENT '创建时间',
    `pay_time`            string COMMENT '支付时间',
    `pay_price`           string COMMENT '支付金额',
    `transaction_id`      string COMMENT '交易单号',
    `out_trade_no`        string COMMENT '内部订单号',
    `refund_time`         string COMMENT '退款时间',
    `refund_price`        string COMMENT '退款金额',
    `updated_at`          string COMMENT '更新时间',
    `trade_state`         string COMMENT '交易状态',
    `refunds`             int COMMENT '退款状态',
    `member_status`       int COMMENT '用户状态',
    `ip`                  string COMMENT '下单的ip地址',
    `wx_rel_status`       string COMMENT '加微状态',
    `wx_add_time`         string COMMENT '添加微信时间',
    `special_id`          string COMMENT '专栏id',
    `goods_name`          string COMMENT '专栏名称',
    `mch_id`              string COMMENT '交易商户号',
    `contact_ex_nickname` string COMMENT '用户昵称',
    `is_get_ticket`       string COMMENT '已领券',
    `xe_id`               string COMMENT '小鹅通ID',
    `ifcollect`           string COMMENT '是否填写问卷',
    `sex`                 string COMMENT '性别',
    `age`                 int COMMENT '年龄',
    `age_level`           string COMMENT '年龄层',
    `address`             string COMMENT '地址',
    `city_level`          string COMMENT '城市等级',
    `work`                string COMMENT '职业',
    `collect_form_name`   string COMMENT '问卷标题',
    `collect_time`        string COMMENT '问卷采集时间',
    `extra`               string COMMENT '问卷内容json',
    `country_code`        string COMMENT '国家编码',
    `cost_ad_department`  string COMMENT '账户投放部门'
)
    COMMENT '培训业务-期次用户明细-带账户投放部门'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
;

SET mapred.job.name="dwd_xt_user_with_ad_department#${datebuf}";


with cost_department AS (SELECT cost_id as cost_id -- 账户id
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
                         WHERE cost_id <> ''),
     base_xt_user AS (select *
                      from dw.dwd_xt_user
                      where dt = '${datebuf}')
INSERT OVERWRITE TABLE dwd.dwd_xt_user_with_cost_ad_department PARTITION ( dt = '${datebuf}')
select place_order_id,
       member_id,
       cat,
       a.ad_department,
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
       a.cost_id,
       ad_id,
       sucai_id,
       report_link,
       openid,
       unionid,
       phone,
       sales_id,
       sales_name,
       sales_sop_type,
       department,
       user_group,
       created_at,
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
       NVL(b.ad_department,a.ad_department) as cost_ad_department
from base_xt_user a
         left join cost_department b
                   on a.cost_id = b.cost_id
                       and to_date(a.created_at) between b.start_date and b.end_date;
