import pandas as pd
from sqlalchemy import create_engine
from pyhive import hive
from textblob import TextBlob

# 创建 Hive 连接
conn = hive.Connection(host='10.42.45.120', port=10000, username='zhengmu')

# 分批读取数据
batch_size = 10000
offset = 0
dfs = []

while True:
    query = f'SELECT * FROM dw.lexue_message_all_platform WHERE dt="2024-12-30" LIMIT {batch_size} OFFSET {offset}'
    df_batch = pd.read_sql(query, conn)
    if df_batch.empty:
        break
    dfs.append(df_batch)
    offset += batch_size

# 合并所有批次数据
df = pd.concat(dfs, ignore_index=True)

# 显示前几条记录
print(df.head())

# 按用户分组并统计消息数量
user_message_counts = df.groupby('externaluserid').size().reset_index(name='message_count')
print(user_message_counts)

# 计算每个用户的消息长度
df['message_length'] = df['payload'].apply(len)
user_message_lengths = df.groupby('externaluserid')['message_length'].mean().reset_index(name='average_message_length')
print(user_message_lengths)

# 进行情感分析
df['sentiment'] = df['payload'].apply(lambda x: TextBlob(x).sentiment.polarity)

# 按用户分组并计算平均情感得分
user_sentiments = df.groupby('externaluserid')['sentiment'].mean().reset_index(name='average_sentiment')
print(user_sentiments)