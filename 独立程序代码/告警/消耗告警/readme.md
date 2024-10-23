# 日/期次消耗推送告警程序

## 1. 脚本用途：每天早上10点，按各模块负责版位，将对应版位的消耗和例子数发送到群聊机器人，并将汇总数据发送到领导群和数据组群。

## 2. 脚本部署位置：/data/liyifei/ad_daily_warning/

## 3. 中间文件：记录从hive中获取的消耗结果，用于下一步消息推送
     /data/liyifei/ad_daily_warning/mid/daily_ad_info_mawenfei_2024-10-23.txt  //日消耗分模块中间文件
     /data/liyifei/ad_daily_warning/mid/periodly_ad_info_mawenfei_2024-10-23.txt //期次消耗分模块中间文件
     /data/liyifei/ad_daily_warning/mid/daily_ad_info_all_2024-10-23.txt //日消耗汇总级中间文件
     /data/liyifei/ad_daily_warning/mid/periodly_ad_info_all_2024-10-23.txt //期次消耗汇总级中间文件
先将文件导出到文件中，再根据文件进行告警。

## 4. 脚本结构：

    1. config/webhook.conf:记录各模块群聊消耗机器人的key
    2. mid:记录中间文件
    3. log 日志目录

## 5. 脚本逻辑：脚本先对impala中的1416/1417对应的底表昨天分区进行检索，如果有数据则从hive中将数据下载下来，格式化之后推送到消耗leader群

## 6. 调用方式：crontab（账号:liyifei）
```bash
# add by lyf@241023
00 10 * * * cd /data/liyifei/ad_daily_warning && sh ad_daily_warning.sh
00 10 * * * cd /data/liyifei/ad_daily_warning && sh ad_daily_part_warning.sh
00 10 * * * cd /data/liyifei/ad_daily_warning && sh ad_periodly_warning.sh
00 10 * * * cd /data/liyifei/ad_daily_warning && sh ad_periodly_part_warning.sh
```

## 7. 消耗leader群webhook地址：
```url
老马哥：20021acd-3ca1-4887-bb15-691b84108a9a

童靖曦：ffd7d4a9-1a68-4de7-b5c6-a6c6d914ccd6
马源非：d9d868b6-084d-4da0-be1c-225c418cbc84
马文飞：044d2f39-a004-4bc0-8e26-bc41cff763a5
张慧晶：5631dbbf-807f-4e18-a159-a5b0cd86fa85


数据组：0041832e-d10f-41e6-94e3-bec9f1337aaa
```