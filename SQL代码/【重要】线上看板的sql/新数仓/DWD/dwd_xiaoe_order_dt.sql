CREATE TABLE IF NOT EXISTS dwd.dwd_xiaoe_order_dt
(
    id                  int COMMENT 'ID自增',
    xe_id               string COMMENT 'xiaoe 订单id',
    member_id           bigint COMMENT 'xiaoe member_id',
    user_id             string COMMENT 'xiaoe uid',
    special_id          string COMMENT '商品id',
    goods_name          string COMMENT '商品名称',
    goods_period_type   string COMMENT '商品期次类型',
    resource_type       int COMMENT '商品类型',
    cou_price           int COMMENT '优惠券抵扣金额 单位分',
    channel_info        string COMMENT '渠道来源',
    price               float COMMENT '实付价格 单位元',
    order_state         int COMMENT '订单状态',
    pay_time            string COMMENT '支付时间',
    refund_money        int COMMENT '退款金额',
    created_at          string COMMENT '创建时间',
    sync_time           int COMMENT '同步时间',
    unit_price          int COMMENT '商品单价单位分',
    pay_way             int COMMENT '支付方式',
    xe_app_id           string COMMENT '小鹅店铺appid',
    out_order_id        string COMMENT '商户单号',
    transaction_id      string COMMENT '支付单号',
    refund_created_at   string COMMENT '退款创建时间',
    department          int COMMENT '部门',
    user_group          int COMMENT '用户组',
    order_type          int COMMENT '1系统订单2录入订单',
    parent_orderno      string COMMENT '父订单号-拆单才有',
    create_uid          int COMMENT '后台创建订单的员工id',
    parent_price        float COMMENT '商品总价',
    is_agreement        tinyint COMMENT '是否同意协议',
    agree_from          string COMMENT '协议同意来源:miniapp 小程序用户协议,h5 物流表单',
    sub_mchid           string COMMENT '服务商号',
    xiaoe_order_type    string COMMENT '小鹅通订单类型',
    sys_version         tinyint COMMENT '系统版本=1是老系统，=2是新系统',
    per                 tinyint COMMENT '支付宝花呗分期期数',
    owner_id            int COMMENT '订单归属人id',
    owner_class         string COMMENT '订单归属班级/训练营',
    owner_class_name    String COMMENT '成单期次名称',
    owner_period_type   string COMMENT '成单期次类型',
    h5_id               int COMMENT 'h5_id',
    channel_pagestat_id int COMMENT '渠道页面统计ID',
    sys_shop_id         string COMMENT '店铺ID',
    conversion_stage    string COMMENT '转化阶段',
    order_coefficient   string COMMENT '订单系数',
    order_amount        string COMMENT '订单金额',
    cat                 string COMMENT '品类'

)
    COMMENT 'DWD层小鹅通订单表'
    PARTITIONED BY (dt STRING)
    STORED AS orcfile;


-- 清洗空字符串为null
DROP TABLE result;
CREATE TEMPORARY TABLE result AS
SELECT id
     , xe_id
     , user_id
     , resource_id                                                  AS special_id
     , resource_type
     , cou_price
     , IF(channel_info = '', NULL, channel_info)                    AS channel_info
     , price
     , order_state
     , IF(pay_time = '', NULL, pay_time)                            AS pay_time
     , refund_money
     , created_at
     , sync_time
     , unit_price
     , pay_way
     , xe_app_id
     , IF(out_order_id = '', NULL, out_order_id)                    AS out_order_id
     , IF(transaction_id = '', NULL, transaction_id)                AS transaction_id
     , IF(refund_created_at = '', NULL, refund_created_at)          AS refund_created_at
     , department
     , user_group
     , order_type
     , IF(parent_orderno = '', NULL, parent_orderno)                AS parent_orderno
     , create_uid
     , parent_price
     , is_agreement
     , IF(agree_from = '' OR agree_from = 'null', NULL, agree_from) AS agree_from
     , IF(sub_mchid = '', NULL, sub_mchid)                          AS sub_mchid
     , IF(xiaoe_order_type = '', NULL, xiaoe_order_type)            AS xiaoe_order_type
     , sys_version
     , per
     , owner_id
     , IF(owner_class = '', NULL, owner_class)                      AS owner_class
     , h5_id
     , channel_pagestat_id
     , sys_shop_id
