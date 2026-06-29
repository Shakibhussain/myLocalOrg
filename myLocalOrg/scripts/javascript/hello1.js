import {LightningElement, wire} from 'lwc';
import getAccount from '@saleforce/apex/Hello1Controller.getAccount';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import SAMPLE_CHANNEL from '@salesforce/messageChannel/SampleMessageChannel__c';
import {subscribe, MessageContext} from 'lightning/messageService';


export default class Hello1 extends LightningElement {

    columns = [
        {label : "label", fieldName}
    ];

    @wire(getAccount, {accountId: '0015g00000N8m9OAAR'})
    wireData({error, data}){
        if(data){
            console.log('Account Name: ' + data.Name);
        }else if(error){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: error.body.message,
                    variant: 'error',
                })
            );
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: error.body.message,
                    variant: 'error',
                }),
            );
        }
    }

    connectedCallback() {
        subscribe(this.messageContext, SAMPLE_CHANNEL, (message) => {
            console.log('Received message: ' + message);
        });
        const event = new CustomEvent('myevent',{
        detail: {message: 'Hello from LWC!'}
        });
        this.dispatchEvent(event);
    }


}


import {createRecord} from 'lightning/uiRecordApi';
import CONTACT_OBJECT from '@salesforce/schema/Contact';
import FIRST_NAME from '@salesforce/schema/Contact.FirstName';

export default class Hello1 extends LightningElement {
    fields = {FirstName : "", LastName : "", Email : ""};

    handleSave(event){
        
    }
}
