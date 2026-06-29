trigger ContactTrigger on Contact (after insert, after delete, after undelete){

    switch on Trigger.operationType {
        when AFTER_INSERT {
            ContactTriggerHandler.afterInsert(Trigger.new, Trigger.newMap);
        }
        when AFTER_DELETE {
            ContactTriggerHandler.afterdelete(Trigger.old, Trigger.oldMap);
        }
        when AFTER_UNDELETE {
           ContactTriggerHandler.afterUndelete(Trigger.new, Trigger.newMap);
        }
        when else {
            system.debug('Unsupported Context');
        }
    }

}