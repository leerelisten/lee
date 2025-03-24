
CREATE TABLE ods.ods_xiaotang_a_b_test
(
    test_name    STRING COMMENT '实验名',
    bucketlist   STRING COMMENT '分桶',
    platform     STRING COMMENT '渠道',
    platform_id  STRING COMMENT '渠道用户唯一标识',
    unionid      STRING COMMENT '小程序相关链路的用户ID',
    member_id    STRING COMMENT '用户自增ID',
    link_type    STRING COMMENT '链路类型',
    h5_id        STRING COMMENT 'h5_id',
    special_id   STRING COMMENT '期次ID',
    p_name       STRING COMMENT '当前页面',
    page_source  STRING COMMENT '来源页面',
    time_on_page STRING COMMENT '页面停留时间',
    event_id     STRING COMMENT 'e_dadan_course_sw-曝光/e_dadan_course_ck-点击',
    p_button     STRING COMMENT '点击按钮',
    p_time       STRING COMMENT '事件触发时间',
    mobile       STRING COMMENT '手机号',
    age          STRING COMMENT '年龄',
    gender       STRING COMMENT '性别',
    sale_id      STRING COMMENT '销售ID',
    p_price      STRING COMMENT '落地页价格',
    p_checked    STRING COMMENT '是否勾选协议',
    p_status     STRING COMMENT '支付状态'
) COMMENT '用户行为数据表'
    PARTITIONED BY (dt STRING COMMENT '分区字段：日期')
    STORED AS ORC
;
