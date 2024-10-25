#!/bin/bash

log_file="output.log"

# 定义一个函数执行某项任务
run_task() {
    local task_number=$1
    # 模拟任务执行
#     sleep 2
    # 使用文件锁写入日志
    {
        flock -x 200  # 独占锁
        echo "任务 $task_number 完成" >> "$log_file"
    } 200>"$log_file.lock"  # 使用锁文件
}

# 启动多进程
for i in {1..100}; do
    run_task $i &
done

# 等待所有后台进程完成
wait



cat $log_file