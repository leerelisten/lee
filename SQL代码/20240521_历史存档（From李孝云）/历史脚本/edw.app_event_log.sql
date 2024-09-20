set mapred.job.name="app_event_log#${datebuf}";

set mapreduce.map.memory.mb=2048;

use edw;
CREATE EXTERNAL TABLE IF NOT EXISTS edw.app_event_log(
    -- 请求信息
    u_timestamp TIMESTAMP COMMENT '东八区时间1',
    u_backtime FLOAT COMMENT 'php层响应时间',
    u_responsetime FLOAT COMMENT '完整服务响应时间',
    u_host STRING COMMENT '服务器内网ip',
    u_xff STRING COMMENT '客户端ip',
    u_status STRING COMMENT 'http状态',
    u_size INT COMMENT 'http返回大小',
    u_agent STRING COMMENT '客户端agent',
    u_method STRING COMMENT 'http方法',
    -- 必传通用字段
    u_div STRING COMMENT '客户端版本号,用于标志客户端产品的不同软件版本',
    u_dic STRING COMMENT '客户端渠道代码',
    u_diu STRING COMMENT '设备唯一号,android--imei, ios--IDFV',
    u_diu2 STRING COMMENT '广告ID,android--mac, ios--IDFA',
    u_diu3 STRING COMMENT 'GUID,android--guid, ios--guid',
    u_uid STRING COMMENT '注册用户id',
    u_startid STRING COMMENT '启动标识号(距离2016年1月1号0点0分0秒这时刻有多少秒）',
    u_stepid INT COMMENT '客户端的操作步骤',
    u_time STRING COMMENT '客户端时间戳',
    u_mod STRING COMMENT '服务端接口模块',
    u_ac STRING COMMENT '服务端具体接口:fav-收藏,good-喜欢',
    u_client STRING COMMENT '客户端类型',
    u_ver STRING COMMENT '服务端版本',
    u_uuid STRING COMMENT '用户设备号(md5)',
    u_hash STRING COMMENT '加密验证串',
    u_xinge STRING COMMENT '信鸽token',
    u_token STRING COMMENT '用户单点登录token',
    u_width INT COMMENT '屏幕尺寸——宽',
    u_height INT COMMENT '屏幕尺寸——高',
    u_lon STRING COMMENT '用户位置——经度',
    u_lat STRING COMMENT '用户位置——纬度',
    u_province STRING COMMENT '用户省份',
    u_city STRING COMMENT '用户城市',
    u_netop STRING COMMENT '网络运营商',
    u_nettype STRING COMMENT '网络类型',
    u_sdkversion STRING COMMENT 'android 系统版本号',
    u_model STRING COMMENT 'ios:固件版本, android:手机模型',
    u_device STRING COMMENT 'model+sdkversion',
    u_device_s STRING COMMENT 'ios:设备型号, android:设备',
    u_manufacture STRING COMMENT '厂商',
    u_abtag INT COMMENT '设备AB测试批次ID',
    -- 其他字段
    u_bigger_json STRING COMMENT '其他字段-json',
    -- 预留字段
    u_event_id STRING COMMENT '事件ID，用于区分秀舞拍摄各行为',
    p_source STRING COMMENT '来源ID',
    u_vid STRING COMMENT '视频id',
    u_bucketlist string COMMENT 'AB实验策略名',
    field5 STRING COMMENT '预留字段5'
)
COMMENT 'EDW——APP PUSH接口相关日志'
PARTITIONED BY(dt STRING)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\001'
STORED AS PARQUET
LOCATION '/dw/edw/app_event_log'
TBLPROPERTIES ('parquet.compress'='SNAPPY')
;


set hive.exec.compress.output=true;
set mapred.output.compress=true;
set mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;
set io.compression.codecs=org.apache.hadoop.io.compress.GzipCodec;
set mapreduce.map.memory.mb=4096;
set mapreduce.reduce.memory.mb=4096;
set hive.execution.engine = tez;


