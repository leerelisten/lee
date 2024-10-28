    #/bin/bash
    output_file="/data/liyifei/ad_daily_warning/mid/daily_ad_info_all_2024-10-27.txt"

    # 初始化Markdown格式告警信息
    markdown_content="【$yesterday】  日消耗数据\\n\\n"

    # 处理查询结果并格式化为Markdown
    while IFS=$'\t' read -r platform_pos cost; do
    if [ -z $cost ];then
        continue
    fi
       markdown_content="$markdown_content > <font color=\\\"info\\\"> $platform_pos</font> : <font color=\\\"comment\\\">$cost </font>\\n"
    done < "$output_file"

    echo $markdown_content