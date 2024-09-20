use dw;
CREATE TABLE IF NOT EXISTS dw.tdlive_dim_place_costname 
(
id           			int    				COMMENT 'ID自增'
,name_type   			string 				COMMENT '类型(NEW为新增,MODIFIED为修改)'
,main_account			string              COMMENT '主体'
,open_agent             string				COMMENT '开户代理商'
,operation_agent 	    string      		COMMENT '运营代理商'
,material_agent 	    string      		COMMENT '素材代理商'
,ad_method 	    		string      		COMMENT '投放方式'
,d_cat 	    			string      		COMMENT '品类'
,d_platform 	    	string      		COMMENT '渠道'
,d_pos 	    			string      		COMMENT '版位'
,age 	    			string      		COMMENT '年龄'
,price 	    			string      		COMMENT '价格'
,collect_phone_type 	string      		COMMENT '收集手机号类型'
,d_linktype 			string      		COMMENT '链路类型'
,sort_number 			string      		COMMENT '账户序号'
,full_version_name 		string      		COMMENT '完整版名称'
,simple_version_name 	string      		COMMENT '简单版名称'
,cost_id 				string      		COMMENT '广告账户id'
,old_name 				string      		COMMENT '旧名称'
,operator_man 			string      		COMMENT '操作人'
,created_at 			string      		COMMENT '添加时间'
,updated_at 			string      		COMMENT '修改时间'
)
COMMENT '历史全部账户名称表'
    PARTITIONED BY (dt STRING)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    LOCATION '/dw/tdlive_dim_place_costname/';
