-- 建表思路：基于place_order，匹配H5例子、账户-计划-素材、问卷

SET mapred.job.name="dwd_xt_user_mid#${datebuf}";
USE dw;
CREATE TABLE IF NOT EXISTS dw.dwd_xt_user_mid
(
    place_order_id      int COMMENT 'place_order_id',
    member_id           int COMMENT '用户ID',
    cat                 string COMMENT '品类',
    ad_department       string COMMENT '投放部门',
    platform            string COMMENT '渠道',
    platform_name       string COMMENT '渠道(中文)',
    h5_id               int COMMENT 'h5id',
    h5_owner_name       string COMMENT 'h5归属人',
    p_source            string COMMENT '渠道编号',
    pos                 string COMMENT '版位',
    price               string COMMENT '价格',
    mobile              string COMMENT '收集手机号',
    link_type_v1        string COMMENT '链路类型-旧', -- x元有/无手机号
    link_type_v2        string COMMENT '链路类型-新', -- 小程序加微,获客助手,企微活码,新一键授权,无
    cost_id             string COMMENT '投放账户id',
    ad_id               string COMMENT '投放计划id',
    sucai_id            string COMMENT '投放素材id',
    report_link         string COMMENT '回传链接',
    openid              string COMMENT '支付小程序的openid',
    unionid             string COMMENT '微信unionid',
    phone               string COMMENT '手机号',
    sales_id            int COMMENT '销售id',
    sales_name          string COMMENT '销售姓名',
    sales_sop_type      string COMMENT '销售SOP类型',
    department          string COMMENT '部门',
    user_group          string COMMENT '组',
    created_at          string COMMENT '创建时间',
    pay_time            string COMMENT '支付时间',
    pay_price           string COMMENT '支付金额',
    transaction_id      string COMMENT '交易单号',
    out_trade_no        string COMMENT '内部订单号',
    refund_time         string COMMENT '退款时间',
    refund_price        string COMMENT '退款金额',
    updated_at          string COMMENT '更新时间',
    trade_state         string COMMENT '交易状态',    -- SUCCESS/PREPARE:成功/临时用户池,REFUND:已退款
    refunds             int COMMENT '退款状态',       -- 0:无退款,1:已退款
    member_status       int COMMENT '用户状态',       -- 1:有效用户
    ip                  string COMMENT '下单的ip地址',
    wx_rel_status       string COMMENT '加微状态',    -- 1:未添加,2:已添加,3:单向好友
    wx_add_time         string COMMENT '添加微信时间',
    special_id          string COMMENT '专栏id',
    goods_name          string COMMENT '专栏名称',
    mch_id              string COMMENT '交易商户号',
    contact_ex_nickname string COMMENT '用户昵称',
    is_get_ticket       string COMMENT '已领券',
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
    group_sales_id    int COMMENT '归属集团账号销售',
    group_sales_department string COMMENT '归属集团账号销售部门',
    group_sales_user_group string COMMENT '归属集团账号销售用户组',
    group_sales_account     string COMMENT '归属集团账号销售账号',
    sales_account           string COMMENT '接量销售账号'
)
    COMMENT '培训业务-期次用户明细-中间表'
    STORED AS ORC;

SET hive.exec.compress.output=true;
SET mapred.output.compress=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
SET io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
SET mapreduce.map.memory.mb=8196;
SET mapreduce.reduce.memory.mb=8196;
-- -- SET hive.execution.engine = tez;
SET hive.exec.parallel=true;
SET mapred.map.tasks =20;
-- set mapred.reduce.tasks = 10;
SET hive.exec.parallel.thread.number=12;
-- 更新记录
-- 20240808 添加腾讯公众号关注渠道，与肖傲沟通和腾讯区分开来
-- 20240812 当渠道为“腾讯公众号关注时”从report_link中抓取投放计划id
-- 20240821 新增百度解析规则,使用宏参数解析(百度搜索)
-- 20240821 新增百度素材ID,用宏参数解析(百度搜索)
-- 20240822 解析腾讯渠道下投放计划ID情况D
-- 20240902 H5_id全部使用线上维表
-- 20240912 头条直播换直播间或渠道加微导致根据回传链接clickid解析不出计划，修复该问题；增加tencent、fenxiao、xiaotangsiyu的转译；修改加微时间判断逻辑分割线为0805
-- 待调整
-- 腾讯账户计划解析办法可能需要调整qz_gdt|gdt_vid,先和click表中的clickid关联,然后再和click表中report_link中的request_id|impression_id关联


