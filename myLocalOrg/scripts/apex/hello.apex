/**
 * @description       : 
 * @author            : Shakib Hussain / MindRuby
 * @group             : 
 * @last modified on  : 06-29-2026
 * @last modified by  : Shakib Hussain / MindRuby
**/
// Use .apex files to store anonymous Apex.
// You can execute anonymous Apex in VS Code by selecting the
//     apex text and running the command:
//     SFDX: Execute Anonymous Apex with Currently Selected Text
// You can also execute the entire file by running the command:
//     SFDX: Execute Anonymous Apex with Editor Contents

string tempvar = 'Enter_your_name_here';
System.debug('Hello World!');
System.debug('My name is ' + tempvar);

public class AccountBatchUpdate implements Database.Batchable<SObject> {

    public Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator('SELECT Id FROM Account');
    }

    public void execute(Database.BatchableContext BC, List<Account> scope){
        
    }

    public void finish(Database.BatchableContext BC){

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[] {'shakib.hussain@mindruby.com'});
        mail.setSubject('Batch Job Completed');
        mail.setPlainTextBody('The batch job has completed successfully.');
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}

//When Opportunity stage changes to Closed Won, create a Task for the owner.
trigger OpportunityTrigger on Opportunity (after update){

}

public class OpportunityTriggerHandler {
    public static void handleAfterUpdate(List<Opportunity> oldOpps, List<Opportunity> newOpps, Map<Id, Opportunity> oldOppMap, Map<Id, Opportunity> newOppMap){
        
        for(Opportunity opp : newOpps){
            Opportunity oldOpp = oldOppMap.get(opp.Id);
            
            if(oldOpp.StageName == 'Closed Won'){
                continue; // Skip if already Closed Won
            }   
            
        }
    }
}

import {LightningElement, wire, api} from 'lwc';
import {APPLICATION_SCOPE, publish, MessageContext} from 'lightning/messageService';

export default class LwcPublisher extends LightningElement {
    @wire(MessageContext)
    messageContext;

    handleClick(){
        const message = {
            recordId: '001xx000003DGbPAAW',
            messageText: 'Hello from LWC Publisher!'
        };
        publish(this.messageContext, 'LWCMessageChannel', message, {scope: APPLICATION_SCOPE});
    }

}

import {LightningElement, wire} from 'lwc';
import {subscribe, MessageContext, APPLICATION_SCOPE} from 'lightning/messageService';
import LWCMessageChannel from '@salesforce/messageChannel/LWCMessageChannel__c';

export default class LwcSubscriber extends LightningElement {
    @wire(MessageContext)
    messageContext;

    connectedCallback(){
        this.subscribeToMessageChannel();
    }

    subscribeToMessageChannel(){
        subscribe(this.messageContext, LWCMessageChannel, (message) => this.handleMessage(message), {scope: APPLICATION_SCOPE});
    }

    handleMessage(message){
        console.log('Received message: ', message);
        // You can add logic here to update the component based on the received message
    }
}


@wire
wiredData({error, data}){
    if(data){
        console.log('Data received: ', data);
    } else if(error){
        console.error('Error: ', error);
    }
}

import SAMPLE_MESSAGE_CHANNEL from '@salesforce/messageChannels/SampleMessageChannel__c';
import {publish, MessageContext} from 'lightning/messageService';
import {LightningElement, wire} from 'lwc';

export default class MessagePublisher extends LightningElement {
    @wire(MessageContext)
    messageContext;

    handleClick(){
        const payload = {
            recordId: '001xx000003DGbPAAW',
            messageText: 'Hello from Message Publisher!'
        };
        publish(this.messageContext, SAMPLE_MESSAGE_CHANNEL, payload);
    }
}

import {LightningElement, wire} from 'lwc';
import {subscribe, MessageContext} from 'lightning/messageService';
import SAMPLE_MESSAGE_CHANNEL from '@salesforce/messageChannels/SampleMessageChannel__c';


export default class MessageSubscriber extends LightningElement {
    @wire(MessageContext)
    messageContext;

    connectedCallback(){
        this.subscribeToMessageChannel();
    }

    subscribeToMessageChannel(){
        subscribe(this.messageContext, SAMPLE_MESSAGE_CHANNEL, (message) => this.handleMessage(message));
    }

    handleMessage(message){
        console.log('Received message: ', message);
        // You can add logic here to update the component based on the received message
    }
}


<?xml version="1.0" encoding="UTF-8"?>
<LightningMessageChannel xmlns="http://soap.sforce.com/2006/04/metadata">
    <description>Message channel for LWC communication</description>
    <isExposed>true</isExposed>
    <masterLabel>LWC Message Channel</masterLabel>
    <messageChannelFields>
        <fieldName>recordId</fieldName>
        <fieldType>String</fieldType>
    </messageChannelFields>
    <messageChannelFields>
        <fieldName>messageText</fieldName>
        <fieldType>String</fieldType>
    </messageChannelFields>
</LightningMessageChannel>

this.dispatchEvent(new CustomEvent('myevent', {
    detail: {
        recordId: '001xx000003DGbPAAW',
        messageText: 'Hello from Custom Event!'
    }
}),);


HttpRequest req = new HttpRequest();
req.setEndpoint('callout:TestNamedCredential');
req.setMethod('GET');
Http http = new Http();
HttpResponse res = http.send(req);
if(res.getStatusCode() == 200){
    System.debug('Response: ' + res.getBody());
} else {
    System.debug('Error: ' + res.getStatusCode());
}

