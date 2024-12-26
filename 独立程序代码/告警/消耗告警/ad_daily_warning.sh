#!/bin/bash
source /etc/profile
path="/data/project/bigdata-project/独立程序代码/告警/消耗告警"
today=$(date +"%Y-%m-%d")
yesterday=$(date -d "yesterday" +"%Y-%m-%d")

output_file=$path"/mid/daily_ad_info_all_$today.txt"
log_file=$path"/log/log_daily_all_$today.log"

###如果文件存在，则在后面加上序号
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

if [ -e "$output_file" ]; then
    # 初始化序号
    i=1
    # 循环检查并递增序号
    while [ -e "${output_file%.txt}_$i.txt" ]; do
        ((i++))  # 递增序号
    done
    # 重命名 output_file
    output_file="${output_file%.txt}_$i.txt"
fi



current_datetime() {
    date +"%Y-%m-%d %H:%M:%S"
}

# 功能：传入告警信息，给数据组发送告警
# 函数: send_warning
# 参数: 告警信息
send_warning(){
    text_type=$1
    warning=$2

    warning_result=`curl "https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=b2e494f2-62c3-4a8e-90cb-04d1324fcf26" \
           -H 'Content-Type: application/json' \
           -d "{\"msgtype\":\"$text_type\",\"$text_type\": {\"content\":\"$warning\"}}"`
    if [[ $warning_result == *'errcode":0'* ]]; then
        echo "$(current_datetime)    发送告警到数据组群成功">>$log_file
        echo 0
    else
        echo "$(current_datetime)    发送告警到数据组失败，异常退出！">>$log_file
        echo 1
    fi
}


# 功能：传入表名字，判断impala表是否有数据
# 函数: check_impala_table_data_count
# 参数: 表名
check_impala_table_data_count() {
    local table_name=$1
# 使用 impala-shell 查询表中记录的数量
    sql="SELECT COUNT(*) FROM $table_name  where dt='$yesterday';"
    echo "$(current_datetime)    检测的SQL语句为：$sql">>$log_file
    data_count=`sh /data/impala-2.10.0-cdh5.13.3/bin/impala-shell.sh -i uhadoop-ljmcjbuf-task42   -q "$sql" --quiet|grep '|'|grep -v  'count'|sed  's/|//g'`
    # 检查数据条数
    if [[ $data_count -gt 0 ]]; then
		echo "$(current_datetime)    表 $table_name 中有$data_count 条数据。">>$log_file
		echo $data_count
    else
		echo "$(current_datetime)    表 $table_name 中没有数据。">>$log_file
        echo 0
    fi
}


echo "--------------------------------start--------------------------------">$log_file
echo "$(current_datetime)    开始程序!">>$log_file

echo "$(current_datetime)    日志文件路径：$log_file">>$log_file
echo "$(current_datetime)    中间文件路径：$output_file">>$log_file

echo "$(current_datetime)    开始进行日消耗检测，检测1416报表是否刷新">>$log_file


#迁移到新集群之后使用海豚调度，不用检测这一步
# ##判断是否有数据，有数据给投放群发送通报，没数据给数据组发送告警。
# has_data=0
# has_data=`check_impala_table_data_count "app.c_app_course_daily_ad_dashboard_repartition"`
#
# if [ $has_data -eq 0 ]; then
#     #没数据,给数据组发送告警退出程序
#     warning="【日消耗推送告警】$(current_datetime)   1416-投放日报表未刷新，未给消耗leader群发送告警，请查看！！"
#     echo "$warning">>$log_file
#     send_warning "text" "$warning"
#     return -1
# fi
#
# echo "$(current_datetime)    1416-投放日报表已刷新，开始导出消耗数据">>$log_file


# Hive查询并获取结果
sql="WITH dim1 AS (SELECT platform, pos               FROM da.da_course_daily_cost_by_adid               WHERE dt = DATE_SUB(CURRENT_DATE(), 1)                 AND d_date >= DATE_SUB(DATE_SUB(CURRENT_DATE(), 1), 30)                 AND cat = '太极'               GROUP BY platform, pos)    , value1 AS (SELECT platform, pos, SUM(cost) AS cost                 FROM da.da_course_daily_cost_by_adid                 WHERE dt = DATE_SUB(CURRENT_DATE(), 1)                   AND d_date = DATE_SUB(CURRENT_DATE(), 1)                   AND cat = '太极'                   AND platform IS NOT NULL                   AND platform != '无'                 GROUP BY platform, pos) SELECT platform_pos, cost FROM (SELECT CONCAT_WS('-', a.platform, a.pos) AS platform_pos, NVL(ROUND(b.cost, 2), 0) AS cost FROM dim1 a          LEFT JOIN value1 b ON a.platform = b.platform AND a.pos = b.pos) aa ORDER BY cost DESC;"
echo "$(current_datetime)    获取消耗的SQL为：$sql">>$log_file

hive -S -e "$sql"  > $output_file



line_cnt=`cat $output_file|awk -F'\t' ' NF == 2 {print $0}'|wc -l`
# 检查导出结果
if [ $line_cnt -gt 0 ];then
    echo "$(current_datetime)    消耗数据已导出到 $output_file">>$log_file
else
    warning="【日消耗推送告警】$(current_datetime)    消耗数据查询失败，未给消耗leader群发送告警，查询SQL为$sql,请查看！！！"
    echo "$warning">>$log_file
    send_warning "text" "$warning"
    exit -1
fi


#有数据才开始推送消息
if [ $line_cnt -gt 0 ];then
    echo "$(current_datetime)    昨天有消耗，开始发送告警">>$log_file

    # 初始化Markdown格式告警信息
    markdown_content="【$yesterday】  日消耗数据\\n\\n"

    # 处理查询结果并格式化为Markdown
    while IFS=$'\t' read -r platform_pos cost; do
        if [ -z $cost ];then
            continue
        fi
       markdown_content="$markdown_content > <font color=\\\"info\\\"> $platform_pos</font> : <font color=\\\"comment\\\">$cost </font>\\n"
    done < "$output_file"


    #有数据
    echo "$(current_datetime)    告警内容是：$markdown_content">>$log_file
#     curl 'https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=20021acd-3ca1-4887-bb15-691b84108a9a' \
#        -H 'Content-Type: application/json' \
#        -d "{\"msgtype\":\"markdown\",\"markdown\": {\"content\":\"$markdown_content\"}}"

    if [ $? -eq 0 ];then
        echo "$(current_datetime)    发送告警到leader群成功">>$log_file
    else
        echo "$(current_datetime)    发送告警到leader群失败，异常退出！">>$log_file
    fi

    warning=$markdown_content
    #给数据组群也推送一份
    send_warning "markdown" "$warning"
fi