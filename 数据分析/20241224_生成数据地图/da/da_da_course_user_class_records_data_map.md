# 数据地图: da.da_course_user_class_records

## 表字段

| 字段名称            | 数据类型   | 字段说明         |
|:--------------------|:-----------|:-----------------|
| id                  | int        | 用户ID           |
| xe_id               | string     | 小鹅通ID         |
| unionid             | string     | unionid          |
| contact_ex_nickname | string     | 用户名           |
| mobile              | string     | 联系电话         |
| goods_id            | string     | 训练营id         |
| goods_name          | string     | 训练营名称       |
| goods_name_period   | string     | 训练营期次       |
| coursetime_d0       | int        | D0导学课时长     |
| total_play_time_d0  | int        | D0导学课上课时长 |
| ifcome0             | int        | D0导学课是否到课 |
| ifok0               | int        | D0导学课是否完课 |
| coursetime_d1       | int        | D1课程时长       |
| total_play_time_d1  | int        | D1上课时长       |
| ifcome1             | int        | D1是否到课       |
| ifok1               | int        | D1是否完课       |
| ifwork1             | int        | D1是否交作业     |
| coursetime_d2       | int        | D2课程时长       |
| total_play_time_d2  | int        | D2上课时长       |
| ifcome2             | int        | D2是否到课       |
| ifok2               | int        | D2是否完课       |
| ifwork2             | int        | D2是否交作业     |
| coursetime_d3       | int        | D3课程时长       |
| total_play_time_d3  | int        | D3上课时长       |
| ifcome3             | int        | D3是否到课       |
| ifok3               | int        | D3是否完课       |
| ifwork3             | int        | D3是否交作业     |
| coursetime_d4       | int        | D4课程时长       |
| total_play_time_d4  | int        | D4上课时长       |
| ifcome4             | int        | D4是否到课       |
| ifok4               | int        | D4是否完课       |
| ifwork4             | int        | D4是否交作业     |
| coursetime_d5       | int        | D5课程时长       |
| total_play_time_d5  | int        | D5上课时长       |
| ifcome5             | int        | D5是否到课       |
| ifok5               | int        | D5是否完课       |
| ifwork5             | int        | D5是否交作业     |
| coursetime_d6       | int        | D6课程时长       |
| total_play_time_d6  | int        | D6上课时长       |
| ifcome6             | int        | D6是否到课       |
| ifok6               | int        | D6是否完课       |
| ifwork6             | int        | D6是否交作业     |
| coursetime_d7       | int        | D7课程时长       |
| total_play_time_d7  | int        | D7上课时长       |
| ifcome7             | int        | D7是否到课       |
| ifok7               | int        | D7是否完课       |
| ifwork7             | int        | D7是否交作业     |

## 分区字段

| 字段名称   | 数据类型   | 字段说明   |
|:-----------|:-----------|:-----------|
| dt         | string     |            |
| Database:  | da         |            |

## 表元数据信息

| 属性            | 值                                                         | 备注   |
|:----------------|:-----------------------------------------------------------|:-------|
| Owner:          | hadoop                                                     |        |
| CreateTime:     | Tue Jul 30 19:02:07 CST 2024                               |        |
| LastAccessTime: | UNKNOWN                                                    |        |
| Retention:      | 0                                                          |        |
| Location:       | hdfs://Ucluster/dw/da/da_course_user_class_records         |        |
| Table Type:     | EXTERNAL_TABLE                                             |        |
| SerDe Library:  | org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe         |        |
| InputFormat:    | org.apache.hadoop.mapred.TextInputFormat                   |        |
| OutputFormat:   | org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat |        |
| Compressed:     | No                                                         |        |
| Num Buckets:    | -1                                                         |        |
| Bucket Columns: | []                                                         |        |
| Sort Columns:   | []                                                         |        |

