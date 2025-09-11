
-- 同步1447 培训项目-素材整体看板


CREATE TABLE if not exists app.app_lexue_sucai_month_report(  
    start_date date null COMMENT '时间区间第一天',
    sucaiid BIGINT null comment '素材id数字',
    date_dim                 varchar(5) null comment '日期维度(月/周)',
    month_week               varchar(30) null comment '时间区间',
    ad_department            varchar(30) null comment '投放部门',
    cat                      varchar(20) null comment '品类',
    platform_name            varchar(20) null comment '平台名称',
    sucai_id                 varchar(50) null comment '素材ID',
    sucai_name               varchar null comment '素材名称',
    sucai_url                varchar null comment '素材链接',
    director                 varchar(20) null comment '编导',
    post_production          varchar(20) null comment '后期',
    items                    varchar(20) null comment '项目',
    content_type             varchar(30) null comment '内容类型',
    cost                     DECIMAL(19,4) null comment '账面消耗(元)',
    cost_real                DECIMAL(19,4) null comment '实际消耗(元)',
    roi_D4                   DECIMAL(19,4) null comment 'D4ROI',
    roi_D7                   DECIMAL(19,4) null comment 'D7ROI',
    roi_D8                   DECIMAL(19,4) null comment 'D8ROI',
    roi_D10                  DECIMAL(19,4) null comment 'D10ROI',
    roi                      DECIMAL(19,4) null comment 'ROI',
    show_cnt                 BIGINT null comment '曝光量(次)',
    click_cnt                BIGINT null comment '点击量(次)',
    avg_click_price          DECIMAL(19,4) null comment '平均点击单价(元/次)',
    click_rate               DECIMAL(19,4) null comment '点击率(%) ',
    convert_cnt              BIGINT null comment '转化数(次)',
    cov_rate                 DECIMAL(19,4) null comment '转化率(%) ',
    cov_price                DECIMAL(19,4) null comment '转化成本(元/次)',
    game_pay_count           BIGINT null comment '付费次数(次)',
    pay_price                DECIMAL(19,4) null comment '付费成本(元/次)',
    customer_effective_price DECIMAL(19,4) null comment '有效获客成本(元/次) ',
    valid_play_price         DECIMAL(19,4) null comment '有效播放成本(元/次) ',
    valid_rate               DECIMAL(19,4) null comment '有效播放率(%)',
    play_3s_rate             DECIMAL(19,4) null comment '3秒播放率(%)',
    play_rate                DECIMAL(19,4) null comment '完播率(%)',
    wx_rate                  DECIMAL(19,4) null comment '加微率(%)',
    d1_come_rate             DECIMAL(19,4) null comment 'D1到课率(%)',
    d1_ok_rate               DECIMAL(19,4) null comment 'D1完课率(%)',
    d_date                   varchar(10) null comment '分区日期'

) ENGINE = OLAP DUPLICATE KEY(start_date, sucaiid)  COMMENT '培训项目-素材整体看板' DISTRIBUTED BY HASH(start_date, sucaiid ) BUCKETS 10 PROPERTIES (
    "replication_allocation" = "tag.location.default: 3",
    "storage_format" = "V2",
    "inverted_index_storage_format" = "V2",
    "in_memory" = "false",
    "compression" = "zstd"
);



TRUNCATE TABLE app.app_lexue_sucai_month_report;
INSERT INTO
    app.app_lexue_sucai_month_report
SELECT
  cast(left(month_week,10) as date) as start_date
, CAST(REGEXP_extract(sucai_id,"([0-9]+)",1) as BIGINT) as sucaiid
, date_dim
, month_week
, ad_department
, cat
, platform_name
, sucai_id
, sucai_name
, sucai_url
, director
, post_production
, items
, content_type
, cost
, cost_real
, roi_D4
, roi_D7
, roi_D8
, roi_D10
, roi
, show_cnt
, click_cnt
, avg_click_price
, click_rate
, convert_cnt
, cov_rate
, cov_price
, game_pay_count
, pay_price
, customer_effective_price
, valid_play_price
, valid_rate
, play_3s_rate
, play_rate
, wx_rate
, d1_come_rate
, d1_ok_rate
, d_date
from wuhan_hive.app.c_app_lexue_sucai_month_report
where dt = '${datebuf}'
-- where dt = '2025-09-09'
;

---- 在新BI 建立数据集

-- select 
--     start_date as `时间区间第一天`,
--     sucaiid as `素材id数字`,
--     date_dim                as `日期维度（月/周）`,
--     month_week              as `时间区间`,
--     ad_department           as `投放部门`,
--     cat                     as `品类`,
--     platform_name           as `平台名称`,
--     sucai_id                as `素材ID`,
--     sucai_name              as `素材名称`,
--     sucai_url               as `素材链接`,
--     director                as `编导`,
--     post_production         as `后期`,
--     items                   as `项目`,
--     content_type            as `内容类型`,
--     cost                    as `账面消耗（元）`,
--     cost_real               as `实际消耗（元）`,
--     roi_D4                  as `D4ROI`,
--     roi_D7                  as `D7ROI`,
--     roi_D8                  as `D8ROI`,
--     roi_D10                 as `D10ROI`,
--     roi                     as `ROI`,
--     show_cnt                as `曝光量（次）`,
--     click_cnt               as `点击量（次）`,
--     avg_click_price         as `平均点击单价（元/次）`,
--     click_rate              as `点击率（%） `,
--     convert_cnt             as `转化数（次）`,
--     cov_rate                as `转化率（%） `,
--     cov_price               as `转化成本（元/次）`,
--     game_pay_count          as `付费次数（次）`,
--     pay_price               as `付费成本（元/次）`,
--     customer_effective_price  as `有效获客成本（元/次） `,
--     valid_play_price        as `有效播放成本（元/次） `,
--     valid_rate              as `有效播放率（%）`,
--     play_3s_rate            as `3秒播放率（%）`,
--     play_rate               as `完播率（%）`,
--     wx_rate                 as `加微率（%）`,
--     d1_come_rate            as `D1到课率（%）`,
--     d1_ok_rate              as `D1完课率（%）`,
--     d_date                  as `分区日期`
-- from internal.app.app_lexue_sucai_month_report

