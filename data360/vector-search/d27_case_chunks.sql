-- D27: inspect 5 chunks of the Case Description hybrid index.
SELECT SourceRecordId__c, ChunkSequenceNumber__c, Chunk__c
FROM NovaHome_Case_Description_chunk__dlm
LIMIT 5
