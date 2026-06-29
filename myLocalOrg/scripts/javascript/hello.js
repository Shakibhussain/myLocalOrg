// //We have Account which have multiple contacts 


// //Channel
// //Component A

// <lightning-combobox value={accounts}  onclick={handleClick}></lightning-combobox>


// import {publish, MessageContext, wire} from 'lightning/messageService';

// @wire(MessageContext)
// MessageContext;
// handleClick(event) {
//     let accounId = event.target.Id;
//     const payload = {
//         "accountId" : accountId;
//     };
//     publish(SAMPLE_MESSAGE_CHANNEL, messageContext, payload);
// }

// //Component B

// import {subsribe, MessageContext} from 'lightning/messageService';
// import getRelatedOpp from '@salesforce/apex/OpportunityService.getRelatedOpp';

// relatedOpportunities=[];
// accountId;
// connectedCallback(){
// this.subscribeToChannel();
// }

// subscribeToChannel(){
//     subscribe(SAMPLE_MESSAGE_CHANNEL, messageContext, (message)=>handleSubscription());
// }

// handleSubscription(data){
//  this.accoundId = data.accountId;

// if(!accoundId){
// return;
// }
// try{
// relatedOpportunities = getRelatedOpp({accoundId : this.accountId});

// }catch(error){
//     console.error(error);
// }
// }

// // //Apex

// public class OpportunityService {

//     @AuraEnabled(
//     public static List<Opportunity> getRelatedOpp(String accoundId){
//         return[SELECT Id, Name FROM Opportunity WHERE AccountId = :accoundId];
//     }
// }
