# 报表刷新告警程序

## 1. 脚本用途：每天早上10点，对配置文件中的报表对应的impala表进行扫描，判断impala表当天是否产生了数据

## 2. 脚本部署位置：/data/liyifei/report_warning

## 3. 配置文件：config.txt，以竖线为分割，格式：table_name|报表中文名

## 4. 脚本结构：
    1. config.txt配置文件
    2. report_warning.sh 脚本文件
    3. log 日志目录

## 5. 脚本逻辑：脚本对配置文件进行遍历，读取文件中的表名，先刷新impala元数据，再查询当日的分区中是否有数据，如果没数据则计入告警的string中，遍历完成之后调用数据组企业微信接口进行告警。

## 6. 调用方式：crontab（账号:liyifei）
