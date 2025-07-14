CREATE EXTERNAL TABLE IF NOT EXISTS dw.tdlive_dim_place_city
(
		address			string	COMMENT '地址',
		city_live		string	COMMENT '城市等级',
		co3				string	COMMENT '预留字段1',
		co4				string	COMMENT '预留字段2',
		co5             string 	COMMENT '预留字段3',
		co6             string 	COMMENT '预留字段4',
		co7             string 	COMMENT '预留字段5',
		co8             string 	COMMENT '预留字段6',
		co9             string 	COMMENT '预留字段7'
)

COMMENT '中国城市等级维表'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE;
LOAD DATA LOCAL INPATH '/D/办公用品/当前使用各维表/20240625_中国城市等级维表.csv' OVERWRITE INTO TABLE dw.tdlive_dim_place_city;