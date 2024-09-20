
import pandas as pd

df1 = pd.read_csv('A1.xlsx', sep='\t')
df2 = pd.read_csv('A2.xlsx', sep='\t')
#df3 = pd.read_csv('result3.xlsx', sep='\t')
#df4 = pd.read_csv('result4.xlsx', sep='\t')
#df5 = pd.read_csv('result5.xlsx', sep='\t')
#df6 = pd.read_csv('result6.xlsx', sep='\t')
#df7 = pd.read_csv('result7.xlsx', sep='\t')
# df8 = pd.read_csv('result8.xlsx', sep='\t')
# df9 = pd.read_csv('result9.xlsx', sep='\t')

writer = pd.ExcelWriter('A.xlsx')
df1.to_excel(writer, sheet_name='古典舞1元有手机号', index=False)
df2.to_excel(writer, sheet_name='太极1元有手机号', index=False)
#df3.to_excel(writer, sheet_name='ab_function_split', index=False)
#df4.to_excel(writer, sheet_name='function', index=False)
#df5.to_excel(writer, sheet_name="detail", index=False)
#df6.to_excel(writer, sheet_name='detail_summary', index=False)
#df7.to_excel(writer, sheet_name="wx_ab", index=False)
# df8.to_excel(writer, sheet_name="hongbaolink", index=False)
# df9.to_excel(writer, sheet_name="pageview", index=False)

writer.save()



import pandas as pd

df1 = pd.read_csv('result1.txt', dtype=None, sep='\t')
# df2 = pd.read_csv('result2.xlsx', sep='\t')
#df3 = pd.read_csv('result3.xlsx', sep='\t')
#df4 = pd.read_csv('result4.xlsx', sep='\t')
#df5 = pd.read_csv('result5.xlsx', sep='\t')
#df6 = pd.read_csv('result6.xlsx', sep='\t')
#df7 = pd.read_csv('result7.xlsx', sep='\t')
# df8 = pd.read_csv('result8.xlsx', sep='\t')
# df9 = pd.read_csv('result9.xlsx', sep='\t')

writer = pd.ExcelWriter('result_merge.xlsx')
pd.DataFrame(df1).to_excel(writer, sheet_name='PT_1', index=None)
#df3.to_excel(writer, sheet_name='ab_function_split', index=False)
#df4.to_excel(writer, sheet_name='function', index=False)
#df5.to_excel(writer, sheet_name="detail", index=False)
#df6.to_excel(writer, sheet_name='detail_summary', index=False)
#df7.to_excel(writer, sheet_name="wx_ab", index=False)
# df8.to_excel(writer, sheet_name="hongbaolink", index=False)
# df9.to_excel(writer, sheet_name="pageview", index=False)

writer.save()