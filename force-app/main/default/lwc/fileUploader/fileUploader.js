import { LightningElement } from 'lwc';
import processFileWithBulkAPI from '@salesforce/apex/BulkApiService.processFileWithBulkAPI';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';

export default class FileUploader extends LightningElement {
    isProcessing = false;
    selectedFile;
    statusMessage = '';
    statusMessageClass = '';

    handleUploadFinished(event){
        const uploadFiles = event.detail.files;
        console.log(JSON.stringify(uploadFiles));
        if(uploadFiles.length > 0){
            const file = uploadFiles[0];
            this.selectedFile = {
                title : file.name,
                DocumentId : file.documentId
            }
            this.statusMessage = 'File Upload Successfully! Ready For Processing';
            this.statusMessageClass = 'slds-notify slds-notify_alert slds-m-top_medium slds-theme_success';
        }
    }

    handleSubmitForProcessing(){
        this.isProcessing = true;
        this.statusMessage = 'Processing File For Bulk API 2.0';
        this.statusMessageClass = 'slds-notify slds-notify_alert slds-m-top_medium';
        processFileWithBulkAPI({
            fileId : this.selectedFile.DocumentId
        }).then(result=>{
            this.statusMessage = 'File Processed Successfully With Bulk API 2.0';
            this.statusMessageClass = 'slds-notify slds-notify_alert slds-m-top_medium slds-theme_success';
            this.showToast('Success',this.statusMessage,'success');
        }).catch(error=>{
            this.statusMessage = 'Error While Processing File';
            this.statusMessageClass = 'slds-notify slds-notify_alert slds-m-top_medium slds-theme_error';
            this.showToast('Error',this.statusMessage,'error');
        }).finally(()=>{
            this.isProcessing = false;
            this.statusMessage = '';
            this.selectedFile = '';
        })
    }

    get isButtonDisabled(){
        return !this.selectedFile || this.isProcessing;
    }

    handleClearSelection(){
        this.selectedFile = null;
        this.statusMessage = '';
        this.statusMessageClass = '';
    }

    showToast(title,message,variant){
        const evt = new ShowToastEvent({
            title,
            message,
            variant
        })
        this.dispatchEvent(evt);
    }

}