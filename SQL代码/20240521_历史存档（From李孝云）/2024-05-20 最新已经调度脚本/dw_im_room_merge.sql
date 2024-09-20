set mapred.job.name=im_room_merge${env_suffix}#${datebuf};

CREATE EXTERNAL TABLE IF NOT EXISTS dw.im_room_merge${env_suffix}(
    sourcedata STRING COMMENT '',
    td_role STRING COMMENT '发送方的身份角色，bot 为销售自己，user 为客户',
    td_externalUserId STRING COMMENT '客户的userid',
    utime STRING COMMENT '更新时间',
    roomWecomChatId STRING COMMENT '群的企微chatId, 详见wecomChatId, 缺失：空串，非必须',
    messageId STRING COMMENT '消息id, 缺失：空串，非必须',
    contactType STRING COMMENT '客户的类型',
    source STRING COMMENT '消息来源',
    datetime STRING COMMENT '',
    td_userContactName STRING COMMENT '私聊中，聊天信息中心客户的 contactName',
    messageType STRING COMMENT '消息类型',
    payload STRING COMMENT '',
    td_imContactId STRING COMMENT '客户的imContactId',
    roomTopic STRING COMMENT '群名',
    imRoomId STRING COMMENT '群id',
    sourcetype STRING COMMENT '',
    botId STRING COMMENT 'bot的账号id',
    `timestamp` STRING COMMENT '消息的时间'
)
COMMENT '乐学IM聊天信息'
PARTITIONED BY(dt STRING)
ROW FORMAT SERDE 'org.openx.data.jsonserde.JsonSerDe'
WITH SERDEPROPERTIES ("ignore.malformed.json" = "true")
LOCATION '/lexue/im_room_merge${env_suffix}/';

ALTER TABLE dw.im_room_merge${env_suffix} ADD IF NOT EXISTS
PARTITION (dt='${datebuf}') LOCATION '/lexue/im_room_merge${env_suffix}/${datebuf}';
