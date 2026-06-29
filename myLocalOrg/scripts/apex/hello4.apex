//We need to write a validation we need to restrict the change of stage change when current stage is Closed Won

(IF(PRIOTVALUE(opp.StageName) == 'Closed Won', true, false))

Database.executeBatch(new ClassName(),200);


//Duplicate email
trigger ContactTrigger on Contact(before insert, before update){


    switch on Trigger.operationType{
        when BEFORE_INSERT {

    Set<String> emails = new Set<String>();
    for(Contact newCon : Trigger.new){
        if(String.isBlank(newCon.Email)){
            continue;
        }

        emails.add(newEmail.Email);
    }

    List<Contact> existingContact = [SELECT Id, Email FROM Contact WHERE Email IN :emails];
    if(existingContact.isEmpty()){
        return;
    }

    Map<String,Contact> existingEmailConMap = new Map<String,Contact>();
    for(Contact con : existingContact){
        if(String.isBlank(con.Email)){
            continue;
        }
        existingEmailConMap.put(con.Email, con);
    }

    for(Contact con : Trigger.new){
        if(String.isBlank(con.Email)){
            continue;
        }
        
        if(existingEmailConMap.containsKey(con.Email)){
            con.addError('Duplicate email found');
        }

        
    }
        }
    }
}