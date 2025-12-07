public with sharing class ObjectController {

    // Get All Objects
    @AuraEnabled(cacheable=true)
    public static List<ObjectOption> getAllObjects() {
        List<ObjectOption> objectOptions = new List<ObjectOption>();
        for (Schema.SObjectType s : Schema.getGlobalDescribe().values()) { // Using `getGlobalDescribe` to get a map of all standard and custom objects
            Schema.DescribeSObjectResult objDescribe = s.getDescribe();
            if (objDescribe.isQueryable()) { // Filter for queryable objects
                objectOptions.add(new ObjectOption(objDescribe.getName(), objDescribe.getLabel()));
            }
        }
        return objectOptions;
    }

    // Get Fields for Selected Object
    @AuraEnabled(cacheable=true)
    public static List<ObjectOption> getFieldsForObject(String objectApiName) {
        List<ObjectOption> fieldOptions = new List<ObjectOption>();
        if (String.isNotBlank(objectApiName)) {
            Map<String, Schema.SObjectField> fieldMap = Schema.getGlobalDescribe().get(objectApiName).getDescribe().fields.getMap();
            for (Schema.SObjectField field : fieldMap.values()) {
                Schema.DescribeFieldResult fieldDescribe = field.getDescribe();
                if (fieldDescribe.isAccessible() && !fieldDescribe.isCalculated()) { // Filter for accessible and standard fields
                    fieldOptions.add(new ObjectOption(fieldDescribe.getName(), fieldDescribe.getLabel()));
                }
            }
        }
        return fieldOptions;
    } 

    // Method to fetch data from the selected object and fields
    @AuraEnabled(cacheable=true)
    public static List<SObject> getObjectData(String objectApiName, List<String> fieldApiNames) {
        if (String.isBlank(objectApiName) || fieldApiNames == null || fieldApiNames.isEmpty()) {
            return new List<SObject>();
        }
        // Construct and execute a dynamic SOQL query
        String fieldsString = String.join(fieldApiNames, ',');
        String query = 'SELECT ' + fieldsString + ' FROM ' + objectApiName + ' LIMIT 50'; // Limits rows for performance
        return Database.query(query);
    }



    //Wrapper class for object options
    public class ObjectOption{

        @AuraEnabled public String value;
        @AuraEnabled public String label;

        public ObjectOption(String value, String label){
            this.value = value;
            this.label = label;
        }
    }

}