DROP TABLE IF EXISTS base_user_row_data;
CREATE TEMPORARY TABLE base_user_row_data AS
SELECT t1.id
     , t1.member_id
     , t3.cat
     , t1.platform
     , nvl(t6.rights_owner_h5_id,t1.h5_id)  as h5_id--250626 优先取换号报名表里的h5id
     , t1.p_source
     , t1.report_link
     , CASE
           WHEN t1.p_source = '' OR t1.p_source IS NULL
               THEN NVL(SUBSTR(SPLIT(t1.report_link, 'p_source=')[1], 0, 3), '无')
           ELSE t1.p_source
    END                                                    AS p_source_1 -- 为匹配手工h5维表中的p_source为空的定义为“无”的情况
     , CASE
           WHEN t1.platform = 'douyin' AND t1.report_link RLIKE 'live_' -- 优化判断方式,避免reportlink中无意包含了live字段
               THEN 'live'
           ELSE '无'
    END                                                    AS live       -- 为匹配手工h5维表中头条渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
     , CASE
           WHEN t1.platform = 'baidu'
               THEN CASE
                        WHEN t1.report_link LIKE '%a_id=ss%'
                            THEN 'a_id=ss'
                        WHEN t1.report_link LIKE '%a_id=xxl%'
                            THEN 'a_id=xxl'
                        ELSE '无'
               END
           ELSE '无'
    END                                                    AS a_id       -- 为匹配手工h5维表中百度渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
     , CASE
           WHEN t1.platform = 'wx' AND t1.report_link LIKE '%form_type=2%'
               THEN 'form_type=2'
           ELSE '无'
    END                                                    AS form_type  -- 为匹配手工h5维表中腾讯渠道下回传的特殊参数作为匹配参数，其他情况定义为“无”
     , t1.openid
     , t4.unionid                                                        -- 微信从place_member中取
     , t4.mobile                                           AS phone      -- 手机号从place_member中取
     , t1.sales_id
     , t2.name                                             AS sales_name
     , SPLIT(ps.clean_name, '_')[0]                        AS sales_real_name
     -- 单独处理250309 ~ 250311 期次销售对应的部门 取其最新的部门 组。4月25日再次调整，口径为0424、0426期次按照最新架构处理
     , CASE
           WHEN SUBSTR(t3.goods_name, 2, 6) IN ('250309', '250311', '250313', '250424', '250426')
               THEN NVL(dept2.name, '其他')
     -- 20250704切换销售架构 以下special_id 取自7月4号的有效例子
           WHEN t1.special_id IN (  'p_68552013e4b0694ca0cbfb36'
                                   ,'p_685e4153e4b0694ca0d105f3'
                                   ,'co_2zHt5vOV8oX2lPY9VcWQY9yejHp'
                                   ,'p_68651baae4b0694c5af8f957'
                                   ,'co_2zHwTsqDuyzGJOtNehDgDd0o3rk'
                                   ,'p_686549afe4b0694ca0d57678'
                                   ,'p_6864da9ae4b0694ca0d4fa2b'
                                   ,'p_6855197de4b0694ca0cbf1d3'
                                   ,'p_685f8129e4b0694c5af53f77'
                                   ,'p_67aaf4b7e4b0694c5a8f33a9'
                                   ,'p_6857be8ce4b0694ca0ccfe48'
                                   ,'p_68676d92e4b0694ca0d6eb36'
                                   ,'p_68676d64e4b0694ca0d6eb0a')
                THEN NVL(dept2.name, '其他')
           ELSE NVL(dept.name, '其他')
    END                                                    AS department
     , CASE
           WHEN SUBSTR(t3.goods_name, 2, 6) IN ('250309', '250311', '250313', '250424', '250426')
               THEN NVL(grp2.name, '其他')
           WHEN t1.special_id IN (  'p_68552013e4b0694ca0cbfb36'
                                   ,'p_685e4153e4b0694ca0d105f3'
                                   ,'co_2zHt5vOV8oX2lPY9VcWQY9yejHp'
                                   ,'p_68651baae4b0694c5af8f957'
                                   ,'co_2zHwTsqDuyzGJOtNehDgDd0o3rk'
                                   ,'p_686549afe4b0694ca0d57678'
                                   ,'p_6864da9ae4b0694ca0d4fa2b'
                                   ,'p_6855197de4b0694ca0cbf1d3'
                                   ,'p_685f8129e4b0694c5af53f77'
                                   ,'p_67aaf4b7e4b0694c5a8f33a9'
                                   ,'p_6857be8ce4b0694ca0ccfe48'
                                   ,'p_68676d92e4b0694ca0d6eb36'
                                   ,'p_68676d64e4b0694ca0d6eb0a')
               THEN NVL(grp2.name, '其他')
           ELSE NVL(grp.name, '其他')
    END                                                    AS user_group
     , t1.created_at
     , t1.pay_time
     , t1.price / 100                                      AS pay_price
     , t1.transaction_id
     , t1.out_trade_no
     , t1.refund_time
     , t1.refund_price
     , t1.updated_at
     , t1.trade_state
     , t1.refunds
     , t1.member_status
     , t1.ip
     , t1.wx_rel_status
     , t1.special_id
     , REGEXP_REPLACE(TRIM(t3.goods_name), '【2024', '【24') AS goods_name
     , t1.mch_id
     , t5.xe_id
     , t2.corp_userid
      ,t1.group_sales_id
     -- 单独处理250309 ~ 250311 期次销售对应的部门 取其最新的部门 组。4月25日再次调整，口径为0424、0426期次按照最新架构处理
     , CASE
           WHEN SUBSTR(t3.goods_name, 2, 6) IN ('250309', '250311', '250313', '250424', '250426')
               THEN NVL(deptjt2.name, '其他')
    -- 20250704切换销售架构 以下special_id 取自7月4号的有效例子
           WHEN t1.special_id IN (  'p_68552013e4b0694ca0cbfb36'
               ,'p_685e4153e4b0694ca0d105f3'
               ,'co_2zHt5vOV8oX2lPY9VcWQY9yejHp'
               ,'p_68651baae4b0694c5af8f957'
               ,'co_2zHwTsqDuyzGJOtNehDgDd0o3rk'
               ,'p_686549afe4b0694ca0d57678'
               ,'p_6864da9ae4b0694ca0d4fa2b'
               ,'p_6855197de4b0694ca0cbf1d3'
               ,'p_685f8129e4b0694c5af53f77'
               ,'p_67aaf4b7e4b0694c5a8f33a9'
               ,'p_6857be8ce4b0694ca0ccfe48'
               ,'p_68676d92e4b0694ca0d6eb36'
               ,'p_68676d64e4b0694ca0d6eb0a')
               THEN NVL(deptjt2.name, '其他')
           ELSE NVL(deptjt.name, '其他')
    END                                                    AS group_sales_department
     , CASE
           WHEN SUBSTR(t3.goods_name, 2, 6) IN ('250309', '250311', '250313', '250424', '250426')
               THEN NVL(grpjt2.name, '其他')
           WHEN t1.special_id IN (  'p_68552013e4b0694ca0cbfb36'
               ,'p_685e4153e4b0694ca0d105f3'
               ,'co_2zHt5vOV8oX2lPY9VcWQY9yejHp'
               ,'p_68651baae4b0694c5af8f957'
               ,'co_2zHwTsqDuyzGJOtNehDgDd0o3rk'
               ,'p_686549afe4b0694ca0d57678'
               ,'p_6864da9ae4b0694ca0d4fa2b'
               ,'p_6855197de4b0694ca0cbf1d3'
               ,'p_685f8129e4b0694c5af53f77'
               ,'p_67aaf4b7e4b0694c5a8f33a9'
               ,'p_6857be8ce4b0694ca0ccfe48'
               ,'p_68676d92e4b0694ca0d6eb36'
               ,'p_68676d64e4b0694ca0d6eb0a')
               THEN NVL(grpjt2.name, '其他')
           ELSE NVL(grpjt.name, '其他')
    END                                                    AS group_sales_user_group
      ,t7.name     AS group_sales_account
      ,concat(t2.name,'(',t2.id,')')     AS sales_account