FROM ods.ods_xiaoe_order_dt
WHERE dt = '${datebuf}'
  AND resource_type IN (8, 100008)
  AND order_state IN (1, 10, 11)
  AND xiaoe_order_type != '开放API导入订单'
-- 去掉price>0限制，否则会剃掉换号后的订单
-- 20250421 加上，管理台导入订单会使订单数变多
  AND price > 0;

INSERT OVERWRITE TABLE dwd.dwd_xiaoe_order_dt PARTITION (dt = '${datebuf}')
SELECT a.id
     , a.xe_id
     , NVL(vm.member_id, xm.id) AS member_id
     , a.user_id
     , a.special_id
     , xs.goods_name
     , pt.name as goods_period_type
     , a.resource_type
     , a.cou_price
     , a.channel_info
     , a.price
     , a.order_state
     , a.pay_time
     , a.refund_money
     , a.created_at
     , a.sync_time
     , a.unit_price
     , a.pay_way
     , a.xe_app_id
     , a.out_order_id
     , a.transaction_id
     , a.refund_created_at
     , a.department
     , a.user_group
     , a.order_type
     , a.parent_orderno
     , a.create_uid
     , a.parent_price
     , a.is_agreement
     , a.agree_from
     , a.sub_mchid
     , a.xiaoe_order_type
     , a.sys_version
     , a.per
     , a.owner_id
     , a.owner_class
     , xs1.goods_name
     , pt1.name as owner_period_type
     , a.h5_id
     , a.channel_pagestat_id
     , a.sys_shop_id
     , if(xs1.goods_name rlike '武当秘传太极养生功','一转',pt1.conversion_stage)
     , pt.order_coefficient
     , pt.order_amount
     , pt.cat  -- 新增品类字段
FROM result a
         -- inner join去除测试商品
         INNER JOIN
     dwd.dwd_xiaoe_special xs
     ON a.special_id = xs.special_id
         INNER JOIN
     dwd.dwd_xiaoe_special xs1
     ON a.owner_class = xs1.special_id
         LEFT JOIN
     (SELECT *
      FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY xe_id ORDER BY member_id DESC) rn FROM dwd.dwd_xiaoe_vip_member) a
      WHERE rn = 1) vm
     ON a.xe_id = vm.xe_id
         INNER JOIN -- 剔除测试账号
-- 由于xiaoe_member表中在25年之前还存在一个user_id对应多个member_id的情况，故这里直接获取最新的一个member_id
    (SELECT *
     FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY id DESC) rn FROM dwd.dwd_xiaoe_member) a
     WHERE rn = 1) xm
                    ON a.user_id = xm.user_id
         LEFT JOIN
     (SELECT id
           , xe_app_id
           , creator_id
           , title
           , resource_id
           , created_at
           , updated_at
           , type
      FROM ods.ods_xiaoe_class --班级表
     ) xc1
     ON a.owner_class = xc1.resource_id
         LEFT JOIN
     (
--              商品类型表
         SELECT id
              , name
              , order_coefficient --订单系数
              , order_amount      --订单金额
              , conversion_stage
         FROM dim.dim_crm_product_types) pt1
     ON xc1.type = pt1.id
         LEFT JOIN
     (SELECT id
           , xe_app_id
           , creator_id
           , title
           , resource_id
           , created_at
           , updated_at
           , type
      FROM ods.ods_xiaoe_class --班级表
     ) xc
     ON a.special_id = xc.resource_id
         LEFT JOIN
     (
--              商品类型表
         SELECT id
              , name
              , cat
              , order_coefficient --订单系数
              , order_amount      --订单金额
              , conversion_stage
         FROM dim.dim_crm_product_types) pt
     ON xc.type = pt.id