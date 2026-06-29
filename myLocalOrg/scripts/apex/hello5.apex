//Globant Rollup of all Contact Emails to Account field

trigger ContactTrigger on Contact(after insert, after update, after delete){
    ContactTriggerHandler handler = new ContactTriggerHandler();
    switch on Trigger.operationType {
        when AFTER_INSERT {
            handler.afterInsert(Trigger.new, Trigger.newMap);
        }
        when AFTER_UPDATE {
            
        }
        when AFTER_DELETE {
            
        }
    }
}

public class ContactTriggerHandler {

   public void afterInsert(List<Contact> newContacts, Map<Id, Contact> newContactsMap){
    Map<Id, String> accIdRelatedContactEmails = new Map<Id, String>();
    for(Contact con : newContacts){
        if(String.isBlank(con.Email) || con.AccountId == null){
            continue;
        }
        if(accIdRelatedContactEmails.containsKey(con.AccountId)){
            String relatedEmails =  accIdRelatedContactEmails.get(con.AccountId) + con.Email;
            accIdRelatedContactEmails.put(con.AccountId, relatedEmails);
        }else{
            accIdRelatedContactEmails.put(con.AccountId, con.Email);
        }
    }
    
    if(accIdRelatedContactEmails.isEmpty()){
        return;
    }


    List<Account> accountsToUpdate = new List<Account>();

    for(Id accId : accIdRelatedContactEmails.keySet()){
        accountsToUpdate.add(new Account(Id = accId, allEmails__c = accIdRelatedContactEmails.get(accId)));
    }

    if(!accountsToUpdate.isEmpty()){
        update accountsToUpdate;
    }


   }

}

// --- IGNORE ---
/**

Object 1 : Opportunity
Field : Total_Revenue__c

Object 2 : Item__c
Field : Status - values : Unsold, Sold, Returned
        Price
        Opportunity_Lookup__c
NOTE : Opportunity can have more than one Item__c records related to it.

In a single instance record can be added, deleted, undeleted, updated.

Requirements : When Item is created with status sold add its price to the Total_Revenue__c field on Opportunity.
               When Item an status changes from Unsold to Sold add its price to the Total_Revenue__c field on Opportunity.
               When Item status is changes from Sold to Returned subtract its price from the Total_Revenue__c field on Opportunity.
               When Item is deleted with status sold subtract its price from the Total_Revenue__c field on Opportunity.
               When Item is undeleted with status sold add its price to the Total_Revenue__c field on Opportunity.
 */


trigger ItemTrigger on Item__c (after insert, after update, after delete, after undelete){
    ItemTriggerHandler handler = new ItemTriggerHandler();

    switch on Trigger.operationType {
        when AFTER_INSERT {
            handler.afterInsert(Trigger.new, Trigger.newMap);
        }
        when AFTER_UPDATE {
            handler.afterUpdate(Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap);
        }
        when AFTER_DELETE {
            
        }
        when AFTER_UNDELETE {
            
        }
    }

}

public class ItemTriggerHandler {

    public void afterInsert(List<Item__c> newItems, Map<Id, Item__c> newItemsMap){
        
        Set<Id> oppIds = new Set<Id>();
        
        for(Item__c itm : newItems){
            if(String.isNotBlank(itm.Status) && itm.Status == 'Sold' && itm.Opportunity_Lookup__c != null){
                oppIds.add(itm.Opportunity_Lookup__c);
            }
        }

        if(oppIds.isEmpty()){
            return;
        }

        ItemTriggerHelper.processTotalRevenue(oppIds);
    }

    public void afterUpdate(List<Item__c> newItems, List<Item__c> oldItems, Map<Id, Item__c> newItemsMap, Map<Id, Item__c> oldItemsMap){

        Set<Id> oppIds = new Set<Id>();

        for(Item__c itm : newItems){
            if(String.isBlank(itm.Status) || itm.Opportunity_Lookup__c == null){
                continue;
            }

            Item__c oldItem = oldItemsMap.get(itm.Id);

            if(String.isNotBlank(oldItem.Status) && oldItem.Status == 'Unsold' && itm.Status == 'Sold'){
                oppIds.add(itm.Opportunity_Lookup__c);
            }

            if(String.isNotBlank(oldItem.Status) && oldItem.Status == 'Sold' && itm.Status == 'Return')
        }

        if(oppIds.isEmpty()){
            return;
        }

        ItemTriggerHelper.processTotalRevenue(oppIds);
        
    }

