public class ContactTriggerHelper{

    public static void updateContactCount(Set<Id> accIds){
    try{
          Map<Id, Integer> accCountMap = new Map<Id, Integer>();
          for(AggregateResult ar : [SELECT AccountId accId, COUNT(Id) totalContacts FROM Contact WHERE AccountId IN :accIds GROUP BY AccountId]){
              accCountMap.put((Id)ar.get('accId'), (Integer)ar.get('totalContacts'));
          }
      
          List<Account> accountsToUpdate = new List<Account>();
          for(Id accId : accIds){
              // skip if not account match or contain
              if(!accCountMap.containsKey(accId)){
                  continue;
              }
              accountsToUpdate.add(new Account (Id = accId, Total_Contacts__c = accCountMap.get(accId) ?? 0));
          }
      
          if(!accountsToUpdate.isEmpty()){
              update accountsToUpdate;
          }
          }catch(Exception ex){
                  // Log errors in custom object or in Nebula logger
          }
    }
}