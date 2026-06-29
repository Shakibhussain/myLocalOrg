trigger AccountTrigger on Account(before insert, before delete){
    AccountTriggerHandler handler = new AccountTriggerHandler();
    
    switch on Trigger.operationType {
        when BEFORE_DELETE {
            handler.beforeDelete(Trigger.old, Trigger.oldMap);
        }
    }
}