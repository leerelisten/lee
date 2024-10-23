# 日/期次消耗推送告警程序

## 1. 脚本用途：每天早上10点，将1416/1417报表分版位消耗/例子数数据推送到消耗leader群，有问题推送异常信息到数据组群里

## 2. 脚本部署位置：/data/liyifei/ad_daily_warning

## 3. 中间文件：
     /data/liyifei/ad_daily_warning/daily_ad_info.txt
     /data/liyifei/ad_daily_warning/periodly_ad_info.txt
先将文件导出到文件中，再根据文件进行告警。

## 4. 脚本结构：

    1. daily_ad_info.txt配置文件
    2. ad_daily_warning.sh 脚本文件
    3. log 日志目录

## 5. 脚本逻辑：脚本先对impala中的app.c_app_course_daily_ad_dashboard_repartition的昨天分区进行检索，如果有数据则从hive中将数据下载下来，格式化之后推送到消耗leader群

## 6. 调用方式：crontab（账号:liyifei）
```bash
# add by lyf@241022
00 10 * * * cd /data/liyifei/ad_daily_warning && sh ad_daily_warning.sh
00 10 * * * cd /data/liyifei/ad_daily_warning && sh ad_periodly_warning.sh
```

## 7. 消耗leader群webhook地址：
```url
https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=855af514-9ea8-4c7b-87b7-1751274e21bf
```