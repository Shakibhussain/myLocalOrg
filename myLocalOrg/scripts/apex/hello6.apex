/*
A and B - Constructor

A and B - ConnectedCallback

B - renderedCallback
A - renderedCallback

A and B - disconnectedCallback


*/

trigger ContactTrigger on Contact (after insert, after update, after delete, after undelete){
    switch on Trigger.operationType {
        when AFTER_INSERT {

            Set<Id> accIds = new Set<Id>();

            for(Contact con : Trigger.new){
                if(con.AccountId == null){
                    continue;
                }
                accIds.add(con.AccountId);
            }

            if(accIds.isEmpty()){
                return;
            }

            List<AggregateResult> results = [SELECT Id, SUM(Amount) totalAmt, AccountId FROM Contact WHERE AccountId IN :accIds GROUP BY AccountId];

            if(results.isEmpty()){
                return;
            }

            List<Account> accToUpdate = new List<Account>();
            for(AggregateResult res : results ){
                accToUpdate.add(new Account(Id=(Id)res.get('AccountId'), TotalSum__c = (Decimal)res.get('totalAmt')));
            }

            if(!accToUpdate.isEmpty()){
                update accToUpdate;
            }
        }
    }
}

Database.convertLead()

/**Trigger Scenario
1. Write a trigger for the following scenario:
There are two custom fields on the Account object:
* Warm Contact Count
* Cold Contact Count
There is a picklist field on the Contact object called Temperature with the following values:
* Warm
* Cold
Whenever a Contact is inserted, updated, deleted, or undeleted, update the respective Account with the count of Warm and Cold Contacts. */


trigger ContactTrigger on Contact(after insert, after update, after delete, after undelete){

}

public class ContactTriggerHelper {

    public static void processContactCounts(List<Contact> contacts){

        Set<Id> accIds = new Set<Id>();

        for(Contact con : contacts){
            if(con.AccountId == null){
                continue;
            }

            accIds.add(con.AccountId);
        }

        if(accIds.isEmpty()){
            return;
        }

        List<AggregateResult> results = [SELECT COUNT(Id) totalCount, Temperature__c, AccountId FROM Contact WHERE AccountId IN :accIds AND Temperature IN ('Warm', 'Cold') GROUP BY AccountId, Temperature];

        if(results.isEmpty()){
            return;
        }

        List<Account> accountsToUpdate = new List<Account>();

        for(AggregateResult res : results){
            String temprature = (String) res.get('Temperature__c');

           Account acc = new Account();
           acc.Id = (Id)res.get('AccountId');
           if(temprature == 'Warm'){
           acc.Warm_Count__c = (Integer)res.get('totalCount');
           }else {
            acc.Cold_Count__c = (Integer)res.get('totalCount');
           }
           accountsToUpdate.add(acc);
        }

        if(!accountsToUpdate.isEmpty()){
            update accountsToUpdate;
        }  


    }
}