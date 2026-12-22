-- D27: hybrid search on Case Description. An index built on a DMO field
-- returns no chunk text, so join the chunk object on RecordId__c.
SELECT ROUND(v.hybrid_score__c, 4) AS score, c.Chunk__c AS chunk_text
FROM hybrid_search(
    TABLE(NovaHome_Case_Description_index__dlm), 'RF-21', '', 5
) AS v
JOIN NovaHome_Case_Description_chunk__dlm AS c
    ON c.RecordId__c = v.RecordId__c
ORDER BY v.hybrid_score__c DESC
