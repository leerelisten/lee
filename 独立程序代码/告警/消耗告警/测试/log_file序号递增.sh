#!/bin/bash

# 设置路径和日期
path="/home/liyifei"
today=$(date +"%Y-%m-%d")
yesterday=$(date -d "yesterday" +"%Y-%m-%d")

log_file="$path/log_daily_all_$today.log"

# 检查 log_file 是否存在
if [ -e "$log_file" ]; then
    # 初始化序号
    i=1
    # 循环检查并递增序号
    while [ -e "${log_file%.log}_$i.log" ]; do
        ((i++))  # 递增序号
    done
    # 重命名 log_file
    log_file="${log_file%.log}_$i.log"
fi


echo $log_file