@RestResource(urlMapping='/HelloWorld/*')
public class RestResourceExample{

@HttpGet
global static String doGet(){
    return 'Hello, World!';
}

@HttpPost
global static String doPost(String name){

}

}



//We need to populate Total Pricing of related opportunity on Account

trigger OpportunityTrigger on Opportunity(after insert, after update, after delete, after undelete){

    OpportunityTriggerHandler handler = new OpportunityTriggerHandler();
    
    switch on Trigger.operationType {
        when AFTER_INSERT {
            handler.afterInsert(Trigger.new, Trigger.newMap);
        }
    }

}

public class OpportunityTriggerHandler {

    public void afterInsert(List<Opportunity> newOpps, Map<Id,Opportunity> newOppsMap){
        OpportunityTriggerHelper.processTotalPricing(newOpps);
    }

}

public class OpportunityTriggerHelper {
    
    public static void processTotalPricing(List<Opportunity> opportunities){

        Set<Id> relatedAccountIds = new Set<Id>();
        
        for(Opportunity opp : opportunities){
            
            if(opp.AccountId == null){
                continue;
            }

            relatedAccountIds.add(opp.AccountId);
        }


        List<AggregateResult> results = [SELECT Id, SUM(Pricing__c) totalPricing, AccountId FROM Opportunity WHERE AccountId IN :relatedAccountIds GROUP BY AccountId];

        if(results.isEmpty()){
            return;
        } 
        
       List<Account> accountsToUpdate = new List<Account>(); 
        
        for(AggregateResult res : results){

            accountsToUpdate.add(new Account(Id = (Id)res.get('AccountId'), Total_Pricing__c = (Decimal)res.get('totalPricing')));     

        }

        if(!accountsToUpdate.isEmpty()){
           update accountsToUpdate;
        }
    
    }
}

//For Each Account there should be only one primary contact should exist

trigger ContactTrigger on Contact(before insert, before update){
    ContactTriggerHandler handler = new ContactTriggerHandler();
}

public class ContactTriggerHandler {

    public void beforeInsert(List<Contact> newContacts){
        ContactTriggerHelper.processPrimaryContacts(newContacts);
    }

    public void beforeUpdate(List<Contact> oldContacts, List<Contact> newContacts, Map<Id, Contact> oldContactsMap, Map<Id, Contact> newContactsMap){

    }

}

public class ContactTriggerHelper {

    public static void processPrimaryContacts(List<Contact> contacts){

        Set<Id> primaryConAccIds = new Set<Id>();

        for(Contact con : contacts){
            
            if(con.AccountId == null || !con.Primary__c){
                continue;
            }

            primaryConAccIds.add(con.AccountId);

        }

        if(primaryConAccIds.isEmpty()){
            return;
        }

        List<Contact> existingPrimaryContacts = [SELECT Id FROM Contact WHERE AccountId IN :primaryConAccIds AND Primary__c = TRUE];

        if(existingPrimaryContacts.isEmpty()){
            return;
        }

        List<Contact> contactsToUpdate = new List<Contact>();

        for(Contact con : existingPrimaryContacts){
            con.Primary__c = false;
            contactsToUpdate.add(con);
        }

        if(!contactsToUpdate.isEmpty()){
           update contactsToUpdate;
        }



    }
    
}

// we need to ensure only one opportunity should be created for per account per day

trigger OpportunityTrigger on Opportunity(before insert, before update){
    
    OpportunityTriggerHandler handler = new OpportunityTrigger();
    
    switch on Trigger.operationType{
        when BEFORE_INSERT {

        }
        when BEFORE_UPDATE {

        }
    }
}

public class OpportunityTriggerHandler {
   
   public void beforeInsert(List<Opportunity> newOpportunities){
    Set<Id> accIds = new Set

   }
   
   public void beforeUpdate(List<Opportunity> newOpportunities, List<Opportunity> oldOpportunities, Map<Id, Opportunity> newOppsMap, Map<Id, Opportunity> oldOppsMap){

   }
}

public class OpportunityTriggerHelper {


    
}


public class ContactService {

    @AuraEnabled(Cacheable=true)
    public static List<Contact> getAccountContacts(Id accountId){
        return [SELECT Id, Name , Email FROM Contact WHERE AccountId =:accountId];
    }
}

//. Write a Trigger to update Contact Phone when Account Phone changes

trigger AccountTrigger on Account(after update){
    switch on Trigger.operationType {
        when AFTER_UPDATE {
          Map<Id, Account> accFilteredMap = new Map<Id, Account>();
          for(Account acc : Trigger.new){
            Account oldAcc = Trigger.oldMap.get(acc.Id);
            
            if(acc.Phone == oldAcc.Phone){
                continue;
            }

            accFilteredMap.put(acc.Id, acc);

          }

          if(!accFilteredMap.isEmpty()){
              AccountTriggerHelper.processAccounts(accFilteredMap);
          }
        }
    }
}

public class AccountTriggerHelper {
    public static void processAccounts(Map<Id, Account> accsMap){
        List<Contact> relatedContacts = [SELECT Id, Phone, AccountId FROM Contact WHERE AccountId IN :accsMap.keySet()];
        if(relatedContacts.isEmpty()){
            return;
        }  

        List<Contact> contactsToUpdate = new List<Contact>();

        for(Contact con : relatedContacts){
            Account acc = accsMap.get(con.AccountId);
            if(acc.Phone == con.Phone){
                continue;
            }

            con.Phone = acc.Phone;
            contactsToUpdate.add(con);
        }

        if(!contactsToUpdate.isEmpty()){
            update contactsToUpdate;
        }
         
    }
}

