/**
 * @description       : Comprehensive test class for RecordDeletionUtility, RecordDeletionBatch, and RecordDeletionBatchInvocable
 * @author            : caleb.murphy
 * @group             : Protiviti
 * @last modified on  : 02-13-2026
 * @last modified by  : caleb.murphy
**/
@isTest
private class RecordDeletionUtilityTest {
    
    /**
     * @description Test setup method to create comprehensive test data for all classes
     */
    @testSetup
    static void setupTestData() {
        // Create test accounts
        List<Account> testAccounts = new List<Account>();
        for (Integer i = 0; i < 50; i++) {
            testAccounts.add(new Account(
                Name = 'Test Account ' + i,
                Industry = i < 25 ? 'Technology' : 'Healthcare',
                BillingCity = 'Test City',
                BillingState = 'CA',
                AnnualRevenue = 100000 * (i + 1)
            ));
        }
        insert testAccounts;
        
        // Create test contacts
        List<Contact> testContacts = new List<Contact>();
        for (Integer i = 0; i < 30; i++) {
            testContacts.add(new Contact(
                FirstName = 'Test',
                LastName = 'Contact ' + i,
                Email = 'test' + i + '@example.com'
            ));
        }
        insert testContacts;
        
        // Create test tasks
        List<Task> testTasks = new List<Task>();
        for (Integer i = 0; i < 20; i++) {
            testTasks.add(new Task(
                Subject = 'Test Task ' + i,
                Status = 'Not Started',
                Priority = 'Normal',
                ActivityDate = Date.today().addDays(i)
            ));
        }
        insert testTasks;
        
        // Create test opportunities
        List<Opportunity> testOpps = new List<Opportunity>();
        for (Integer i = 0; i < 15; i++) {
            testOpps.add(new Opportunity(
                Name = 'Test Opp ' + i,
                StageName = 'Prospecting',
                CloseDate = Date.today().addDays(30)
            ));
        }
        insert testOpps;
    }
    
    // ═══════════════════════════════════════════════════════════════════════════
    // UTILITY CLASS TESTS - RecordDeletionUtility
    // ═══════════════════════════════════════════════════════════════════════════
    
    /**
     * @description Test successful deletion of records
     */
    @isTest
    static void testDeleteRecords_Success() {
        // Arrange
        List<Account> accountsToDelete = [SELECT Id FROM Account LIMIT 5];
        Integer initialCount = [SELECT COUNT() FROM Account];
        
        // Act
        Test.startTest();
        RecordDeletionUtility.deleteRecords(accountsToDelete);
        Test.stopTest();
        
        // Assert
        Integer finalCount = [SELECT COUNT() FROM Account];
        System.assertEquals(initialCount - 5, finalCount, 
            'Five accounts should have been deleted');
    }
    
    /**
     * @description Test deletion with null list
     */
    @isTest
    static void testDeleteRecords_NullList() {
        // Arrange
        Integer initialCount = [SELECT COUNT() FROM Account];
        
        // Act
        Test.startTest();
        RecordDeletionUtility.deleteRecords(null);
        Test.stopTest();
        
        // Assert
        Integer finalCount = [SELECT COUNT() FROM Account];
        System.assertEquals(initialCount, finalCount, 
            'No records should have been deleted with null list');
    }
    
    /**
     * @description Test deletion with empty list
     */
    @isTest
    static void testDeleteRecords_EmptyList() {
        // Arrange
        List<SObject> emptyList = new List<Account>();
        Integer initialCount = [SELECT COUNT() FROM Account];
        
        // Act
        Test.startTest();
        RecordDeletionUtility.deleteRecords(emptyList);
        Test.stopTest();
        
        // Assert
        Integer finalCount = [SELECT COUNT() FROM Account];
        System.assertEquals(initialCount, finalCount, 
            'No records should have been deleted with empty list');
    }
    
