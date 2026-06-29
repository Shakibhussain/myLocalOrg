public class AccountTriggerHelper {
    
    public static void preventActiveAccountDeletion(List<Account> oldAccounts, Map<Id, Account> oldAccountMap){
       List<Opportunity> relatedActiveOpportunities = [SELECT Id, StageName, AccountId FROM Opportunity WHERE AccountId IN :oldAccountMap.keySet() AND StageName != 'Closed Lost'];
        if(relatedActiveOpportunities.isEmpty()){
            return;
        }
        Map<Id, List<Opportunity>> accRelatedOpps = new Map<Id, List<Opportunity>>();
        for(Opportunity opp : relatedActiveOpportunities){
            if(accRelatedOpps.containsKey(opp.AccountId)){
                accRelatedOpps.get(opp.AccountId).add(opp);
                continue;
            }
            accRelatedOpps.put(opp.AccountId, new List<Opportunity>{opp});
        }
        
        for(Account acc : oldAccounts){
            if(!accRelatedOpps.containsKey(acc.Id)){
                continue;
            }
            acc.addError('You delete this Account as it have active opportunity');
        }
        
        
    }

}