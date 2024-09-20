set mapred.job.name="app_event_log_course#${datebuf}";

use edw;

CREATE EXTERNAL TABLE IF NOT EXISTS edw.app_event_log_course
(
--请求信息
    u_timestamp    TIMESTAMP COMMENT '东八区时间1',
    u_backtime     FLOAT COMMENT 'php层响应时间',
    u_responsetime FLOAT COMMENT '完整服务响应时间',
    u_host         STRING COMMENT '服务器内网ip',
    u_xff          STRING COMMENT '客户端ip',
    u_status       STRING COMMENT 'http状态',
    u_size         INT COMMENT 'http返回大小',
    u_agent        STRING COMMENT '客户端agent',
    u_method       STRING COMMENT 'http方法',
    u_div          STRING COMMENT '客户端版本号,用于标志客户端产品的不同软件版本',
    u_dic          STRING COMMENT '客户端渠道代码',
    u_client       STRING COMMENT '客户端类型',
    u_ver          STRING COMMENT '服务端版本',
    u_uuid         STRING COMMENT '用户设备号(md5)',
    u_width        INT COMMENT '屏幕尺寸——宽',
    u_height       INT COMMENT '屏幕尺寸——高',
    u_lon          STRING COMMENT '用户位置——经度',
    u_lat          STRING COMMENT '用户位置——纬度',
    u_province     STRING COMMENT '用户省份',
    u_city         STRING COMMENT '用户城市',
    u_netop        STRING COMMENT '网络运营商',
    u_nettype      STRING COMMENT '网络类型',
    u_sdkversion   STRING COMMENT 'android 系统版本号',
    u_model        STRING COMMENT 'ios:固件版本, android:手机模型',
    u_device       STRING COMMENT 'model+sdkversion',
    u_device_s     STRING COMMENT 'ios:设备型号, android:设备',
    u_manufacture  STRING COMMENT '厂商',
    u_bigger_json  STRING COMMENT '其他字段-json',
    u_event_id     STRING COMMENT '事件ID，用于区分秀舞拍摄各行为',
    p_source       STRING COMMENT '来源ID',
    h5_id          int COMMENT 'h5素材id',
    platform       string COMMENT '平台',
    platform_id    string COMMENT '平台用户id',
    clickid        string COMMENT '抖音素材点击的clickid',
    member_id      string COMMENT '用户表自增id',
    p_openid_wx    string COMMENT '小程序uuid',
    p_name         string COMMENT '曝光元素以及点击交互',
    p_link         string COMMENT '跳转链接',
    p_status       int COMMENT '支付状态',
    p_mobile       string COMMENT '手机号',
    p_age          string COMMENT '年龄段',
    p_type         int COMMENT '是否授权',
    p_time         int COMMENT '停留时长',
    p_page         string COMMENT '曝光元素',
    p_state        string COMMENT '页面详情',
    p_openid       string COMMENT '用户唯一标识',
    extra_json     string COMMENT '扩展字段',
    unionid        string COMMENT '',
    p_value        string COMMENT '页面详细交互',
    mobile         string COMMENT '手机号',
    p_oid          string COMMENT '活动投放id同h5_id'
)
    COMMENT '培训主题数仓-前段引流页面埋点明细'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/edw/app_event_log_course'
;



set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=4096;
set mapreduce.reduce.memory.mb=4096;
set hive.execution.engine = tez;

insert
    OVERWRITE
    table edw.app_event_log_course
    PARTITION (dt = '${datebuf}')


select u_timestamp
     , u_backtime
     , u_responsetime
     , u_host   
     , u_xff
     , u_status
     , u_size
     , u_agent
     , u_method
     , u_div
     , u_dic
     , u_client
     , u_ver
     , u_uuid
     , u_width
     , u_height
     , u_lon
     , u_lat
     , u_province     
     , u_city
     , u_netop
     , u_nettype
     , u_sdkversion
     , u_model
     , u_device
     , u_device_s
     , u_manufacture   
     , u_bigger_json
     , u_event_id
     , p_source
     , get_json_object(u_bigger_json, '$.u_h5_id')       h5_id       --活动投放id
     , get_json_object(u_bigger_json, '$.u_platform')    platform    --平台
     , get_json_object(u_bigger_json, '$.u_platform_id') platform_id --本地ID
     , get_json_object(u_bigger_json, '$.u_clickid')     clickid     --抖音素材点击的clickid
     , get_json_object(u_bigger_json, '$.u_member_id')   member_id   --用户表自增id
     , get_json_object(u_bigger_json, '$.u_p_openid_wx') p_openid_wx --小程序uuid
     , get_json_object(u_bigger_json, '$.u_p_name')      p_name      --各页面
     , get_json_object(u_bigger_json, '$.u_p_link')      p_link      --跳转链接
     , get_json_object(u_bigger_json, '$.u_p_status')    p_status    --支付状态
     , get_json_object(u_bigger_json, '$.u_p_mobile')    p_mobile    --手机号
     , get_json_object(u_bigger_json, '$.u_p_age')       p_age       --年龄段
     , get_json_object(u_bigger_json, '$.u_p_type')      p_type      --是否已授权
     , get_json_object(u_bigger_json, '$.u_p_time')      p_time      --停留时长
     , get_json_object(u_bigger_json, '$.u_p_page')      p_page      --乐学作业页面
     , get_json_object(u_bigger_json, '$.u_p_state')     p_state
     , get_json_object(u_bigger_json, '$.u_p_openid')    p_openid
     , get_json_object(u_bigger_json, '$.u_extra_json')  extra_json
     , get_json_object(u_bigger_json, '$.u_unionid')     unionid
     , get_json_object(u_bigger_json, '$.u_p_value')     p_value
     , get_json_object(u_bigger_json, '$.u_mobile')      mobile
     , get_json_object(u_bigger_json, '$.u_p_oid')       p_oid
	  , get_json_object(u_bigger_json, '$.u_p_if_course') p_if_course
	  
from edw.app_event_log
where dt = '${datebuf}'
  and u_event_id IN (
                     'e_dadan_course_sw', 'e_dadan_course_ck', 'e_dadan_course_sw_time', 'e_mp_lexue_page_sw',
                     'e_mp_lexue_page_ck', 'e_mp_lexue_element_sw', 'e_wan_course_activity_sw',
                     'e_wan_course_activity_button_sw', 'e_wan_course_activity_button_ck',
                     'e_student_growth_report_page_sw', 'e_student_growth_report_page_sw_status',
                     'e_student_growth_report_page_ck', 'e_dadan_paysuccesspage_sw','e_train_applet_sw','e_train_applet_ck')
    );
dfs -touchz /dw/edw/app_event_log_course/dt=${datebuf}/_SUCCESS;