    /**
     * @description Test deletion of different SObject types
     */
    @isTest
    static void testDeleteRecords_DifferentSObjectTypes() {
        // Arrange - Contacts
        List<Contact> contactsToDelete = [SELECT Id FROM Contact LIMIT 3];
        Integer initialContactCount = [SELECT COUNT() FROM Contact];
        
        // Act
        Test.startTest();
        RecordDeletionUtility.deleteRecords(contactsToDelete);
        Test.stopTest();
        
        // Assert
        Integer finalContactCount = [SELECT COUNT() FROM Contact];
        System.assertEquals(initialContactCount - 3, finalContactCount, 
            'Three contacts should have been deleted');
    }
    
    /**
     * @description Test deletion with partial success (allOrNone = false)
     * This tests that the method handles failures gracefully
     */
    @isTest
    static void testDeleteRecords_PartialSuccess() {
        // Arrange
        List<Account> accounts = [SELECT Id FROM Account LIMIT 5];
        
        // Create a scenario where some records might fail
        // (This is just to verify the allOrNone=false behavior)
        
        // Act
        Test.startTest();
        RecordDeletionUtility.deleteRecords(accounts);
        Test.stopTest();
        
        // Assert - All records should be deleted since there are no validation rules
        List<Account> remainingAccounts = [SELECT Id FROM Account WHERE Id IN :accounts];
        System.assertEquals(0, remainingAccounts.size(), 
            'All accounts should have been deleted');
    }
    
    /**
     * @description Test deletion of single record
     */
    @isTest
    static void testDeleteRecords_SingleRecord() {
        // Arrange
        Account singleAccount = [SELECT Id FROM Account LIMIT 1];
        List<Account> accountList = new List<Account>{singleAccount};
        Integer initialCount = [SELECT COUNT() FROM Account];
        
        // Act
        Test.startTest();
        RecordDeletionUtility.deleteRecords(accountList);
        Test.stopTest();
        
        // Assert
        Integer finalCount = [SELECT COUNT() FROM Account];
        System.assertEquals(initialCount - 1, finalCount, 
            'One account should have been deleted');
    }
    
    /**
     * @description Test deletion of large number of records
     */
    @isTest
    static void testDeleteRecords_BulkDeletion() {
        // Arrange - Create additional accounts for bulk test
        List<Account> bulkAccounts = new List<Account>();
        for (Integer i = 0; i < 100; i++) {
            bulkAccounts.add(new Account(
                Name = 'Bulk Test Account ' + i,
                Industry = 'Finance'
            ));
        }
        insert bulkAccounts;
        
        Integer initialCount = [SELECT COUNT() FROM Account];
        
        // Act
        Test.startTest();
        RecordDeletionUtility.deleteRecords(bulkAccounts);
        Test.stopTest();
        
        // Assert
        Integer finalCount = [SELECT COUNT() FROM Account];
        System.assertEquals(initialCount - 100, finalCount, 
            '100 accounts should have been deleted');
    }
    
    // ═══════════════════════════════════════════════════════════════════════════
    // BATCH CLASS TESTS - RecordDeletionBatch
    // ═══════════════════════════════════════════════════════════════════════════
    
    
    
    /**
     * @description Test batch with different SObject types using DELETE_EMAIL_MESSAGES
     */
    @isTest
    static void testBatchExecution_ContactDeletion() {
        // Arrange
        String query = 'SELECT Id FROM Contact WHERE LastName LIKE \'Contact%\'';
        Integer initialCount = [SELECT COUNT() FROM Contact WHERE LastName LIKE 'Contact%'];
        
        // Act
        Test.startTest();
        RecordDeletionBatch batch = new RecordDeletionBatch(
            query,
            'Contact',
            RecordDeletionBatch.JobType.DELETE_EMAIL_MESSAGES
        );
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        // Assert
        Integer finalCount = [SELECT COUNT() FROM Contact WHERE LastName LIKE 'Contact%'];
        System.assertEquals(0, finalCount, 
            'All matching contacts should have been deleted');
    }
    
