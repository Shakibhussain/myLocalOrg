// ClearTax
trigger OrderTrigger on Order(after update){
    OrderTriggerHandler handler = new OrderTriggerHandler();

    switch on Trigger.operationType{
        when AFTER_UPDATE {

            handler.afterUpdate(Trigger.old, Trigger.new, Trigger.oldMap, Trigger.newMap);
            
        }
    }

}

public class OrderTriggerHandler {
    public static final String READY_TO_SHIPMENT = 'Ready_to_shipment';
    public void afterUpdate(List<Order> oldOrders, List<Order> newOrders, Map<Id, Order> oldOrdersMap, Map<Id, Order> newOrdersMap){
       Map<Id, Order> filteredOrdersMap = new Map<Id, Order>();
       
       for(Order or : newOrders){
          Order oldOrder =  oldOrdersMap.get(or.Status);
          if(or.Status != oldOrder.Status && or.Status == READY_TO_SHIPMENT) {
            filteredOrdersMap.put(or.Id, or);
          }
       }

       if(!filteredOrdersMap.isEmpty()){
        OrderTriggerHelper.processOrders(filteredOrdersMap);
       }

    }

}

public class OrderTriggerHelper {

     public static final String PENDING = 'Pending';

    public static void processOrders(Map<Id, Order> filteredOrdersMap){
        Map<String, Integer> warehouseOliCountMap = new  warehouseOliCountMap();
        List<AggregateResult> results = [SELECT COUTN(Id) totalCount, Product.Warehouse__c FROM Order_Line_Item__c WHERE Order__c IN :filteredOrdersMap.keySet() GROUP BY Product.Warehouse__c ]; 

        if(results.isEmpty()){
            return;
        }

        for(AggregateResult res : results){
          warehouseOliCountMap.put((String)res.get('Product.Warehouse__c'), (Integer) res.get('totalCount'));
        }
        
        if(warehouseOliCountMap.isEmpty()){
            return;
        }
        
        List<Shipment> shipmentRecordsToInsert = new List<Shipment>();
        for(Id warehouseId : warehouseOliCountMap.keySet()){

            shipmentRecordsToInsert.add(new Shipment(Warehouse__c = warehouseId, Item_Count__c = warehouseOliCountMap.get('totalCount'), Status__c = PENDING ));

        }
        
        if(!shipmentRecordsToInsert.isEmpty()){
           insert shipmentRecordsToInsert; 
        }

        


    }
    
}

/*When an Opportunity Line Item is inserted or deleted, 
recalculate and update the parent Opportunity's custom field Total_Product_Count__c*/

trigger OpportunityLineItemTrigger on Opportunity_Line_Item__c (after insert, after delete){
    
}