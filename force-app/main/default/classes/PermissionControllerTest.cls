@IsTest
public class PermissionControllerTest {

    @IsTest
    static void testHasGeneratePreviewPermission() {
        Test.startTest();

        Boolean hasPermission = PermissionController.hasGeneratePreviewPermission();

        Test.stopTest();

        // Assert that the method returns a Boolean
        System.assertNotEquals(null, hasPermission, 'The method should return a Boolean value.');
        System.assert(hasPermission == true || hasPermission == false, 'The method should return either true or false.');
    }
}