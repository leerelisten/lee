if [ -e "$output_file" ]; then
    # 初始化序号
    i=1
    # 循环检查并递增序号
    while [ -e "${output_file%.log}_$i.log" ]; do
        ((i++))  # 递增序号
    done
    # 重命名 output_file
    output_file="${output_file%.txt}_$i.log"
fi