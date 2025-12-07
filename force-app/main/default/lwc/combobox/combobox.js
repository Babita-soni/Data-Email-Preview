import { LightningElement, wire, api, track } from 'lwc';
import getAllObjects from '@salesforce/apex/ObjectController.getAllObjects';
import getFieldsForObject from '@salesforce/apex/ObjectController.getFieldsForObject';
import getObjectData from '@salesforce/apex/ObjectController.getObjectData';
import hasGeneratePreviewPermission from '@salesforce/apex/PermissionController.hasGeneratePreviewPermission';

export default class Combobox extends LightningElement {

    selectedOption = 'Account';
    selectedFields = [];
    objectOptions = [];
    fieldOptions = [];
    showData = false;
    data = [];
    columns = [];
    openModal = false;
    selectedRecords = [];
    pdfUrl;
    recordId;
    hasPermission = false;
    isDisabled = true;
    @track showDropdownList = false;

    @wire(hasGeneratePreviewPermission)
    wiredPermission({error, data}) {
        if(data != undefined){
            this.hasPermission = data;
            this.isDisabled = !this.hasPermission;
            console.log('Permission: ', this.hasPermission)
            console.log('Disabled: ', !this.hasPermission)
        } else if(error) {
            console.log(error);
        }
    }

    @wire(getAllObjects)
    wiredObjects({error, data}) {
        if(data){
            this.objectOptions = data;
            console.log('Fetched Objects:', JSON.parse(JSON.stringify(data)));
        }else if (error){
            console.log(error);
        }
    }

    @wire(getFieldsForObject, { objectApiName: '$selectedOption' })
    wiredFields({error, data}) {
        if(data) {
            this.fieldOptions = data;
            console.log('Fetched Fields:', JSON.parse(JSON.stringify(data)));
        }else if(error) {
            console.log(error);
        }
    }

    @wire(getObjectData, { objectApiName: '$selectedOption', fieldApiNames: '$selectedFields' }) 
    wiredData({error, data}) {
        if(data) {
            this.data = data;
            //console.log('Fetched data:', JSON.parse(JSON.stringify(data)));
        }else if(error) {
            console.log(error);
        }
    }

    get filteredObjectOptions() {
        const key = this.selectedOption.toLowerCase();
        return this.objectOptions.filter(obj => obj.label.toLowerCase().includes(key));
    }

    handleSearchKeyChange(event) {
        this.selectedOption = event.target.value;
        this.showDropdownList = true;
    }

    showDropdown() {
        this.showDropdownList = true;
    }

    hideDropdownWithDelay() {
        // delay to allow click before hiding
        setTimeout(() => {
            this.showDropdownList = false;
        }, 200);
    }

    selectObject(event) {
        const value = event.target.innerText;
        this.selectedOption = value;
        this.searchKey = value;
        this.showDropdownList = false;
    }

    handleObjectChange(event) {
        this.selectedOption = event.detail.value;
    }

    handleObjectSearch(event) {
        const searchKey = event.target.value.toLowerCase();
        this.filteredObjectOptions = this.objectOptions.filter(obj =>
            obj.label.toLowerCase().includes(searchKey)
        );
    }

    handleObjectChange(event) {
        this.selectedOption = event.detail.value;
        //console.log('Selected Object:', this.selectedOption);
    }

    handleFieldChange(event) {
        this.selectedFields = event.detail.value;
        //console.log('Selected Fields:', this.selectedFields);
        this.columns = this.selectedFields.map(field => ({           // Dynamically create columns for datatable
            label: field,
            fieldName: field
        }));
        if(this.selectedFields.length > 0) {
            this.showData = true;
        } else {
            this.showData = false;
        }
    }

    handleGeneratePreview() {
        this.selectedRecords = this.template.querySelector('lightning-datatable').getSelectedRows();
        console.log('Selected Records:', this.selectedRecords);
        // console.log("selected records: ", this.template.querySelector('lightning-datatable').getSelectedRows());
        // console.log(JSON.stringify(this.selectedRecords));
        // console.log(this.selectedRecords[0].Id)
        if(this.selectedRecords.length === 0) {
            alert('Please select at least one record.');
            return;
        }
        const recordIds = this.selectedRecords.map(r => r.Id);
        this.recordId = recordIds.join(', ');
        const fields = this.selectedFields.join(',');
        const objectName = this.selectedOption;
        this.pdfUrl = `/apex/SelectedRecordsPdf?objectName=${objectName}&fields=${fields}&recordIds=${recordIds.join(',')}`;
        console.log('PDF URL is: ', this.pdfUrl);
        console.log(recordIds.join(','));
        
        console.log(objectName);
        this.openModal = true;
    }

    closeModal() {
        this.openModal = false;
    }

}