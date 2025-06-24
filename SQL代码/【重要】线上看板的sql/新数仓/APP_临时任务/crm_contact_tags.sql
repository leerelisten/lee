DROP TABLE IF EXISTS temp.crm_contact_tags_${datebuf};
CREATE TABLE IF NOT EXISTS temp.crm_contact_tags_${datebuf} AS
SELECT id,
       contact_id,
       wx_tag_id,
       creator_id,
       created_at,
       updated_at,
       deleted_at
FROM ods.crm_contact_tags;
-- 回插数据
INSERT OVERWRITE TABLE ods.crm_contact_tags
SELECT id,
       contact_id,
       wx_tag_id,
       creator_id,
       created_at,
       updated_at,
       deleted_at
FROM temp.crm_contact_tags_${datebuf};

DROP TABLE IF EXISTS temp.crm_contact_tags_${datebuf};


DFS -touchz hdfs://Ucluster/wuhan_hive/warhouse/ods.db/crm_contact_tags/_SUCCESS;