FROM (SELECT * FROM ods.ods_place_order_dt WHERE dt = '${datebuf}') t1
         LEFT JOIN ods.ods_place_sales t2
                   ON t1.sales_id = t2.id
         LEFT JOIN ods.ods_place_sales tjt2 --250815 关联集团销售 6月底上线集团账号接量 7月4号调整了销售架构，复刻department逻辑
                   ON t1.group_sales_id = tjt2.id
         LEFT JOIN ods.ods_place_sales t7
                   ON t1.group_sales_id = t7.id
         INNER JOIN dwd.dwd_xiaoe_special t3
                    ON t1.special_id = t3.special_id
         LEFT JOIN dwd.dwd_place_sales ps
                   ON t2.id = ps.id
         LEFT JOIN ods.ods_place_member t4
                   ON t1.member_id = t4.id
         LEFT JOIN ods.ods_xiaoe_member t5
                   ON t1.member_id = t5.id
         LEFT JOIN (SELECT * FROM ods.ods_crm_department_group WHERE parentid = 0) dept
                   ON t1.department = dept.id
         LEFT JOIN (SELECT * FROM ods.ods_crm_department_group WHERE parentid != 0) grp
                   ON t1.user_group = grp.id
         LEFT JOIN (SELECT * FROM ods.ods_crm_department_group WHERE parentid = 0) dept2 -- 0309 ~0313 销售使用最新的部门
                   ON t2.department = dept2.id
         LEFT JOIN (SELECT * FROM ods.ods_crm_department_group WHERE parentid != 0) grp2
                   ON t2.user_group = grp2.id
         LEFT JOIN (SELECT * FROM ods.ods_crm_department_group WHERE parentid = 0) deptjt
                   ON t1.group_sales_department = deptjt.id
         LEFT JOIN (SELECT * FROM ods.ods_crm_department_group WHERE parentid != 0) grpjt
                   ON t1.group_sales_user_group = grpjt.id
         LEFT JOIN (SELECT * FROM ods.ods_crm_department_group WHERE parentid = 0) deptjt2
                   ON tjt2.department = deptjt2.id
         LEFT JOIN (SELECT * FROM ods.ods_crm_department_group WHERE parentid != 0) grpjt2
                   ON tjt2.user_group = grpjt2.id
         LEFT JOIN (select * from dwd.dwd_crm_order_rights_owner where rights_owner_h5_id<>0) t6
                   ON t5.xe_id = t6.user_id and t1.special_id=t6.owner_class
