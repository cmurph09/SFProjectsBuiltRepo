/**
 * @description       : Utility class for Deleting Records.
 * @author            : caleb.murphy
 * @group             : Protiviti
 * @last modified on  : 02-16-2026
 * @last modified by  : caleb.murphy
**/
public inherited sharing class RecordDeletionBatch implements Database.Batchable<SObject> {

    public enum JobType {
        DELETE_EMAIL_MESSAGES,
        DELETE_TASKS
    }
    
    private String query;
    private String sObjectType;
    private JobType job;
    
    public RecordDeletionBatch(String query, String sObjectType, RecordDeletionBatch.JobType j) {
        this.query = query;
        this.sObjectType = sObjectType;
        this.job = j;    
    }
    
    /**
     * @description Start method - retrieves records to process
     * @param bc Database.BatchableContext
     * @return Database.QueryLocator
     */
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(query);
    }
    
    /**
     * @description Execute method - processes each batch of records
     * @param bc Database.BatchableContext
     * @param scope List of SObject records to delete
     */
    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        switch on this.job {
             when DELETE_EMAIL_MESSAGES {
                // Call the delete utility method
                RecordDeletionUtility.deleteRecords(scope);
             }
             when DELETE_TASKS {
                // Call the delete utility method
                RecordDeletionUtility.deleteRecords(scope);
             }

        }
        
    }
    
    /**
     * @description Finish method 
     * @param bc Database.BatchableContext
     */
    public void finish(Database.BatchableContext bc) {
        // Get job statistics
        AsyncApexJob jobInfo = [
            SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedDate, CompletedDate
            FROM AsyncApexJob
            WHERE Id = :bc.getJobId()
        ];
        
        // Get group member emails
        List<String> recipientEmails = getGroupMemberEmails('Batch_Jobs_Group');
        
        if (recipientEmails.isEmpty()) {
            System.debug('No recipients found in group');
            return;
        }
        OrgWideEmailAddress owea = new OrgWideEmailAddress();
        owea = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE Address ='noreply_salesforce@nationalmi.com'];
        
        // Build email
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setOrgWideEmailAddressId(owea.Id);
        email.setToAddresses(recipientEmails);
        email.setSubject(getEmailSubject());
        email.setHtmlBody(getEmailBody(jobInfo));
        
        // Send email
        if(!Test.isRunningTest()) Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
    }
    
    /**
     * @description Get emails of all users in the specified group
     * @param groupName Name of the public group
     * @return List of email addresses
     */
    private List<String> getGroupMemberEmails(String groupName) {
        List<String> emails = new List<String>();
        
        // Get the group
        List<Group> groups = [
            SELECT Id 
            FROM Group 
            WHERE DeveloperName = :groupName
            LIMIT 1
        ];
        
        if (groups.isEmpty()) {
            return emails;
        }
        
        // Get group members
        Set<Id> userIds = new Set<Id>();
        for (GroupMember gm : [SELECT UserOrGroupId FROM GroupMember WHERE GroupId = :groups[0].Id]) {
            userIds.add(gm.UserOrGroupId);
        }
        
        // Get user emails
        for (User u : [SELECT Email FROM User WHERE Id IN :userIds AND IsActive = true]) {
            emails.add(u.Email);
        }
        
        return emails;
    }
    
    /**
     * @description Generate email subject based on job type
     * @return Email subject string
     */
    private String getEmailSubject() {
        String jobName = '';
        switch on this.job {
            when DELETE_EMAIL_MESSAGES {
                jobName = 'Email Messages Deletion';
            }
            when DELETE_TASKS {
                jobName = 'Tasks Deletion';
            }
        }
        return jobName + ' Job Completed';
    }
    
    /**
     * @description Generate email body with job statistics
     * @param jobInfo AsyncApexJob record with job details
     * @return HTML formatted email body
     */
    private String getEmailBody(AsyncApexJob jobInfo) {
        String body = '<html><body>';
        body += '<h2>Record Deletion Job Complete</h2>';
        body += '<p><strong>Job Type:</strong> ' + this.job.name() + '</p>';
        body += '<p><strong>Status:</strong> ' + jobInfo.Status + '</p>';
        body += '<p><strong>Batches Processed:</strong> ' + jobInfo.JobItemsProcessed + ' / ' + jobInfo.TotalJobItems + '</p>';
        body += '<p><strong>Errors:</strong> ' + jobInfo.NumberOfErrors + '</p>';
        body += '<p><strong>Started:</strong> ' + jobInfo.CreatedDate + '</p>';
        body += '<p><strong>Completed:</strong> ' + jobInfo.CompletedDate + '</p>';
        body += '</body></html>';
        return body;
    }
}