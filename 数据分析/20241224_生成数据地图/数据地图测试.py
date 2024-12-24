# 连接hive-describe表信息-生成文件保存

from pyhive import hive
import pandas as pd
import os

# Hive 连接设置
HIVE_HOST = '10.42.81.90'
HIVE_PORT = 10000
HIVE_USER = 'zhengm'

def get_all_tables(database):
    """
    获取指定数据库中的所有表
    """
    query = f"SHOW TABLES IN {database}"
    conn = hive.Connection(host=HIVE_HOST, port=HIVE_PORT, username=HIVE_USER)
    with conn.cursor() as cursor:
        cursor.execute(query)
        rows = cursor.fetchall()
    return [row[0] for row in rows]

def get_hive_metadata(database, table):
    """
    获取指定库和表的元数据
    """
    query = f"DESCRIBE FORMATTED {database}.{table}"
    conn = hive.Connection(host=HIVE_HOST, port=HIVE_PORT, username=HIVE_USER)
    with conn.cursor() as cursor:
        cursor.execute(query)
        rows = cursor.fetchall()
    return rows

def process_metadata(metadata):
    """
    解析元数据，区分普通字段、分区字段，并提取表的元数据信息。
    """
    fields = []
    partitions = []
    metadata_info = []
    is_partition = False

    for row in metadata:
        # 提取表的元数据信息
        if any(keyword in row[0] for keyword in ["Location:", "Table Type:", "Owner:", "CreateTime:", "LastAccessTime:", "Retention:", "SerDe Library:", "InputFormat:", "OutputFormat:", "Compressed:", "Bucket Columns:", "Sort Columns:", "Num Buckets:"]):
            metadata_info.append(row)
            continue

        # 判断是否进入分区字段部分
        if "# Partition Information" in row[0]:
            is_partition = True
            continue

        # 过滤无效行
        if row[0].strip() == "# col_name":
            continue

        # 处理字段信息
        if row[0] and row[1]:  # 有效字段行
            if is_partition or row[0].strip() == "dt":  # 分区字段或特殊处理的 dt 字段
                partitions.append(row)
            else:
                fields.append(row)

    return fields, partitions, metadata_info

def generate_markdown(database, table, fields, partitions, metadata_info, output_path):
    """
    生成 Markdown 文件
    """
    # 转换字段数据为 DataFrame
    fields_df = pd.DataFrame(fields, columns=["字段名称", "数据类型", "字段说明"])
    partitions_df = pd.DataFrame(partitions, columns=["字段名称", "数据类型", "字段说明"])
    metadata_df = pd.DataFrame(metadata_info, columns=["属性", "值", "备注"])

    # Markdown 文件内容
    md = f"# 数据地图: {database}.{table}\n\n"
    md += "## 表字段\n\n"
    md += fields_df.to_markdown(index=False)
    md += "\n\n"

    if not partitions_df.empty:
        md += "## 分区字段\n\n"
        md += partitions_df.to_markdown(index=False)
        md += "\n\n"

    if not metadata_df.empty:
        md += "## 表元数据信息\n\n"
        md += metadata_df.to_markdown(index=False)
        md += "\n\n"

    # 确保输出目录存在
    os.makedirs(output_path, exist_ok=True)
    filepath = os.path.join(output_path, f"{database}_{table}_data_map.md")

    # 保存文件
    with open(filepath, "w", encoding="utf-8") as f:
        f.write(md)
    print(f"数据地图已生成: {filepath}")

# 用户输入
database = input("请输入 Hive 数据库名: ").strip()
output_path = input("请输入文件保存路径（默认为当前目录）: ").strip()

if not output_path:
    output_path = "."

# 主程序调用
try:
    # 获取所有表名
    tables = get_all_tables(database)
    print(f"数据库 {database} 下的表数量: {len(tables)}")

    # 遍历每个表，获取元数据并生成 Markdown
    for table in tables:
        print(f"处理表: {table}...")
        metadata = get_hive_metadata(database, table)
        fields, partitions, metadata_info = process_metadata(metadata)
        generate_markdown(database, table, fields, partitions, metadata_info, output_path)
    
    print(f"所有表的数据地图已生成，保存路径: {output_path}")
except Exception as e:
    print(f"操作失败: {e}")