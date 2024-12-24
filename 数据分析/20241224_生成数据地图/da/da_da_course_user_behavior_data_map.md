# 数据地图: da.da_course_user_behavior

## 表字段

| 字段名称            | 数据类型   | 字段说明                                |
|:--------------------|:-----------|:----------------------------------------|
| id                  | int        | 用户ID                                  |
| xe_id               | string     | 小鹅通ID                                |
| unionid             | string     | unionid                                 |
| contact_ex_nickname | string     | 用户名                                  |
| mobile              | string     | 联系电话                                |
| goods_id            | string     | 训练营id                                |
| goods_name          | string     | 训练营名称                              |
| goods_name_period   | string     | 训练营期次                              |
| coursetime_d0       | int        | D0导学课时长                            |
| total_play_time_d0  | int        | D0导学课上课时长                        |
| ifcome0             | int        | D0导学课是否到课                        |
| ifok0               | int        | D0导学课是否完课                        |
| coursetime_d1       | int        | D1课程时长                              |
| total_play_time_d1  | int        | D1上课时长                              |
| ifcome1             | int        | D1是否到课                              |
| ifok1               | int        | D1是否完课                              |
| ifwork1             | int        | D1是否交作业                            |
| coursetime_d2       | int        | D2课程时长                              |
| total_play_time_d2  | int        | D2上课时长                              |
| ifcome2             | int        | D2是否到课                              |
| ifok2               | int        | D2是否完课                              |
| ifwork2             | int        | D2是否交作业                            |
| coursetime_d3       | int        | D3课程时长                              |
| total_play_time_d3  | int        | D3上课时长                              |
| ifcome3             | int        | D3是否到课                              |
| ifok3               | int        | D3是否完课                              |
| ifwork3             | int        | D3是否交作业                            |
| coursetime_d4       | int        | D4课程时长                              |
| total_play_time_d4  | int        | D4上课时长                              |
| ifcome4             | int        | D4是否到课                              |
| ifok4               | int        | D4是否完课                              |
| ifwork4             | int        | D4是否交作业                            |
| coursetime_d5       | int        | D5课程时长                              |
| total_play_time_d5  | int        | D5上课时长                              |
| ifcome5             | int        | D5是否到课                              |
| ifok5               | int        | D5是否完课                              |
| ifwork5             | int        | D5是否交作业                            |
| coursetime_d6       | int        | D6课程时长                              |
| total_play_time_d6  | int        | D6上课时长                              |
| ifcome6             | int        | D6是否到课                              |
| ifok6               | int        | D6是否完课                              |
| ifwork6             | int        | D6是否交作业                            |
| coursetime_d7       | int        | D7课程时长                              |
| total_play_time_d7  | int        | D7上课时长                              |
| ifcome7             | int        | D7是否到课                              |
| ifok7               | int        | D7是否完课                              |
| ifwork7             | int        | D7是否交作业                            |
| begindt             | string     | D1开课日期                              |
| ifbuy               | int        | 是否转化                                |
| buy_courseday       | string     | 转化节点                                |
| buy_time            | string     | 转化时间                                |
| buy_year            | string     | 年                                      |
| buy_month           | string     | 月                                      |
| buy_day             | string     | 日                                      |
| buy_total_price     | float      | 转化期内累计金额                        |
| buy_real_price      | float      | 累计实收金额                            |
| buy_refund_price_1  | float      | 累计退费金额(含部分退和全额退)          |
| buy_refund_time_1   | string     | 退费时间(含部分退和全额退)              |
| buy_refund_price    | float      | 累计退费金额                            |
| buy_refund_time     | string     | 退费时间                                |
| buy_refund_type     | string     | 退费归属                                |
| buy_course_name     | string     | 课程名称                                |
| buy_course_period   | string     | 课程期次                                |
| buy_course_class    | string     | 班主任                                  |
| buy_course_cat      | string     | 课程类型                                |
| ifcollect           | string     | 是否填写问卷                            |
| col2                | string     | 加微状态 0=未添加 1=被动添加 2=主动添加 |
| col3                | string     | 问卷状态0=未添加 1=被动添加 2=主动添加  |
| col4                | string     | col4                                    |
| col5                | string     | col5                                    |
| col6                | string     | col6                                    |
| col7                | string     | col7                                    |
| col8                | string     | col8                                    |
| col9                | string     | col9                                    |
| col10               | string     | col10                                   |

## 分区字段

| 字段名称   | 数据类型   | 字段说明   |
|:-----------|:-----------|:-----------|
| dt         | string     |            |
| Database:  | da         |            |

## 表元数据信息

| 属性            | 值                                                         | 备注   |
|:----------------|:-----------------------------------------------------------|:-------|
| Owner:          | hadoop                                                     |        |
| CreateTime:     | Sat Sep 02 21:19:44 CST 2023                               |        |
| LastAccessTime: | UNKNOWN                                                    |        |
| Retention:      | 0                                                          |        |
| Location:       | hdfs://Ucluster/dw/da/da_course_user_behavior              |        |
| Table Type:     | EXTERNAL_TABLE                                             |        |
| SerDe Library:  | org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe         |        |
| InputFormat:    | org.apache.hadoop.mapred.TextInputFormat                   |        |
| OutputFormat:   | org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat |        |
| Compressed:     | No                                                         |        |
| Num Buckets:    | -1                                                         |        |
| Bucket Columns: | []                                                         |        |
| Sort Columns:   | []                                                         |        |