;


DROP TABLE IF EXISTS base_user;
CREATE TEMPORARY TABLE base_user AS
SELECT t1.id
     , t1.member_id
     , t1.platform
     , t1.h5_id
     , t1.cat
     , t1.p_source
     , t1.report_link
     , t1.p_source_1
     , t1.live
     , t1.a_id
     , t1.form_type
     , t1.openid
     , t1.unionid
     , t1.phone
     , t1.sales_id
     , t1.sales_real_name                                     AS sales_name
     , COALESCE(tmp.actual_version_unified, ai.ai_type, '无') AS sales_sop_type
     , CASE
    -- 3月20日更改：更改AI的打标逻辑，0309期-0321期按照陈雪萍提供的维表进行打标。3月21日之后按照系统配置进行打标。
           WHEN SUBSTR(t1.goods_name, 2, 6) BETWEEN '250301' AND '250321' AND tmp.is_ai = 1
               THEN CONCAT('AI-', t1.department)
           WHEN SUBSTR(t1.goods_name, 2, 6) BETWEEN '250301' AND '250321' AND
                (tmp.is_ai = 0 OR tmp.goods_name IS NULL)
               THEN CONCAT('人工-', t1.department)
           WHEN SUBSTR(t1.goods_name, 2, 6) > '250321' AND (ai.goods_name IS NOT NULL) AND
                (ai.sales_id IS NOT NULL) THEN CONCAT('AI-', t1.department)

           WHEN SUBSTR(t1.goods_name, 2, 6) > '250321'
               AND ai.sales_id IS NULL
               AND t1.sales_id > 0 THEN CONCAT('人工-', t1.department)
           ELSE t1.department
    END                                                       AS department
     , t1.user_group
     , t1.created_at
     , t1.pay_time
     , t1.pay_price
     , t1.transaction_id
     , t1.out_trade_no
     , t1.refund_time
     , t1.refund_price
     , t1.updated_at
     , t1.trade_state
     , t1.refunds
     , t1.member_status
     , t1.ip
     , t1.wx_rel_status
     , t1.special_id
     , t1.goods_name
     , t1.mch_id
     , t1.xe_id
     , t1.corp_userid
      ,t1.group_sales_id
     , CASE
    -- 3月20日更改：更改AI的打标逻辑，0309期-0321期按照陈雪萍提供的维表进行打标。3月21日之后按照系统配置进行打标。
           WHEN SUBSTR(t1.goods_name, 2, 6) BETWEEN '250301' AND '250321' AND tmp.is_ai = 1
               THEN CONCAT('AI-', t1.group_sales_department)
           WHEN SUBSTR(t1.goods_name, 2, 6) BETWEEN '250301' AND '250321' AND
                (tmp.is_ai = 0 OR tmp.goods_name IS NULL)
               THEN CONCAT('人工-', t1.group_sales_department)
           WHEN SUBSTR(t1.goods_name, 2, 6) > '250321' AND (ai.goods_name IS NOT NULL) AND
                (ai.sales_id IS NOT NULL) THEN CONCAT('AI-', t1.group_sales_department)

           WHEN SUBSTR(t1.goods_name, 2, 6) > '250321'
               AND ai.sales_id IS NULL
               AND t1.sales_id > 0 THEN CONCAT('人工-', t1.group_sales_department)
           ELSE t1.group_sales_department
    END                                                       AS group_sales_department
      ,t1.group_sales_user_group
      ,t1.group_sales_account
      ,t1.sales_account
