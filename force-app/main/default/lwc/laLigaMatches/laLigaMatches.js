import { LightningElement, track, wire } from 'lwc';
import getMatches from '@salesforce/apex/LaLigaController.getMatches';
import triggerSync from '@salesforce/apex/LaLigaController.triggerSync';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class LaLigaMatches extends LightningElement {
    @track matches;
    @track error;

    @track allMatches = [];
    @track sortDirection = 'asc';
    @track sortedBy;

    @wire(getMatches)
    wiredMatches({ error, data }) {
        if (data) {
            this.allMatches = data.map(match => ({
                ...match,
                isFinished: match.Status__c === 'FINISHED' || match.Status__c === 'AWARDED'
            }));
            this.matches = [...this.allMatches];
            this.error = undefined;
        } else if (error) {
            this.error = error.body ? error.body.message : error.message;
            this.matches = undefined;
            this.allMatches = [];
        }
    }

    handleSort(event) {
        let field = event.currentTarget.dataset.field;
        let reverse = this.sortDirection === 'asc' ? 1 : -1;
        
        let data = [...this.matches];
        data.sort((a, b) => {
            let valA = a[field] ? a[field] : '';
            let valB = b[field] ? b[field] : '';
            return valA > valB ? 1 * reverse : -1 * reverse;
        });
        
        this.matches = data;
        this.sortDirection = this.sortDirection === 'asc' ? 'desc' : 'asc';
        this.sortedBy = field;
    }

    handleSync() {
        triggerSync()
            .then(() => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Sincronización Iniciada',
                        message: 'La actualización de partidos se está ejecutando en segundo plano.',
                        variant: 'success'
                    })
                );
            })
            .catch(error => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error Sincronizando',
                        message: error.body ? error.body.message : error.message,
                        variant: 'error'
                    })
                );
            });
    }
}
