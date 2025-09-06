public with sharing class BulkApiProcessor implements Queueable, Database.AllowsCallouts {
    
    private String fileId;
    public BulkApiProcessor(String fileId) {
        this.fileId = fileId;
    }

    public void execute(QueueableContext QC){
        ContentVersion contentVersionFile = [SELECT VersionData from ContentVersion Where ContentDocumentId =: fileId and Islatest = true limit 1];

        if(contentVersionFile == null){
            throw new BulkAPIException('File Not Found in Content Version');
        }
        String csvData = contentVersionFile.VersionData.toString();
        String result = bulkAPIOperation(csvData);
        System.debug(result);
    }
    private String bulkAPIOperation(String csvContent){
        try{
            
            String JobId = createBulkApiJob();

            uploadCSVData(JobId,csvContent);
            
            closeBulkApiJob(JobId);

            return 'BULK API Job Completed Successfully!';
        }catch(Exception ex){
            throw new BulkAPIException('Bulk API Processing Failed '+ex.getMessage());
        }
        
    }

    private static String createBulkApiJob(){
        HttpRequest request = new HttpRequest();
        request.setEndPoint(Url.getOrgDomainUrl().toExternalForm()+'/services/data/v64.0/jobs/ingest');
        request.setMethod('POST');
        request.setHeader('Content-Type','application/json');
        request.setHeader('Authorization','Bearer '+UserInfo.getSessionId());
        Map<String,String> requestBody = new Map<String,String>{
            'operation'=>'insert',
            'object'=>'Account',
            'lineEnding'=>'CRLF'
        };
        request.setBody(JSON.serialize(requestBody));
        Http http = new Http();
        HttpResponse response = http.send(request);

        if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
            throw new BulkAPIException('Bulk API Job Creation Failed '+response.getBody());
        }

        Map<String,Object> responseBody = (Map<String,Object>)JSON.deserializeUntyped(response.getBody());
        String JobId = (String)responseBody.get('id');
        return JobId;
    }

    private static void uploadCSVData(String JobId,String csvData){
        HttpRequest request = new HttpRequest();
        request.setEndPoint(Url.getOrgDomainUrl().toExternalForm()+'/services/data/v64.0/jobs/ingest/' + JobId+'/batches');
        request.setMethod('PUT');
        request.setHeader('Content-Type','text/csv');
        request.setHeader('Authorization','Bearer '+UserInfo.getSessionId());
        request.setBody(csvData);
        Http http = new Http();
        HttpResponse response = http.send(request);

        if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
            throw new BulkAPIException('Bulk API Job Upload Data Failed '+response.getBody());
        }
    }

    private static void closeBulkApiJob(String JobId){
        HttpRequest request = new HttpRequest();
        request.setEndPoint(Url.getOrgDomainUrl().toExternalForm()+'/services/data/v64.0/jobs/ingest/' + JobId);
        request.setMethod('PATCH');
        request.setHeader('Content-Type','application/json');
        request.setHeader('Authorization','Bearer '+UserInfo.getSessionId());
        Map<String,String> requestBody = new Map<String,String>{
            'state'=>'UploadComplete'
        };
        request.setBody(JSON.serialize(requestBody));
        Http http = new Http();
        HttpResponse response = http.send(request);

        if(response.getStatusCode() != 200 && response.getStatusCode() != 201){
            throw new BulkAPIException('Bulk API Job Close Operation Failed '+response.getBody());
        }
    }

    public class BulkAPIException extends Exception{}
}