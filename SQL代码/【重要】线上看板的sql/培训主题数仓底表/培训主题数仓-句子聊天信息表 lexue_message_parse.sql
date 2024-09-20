CREATE EXTERNAL TABLE IF NOT EXISTS dw.lexue_message
(
    botId              STRING COMMENT 'bot的账号id',
    contactType        STRING COMMENT '客户的类型',
    imRoomId           STRING COMMENT '',
    roomWecomChatId    STRING COMMENT '群的企微chatId',
    roomTopic          STRING COMMENT '群名',
    messageId          STRING COMMENT '消息id',
    source             STRING COMMENT '消息来源',
    `timestamp`        STRING COMMENT '消息的时间',
    messageType        STRING COMMENT '消息类型',
    payload            STRING COMMENT '',
    datetime           STRING COMMENT '',
    sourcedata         STRING COMMENT '',
    sourcetype         STRING COMMENT '',
    td_role            STRING COMMENT '补齐对话中 发送方的身份角色，bot 为销售自己，user 为客户',
    td_botUserId       STRING COMMENT '补齐对话中 销售的botuserid',
    td_imBotId         STRING COMMENT '补齐对话中 销售的bimBotId',
    td_externalUserId  STRING COMMENT '补齐对话中 客户的userid',
    td_imContactId     STRING COMMENT '补齐对话中 客户的imContactId',
    td_contactName     STRING COMMENT '补齐对话中 客户的imContactName',
    td_userContactName STRING COMMENT '',
    utime              STRING COMMENT '更新时间'
)
    COMMENT '句子聊天信息表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS PARQUET
    LOCATION '/olap/dw/lexue_message/';


ALTER TABLE dw.lexue_message
    ADD IF NOT EXISTS
        PARTITION (dt = '${datebuf}') LOCATION '/olap/dw/lexue_message/dt=${datebuf}/';
