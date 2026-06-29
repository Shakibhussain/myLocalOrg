public class ContactTriggerHandler {

public static void afterInsert(List<Contact> newContacts, Map<Id, Contact> newContactsMap){
 ContactTriggerHelper.updateContactCount(newContactsMap.keySet());

}

public static void afterDelete(List<Contact> oldContacts, Map<Id, Contact> oldContactsMap){
 ContactTriggerHelper.updateContactCount(oldContactsMap.keySet());
}

public static void afterUndelete(List<Contact> newContacts, Map<Id, Contact> newContactsMap){
 ContactTriggerHelper.updateContactCount(newContactsMap.keySet());
}
}