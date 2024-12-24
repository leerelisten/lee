# 数据地图: da.da_course_crm_userinfo

## 表字段

| 字段名称            | 数据类型   | 字段说明                                                                                                  |
|:--------------------|:-----------|:----------------------------------------------------------------------------------------------------------|
| id                  | int        | 用户ID                                                                                                    |
| contact_ex_nickname | string     | 用户名                                                                                                    |
| mobile              | string     | 联系电话                                                                                                  |
| intention_level     | int        | 意向等级                                                                                                  |
| goods_name          | string     | 专栏                                                                                                      |
| goods_name_period   | string     | 期次                                                                                                      |
| created_at          | string     | 订单时间                                                                                                  |
| year                | string     | 年                                                                                                        |
| month               | string     | 月                                                                                                        |
| day                 | string     | 日                                                                                                        |
| sales_name          | string     | 销售姓名                                                                                                  |
| department          | string     | 部门                                                                                                      |
| user_group          | string     | 组                                                                                                        |
| wx_relation_status  | string     | 微信关系                                                                                                  |
| d_pricetype         | string     | 例子类型                                                                                                  |
| is_get_ticket       | string     | 已领券                                                                                                    |
| max_sale_status     | string     | 最大销售状态                                                                                              |
| xe_id               | string     | 小鹅通ID                                                                                                  |
| unionid             | string     | unionid                                                                                                   |
| platform            | string     | 渠道                                                                                                      |
| d_platform          | string     | 扩展-渠道(头条、头条直播、百度搜索、百度信息流等)                                                         |
| d_platform_big      | string     | 扩展-聚合渠道(头条、腾讯、百度、快手)                                                                     |
| d_pos               | string     | 扩展-版位(头条直播、头条信息流、百度搜索、百度信息流、腾讯视频号、腾讯朋友圈等（腾讯从20230801开始区分）) |
| d_created_dt        | string     | 扩展-创建日期                                                                                             |
| report_link         | string     | report_link                                                                                               |
| d_adid              | string     | 广告ID(投放id)                                                                                            |
| h5_id               | string     | H5ID                                                                                                      |
| sucai_id            | string     | 素材ID                                                                                                    |
| d_cat               | string     | 课程品类                                                                                                  |
| ifcollect           | string     | 是否填写问卷                                                                                              |
| collect_sex         | string     | 性别                                                                                                      |
| collect_age         | int        | 年龄                                                                                                      |
| collect_age_level   | string     | 年龄层                                                                                                    |
| collect_address     | string     | 地址                                                                                                      |
| collect_province    | string     | 省                                                                                                        |
| collect_city        | string     | 市                                                                                                        |
| collect_area        | string     | 区                                                                                                        |
| collect_city_level  | string     | 城市等级                                                                                                  |
| collect_work        | string     | 职业                                                                                                      |
| collect_form_name   | string     | 问卷标题                                                                                                  |
| collect_time        | string     | 问卷采集时间                                                                                              |
| extra               | string     | 问卷内容json                                                                                              |
| d_newuser           | string     | 扩展-是否新用户(1新,2老),20230918开始                                                                     |
| d_toufang_source    | string     | 扩展-例子来源,20230918开始                                                                                |
| city_live           | string     | 城市等级_新                                                                                               |
| col4                | string     | 预留字段4                                                                                                 |
| col5                | string     | 预留字段5                                                                                                 |
| col6                | string     | 预留字段6                                                                                                 |
| col7                | string     | 预留字段7                                                                                                 |
| col8                | string     | 预留字段8                                                                                                 |
| col9                | string     | 预留字段9                                                                                                 |
| col10               | string     | 预留字段10                                                                                                |

## 分区字段

| 字段名称   | 数据类型   | 字段说明   |
|:-----------|:-----------|:-----------|
| dt         | string     |            |
| Database:  | da         |            |

## 表元数据信息

| 属性            | 值                                                         | 备注   |
|:----------------|:-----------------------------------------------------------|:-------|
| Owner:          | hadoop                                                     |        |
| CreateTime:     | Tue Sep 05 16:05:27 CST 2023                               |        |
| LastAccessTime: | UNKNOWN                                                    |        |
| Retention:      | 0                                                          |        |
| Location:       | hdfs://Ucluster/dw/da/da_course_crm_userinfo               |        |
| Table Type:     | EXTERNAL_TABLE                                             |        |
| SerDe Library:  | org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe         |        |
| InputFormat:    | org.apache.hadoop.mapred.TextInputFormat                   |        |
| OutputFormat:   | org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat |        |
| Compressed:     | No                                                         |        |
| Num Buckets:    | -1                                                         |        |
| Bucket Columns: | []                                                         |        |
| Sort Columns:   | []                                                         |        |

