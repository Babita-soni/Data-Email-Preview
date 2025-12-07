public with sharing class EmailSender {

    @AuraEnabled
    public static void sendPdfEmail(String objectName, String fields, List<String> recordIds, String recipientEmail, String message) {

        try {
            // Generate PDF
            PageReference pdfPage = Page.SelectedRecordsPdf;
            pdfPage.getParameters().put('objectName', objectName);
            pdfPage.getParameters().put('fields', fields);
            pdfPage.getParameters().put('recordIds', String.join(recordIds, ','));
            Blob pdfBlob = pdfPage.getContentAsPDF();

            // Send email
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[]{ recipientEmail });
            mail.setSubject('Selected Records PDF');
            //mail.setPlainTextBody('Hi,\n\nPlease find the attached PDF preview.\n\nThanks.');
            mail.setHtmlBody(message);

            // Attach PDF to email
            Messaging.EmailFileAttachment pdfAttachment = new Messaging.EmailFileAttachment();
            pdfAttachment.setFileName('SelectedRecords.pdf');
            pdfAttachment.setBody(pdfBlob);
            pdfAttachment.setContentType('application/pdf');
            mail.setFileAttachments(new Messaging.EmailFileAttachment[]{ pdfAttachment });

            Messaging.sendEmail(new Messaging.SingleEmailMessage[]{ mail });

        } catch (Exception e) {
            System.debug('Error sending email with PDF: ' + e.getMessage());
            throw new AuraHandledException('Failed to send email: ' + e.getMessage());
        }
    }




    @AuraEnabled
    public static void savePdfToCurrentUser(String objectName, String fields, List<Id> recordIds) {
        
        if(recordIds == null || recordIds.isEmpty()) {
            throw new AuraHandledException('No records selected.');
        }

        // Generate PDF for selected records via Visualforce page
        PageReference pdfPage = Page.SelectedRecordsPdf; // your VF page name
        pdfPage.getParameters().put('objectName', objectName);
        pdfPage.getParameters().put('fields', fields);
        pdfPage.getParameters().put('recordIds', String.join(recordIds, ','));

        Blob pdfBlob;
        try {
            pdfBlob = pdfPage.getContentAsPDF();
        } catch(Exception e) {
            throw new AuraHandledException('Error generating PDF: ' + e.getMessage());
        }

        // Create ContentVersion to save in Files
        ContentVersion cv = new ContentVersion();
        cv.Title = objectName + '_Records';
        cv.PathOnClient = objectName + '_Records.pdf';
        cv.VersionData = pdfBlob;
        cv.FirstPublishLocationId = UserInfo.getUserId(); // Save in current user's Files
        insert cv;
    }

}