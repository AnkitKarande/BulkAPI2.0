public with sharing class BulkApiService {
    
    @AuraEnabled
    public static String processFileWithBulkAPI(String fileId){
        System.enqueueJob(new BulkApiProcessor(fileId));
        return 'File Upload Successfully';
    }
}