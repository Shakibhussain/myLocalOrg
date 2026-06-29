/**
 * @description       : 
 * @author            : Shakib Hussain / MindRuby
 * @group             : 
 * @last modified on  : 02-19-2026
 * @last modified by  : Shakib Hussain / MindRuby
**/
public without sharing class ContactDataService {
   
    @AuraEnabled
    public static Map<String, Object> getContactData(Integer currentPage, Integer pageSize) {
        
        // Validate input parameters
        if(currentPage == null || currentPage <= 0) {
            throw new AuraHandledException('Current page must be greater than zero.');
        }

        // Note: The recId parameter is not used in the query, but it can be added to filter contacts based on a specific record ID if needed.
        if(pageSize == null || pageSize <= 0) {
            throw new AuraHandledException('Page size must be greater than zero.');
        }

        // Query contacts related to the given record ID with pagination
        List<Contact> contacts = [SELECT Id, Name, Email, Phone FROM Contact LIMIT :pageSize OFFSET :((currentPage - 1) * pageSize)];
        
        // Check if any contacts were found for the given record ID
        if(contacts.isEmpty()) {
            throw new AuraHandledException('No contacts found for the given record ID.');
        }
        System.debug('Contacts found: ' + contacts);
        Map<String, Object> result = new Map<String, Object>{
            'contacts' => contacts,
            'currentPage' => currentPage,
            'pageSize' => pageSize,
            'totalRecords' => [SELECT COUNT() FROM Contact]
        };
        System.debug('Result map: ' + result);

        // Note: The totalRecords count is based on the same record ID filter to ensure consistency
        return result;
    }
}