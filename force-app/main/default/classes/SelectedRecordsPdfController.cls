public with sharing class SelectedRecordsPdfController {
    public String objectName { get; set; }
    public String fieldsParam { get; set; }
    public String recordIdsParam { get; set; }

    // ordered list of field API names
    public List<String> fieldList { get; set; }

    // list of maps: each map = fieldName -> value
    public List<Map<String, Object>> recordDataList { get; set; }

    public SelectedRecordsPdfController() {
        objectName = ApexPages.currentPage().getParameters().get('objectName');
        fieldsParam = ApexPages.currentPage().getParameters().get('fields');
        recordIdsParam = ApexPages.currentPage().getParameters().get('recordIds');

        fieldList = new List<String>();
        recordDataList = new List<Map<String, Object>>();

        if (!String.isBlank(objectName) && !String.isBlank(fieldsParam) && !String.isBlank(recordIdsParam)) {
            // preserve order exactly as passed
            for (String f : fieldsParam.split(',')) {
                if (String.isNotBlank(f)) {
                    fieldList.add(f.trim());
                }
            }

            List<Id> ids = new List<Id>();
            for (String idStr : recordIdsParam.split(',')) {
                if (!String.isBlank(idStr)) ids.add((Id)idStr.trim());
            }

            if (!fieldList.isEmpty() && !ids.isEmpty()) {
                // Build dynamic SOQL using the ordered fieldList
                String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM ' + objectName + ' WHERE Id IN :ids';
                List<SObject> records = Database.query(query);

                for (SObject rec : records) {
                    Map<String, Object> recordMap = new Map<String, Object>();
                    for (String fieldApi : fieldList) {
                        // use get to retrieve field value; null safe
                        recordMap.put(fieldApi, rec.get(fieldApi));
                    }
                    recordDataList.add(recordMap);
                }
            }
        }
    }
}