    public void afterdelete(List<Item__c> oldItems, Map<Id, Item__c> oldItemsMap){


        
    }

    public void afterUndelete(List<Item__c> newItems, Map<Id, Item__c> newItemsMap){

    }

}

public class ItemTriggerHelper {

    public static void processTotalRevenue(Set<Id> oppIds){

        List<AggregateResult> results = [SELECT SUM(Price) totalSum, Opportunity_Lookup__c FROM Item__c WHERE Opportunity_Lookup__c IN :oppIds GROUP BY Opportunity_Lookup__c];
        
        if(results.isEmpty()){
            return;
        }

        List<Opportunity> oppsToUpdate = new List<Opportunity>();

        for(AggregateResult res : results){
            oppsToUpdate.add(new Opportunity(Id = (Id)res.get('Opportunity_Lookup__c'), Total_Revenue__c = (Decimal)res.get('totalSum')));
        }

        if(!oppsToUpdate.isEmpty()){
          update oppsToUpdate;
        }

    }
    
}


public class LWCController {

    @AuraEnabled(cacheable=true)
    public static WrapperObject getAccountData(String cityName){
        try{
            List<Account> accounts = [SELECT Id, (SELECT Id, (SELECT Id, (SELECT Id FROM CaseComments) FROM Cases) FROM Contacts) FROM Account WHERE BillingCity =:cityName];

            if(accounts.isEmpty()){
                throw new AuraHandledException('No account found');
            }
            
            List<WrapperObject> wrpObjList = new List<WrapperObject>();
            
            for(Account acc : accounts){
                WrapperObject wrpObj = new WrapperObject();
                wrpObj.acc = acc;
                wrpObj.con = acc.contacts;
                wrpObj.cs = acc.contacts

            }


        }catch(Exception ex){
            throw new AuraHandledException('Some error occured: '+ ex.getMessage());
        }

    }

    public class WrapperObject {
        @AuraEnabled
        public Account acc { get; set;}

        @AuraEnabled
        public Contact con {get; set;}

        @AuraEnabled
        public Case cs {get; set;}

        @AuraEnabled
        public CaseComment cc {get; set;}
     }


}

/**
Objects : Order
          Order_Line_Item__c : it have lookup of order
          Product__c : it have lookup of 

 */

 trigger OrderTrigger on Order (after update){
    OrderTriggerHandler handler = new OrderTriggerHandler();
    switch on Trigger.operationType {
        when AFTER_UPDATE {
             handler.afterUpdate(Trigger.old, Trigger.new, Trigger.oldMap, Trigger.newMap);
        }

    }
 }

 public class OrderTriggerHandler {
    public void afterUpdate(List<Order> oldOrders, List<Order> newOrders, Map<Id, Order> oldOrdersMap, Map<Id, Order> newOrdersMap){
        Map<Id, Order> filteredOrders = new  Map<Id, Order>();

        for(Order o : newOrders){
            if(String.isBlank(o.Status)){
                continue;
            }

            Order oldOrder = oldOrdersMap.get(o.Id);
            if(oldOrder.Status != o.Status && o.Status == 'Ready_To_Ship'){
                filteredOrders.put(o.Id,o);
            }
        }

        if(filteredOrders.isEmpty()){
            return;
        }

        OrderTriggerHelper.processShipments(filteredOrders);
    }
 }

public class OrderTriggerHelper {
  
  public static void processShipments(Map<Id, Order> ordersMap){
    List<AggregateResult> results = [SELECT COUNT(Id) totalItems, Product.Warehouse__c, Order__c FROM Order_Line_Item__c WHERE Order__c IN :ordersMap.keySet() GROUP BY Product.Warehouse__c];

    if(results.isEmpty()){
        return;
    }

    Map<Id, Order> wareHouseOrderMap = new Map<Id, Order>();

    for(AggregateResult res : results){
        wareHouseOrderMap.put(res.get('Product.Warehouse__c'), )
    }

  }

}




/**When an OpportunityLineItem is inserted, updated, or deleted, 
   automatically recalculate and update a custom field Total_Product_Count__c (number of line items) 
   and Max_Unit_Price__c (highest UnitPrice among all line items) on the parent Opportunity — in a single bulkified trigger.
 */


