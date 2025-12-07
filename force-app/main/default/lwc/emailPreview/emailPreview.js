import { LightningElement, api, wire, track } from 'lwc';
import sendPdfEmail  from '@salesforce/apex/EmailSender.sendPdfEmail';
import savePdfToCurrentUser from '@salesforce/apex/EmailSender.savePdfToCurrentUser';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class EmailPreview extends LightningElement {

    email = '';
    cc = '';
    message = '';
    preview = true;
    @api selectedrecords ;
    @api selectedfields ;
    @api selectedobject ;
    @api pdfurl;
    @api recordids;
    

    handleEmailChange(event) {
        this.email = event.target.value;
    }

    handleCcChange(event) {
        this.cc = event.target.value;
    }

    handleMessageChange(event) {
        this.message = event.target.value;
    }

    handleSave() {
        const recordIds = this.selectedrecords.map(r => r.Id);
        const fields = this.selectedfields.join(',');
        const objectName = this.selectedobject;

        console.log("recordIds: ", this.recordids);
        console.log("Fields: ", fields);
        console.log("Object Name: ", objectName);

        savePdfToCurrentUser({ objectName, fields, recordIds })
            .then(() => {
                alert('PDF saved successfully to your Files!');
            })
            .catch(error => {
                console.error(error);
                alert('Error saving PDF: ' + (error.body ? error.body.message : error.message));
            });
    }

    handleSendEmail() {
        sendPdfEmail({
            objectName: this.selectedobject,
            fields: this.selectedfields.join(','),
            recordIds: this.selectedrecords.map(r => r.Id),
            recipientEmail: this.email,
            message: this.message 
        })
            .then(result => {
                const evt = new ShowToastEvent({
                    title: 'Success',
                    message: 'Email sent successfully.',
                    variant: 'success',
                });
                this.dispatchEvent(evt);
                this.preview = false;
            })
            .catch(error => {
                console.error('Error sending email:', error);
            }
        );
    }

}