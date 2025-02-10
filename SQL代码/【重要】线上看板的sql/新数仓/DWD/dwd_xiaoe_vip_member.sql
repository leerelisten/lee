CREATE TABLE IF NOT EXISTS dwd.tdlive_xiaoe_vip_member
(
    `id`                              int COMMENT 'ID自增',
    `class_id`                        int COMMENT '班级',
    `class_sales_id`                  int COMMENT '班主任ID',
    `class_wx_relation_status`        smallint COMMENT '班主微信关系 1=>未添加微,2=>已添加微信,3=>单向好友',
    `finish_course_num`               smallint COMMENT '完课次数',
    `home_work_num`                   smallint COMMENT '作业次数',
    `teacher_comment_num`             smallint COMMENT '点评次数',
    `created_at`                      string COMMENT '添加时间',
    `updated_at`                      string COMMENT '修改时间',
    `xiaoe_member_id`                 int COMMENT 'xiaoe_member的id',
    `xiaoe_order_resource_id`         string COMMENT 'xiaoe_order的resource_id',
    `xe_app_id`                       string COMMENT '小鹅店铺appid',
    `xiaoe_order_id`                  string COMMENT 'xiaoe_order的xe_id',
    `pay_time`                        timestamp COMMENT '付款时间',
    `last_learn_time`                 timestamp COMMENT '最近一次上课时间',
    `last_follow_time`                timestamp COMMENT '最新跟进时间',
    `explain_num`                     int COMMENT '精讲课完课数',
    `practise_num`                    int COMMENT '代练课完课数',
    `alive_num`                       int COMMENT '直播课完课数',
    `order_state`                     int COMMENT '订单状态 1成功,11部分退款,10全额退款',
    `class_wx_created_at`             timestamp COMMENT '班主任加微时间',
    `teacher_assigns_created_at`      timestamp COMMENT '分配班主任时间',
    `grow_video_status`               smallint COMMENT '成长视频状态 1未生成 2已生成',
    `grow_video_owner_watched_status` smallint COMMENT '成长视频查看状态 1未查看 2 已查看',
    `big_course_status`               smallint COMMENT '高徒课成交 1未成交 2已成交',
    `delay_status`                    tinyint COMMENT '延期状态 0  正常 1 延期中',
    `show_delay`                      tinyint COMMENT '延期入口开关 0 关 1 开'
)
    COMMENT '付费学员表'
    STORED AS ORC;

TRUNCATE TABLE dwd.tdlive_xiaoe_vip_member;

INSERT INTO dwd.tdlive_xiaoe_vip_member
SELECT id
     , class_id
     , class_sales_id
     , class_wx_relation_status
     , finish_course_num
     , home_work_num
     , teacher_comment_num
     , created_at
     , updated_at
     , xiaoe_member_id                                                       AS member_id
     , xiaoe_order_resource_id                                               AS special_id
     , xe_app_id
     , xiaoe_order_id                                                        AS order_id
     , pay_time
     , IF(last_learn_time = '', NULL, last_learn_time)                       AS last_learn_time
     , IF(last_follow_time = '', NULL, last_follow_time)                     AS last_follow_time
     , explain_num
     , practise_num
     , alive_num
     , order_state
     , IF(class_wx_created_at = '', NULL, class_wx_created_at)               AS class_wx_created_at
     , IF(teacher_assigns_created_at = '', NULL, teacher_assigns_created_at) AS teacher_assigns_created_at
     , grow_video_status
     , grow_video_owner_watched_status
     , big_course_status
     , delay_status
     , show_delay
FROM dw.tdlive_xiaoe_vip_member
-- 去除测试账号
WHERE xiaoe_member_id NOT IN (
                              '1948363',
                              '2332518',
                              '1738455',
                              '538603',
                              '1765316',
                              '1998164',
                              '2363006'
    );