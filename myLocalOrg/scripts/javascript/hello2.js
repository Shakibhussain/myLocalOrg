import {wire, LightningElement} from 'lwc';
import getAccountContacts from '@salesforce/apex/ContactService.getAccountContacts';

export default class Hello2 extends LightningElement {
    columns=[
        {label : 'Name', fieldName : "Name"},
        {label : "Email", fieldName : "Email"}
    ];

    data;
    @wire(getAccountContacts, {'accountId' : '$recordId'})
    wiredData({error, data}){
        if(data){
          this.data = data;
        }else if(error){
            console.error(error);
        }
    }

}
