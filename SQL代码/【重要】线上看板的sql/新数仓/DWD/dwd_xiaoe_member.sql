--建表思路
--1.NULL值规范处理、脏数据处理、日期格式化
CREATE TABLE IF NOT EXISTS dwd.dwd_xiaoe_member
(
    id                  int COMMENT 'ID自增',
    platform            string COMMENT '平台',
    platform_id         string COMMENT '平台用户id',
    aid                 string COMMENT '投放计划id',
    cid                 string COMMENT '投放素材id',
    p_source            string COMMENT '渠道编号',
    openid              string COMMENT '微信openid',
    unionid             string COMMENT '微信unionid',
    mobile              string COMMENT '手机号',
    age                 string COMMENT '年龄',
    sales_id            int COMMENT '绑定销售id',
    h5_id               int COMMENT 'h5素材id',
    report_link         string COMMENT '转化回传',
    max_sale_status     int COMMENT '最大销售状态 1无转化，2待付款,3已关闭 ,4已付款-直播,5已付款-追单',
    home_work_num       int COMMENT '作业完成次数',
    is_get_ticket       int COMMENT '是否领卷 1 否 2是',
    contact_userid      string COMMENT '内部客服帐号',
    contact_ex_userid   string COMMENT '部联系人帐号',
    contact_ex_nickname string COMMENT '外部联系人昵称',
    contact_avatar      string COMMENT '企微头像',
    created_at          string COMMENT '创建时间',
    updated_at          string COMMENT '更新时间',
    intention_level     int COMMENT '意向等级 1无 2甲、3已、4丙、',
    xe_app_id           string COMMENT '小鹅店铺appid',
    special_id          string COMMENT '专栏ID',
    user_id             string COMMENT '小鹅通UserID 先匹配phone再uniond',
    department          int COMMENT '部门',
    user_group          int COMMENT '用户组',
    wx_relation_status  int COMMENT '1未添加微信,2已添加微信,3单向好友',
    is_agreement        int COMMENT '是否签协议 1 否 2是',
    is_xiaoe_form       int COMMENT '小鹅通表单 1否 2 是',
    corpid              string COMMENT '企业微信id',
    user_label          string COMMENT '用户属性标签 1、回捞',
    zl_num              int COMMENT '专栏数',
    gender              smallint COMMENT '1 男性 2女性',
    role_id             int COMMENT '用户作业角色ID',
    role_type_id        int COMMENT '用户作业用户类型ID',
    last_created_at     string COMMENT '最新训练营时间',
    last_h5_id          int COMMENT '最新h5id',
    sys_version         int COMMENT '1小鹅通 2 自有系统 3 创客 4螳螂',
    sys_shop_id         string COMMENT '店铺ID'
)
    COMMENT 'dwd层-小鹅通cms用户表'
    STORED AS orcfile;
;

INSERT OVERWRITE TABLE dwd.dwd_xiaoe_member
SELECT id
     , platform
     , platform_id
     , IF(TRIM(aid) = '', NULL, aid)                                 AS aid
     , IF(TRIM(cid) = '', NULL, cid)                                 AS cid
     , p_source
     , IF(TRIM(openid) = '', NULL, openid)                           AS openid
     , IF(TRIM(unionid) = '', NULL, unionid)                         AS unionid
     , mobile
     , IF(TRIM(age) = '', NULL, age)                                 AS age
     , sales_id
     , h5_id
     , IF(TRIM(report_link) = '', NULL, report_link)                 AS report_link
     , max_sale_status
     , home_work_num
     , is_get_ticket
     , IF(TRIM(contact_userid) = '', NULL, contact_userid)           AS contact_userid
     , IF(TRIM(contact_ex_userid) = '', NULL, contact_ex_userid)     AS contact_ex_userid
     , IF(TRIM(contact_ex_nickname) = '', NULL, contact_ex_nickname) AS contact_ex_nickname
     , IF(TRIM(contact_avatar) = '', NULL, contact_avatar)           AS contact_avatar
     , DATE_FORMAT(created_at, 'yyyy-MM-dd HH:mm:ss')                AS created_at
     , DATE_FORMAT(updated_at, 'yyyy-MM-dd HH:mm:ss')                AS updated_at
     , intention_level
     , xe_app_id
     , IF(TRIM(special_id) = '', NULL, special_id)                   AS special_id
     , IF(TRIM(xe_id) = '', NULL, xe_id)                             AS user_id
     , department
     , user_group
     , wx_relation_status
     , is_agreement
     , is_xiaoe_form
     , corpid
     , IF(TRIM(user_label) = '', NULL, user_label)                   AS user_label
     , zl_num
     , gender
     , role_id
     , role_type_id
     , DATE_FORMAT(last_created_at, 'yyyy-MM-dd HH:mm:ss')           AS last_created_at
     , last_h5_id
     , sys_version
     , sys_shop_id
FROM dw.tdlive_xiaoe_member
WHERE ID  NOT IN (
    --去除测试账号
     1019064
    ,1948363
    ,1711538
    ,1765316
    ,2332518
    ,2464780
    ,538603
    ,1738455
    ,2363006
    ,1998164
    )
;

