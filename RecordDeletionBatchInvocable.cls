/**
 * @description       : Invocable method for batch deletion of records.
 * @author            : caleb.murphy
 * @group             : Protiviti
 * @last modified on  : 02-13-2026
 * @last modified by  : caleb.murphy
**/
public with sharing class RecordDeletionBatchInvocable {
    
    /**
     * @description Invocable method to execute batch deletion
     * @param requests List of deletion request parameters
     */
    @InvocableMethod(
        label='Execute Batch Delete Records'
        description='Deletes records based on a SOQL query using batch processing'
    )
    public static void executeBatchDelete(List<BatchRequest> requests) {
        
        for (BatchRequest request : requests) {

        // Parse the job type enum
        RecordDeletionBatch.JobType jobTypeEnum;
        try {
            jobTypeEnum = RecordDeletionBatch.JobType.valueOf(request.jobType);
        } catch (Exception e) {
            throw new IllegalArgumentException('Invalid job type: ' + request.jobType);
        }

            RecordDeletionBatch batch = new RecordDeletionBatch(request.query, request.sObjectType, jobTypeEnum);
                
            Database.executeBatch(batch, request.batchSize);        
            
        }
    }
    
    /**
     * @description Input wrapper class for invocable method
     */
    public class BatchRequest {
        
        @InvocableVariable(
            label='SOQL Query'
            description='SOQL query to retrieve records for deletion (must include Id field)'
            required=true
        )
        public String query;
        
        @InvocableVariable(
            label='SObject Type'
            description='API name of the SObject (e.g., EmailMessage, Account, Contact)'
            required=true
        )
        public String sObjectType;

        @InvocableVariable(
            label='Job Type'
            description='Type of batch job to run (e.g., DELETE_EMAIL_MESSAGES)'
            required=true
        )
        public String jobType;
        
        @InvocableVariable(
            label='Batch Size'
            description='Number of records to process per batch (1-2000, default: 200)'
            required=true
        )
        public Integer batchSize;
    }
}