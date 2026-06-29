//amount > 20000

trigger OpportunityTrigger on Opportunity(after insert, after update){
    OpportunityTriggerHandler handler = new OpportunityTriggerHandler();

    switch on Trigger.operationType {
        when AFTER_INSERT {
            handler.afterInsert(Trigger.new, Trigger.newMap);
        }
        when AFTER_UPDATE {
            handler.afterUpdate(Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
        }
    }

}

public class OpportunityTriggerHandler {
    public void afterInsert(List<Opportunity> opportunities, Map<Id, Opportunity> oppsMap){
           Set<Id> accIds = new Set<Id>();
           for(Opportunity opp : opportunities){
            if(opp.AccountId == null){
                continue;
            }
            accIds.add(opp.AccountId);
           }

           if(accIds.isEmpty()){
            return;
           }
           OpportunityTriggerHelper.processTotalSum(accIds);
    }

    public void afterUpdate(List<Opportunity> newOpportunities, Map<Id, Opportunity> newOppsMap, List<Opportunity> oldOpportunities, Map<Id, Opportunity> oldOppsMap){
          Set<Id> accIds = new Set<Id>();

          for(Opportunity opp : newOpportunities){
            Opportunity oldOpp = oldOppsMap.get(opp.Id);
            if(opp.AccountId == null || oldOpp.Amount == opp.Amount){
                continue;
            }

            accIds.add(opp.AccountId);
          }

           if(accIds.isEmpty()){
            return;
           }

          OpportunityTriggerHelper.processTotalSum(accIds);
    }
}

public class OpportunityTriggerHelper {

    public static void processTotalSum(Set<Id> accIds){

        List<AggregateResult> results = [SELECT Id, SUM(Amount) totalAmount, AccountId FROM Opportunity WHERE AccountId IN :accIds AND Amount >= 20000 GROUP BY AccountId];

        if(results.isEmpty()){
            return;
        }

        List<Account> accountsToUpdate = new List<Account>();

        for(AggregateResult res : results){
            accountsToUpdate.add(new Account(Id=(Id)res.get('AccountId'), TotalAmount__c = (Decimal)res.get('totalAmount')));
        }

        if(!accountsToUpdate.isEmpty()){
            update accountsToUpdate;
        }
        
    }
}