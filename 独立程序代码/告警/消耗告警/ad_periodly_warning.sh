#!/bin/bash
path="/data/liyifei/ad_daily_warning"
today=$(date +"%Y-%m-%d")
current_datetime=$(date +"%Y-%m-%d %H:%M:%S")
yesterday=$(date -d "yesterday" +"%Y-%m-%d")

output_file=$path"/periodly_ad_info.txt"
log_file=$path"/log/log_periodly_$today.log"


# 功能：传入告警信息，给数据组发送告警
# 函数: send_warning
# 参数: 告警信息
send_warning(){
    text_type=$1
    warning=$2

    curl 'https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=0041832e-d10f-41e6-94e3-bec9f1337aaa' \
       -H 'Content-Type: application/json' \
       -d "{\"msgtype\":\"$text_type\",\"$text_type\": {\"content\":\"$warning\"}}"
   if [ $? -eq 0 ];then
        echo "$current_datetime    发送告警成功">>$log_file
    else
        echo "$current_datetime    发送告警失败，异常退出！">>$log_file

    fi
}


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


echo "$current_datetime    开始进行期次消耗检测，检测1417报表是否刷新">$log_file

##判断是否有数据，有数据给投放群发送通报，没数据给数据组发送告警。
has_data=`check_impala_table_data_count "app.c_app_course_period_ad_dashboard"`

if [ ! has_data ]; then
    #没数据,给数据组发送告警退出程序
    warning="【日消耗推送告警】$current_datetime   1417-投放期次报表未刷新，未给消耗leader群发送告警，请查看！！"
    echo "$warning">>$log_file
    send_warning "text" "$warning"
    return -1
fi

echo "$current_datetime    1417-投放期次报表已刷新，开始导出消耗数据">>$log_file


# Hive查询并获取结果
sql="SELECT goods_name, platform_name, pos, cost, user_num FROM (SELECT SUBSTR(b.goods_name, 2, 6) AS goods_name            , b.platform_name            , b.pos            , ROUND(SUM(b.cost), 2)      AS cost            , SUM(b.user_num)            AS user_num       FROM (SELECT goods_name             FROM (SELECT *, RANK() OVER (ORDER BY SUBSTR(goods_name, 2, 6) DESC) AS rn                   FROM app.c_app_course_period_ad_dashboard                   WHERE dt = DATE_SUB(CURRENT_DATE, 1)                     AND goods_name LIKE '%太极%'                     AND grouptype = '1_期次'                     AND SUBSTR(goods_name, 2, 6) = DATE_FORMAT(CURRENT_DATE, 'YYMMdd')                     AND user_num >= 30                     AND cost_real > 0) a             WHERE rn = 1             GROUP BY goods_name) a                LEFT JOIN (SELECT goods_name, platform_name, pos, cost, user_num                           FROM app.c_app_course_period_ad_dashboard                           WHERE dt = DATE_SUB(CURRENT_DATE, 1)                             AND grouptype = '3_期次x渠道x版位') b ON a.goods_name = b.goods_name       GROUP BY SUBSTR(b.goods_name, 2, 6), b.platform_name, b.pos) aa ORDER BY cost DESC;"
echo "$current_datetime    获取消耗的SQL为：$sql">>$log_file

hive -S -e "$sql"  > $output_file


# 检查导出结果
if [ $? -eq 0 ]; then
    echo "$current_datetime    消耗数据已导出到 $output_file">>$log_file
else
    warning="【期次消耗推送告警】$current_datetime    消耗数据查询失败，未给消耗leader群发送告警，查询SQL为$sql,请查看！！！"
    echo "$warning">>$log_file
    send_warning "text" "$warning"
    return -1
fi


line_cnt=`cat $output_file|wc -l`
echo $line_cnt

## 如果当天有期次，则推送这条数据，如果没有则忽略
if [ $line_cnt -eq 0 ];then
    echo "$current_datetime    当天没有期次，退出程序">>$log_file
    exit 0
fi

# 初始化Markdown格式告警信息
markdown_content="【${yesterday}期】  期次消耗和例子数据\\n\\n"
cnt=0
# 处理查询结果并格式化为Markdown
while IFS=$'\t' read -r goods_name platform_name pos cost user_num; do
    cnt=$(expr $cnt + 1)
    if [ $cnt -eq 1 ];then
        markdown_content="【${goods_name}期】  期次消耗和例子数据\\n\\n"
    fi
    markdown_content="$markdown_content > <font color=\\\"info\\\"> $platform_name-$pos</font> : <font color=\\\"comment\\\">消耗：$cost </font>，<font color=\\\"warning\\\">例子数：$user_num </font>\\n"
done < "$output_file"


#有数据
echo "$current_datetime    告警内容是：$markdown_content">>$log_file
curl 'https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=855af514-9ea8-4c7b-87b7-1751274e21bf' \
   -H 'Content-Type: application/json' \
   -d "{\"msgtype\":\"markdown\",\"markdown\": {\"content\":\"$markdown_content\"}}"

if [ $? -eq 0 ];then
    echo "$current_datetime    发送告警成功">>$log_file
else
    echo "$current_datetime    发送告警失败，异常退出！">>$log_file
fi

warning=$markdown_content
#给数据组群也推送一份
send_warning "markdown" "$warning"