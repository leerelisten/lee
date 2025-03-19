#!/bin/bash
source /etc/profile
path="/data/project/bigdata-project/独立程序代码/告警/消耗告警"
today=$(date +"%Y-%m-%d")
today_period=$(date +"%y%m%d")
yesterday=$(date -d "yesterday" +"%Y-%m-%d")

output_file=$path"/mid/periodly_ad_info_all_$today.txt"
log_file=$path"/log/log_periodly_all_$today.log"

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

    warning_result=`curl "https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=0041832e-d10f-41e6-94e3-bec9f1337aaa" \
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
    echo "$(current_datetime)    检测的SQL语句为：\"$sql\"">>$log_file
    data_count=`sh /data/impala-2.10.0-cdh5.13.3/bin/impala-shell.sh -i uhadoop-ljmcjbuf-task42   -q "$sql" --quiet|grep '|'|grep -v  'count'|sed  's/|//g'`
    # 检查数据条数
    if [[ $data_count -gt 0 ]]; then
		echo "$(current_datetime)    表 '$table_name' 中有 $data_count 条数据。">>$log_file
		echo $data_count
    else
		echo "$(current_datetime)    表 '$table_name' 中没有数据。">>$log_file
        echo 0
    fi
}

echo "--------------------------------start--------------------------------">$log_file
echo "$(current_datetime)    开始程序!">>$log_file

echo "$(current_datetime)    日志文件路径：$log_file">>$log_file
echo "$(current_datetime)    中间文件路径：$output_file">>$log_file

echo "$(current_datetime)    开始进行期次消耗检测，检测1417报表是否刷新">$log_file


#迁移到新集群之后使用海豚调度，不用检测这一步
# ##判断是否有数据，有数据给投放群发送通报，没数据给数据组发送告警。
# has_data=0
# has_data=`check_impala_table_data_count "app.c_app_course_period_ad_dashboard"`
#
# if [ $has_data -eq 0 ]; then
#     #没数据,给数据组发送告警退出程序
#     warning="【日消耗推送告警】$(current_datetime)   1417-投放期次报表未刷新，未给消耗leader群发送告警，请查看！！"
#     echo "$warning">>$log_file
#     send_warning "text" "$warning"
#     return -1
# fi

echo "$(current_datetime)    1417-投放期次报表已刷新，开始导出消耗数据">>$log_file


# Hive查询并获取结果
sql="SELECT goods_name, platform_name, pos, cost, user_num FROM (SELECT SUBSTR(b.goods_name, 2, 6) AS goods_name            , b.platform_name            , b.pos            , ROUND(SUM(b.cost), 2)      AS cost            , SUM(b.user_num)            AS user_num       FROM (SELECT goods_name             FROM (SELECT *, RANK() OVER (ORDER BY cost_real DESC) AS rn                   FROM app.c_app_course_period_ad_dashboard                   WHERE dt = DATE_SUB(CURRENT_DATE, 1)                     AND goods_name LIKE '%太极%'                     AND is_abroad = '国内'                     AND grouptype = '1_海内外x期次x品类'                     AND SUBSTR(goods_name, 2, 6) = DATE_FORMAT(CURRENT_DATE, 'YYMMdd')                     AND user_num >= 30                     AND cost_real > 0) a             WHERE rn = 1             GROUP BY goods_name) a                LEFT JOIN (SELECT goods_name, platform_name, pos, cost, user_num                           FROM app.c_app_course_period_ad_dashboard                           WHERE dt = DATE_SUB(CURRENT_DATE, 1)                             AND grouptype = '3_海内外x期次x品类x投放部门x渠道x版位') b ON a.goods_name = b.goods_name       GROUP BY SUBSTR(b.goods_name, 2, 6), b.platform_name, b.pos) aa where goods_name is not null ORDER BY cost DESC;"
echo "$(current_datetime)    获取消耗的SQL为：$sql">>$log_file

hive -S -e "$sql"  > $output_file


# 检查导出结果
if [ $? -eq 0 ]; then
    echo "$(current_datetime)    消耗数据已导出到 $output_file">>$log_file
else
    warning="【期次消耗推送告警】$(current_datetime)    消耗数据查询失败，未给消耗leader群发送告警，查询SQL为$sql,请查看！！！"
    echo "$warning">>$log_file
    send_warning "text" "$warning"
    return -1
fi

line_cnt=`cat $output_file|awk -F'\t' ' NF == 5 {print $0}'|wc -l`

if [ $line_cnt -gt 0 ];then
    echo "$(current_datetime)    今天为太极期次日，开始发送告警">>$log_file


    # 初始化Markdown格式告警信息
    markdown_content="【${today_period}期】  期次消耗和例子数据\\n\\n"
    # 处理查询结果并格式化为Markdown
    while IFS=$'\t' read -r goods_name platform_name pos cost user_num; do
        if [ -z $cost ];then
            continue
        fi
        markdown_content="$markdown_content > <font color=\\\"info\\\"> $platform_name-$pos</font> : <font color=\\\"comment\\\">消耗：$cost </font>，<font color=\\\"warning\\\">例子数：$user_num </font>\\n"
    done < "$output_file"


    #有数据
    echo "$(current_datetime)    告警内容是：$markdown_content">>$log_file
    curl 'https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=20021acd-3ca1-4887-bb15-691b84108a9a' \
       -H 'Content-Type: application/json' \
       -d "{\"msgtype\":\"markdown\",\"markdown\": {\"content\":\"$markdown_content\"}}"

    if [ $? -eq 0 ];then
        echo "$(current_datetime)    发送告警到业务群成功">>$log_file
    else
        echo "$(current_datetime)    发送告警到业务群失败，异常退出！">>$log_file
    fi

    warning=$markdown_content
    #给数据组群也推送一份
    send_warning "markdown" "$warning"
fi