insert OVERWRITE table edw.app_event_log${env_suffix} PARTITION(dt='${datebuf}')
select
        -- 请求信息
        u_timestamp,
         u_backtime,
         u_responsetime,
         u_host,
         u_xff,
         u_status,
         u_size,
         u_agent,
         u_method,
        -- 必传通用字段
        if(u_div rlike '^\\d+(\\.\\d+)*$',u_div,null) u_div,
        if(u_dic rlike '^\\w+$', u_dic, null) u_dic ,
        if(u_diu rlike '^[\\w-]{10,50}$', u_diu, null) u_diu,
         u_diu2,
         u_diu3,
        if(u_uid rlike '^(0|[1-9][0-9]*)$', u_uid, null) u_uid,
        --if(u_startid rlike '^(0|[1-9][0-9]*)$', u_startid, null) u_startid,
        u_startid u_startid,
        if(cast(u_stepid as string) rlike '^(0|[1-9][0-9]*)$', u_stepid, null) u_stepid,
        if(u_time rlike '^(0|[1-9][0-9]*)$', u_time, null) u_time,
        if(u_mod rlike '^\\w+$', u_mod, null) u_mod,
        if(u_ac rlike '^\\w+$', u_ac, null) u_ac,
        if(u_client rlike '^[1-2]$', u_client, null) u_client,
        if(u_ver rlike '^v\\d+$',u_ver,null) u_ver,
        if(u_uuid rlike '^[0-9a-fA-F]{32}$',u_uuid,null) u_uuid,
        if(length(u_hash)>5,u_hash,null) u_hash,
        if(length(u_xinge)>5,u_xinge,null) u_xinge,
        if(length(u_token)>5,u_token,null) u_token,
        if(cast(u_width as string) rlike '^(0|[1-9][0-9]*)$', u_width, null) u_width,
        if(cast(u_height as string) rlike '^(0|[1-9][0-9]*)$', u_height, null) u_height,
        if(u_lon rlike '^(-?\\d+)(\\.\\d+)?$', u_lon, null) u_lon,
        if(u_lat rlike '^(-?\\d+)(\\.\\d+)?$', u_lat, null) u_lat,
        if(reflect('java.net.URLDecoder', 'decode', u_province, 'UTF-8') rlike '^[\\u4e00-\\u9fa5\\w-]+$', reflect('java.net.URLDecoder', 'decode', u_province, 'UTF-8'), null) u_province,
        if(reflect('java.net.URLDecoder', 'decode', u_city, 'UTF-8') rlike '^[\\u4e00-\\u9fa5\\w-]+$', reflect('java.net.URLDecoder', 'decode', u_city, 'UTF-8'), null) u_city,
        if(u_netop rlike '^[\\u4E00-\\u9FA5A-Za-z0-9_]+$', u_netop, null) u_netop,
        if(u_nettype rlike '^\\w+$', u_nettype, null) u_nettype,
        if(u_sdkversion rlike '^\\d+(\\.\\d+)*$',u_sdkversion,null) u_sdkversion,
        if(u_model rlike '^[\\d+(\\.\\d+)*]*[\\w-+]*$', u_model, null) u_model,
        if(reflect('java.net.URLDecoder', 'decode', u_device, 'UTF-8') rlike '^[\\w-+,\\s\\/:]*[\\d+(\\.\\d+)*]*$', reflect('java.net.URLDecoder', 'decode', u_device, 'UTF-8') , null) u_device,
        if(get_json_object(u_bigger_json,'$.u_device_s') rlike '^[\\w+-]+$', get_json_object(u_bigger_json,'$.u_device_s'), null) u_device_s,
        if(u_manufacture rlike '^[\\w+-]+$', u_manufacture, null) u_manufacture,
        if(get_json_object(u_bigger_json,'$.u_abtag') rlike '^[0-9]+$', get_json_object(u_bigger_json,'$.u_abtag'), null) u_abtag,
        -- 其他字段
        u_bigger_json,
        -- 预留字段
        if(trim(get_json_object(reflect('java.net.URLDecoder', 'decode', u_bigger_json, 'UTF-8'),'$.u_event_id')) rlike '^[A-Za-z0-9_]+$', trim(get_json_object(reflect('java.net.URLDecoder', 'decode', u_bigger_json, 'UTF-8'),'$.u_event_id')), null) u_event_id,
        if(get_json_object(u_bigger_json,'$.u_p_source') rlike '^[A-Za-z0-9_]+$', get_json_object(u_bigger_json,'$.u_p_source'), null) u_p_source,
        if(u_vid rlike '^(0|[1-9][0-9]*)$', u_vid, null) u_vid,
        if(get_json_object(u_bigger_json,'$.u_bucketlist') in ('-1',''),null,reflect('java.net.URLDecoder', 'decode', get_json_object(u_bigger_json,'$.u_bucketlist'), 'UTF-8')) u_bucketlist,
        u_type field5
  from edw.user_elog
  where dt='${datebuf}'
    and concat(lower(u_mod),'-',lower(u_ac)) = 'emptylog-event';

dfs -touchz /dw/edw/app_event_log/dt=${datebuf}/_SUCCESS;




