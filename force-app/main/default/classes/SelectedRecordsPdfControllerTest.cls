@IsTest
public class SelectedRecordsPdfControllerTest {

    @IsTest
    static void testControllerWithValidParameters() {
        // Arrange: create test data
        Account acc1 = new Account(Name = 'Test Account 1');
        Account acc2 = new Account(Name = 'Test Account 2');
        insert new List<Account>{ acc1, acc2 };

        // Set page parameters
        PageReference pageRef = Page.SelectedRecordsPdf; // Replace with actual VF page
        Test.setCurrentPage(pageRef);

        ApexPages.currentPage().getParameters().put('objectName', 'Account');
        ApexPages.currentPage().getParameters().put('fields', 'Id,Name');
        ApexPages.currentPage().getParameters().put('recordIds', acc1.Id + ',' + acc2.Id);

        // Act
        SelectedRecordsPdfController controller = new SelectedRecordsPdfController();

        // Assert
        System.assert(controller.fieldList.size() == 2, 'fieldList should contain 2 fields.');
        System.assert(controller.recordDataList.size() == 2, 'recordDataList should contain 2 records.');

        // Verify data mapping
        Map<String, Object> firstRecord = controller.recordDataList[0];
        System.assert(firstRecord.containsKey('Id'), 'Record map should contain Id field.');
        System.assert(firstRecord.containsKey('Name'), 'Record map should contain Name field.');
    }

    @IsTest
    static void testControllerWithMissingParameters() {
        // Arrange: no parameters set
        PageReference pageRef = Page.SelectedRecordsPdf; // Replace with actual VF page
        Test.setCurrentPage(pageRef);

        // Act
        SelectedRecordsPdfController controller = new SelectedRecordsPdfController();

        // Assert
        System.assertEquals(0, controller.fieldList.size(), 'fieldList should be empty when parameters missing.');
        System.assertEquals(0, controller.recordDataList.size(), 'recordDataList should be empty when parameters missing.');
    }

    @IsTest
    static void testControllerWithInvalidIds() {
        // Arrange: set invalid recordIds
        PageReference pageRef = Page.SelectedRecordsPdf; // Replace with actual VF page
        Test.setCurrentPage(pageRef);

        ApexPages.currentPage().getParameters().put('objectName', 'Account');
        ApexPages.currentPage().getParameters().put('fields', 'Id,Name');
        ApexPages.currentPage().getParameters().put('recordIds', '001000000000000AAA,001000000000001BBB');

        // Act
        SelectedRecordsPdfController controller = new SelectedRecordsPdfController();

        // Assert
        System.assertEquals(0, controller.recordDataList.size(), 'recordDataList should be empty for invalid Ids.');
    }
}