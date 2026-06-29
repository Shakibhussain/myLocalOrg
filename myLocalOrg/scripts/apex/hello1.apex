//INFOSYS When opportunity stage goes to Closed Won we need to update the Account field Opportunity Status to Closed.

trigger OpportunityTrigger on Opportunity(after update){

    OpportunityTriggerHandler handler  = new OpportunityTriggerHandler();

    switch on Trigger.operationType {
        when AFTER_UPDATE {
            handler.afterUpdate(Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
        }
    }
}

public class OpportunityTriggerHandler {

    public void afterUpdate(List<Opportunity> newOpps, List<Opportunity> oldOpps, Map<Id, Opportunity> newOppMap,  Map<Id, Opportunity> oldOppMap){
        OpportunityTriggerHelper.processAccounts(newOpps, oldOpps, newOppMap, oldOppMap);
    }
}

public class OpportunityTriggerHelper {

    public static final String CLOSED_WON = 'Closed Won';
    public static final String CLOSED = 'Closed';

    public static void processAccounts(List<Opportunity> newOpps, List<Opportunity> oldOpps, Map<Id, Opportunity> newOppMap,  Map<Id, Opportunity> oldOppMap){
        List<Account> accountsToUpdate = new List<Account>();

        for(Opportunity opp : newOpps){
        Opportunity oldOpp = oldOppMap.get(opp.Id);
            if(String.isNotBlank(opp.AccountId) && opp.StageName != oldOpp.StageName && opp.StageName == CLOSED_WON){
              accountsToUpdate.add(new Account(Id = opp.AccountId, Status = CLOSED));
            }
        }

        if(!accountsToUpdate.isEmpty()){
           update accountsToUpdate;
        }
    }
}


//Write a trigger to maintain latest Opportunity amount on Account. explain question

trigger OpportunityTrigger on Opportunity(after insert, after update, after delete, after undelete){

    OpportunityTriggerHandler handler = new OpportunityTriggerHandler();

    switch on Trigger.operationType {
        when AFTER_INSERT {
             handler.afterInsert(Trigger.new, Trigger.newMap);
        }
        when AFTER_UPDATE {
            
        }
        when AFTER_DELETE {
            
        }
        when AFTER_UNDELETE {
            
        }
    }
    
}

public class OpportunityTriggerHandler {

    public void afterInsert(List<Opportunity> newOpps, Map<Id, Opportunit> newOppsMap){
        OpportunityTriggerHelper.processOpportunities(newOpps, newOppsMap);
    }

}

public class OpportunityTriggerHelper {

    public static void processOpportunities(List<Opportunity> newOpps, Map<Id, Opportunit> newOppsMap){
     

        for(Opportunity opp : newOpps){

            if(opp.AccountId == null){
                continue;
            }

            accLatestAmountMap.put(opp.AccountId,0);
           
        }

        List<AggregateResult> results = [SELECT Id, AccountId, Amount
                                         FROM Opportunity
                                         WHERE AccountId IN :accLatestAmountMap.keySet() AND Amount != NULL
                                         ORDER BY AccountId, Amount DESC];

        if(results.isEmpty()){
            return;
        }

     Map<Id, Account> accMap = new Map<Id, Account>();
        for(AggregateResult res : results){

            if(!accMap.containsKey((Id)res.get('AccountId'))){
                accMap.put((Id)res.get('AccountId')), new Account(Id = (Id)res.get('AccountId'), LatestAmount__c = (Integer)res.get('Amount')));
            }

        }

        if(!accMap.values.isEmpty()){

            Database.update(accMap.values);

        }



    }
    
}

HttpRequest req = new HttpRequest();
req.setEndPoint('callout:'+TestNamedCredentialName);
req.setMethod('POST');
req.setHeader('Content-Type', 'application/json')
req.setBody(reqBody);
Http http = new Http();
HttpResponse response = http.send(req);
if(response.getStatusCode() == 200){
    Map<String, Object> respBody = (Map<String, Object>)JSON.deserializeUntyped(response.toString());
}

@RestResource(UrlMapping='/path-name/*')
public class TestRestResource{

    @HttpPost
    public static void doPost(){
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        Map<String, String> headers = req.headers;

        Map<String, Object> requestBody = (Map<String, Object>) JSON.deserializeUntyped(req.requestBody.toString());
    }

}