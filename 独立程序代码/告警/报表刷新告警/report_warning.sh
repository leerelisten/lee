#!/bin/bash
#参数
today=$(date +"%Y-%m-%d")
current_datetime=$(date +"%Y-%m-%d %H:%M:%S")
yesterday=$(date -d "yesterday" +"%Y-%m-%d")


#日志路径
log_file="/data/liyifei/report_warning/log/"$today".log"
# 配置文件路径
config_file="/data/liyifei/report_warning/config.txt"


# 功能：传入表名字，判断impala表是否有数据
# 函数: check_impala_table_data_count
# 参数: 表名
check_impala_table_data_count() {
    local table_name=$1

# 使用 impala-shell 查询表中记录的数量
    sql="SELECT COUNT(*) FROM $table_name  where dt='$yesterday';"
    echo "$current_datetime    检测的SQL语句为：\"$sql\"">>$log_file
    data_count=`sh /data/impala-2.10.0-cdh5.13.3/bin/impala-shell.sh -i uhadoop-ljmcjbuf-task42   -q "$sql" --quiet|grep '|'|grep -v  'count'|sed  's/|//g'`
    # 检查数据条数
    if [[ $data_count -gt 0 ]]; then
		echo "$current_datetime    表 '$table_name' 中有 $data_count 条数据。">>$log_file
		return 0
    else
		echo "$current_datetime    表 '$table_name' 中没有数据。">>$log_file
        return 1
    fi
}


# 功能：传入表名字，刷新impala源数据
# 函数: flash_impala_table_metadata
# 参数: 表名
flash_impala_table_metadata() {
    local table_name=$1

# 使用 impala-shell 查询表中记录的数量
    sql="INVALIDATE METADATA  $table_name;"
    sh /data/impala-2.10.0-cdh5.13.3/bin/impala-shell.sh -i uhadoop-ljmcjbuf-task42  -q "$sql" --quiet
    # 检查数据条数
    if [[ $? -eq 0 ]]; then
		echo "$current_datetime    刷新impala表 '$table_name' 成功。">>$log_file
    else
		echo "$current_datetime    刷新impala表 '$table_name' 失败！">>$log_file
    fi
}



notice_warning="如下报表未刷新\\n"
length=${#notice_warning}
echo "$current_datetime    开始读取配置文件进行遍历，进行报表是否刷新核对">>$log_file


cnt=0
# 遍历配置文件的每一行
while IFS=$'|' read -r table_name chinese_name; do
    cnt=$(expr $cnt + 1)
    echo "$current_datetime    检测第 $cnt 个报表：$chinese_name，表名：$table_name。">>$log_file
    #先刷新impala元数据
    flash_impala_table_metadata $table_name

    # 调用函数，检测是否有数据
    if check_impala_table_data_count "$table_name"; then
        # 如果函数返回真，输出中文名
        :
    else
	    notice_warning="$notice_warning$chinese_name\\n"
    fi
done < "$config_file"

echo "$current_datetime    读取配置文件结束，开始发送告警信息">>$log_file


if [ ${#notice_warning} -eq $length ];then
	warning="所有报表均已刷新"
else
	warning=$notice_warning
fi

echo "$current_datetime    告警信息为：$warning">>$log_file



curl 'https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=0041832e-d10f-41e6-94e3-bec9f1337aaa' \
   -H 'Content-Type: application/json' \
   -d "{\"msgtype\":\"text\",\"text\": {\"content\":\"$warning\"}}"


if [ $? -eq 0 ];then
    echo "$current_datetime    发送告警成功">>$log_file
else
    echo "$current_datetime    发送告警失败，异常退出！">>$log_file
fi
