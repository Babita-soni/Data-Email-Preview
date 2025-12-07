@IsTest
public class ObjectControllerTest {

    @IsTest
    static void testGetAllObjects() {
        Test.startTest();
        List<ObjectController.ObjectOption> objects = ObjectController.getAllObjects();
        Test.stopTest();

        // Assert that the method returns at least one object
        System.assert(objects.size() > 0, 'There should be at least one queryable object returned.');
        System.assert(objects[0].value != null, 'Object value should not be null.');
        System.assert(objects[0].label != null, 'Object label should not be null.');
    }

    @IsTest
    static void testGetFieldsForObject() {
        // Use a standard object for testing
        String objectApiName = 'Account';

        Test.startTest();
        List<ObjectController.ObjectOption> fields = ObjectController.getFieldsForObject(objectApiName);
        Test.stopTest();

        // Assert that the method returns accessible fields
        System.assert(fields.size() > 0, 'There should be at least one accessible field for Account.');
        System.assert(fields[0].value != null, 'Field API name should not be null.');
        System.assert(fields[0].label != null, 'Field label should not be null.');

        // Test with blank objectApiName (should return empty list)
        List<ObjectController.ObjectOption> emptyFields = ObjectController.getFieldsForObject('');
        System.assertEquals(0, emptyFields.size(), 'Empty objectApiName should return empty list.');
    }

    @IsTest
    static void testGetObjectData() {
        // Create a test record
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        String objectApiName = 'Account';
        List<String> fieldApiNames = new List<String>{'Id', 'Name'};

        Test.startTest();
        List<SObject> data = ObjectController.getObjectData(objectApiName, fieldApiNames);
        Test.stopTest();

        // Assert that at least one record is returned
        System.assert(data.size() > 0, 'Should return at least one Account record.');
        System.assert(data[0].get('Id') != null, 'Id field should be populated.');
        System.assert(data[0].get('Name') != null, 'Name field should be populated.');

        // Test with blank objectApiName
        List<SObject> emptyData = ObjectController.getObjectData('', fieldApiNames);
        System.assertEquals(0, emptyData.size(), 'Blank objectApiName should return empty list.');

        // Test with empty field list
        List<SObject> emptyFieldsData = ObjectController.getObjectData(objectApiName, new List<String>());
        System.assertEquals(0, emptyFieldsData.size(), 'Empty field list should return empty list.');
    }
}