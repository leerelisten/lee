CREATE EXTERNAL TABLE IF NOT EXISTS dim.tdlive_place_h5_history
--版位参数1 live 是抖音直播(含免费流)的特殊参数解析出来用于匹配
--版位参数2 a_id 是百度渠道用于区分搜索和信息流的特殊参数 a_id=ss 是搜索 a_id=xxl 是信息流 
--版位参数3 from_type 是腾讯渠道用于区分视频号和公众号的特殊参数 from_type=2 
--组合参数 dbt_live_aid_formtype 拼接顺序“抖音”&“百度”&“腾讯” 用于关联接量用户表
(
		platform		        string	  COMMENT '渠道参数',
		h5_id			        int	      COMMENT 'h5_id',
		p_source		        string	  COMMENT '版位id',
		live			        string	  COMMENT '版位参数1',
		a_id			        string	  COMMENT '版位参数2',
		form_type		        string	  COMMENT '版位参数3',
		dbt_live_aid_formtype   string    COMMENT '组合参数',
		platform_type           string    COMMENT '渠道',
		d_pos                   string    COMMENT '版位',
		d_cat                   string    COMMENT '品类',
		link_type               string    COMMENT '旧链路类型',
		updated_at              string    COMMENT '刷新时间'
		d_linktype             	string 	  COMMENT '新链路类型',
		collect_phone_type      string 	  COMMENT '是否手机手机号',
		price            		string 	  COMMENT '价格',
		co16            		string 	  COMMENT '预留字段4'
)

COMMENT '历史h5_id映射渠道维表_20240531'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE;
LOAD DATA LOCAL INPATH '/D/办公用品/20240531历史h5_id维表处理.csv'
OVERWRITE INTO TABLE dim.tdlive_place_h5_history;