trigger ItemTrigger on Item__c(after insert, after delete, after undelete){
    switch on Trigger.operationType{
        when AFTER_INSERT, AFTER_UNDELETE {
             ItemTriggerHelper.processItems(Trigger.new);
        }
        when AFTER_DELETE {
            ItemTriggerHelper.processItems(Trigger.old);
        }
    }
}


public class ItemTriggerHelper {

    public static void processItems(List<Item__c> items){
        Map<Id,List<Item__c>> oppItemsMap = new Map<Id,List<Item__c>>();
            for(Item__c itm : items){
                if(itm.Opportunity__c == null){
                    continue;
                }
                
                if(oppItemsMap.containsKey(itm.Opportunity__c)){
                    oppItemsMap.get(itm.Opportunity__c).add(itm);
                }else{
                    oppItemsMap.put(itm.Opportunity__c, new List<Item__c> {itm}); 
                } 
            }

            if(oppItemsMap.isEmpty()){
                return;
            }
            
            List<AggregateResult> results = [SELECT COUNT(Id) totalCount, MAX(UnitPrice) maxUnitPrice, OpportunityId FROM OpportunityLineItem WHERE OpportunityId IN :oppItemsMap.keySet() GROUP BY OpportunityId];

            if(results.isEmpty()){
                return;
            }
            List<Opportunity> oppsToUpdate = new List<Opportunity>(); 
            for(AggregateResult res : results){
                oppsToUpdate.add(new Opportunity(Id=(Id)res.get('OpportunityId'), Total_Product_Count__c = (Integer)res.get('totalCount'), Max_Unit_Price__c = (Decimal)res.get('maxUnitPrice')));
            }

            if(!oppsToUpdate.isEmpty()){
               update oppsToUpdate;
            }
    }
}

/**When a Product2 record is deactivated (IsActive set to false), 
   find all PricebookEntry records for that product and deactivate them too. 
   Then find any open Opportunities that have this product as a line item and add a warning Task for the owner. 
*/

trigger ProductTrigger on Product2(after update){

    switch on Trigger.operationType{
        when AFTER_UPDATE {
            Set<Id> filteredProductIds = new Set<Id>();
            for(Product2 newProduct : Trigger.new){
                Product2 oldProduct = Trigger.oldMap.get(newProduct.Id);
                if(oldProduct.IsActive && !newProduct.IsActive){
                    filteredProductIds.add(newProduct.Id);
                }
            }

            if(filteredProductIds.isEmpty()){
                return;
            }

            List<PricebookEntry> pricebookEntries = [SELECT Id, Product2Id FROM PricebookEntry WHERE Product2Id IN :filteredProductIds AND IsActive = TRUE];

            if(pricebookEntries.isEmpty()){
                return;
            }

            Map<Id,PricebookEntry> pricebookEntriesToDeactivateMap = new Map<Id,PricebookEntry>();

            for(PricebookEntry pe : pricebookEntries){
                pe.IsActive = FALSE;
                pricebookEntriesToDeactivateMap.put(pe.Id, pe);
            }

            if(!pricebookEntriesToDeactivateMap.isEmpty()){
                update pricebookEntriesToDeactivate.values();
            }
            
            List<OpportunityLineItem> items = [SELECT Id, OpportunityId, Opportunity.OwnerId, Product2Id, PricebookEntryId FROM OpportunityLineItem WHERE Opportunity.IsClosed = FALSE AND PricebookEntryId IN :pricebookEntriesToDeactivateMap.keySet() ];

            if(items.isEmpty()){
                return;
            }  
            
            Map<Id, Id> oppOwnerMap = new Map<Id, Id>();
            for(OpportunityLineItem itm : items){
                oppOwnerMap.put(itm.OpportunityId, itm?.Opportunity?.OwnerId);
            }
            
            if(oppOwnerMap.isEmpty()){
                return;
            }
            
            List<Task> taskToInsert = new List<Task>();

            for(Id oppId : oppOwnerMap.keySet()){
                taskToInsert.add(new Task(OwnerId = oppOwnerMap.get(oppId), WhatId = oppId, Priority = 'High', Status = 'In Progress'));
            }

            if(!taskToInsert.isEmpty()){
                insert taskToInsert;
            }


        }
    }
}

public class ProductTriggerHelper {
    public static void 
}
