#!/usr/bin/expect


## 用于 10.10.30.91 主机的 message_all_platform 数据备份脚本
set timeout 300
set password='hadoop@wuhan@2024'
set datebuf [lindex $argv 1]

hdfs_path="/lexue/message_all_platform/${datebuf}"
local_path="/data/message_bak/${datebuf}"
# 登录远程服务器
spawn ssh -P 12306 hadoop@10.10.30.91
expect "password:"
send "$password\r"

# 执行hadoop fs -get下载命令
expect "$ "
send "hadoop fs -get $hdfs_path $local_path\r"
expect "$ "

# 执行hadoop fs -cat稽核数据量
send "hadoop fs -cat $hdfs_path | wc -c\r"
expect "$ "

# 退出远程连接
send "exit\r"
expect eof
