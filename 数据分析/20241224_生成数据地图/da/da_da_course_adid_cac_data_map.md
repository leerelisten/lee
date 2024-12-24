# 数据地图: da.da_course_adid_cac

## 表字段

| 字段名称                 | 数据类型   | 字段说明                                                                           |
|:-------------------------|:-----------|:-----------------------------------------------------------------------------------|
| d_date                   | string     | 投放日期                                                                           |
| d_cat                    | string     | 品类                                                                               |
| d_platform_big           | string     | 聚合渠道(头条、腾讯、百度、快手)                                                   |
| d_linktype               | string     | 链路类型(1元有手机号、1元无手机号、0元无手机号)                                    |
| d_pos                    | string     | 版位(头条直播、头条信息流、百度搜索、百度信息流、腾讯视频号、腾讯朋友圈、腾讯pcad) |
| d_name                   | string     | 代理(账户名称)                                                                     |
| d_costid                 | string     | 账户id                                                                             |
| d_adid                   | string     | 投放id(计划id)                                                                     |
| m_cost                   | float      | 支出(账户消耗,元)                                                                  |
| m_cost_real              | float      | 实际支出(账户消耗扣除返点)                                                         |
| m_dv                     | float      | 展示数                                                                             |
| m_ck                     | float      | 点击数                                                                             |
| m_uv1yuan                | int        | 支付1元uv(roi口径)                                                                 |
| m_wxuv                   | int        | 加微信uv(roi口径)                                                                  |
| m_cac                    | float      | 支付1元cac=支出/支付1元uv(roi口径)                                                 |
| m_cac_wx                 | float      | 加微信cac=支出/加微信uv(roi口径)                                                   |
| m_uv1yuan_third          | int        | 支付1元uv(第三方口径)                                                              |
| m_wxuv_third             | int        | 加微信uv(第三方口径)                                                               |
| m_cac_third              | float      | 支付1元cac=支出/支付1元uv(第三方口径)                                              |
| m_cac_wx_third           | float      | 加微信cac=支出/加微信uv(第三方口径)                                                |
| m_uv1yuan_server         | int        | 支付1元uv(后端口径)                                                                |
| m_wxuv_server            | int        | 加微信uv(后端口径)                                                                 |
| m_cac_server             | float      | 支付1元cac=支出/支付1元uv(后端口径)                                                |
| m_cac_wx_server          | float      | 加微信cac=支出/加微信uv(后端口径)                                                  |
| m_uv1yuan_server_refunds | int        | 退款uv(后端口径)                                                                   |
| m_uv1yuan_server_real    | int        | 实际支付uv=支付1元uv-退款uv(后端口径)                                              |
| d_advertiser_name        | string     | 代理商名称(第三方全称)                                                             |
| col1                     | string     | 预留字段1                                                                          |
| col2                     | string     | 预留字段2                                                                          |
| col3                     | string     | 预留字段3                                                                          |
| col4                     | string     | 预留字段4                                                                          |
| col5                     | string     | 预留字段5                                                                          |
| col6                     | string     | 预留字段6                                                                          |
| col7                     | string     | 预留字段7                                                                          |
| col8                     | string     | 预留字段8                                                                          |
| col9                     | string     | 预留字段9                                                                          |
| col10                    | string     | 预留字段10                                                                         |

## 分区字段

| 字段名称   | 数据类型   | 字段说明   |
|:-----------|:-----------|:-----------|
| dt         | string     |            |
| Database:  | da         |            |

## 表元数据信息

| 属性            | 值                                                         | 备注   |
|:----------------|:-----------------------------------------------------------|:-------|
| Owner:          | hadoop                                                     |        |
| CreateTime:     | Fri Sep 01 15:11:37 CST 2023                               |        |
| LastAccessTime: | UNKNOWN                                                    |        |
| Retention:      | 0                                                          |        |
| Location:       | hdfs://Ucluster/dw/da/da_course_adid_cac                   |        |
| Table Type:     | EXTERNAL_TABLE                                             |        |
| SerDe Library:  | org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe         |        |
| InputFormat:    | org.apache.hadoop.mapred.TextInputFormat                   |        |
| OutputFormat:   | org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat |        |
| Compressed:     | No                                                         |        |
| Num Buckets:    | -1                                                         |        |
| Bucket Columns: | []                                                         |        |
| Sort Columns:   | []                                                         |        |

