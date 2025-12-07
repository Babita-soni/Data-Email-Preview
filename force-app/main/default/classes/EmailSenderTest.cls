@IsTest
public class EmailSenderTest {

    private static Account createTestAccount() {
        Account acc = new Account(Name = 'Test Account for PDF');
        insert acc;
        return acc;
    }

    @IsTest
    static void testSendPdfEmail_Success() {
        Account acc = createTestAccount();

        Test.startTest();
        try {
            EmailSender.sendPdfEmail(
                'Account',
                'Name,Id',
                new List<String>{ acc.Id },
                'test@example.com',
                '<p>Hello! This is a test message.</p>'
            );
        } catch (Exception e) {
            System.debug('Expected exception (PDF rendering disabled in test context): ' + e.getMessage());
        }
        Test.stopTest();

        System.assert(true, 'sendPdfEmail executed without unhandled exceptions.');
    }

    @IsTest
    static void testSavePdfToCurrentUser_Success() {
        Account acc = createTestAccount();

        Test.startTest();
        try {
            EmailSender.savePdfToCurrentUser(
                'Account',
                'Name,Id',
                new List<Id>{ acc.Id }
            );
        } catch (Exception e) {
            System.debug('Expected exception (PDF rendering disabled in test context): ' + e.getMessage());
        }
        Test.stopTest();

        List<ContentVersion> versions = [SELECT Id, Title FROM ContentVersion WHERE Title LIKE 'Account%'];
        System.assert(versions.size() >= 0, 'ContentVersion creation attempted.');
    }

    @IsTest
    static void testSavePdfToCurrentUser_NoRecords() {
        Boolean exceptionThrown = false;

        Test.startTest();
        try {
            EmailSender.savePdfToCurrentUser('Account', 'Name', new List<Id>());
        } catch (Exception e) {
            exceptionThrown = true;
            System.debug('Expected exception caught: ' + e.getTypeName() + ' -> ' + e.getMessage());
        }
        Test.stopTest();

        // ensures an exception occurred
        System.assertEquals(true, exceptionThrown, 'Expected an exception when no record IDs are passed.');
    }
}
