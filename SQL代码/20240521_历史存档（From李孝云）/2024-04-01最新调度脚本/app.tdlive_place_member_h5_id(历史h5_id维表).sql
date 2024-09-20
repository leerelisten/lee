CREATE EXTERNAL TABLE IF NOT EXISTS app.tdlive_place_member_h5_id
(
		platform		string	comment '平台',
		h5_id			string	comment 'h5_id',
		p_source		string	comment 'p_source',
		d_pos			string	comment '版位',
		platform_type   string COMMENT '渠道',
		form_type       string COMMENT '腾讯特殊参数',
		anchor_id       string COMMENT '头条特殊参数',
		a_id            string COMMENT '百度特殊参数',
		co9             string COMMENT '预留字段1',
		co10            string COMMENT '预留字段2',
		co11            string COMMENT '预留字段3',
		co12            string COMMENT '预留字段4'
)

COMMENT '历史h5_id映射渠道维表'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE;
LOAD DATA LOCAL INPATH '/D/办公用品/h5_id维表整理v2.csv'
OVERWRITE INTO TABLE app.tdlive_place_member_h5_id;