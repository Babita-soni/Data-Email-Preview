public with sharing class PermissionController {
    
    @AuraEnabled(cacheable=true)
    public static Boolean hasGeneratePreviewPermission() {
        return FeatureManagement.checkPermission('Allow_Generate_Preview');
    }
}
