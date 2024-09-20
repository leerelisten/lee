CREATE EXTERNAL TABLE IF NOT EXISTS app.tdlive_place_member_city
(
		province		string	comment '省份名称',
		city			string	comment '城市名称',
		city_level		string	comment '城市等级',
		descr			string	comment '备注说明',
		co5             string COMMENT '预留字段1',
		co6             string COMMENT '预留字段2',
		co7             string COMMENT '预留字段3',
		co8             string COMMENT '预留字段4',
		co9             string COMMENT '预留字段5'
)

COMMENT '中国省市维表'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE;
LOAD DATA LOCAL INPATH '/D/办公用品/临时需求文档存储/20240510_中国省市维表_1.csv' OVERWRITE INTO TABLE app.tdlive_place_member_city;