FROM base_user_row_data t1
         LEFT JOIN (SELECT * FROM dws.dws_ai_sales_dt WHERE dt = '${datebuf}') ai -- 20250311增加AI销售清单
                   ON t1.sales_id = ai.sales_id
                       AND t1.goods_name = ai.goods_name
         LEFT JOIN dim.dim_ai_sales_250321_changes_in tmp -- 20250320增加陈雪萍AI标签
                   ON t1.goods_name = tmp.goods_name
                       AND t1.sales_real_name = tmp.sales_real_name
;


DROP TABLE IF EXISTS base_user_add_adid;
CREATE TEMPORARY TABLE base_user_add_adid AS
SELECT t1.id
     , t1.member_id
     , t1.platform
     , t1.h5_id
     , t1.cat
     , t1.p_source
     , t1.report_link
     , t1.p_source_1
     , t1.live
     , t1.a_id
     , t1.form_type
     , t1.openid
     , t1.unionid
     , t1.phone
     , t1.sales_id
     , t1.sales_name
     , t1.sales_sop_type
     , t1.department
     , t1.user_group
     , t1.created_at
     , t1.pay_time
     , t1.pay_price
     , t1.transaction_id
     , t1.out_trade_no
     , t1.refund_time
     , t1.refund_price
     , t1.updated_at
     , t1.trade_state
     , t1.refunds
     , t1.member_status
     , t1.ip
     , t1.special_id
     , t1.goods_name
     , t1.mch_id
     , t1.xe_id
     , t1.corp_userid
     , t2.wx_rel_status
     , t2.wx_add_time
     , t2.ad_id
     , t2.sucai_id
     , t2.cost_id_fb
     , t2.country_code
      ,t1.group_sales_id
      ,t1.group_sales_department
      ,t1.group_sales_user_group
      ,t1.group_sales_account
      ,t1.sales_account
