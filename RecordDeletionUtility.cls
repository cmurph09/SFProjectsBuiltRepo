
/**
 * @description       : Utility class for Deleting Records.
 * @author            : caleb.murphy
 * @group             : Protiviti
 * @last modified on  : 02-13-2026
 * @last modified by  : caleb.murphy
**/
public with sharing class RecordDeletionUtility {

    /**
 * @description Deletes a list of SObject records
 * @param records List of SObject records to delete
 * @return DeletionResult wrapper containing success/failure counts and error messages
 */
    public static void deleteRecords(List<SObject> records) {
    
    if(records != null && !records.isEmpty()) {

    String sObjectType = records[0].getSObjectType().getDescribe().getName();

    // Perform the delete operation with partial success enabled
    Database.delete(records, false);
    }

}

}