    /**
     * @description Test batch constructor initialization
     */
    @isTest
    static void testBatchConstruction() {
        // Arrange
        String testQuery = 'SELECT Id FROM Account';
        String testSObjectType = 'Account';
        RecordDeletionBatch.JobType testJobType = RecordDeletionBatch.JobType.DELETE_TASKS;
        
        // Act
        Test.startTest();
        RecordDeletionBatch batch = new RecordDeletionBatch(
            testQuery,
            testSObjectType,
            testJobType
        );
        Test.stopTest();
        
        // Assert - Verify batch object was created successfully
        System.assertNotEquals(null, batch, 'Batch instance should be created');
    }
    
    // ═══════════════════════════════════════════════════════════════════════════
    // INVOCABLE CLASS TESTS - RecordDeletionBatchInvocable
    // ═══════════════════════════════════════════════════════════════════════════  
    
    
   
    /**
     * @description Test invocable method with different job types
     */
    @isTest
    static void testExecuteBatchDelete_DifferentJobTypes() {
        // Arrange
        RecordDeletionBatchInvocable.BatchRequest request = new RecordDeletionBatchInvocable.BatchRequest();
        request.query = 'SELECT Id FROM Account LIMIT 5';
        request.sObjectType = 'Account';
        request.jobType = 'DELETE_EMAIL_MESSAGES';
        request.batchSize = 10;
        
        List<RecordDeletionBatchInvocable.BatchRequest> requests = 
            new List<RecordDeletionBatchInvocable.BatchRequest>{request};
        
        // Act
        Test.startTest();
        RecordDeletionBatchInvocable.executeBatchDelete(requests);
        Test.stopTest();
        
        // Assert
        AsyncApexJob job = [
            SELECT Id, Status
            FROM AsyncApexJob
            WHERE ApexClass.Name = 'RecordDeletionBatch'
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        
        System.assertNotEquals(null, job, 'Batch job should have been created');
    }
    
    /**
     * @description Test invocable method with invalid job type
     */
    @isTest
    static void testExecuteBatchDelete_InvalidJobType() {
        // Arrange
        RecordDeletionBatchInvocable.BatchRequest request = new RecordDeletionBatchInvocable.BatchRequest();
        request.query = 'SELECT Id FROM Account LIMIT 5';
        request.sObjectType = 'Account';
        request.jobType = 'INVALID_JOB_TYPE';
        request.batchSize = 10;
        
        List<RecordDeletionBatchInvocable.BatchRequest> requests = 
            new List<RecordDeletionBatchInvocable.BatchRequest>{request};
        
        // Act & Assert
        Test.startTest();
        try {
            RecordDeletionBatchInvocable.executeBatchDelete(requests);
            System.assert(false, 'Expected IllegalArgumentException to be thrown');
        } catch (IllegalArgumentException e) {
            System.assert(e.getMessage().contains('Invalid job type'), 
                'Exception message should indicate invalid job type');
        }
        Test.stopTest();
    }
       
    /**
     * @description Test invocable method callable from Flow
     * This simulates a Flow calling the invocable method
     */
    @isTest
    static void testExecuteBatchDelete_FlowCompatibility() {
        // Arrange - Simulate Flow input
        RecordDeletionBatchInvocable.BatchRequest request = new RecordDeletionBatchInvocable.BatchRequest();
        request.query = 'SELECT Id FROM Account WHERE Industry = \'Healthcare\'';
        request.sObjectType = 'Account';
        request.jobType = 'DELETE_EMAIL_MESSAGES';
        request.batchSize = 50;
        
        List<RecordDeletionBatchInvocable.BatchRequest> requests = 
            new List<RecordDeletionBatchInvocable.BatchRequest>{request};
        
        // Act
        Test.startTest();
        RecordDeletionBatchInvocable.executeBatchDelete(requests);
        Test.stopTest();
        
        // Assert - Verify batch was queued
        List<AsyncApexJob> jobs = [
            SELECT Id, Status, ApexClass.Name
            FROM AsyncApexJob
            WHERE ApexClass.Name = 'RecordDeletionBatch'
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        
        System.assertEquals(1, jobs.size(), 'One batch job should have been created');
        System.assertEquals('RecordDeletionBatch', jobs[0].ApexClass.Name, 
            'Correct batch class should have been executed');
    }
}