FROM base_user t1
         LEFT JOIN
     dws.dws_place_order_ad_parse_dt t2
     ON t1.id = t2.place_order_id
;


-- 关联h5线上维表
DROP TABLE IF EXISTS mid_v2;
CREATE TEMPORARY TABLE mid_v2 AS
SELECT t1.id
     , t1.member_id
     , t1.platform
     , t1.h5_id
     , t1.p_source
     , t1.report_link
     , t1.openid
     , t1.unionid
     , t1.phone
     , t1.sales_id
     , t1.sales_name
     , t1.sales_sop_type
     , t1.department
     , t1.user_group
     , t1.created_at
     , t1.pay_time
     , t1.pay_price
     , t1.transaction_id
     , t1.out_trade_no
     , t1.refund_time
     , t1.refund_price
     , t1.updated_at
     , t1.trade_state
     , t1.refunds
     , t1.member_status
     , t1.ip
     --,t1.wx_rel_status
     , t1.special_id
     , t1.goods_name
     , t1.mch_id
     , t1.xe_id
     , t1.corp_userid
     , t1.wx_rel_status
     , t1.wx_add_time
     , NVL(t1.cat, t2.cat) AS cat
     , t2.platform_section AS pos
     , t2.link_type        AS link_type_v1
     , t2.d_link_type      AS link_type_v2
     , t2.platform_name
     , t2.price
     , t2.mobile
     , t1.cost_id_fb
     , t1.ad_id
     , t1.sucai_id
     , t1.country_code
     , t2.ad_department
     , t2.h5_owner_name
     ,t1.group_sales_id
      ,t1.group_sales_department
      ,t1.group_sales_user_group
      ,t1.group_sales_account
      ,t1.sales_account
FROM base_user_add_adid t1
         LEFT JOIN
     (SELECT h5_id
                 , category as cat
                 , ad_department
                 , platform
                 , NVL(IF(pltf.long_name = '腾讯pcad', '腾讯', pltf.long_name), platform)           platform_name    -- 20240808 添加腾讯公众号关注渠道，与肖傲沟通和腾讯区分开来
                 , CASE
                       WHEN platform_section = '腾讯视频号付费流' THEN '腾讯视频号直播付费流'
                       WHEN platform_section = '腾讯视频号免费流' THEN '腾讯视频号直播免费流'
                       WHEN platform_section = '腾讯视频号直播' THEN '腾讯视频号直播免费流'
                       WHEN platform_section = '腾讯视频号' AND
                            platform IN ('wx', 'wxpcad', 'wxyoulianghui', 'wxyoulianhui')
                           THEN '腾讯视频号信息流'
              -- 24.12.30 数据标准化暂时添加到此
                       ELSE IF(platform_section IS NULL OR platform_section IN ('其它', ''), '其他',
                               platform_section) END                                                platform_section -- 20240808 腾讯公众号关注渠道的腾讯视频号不做映射处理，与肖傲确认，和腾讯渠道下面的腾讯视频号是两码事
                 , CONCAT(CAST(CASE
                                   WHEN PMOD(price, 100) = 0 THEN CAST(ROUND(price / 100, 0) AS int)
                                   ELSE CAST(ROUND(price / 100, 2) AS string) END AS string), '元',
                          IF(mobile_show IN (1, 2), '有手机号', '无手机号'))                        link_type
                 , NVL(lt.long_name, '无')                                                          d_link_type
                 , IF(mobile_show IN (1, 2), '有手机号', '无手机号')                                mobile
                 , CONCAT(CAST(CASE
                                   WHEN PMOD(price, 100) = 0 THEN CAST(ROUND(price / 100, 0) AS int)
                                   ELSE CAST(ROUND(price / 100, 2) AS string) END AS string), '元') price
                 , SPLIT(sa.clean_name, '_')[0] AS                                                  h5_owner_name
                 , h5.start_date
                 , h5.end_date
            FROM dim.dim_place_h5_zip h5
                     LEFT JOIN (SELECT full_name, long_name
                                FROM ods.ods_place_config
                                WHERE type = 'platform'
                                  AND parent_name = '') pltf
                               ON h5.platform = pltf.full_name
                     LEFT JOIN (SELECT full_name, long_name
                                FROM ods.ods_place_config
                                WHERE type = 'link_type') lt
                               ON h5.link_type = lt.full_name
                     LEFT JOIN (SELECT id, clean_name FROM dwd.dwd_place_sales) sa
                               ON h5.owner_uid = sa.id
            ) t2
     ON t1.h5_id = t2.h5_id and to_date(t1.created_at) between t2.start_date and t2.end_date
