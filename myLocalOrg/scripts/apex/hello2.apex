//LTIMINDTREE we need prevent account deletion when any related contact is present
trigger AccountTrigger on Account(before delete){

    switch on Trigger.operationType{
        when BEFORE_DELETE {
            List<AggregateResult> results = [SELECT COUNT(Id) totalCount, AccountId FROM Contact WHERE AccountId IN :Trigger.oldMap.keySet() GROUP BY AccountId ];
            if(!results.isEmpty()){
                return;
            }
            Map<Id, Integer> accContactCountMap = new Map<Id, Integer>();

            for(AggregateResult res : results){
                accContactCountMap.put((Id)res.get('AccountId'), (Integer)res.get('totalCount'));
            }

            for(Account acc : Trigger.new){
                Integer totalCount = accContactCountMap.get(acc.id);
                if(totalCount !=  null && totalCount > 0){
                    acc.addError('You cannot delete this account')
                }
            } 

        }
    }
}