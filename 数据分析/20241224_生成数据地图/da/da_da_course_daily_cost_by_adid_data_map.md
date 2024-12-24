# 数据地图: da.da_course_daily_cost_by_adid

## 表字段

| 字段名称        | 数据类型   | 字段说明          |
|:----------------|:-----------|:------------------|
| d_date          | string     | 投放日期          |
| cat             | string     | 品类              |
| platform        | string     | 渠道              |
| price           | string     | 价格              |
| mobile          | string     | 是否收集手机号    |
| link_type_v1    | string     | 链路类型(旧)      |
| link_type_v2    | string     | 链路类型(新)      |
| pos             | string     | 版位              |
| name            | string     | 代理名称          |
| advertiser_name | string     | 账户名称          |
| cost_id         | string     | 账户id            |
| agent           | string     | 代理              |
| ad_id           | string     | 计划id            |
| type            | string     | 投放类型          |
| cost            | float      | 账面消耗          |
| cost_real       | float      | 实际消耗          |
| show_cnt        | int        | 曝光量pv          |
| click_cnt       | int        | 点击量pv          |
| pay_cnt         | int        | 付费(支付1元)量pv |
| convert_cnt     | int        | 转化(加微)量pv    |

## 分区字段

| 字段名称   | 数据类型   | 字段说明   |
|:-----------|:-----------|:-----------|
| dt         | string     |            |
| Database:  | da         |            |

## 表元数据信息

| 属性            | 值                                                         | 备注   |
|:----------------|:-----------------------------------------------------------|:-------|
| Owner:          | hadoop                                                     |        |
| CreateTime:     | Mon Nov 11 11:47:54 CST 2024                               |        |
| LastAccessTime: | UNKNOWN                                                    |        |
| Retention:      | 0                                                          |        |
| Location:       | hdfs://Ucluster/dw/da/da_course_daily_cost_by_adid         |        |
| Table Type:     | EXTERNAL_TABLE                                             |        |
| SerDe Library:  | org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe         |        |
| InputFormat:    | org.apache.hadoop.mapred.TextInputFormat                   |        |
| OutputFormat:   | org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat |        |
| Compressed:     | No                                                         |        |
| Num Buckets:    | -1                                                         |        |
| Bucket Columns: | []                                                         |        |
| Sort Columns:   | []                                                         |        |