;


-- 关联xiaoe_member和问卷表获取问卷信息
DROP TABLE IF EXISTS mid_v4;
CREATE TEMPORARY TABLE mid_v4 AS
SELECT t1.*
     , REGEXP_REPLACE(t2.contact_ex_nickname, '\n|\t|\r', '')           contact_ex_nickname
     , CASE
           WHEN t2.is_get_ticket = 2 AND
                DATEDIFF('${datebuf}',
                         FROM_UNIXTIME(UNIX_TIMESTAMP(SUBSTR(t1.goods_name, 2, 6), 'yyMMdd'), 'yyyy-MM-dd')) >= 3
               THEN '2是'
           ELSE '1否' END                                               is_get_ticket
     , IF(t3.user_id IS NOT NULL, 1, 0)                                 ifcollect
     , NVL(IF(TRIM(t3.sex) = '', NULL, t3.sex), '未填写')               sex
     , NVL(t3.age, 0)                                                   age
     , NVL(IF(TRIM(t3.age_level) = '', NULL, t3.age_level), '未填写')   age_level
     , NVL(IF(TRIM(t3.address) = '', NULL, t3.address), '未填写')       address
     , NVL(IF(TRIM(t3.city_level) = '', NULL, t3.city_level), '未填写') city_level
     , NVL(IF(TRIM(t3.work) = '', NULL, t3.work), '未填写')             work
     , NVL(t3.form_name, '未填写')                                      form_name
     , NVL(t3.collect_time, '未填写')                                   collect_time
     , NVL(t3.extra_original, '未填写')                                 extra
FROM mid_v2 t1
         LEFT JOIN ods.ods_xiaoe_member t2
                   ON t1.member_id = t2.id
         LEFT JOIN (SELECT * FROM dws.dws_sale_questionnaire_dt WHERE dt = '${datebuf}') t3
                   ON t2.xe_id = t3.user_id
                       AND t1.cat = t3.cat
;


INSERT
    OVERWRITE
    TABLE dw.dwd_xt_user_mid
SELECT id                                                                     AS place_order_id
     , member_id
     , cat
     , ad_department
     , platform
     , IF(platform_name = '' OR platform_name IS NULL, '其他', platform_name) AS platform_name
     , h5_id
     , h5_owner_name
     , p_source
     , IF(pos = '' OR pos IS NULL, '其他', pos)                               AS pos
     , price
     , mobile
     , link_type_v1
     , link_type_v2
     , cost_id_fb
     , ad_id
     , sucai_id
     , report_link
     , openid
     , unionid
     , phone
     , sales_id
     , sales_name
     , sales_sop_type
     , department
     , user_group
     , created_at
     , pay_time
     , pay_price
     , transaction_id
     , out_trade_no
     , refund_time
     , refund_price
     , updated_at
     , trade_state
     , refunds
     , member_status
     , ip
     , wx_rel_status
     , wx_add_time
     , special_id
     , goods_name
     , mch_id
     , contact_ex_nickname
     , is_get_ticket
     , xe_id
     , ifcollect
     , sex
     , age
     , age_level
     , address
     , city_level
     , work
     , form_name
     , collect_time
     , extra
     , country_code
      ,group_sales_id
      ,group_sales_department
      ,group_sales_user_group
      ,group_sales_account
      ,sales_account
FROM mid_v4;