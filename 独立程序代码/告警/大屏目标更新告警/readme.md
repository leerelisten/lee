# 报表刷新告警程序

## 1. 脚本用途：每天早上10点，对CRM中的销售目标表：tdlive.xiaoe_sale_goal_dashboard进行检索，查看目标是否填入，避免大屏没数据

## 2. 脚本部署位置：/data/liyifei/goal_warning


## 3. 脚本结构：
    1. report_warning.sh 脚本文件
    2. log 日志目录

## 5. 脚本逻辑：查询mysql表中，最大的一个时间和今天的日期差，如果日期差在3天以下，则不进行告警，如果>=3天，则说明需要尽快填入目标，将告警信息推送到数据组群里。

## 6. 调用方式：crontab（账号:liyifei）
```bash
# add by lyf@241018
00 10 * * * cd /data/liyifei/goal_warning && sh goal_warning.sh
```
