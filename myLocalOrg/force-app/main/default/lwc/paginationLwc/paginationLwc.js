import { LightningElement, track, api } from 'lwc';
import getContactData from '@salesforce/apex/ContactDataService.getContactData';

export default class PaginationLwc extends LightningElement {
    
    columns = [{ label : 'Name', fieldName: 'Name'},
               {label : 'Email', fieldName: 'Email'},
               {label : 'Phone', fieldName: 'Phone'}];
    
    @track data;

    @api recordId;

    @track pageData = {
        pageSize : 5,
        pageNumber : 1,
        totalRecords : 0,
        totalPages : 0
    }

    @track uiState = {
        isLoading : false
    }
    
    async connectedCallback() {
        await this.loadData();
    }

    async loadData(){
        try{
            this.uiState.isLoading = true;
            const result = await getContactData({currentPage : this.pageData.pageNumber, pageSize : this.pageData.pageSize});
            if(result){
                console.log('Result ', JSON.stringify(result)); 
                this.data = result?.contacts;
                this.pageData.totalRecords = result?.totalRecords;
                this.pageData.totalPages = Math.ceil(this.pageData?.totalRecords / this.pageData?.pageSize);
            }else{
                console.error('No data found');
            }
        }catch(error){
            console.error('Error occured ', error);
        }finally{
            this.uiState.isLoading = false;
        }
    }

    get disablePrevious(){
        return this.pageData.pageNumber <= 1;
    }

    get disableNext(){
        return this.pageData.pageNumber >= this.pageData.totalPages;
    }



    handleBack(){
        if(this.pageData.pageNumber > 1){
            this.pageData.pageNumber--;
            this.loadData();
        }
    }

    handleNext(){
        if(this.pageData.pageNumber < this.pageData.totalPages){
            this.pageData.pageNumber++;
            this.loadData();
        }
    }

}