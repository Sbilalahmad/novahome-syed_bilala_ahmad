SELECT ROUND(v.score__c, 4) AS score, v.Chunk__c AS chunk_text
FROM vector_search(
    TABLE(ADL_NovaHome_Manual_index__dlm),
    'My AC is not cooling the room. What should I check?',
    '',
    3
) AS v
ORDER BY v.score__c DESC
