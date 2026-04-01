import { LightningElement, track, wire } from 'lwc';
import getMatches from '@salesforce/apex/LaLigaController.getMatches';
import triggerSync from '@salesforce/apex/LaLigaController.triggerSync';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class LaLigaMatches extends LightningElement {
    @track matches;
    @track error;

    @wire(getMatches)
    wiredMatches({ error, data }) {
        if (data) {
            this.matches = data.map(match => ({
                ...match,
                isFinished: match.Status__c === 'FINISHED' || match.Status__c === 'AWARDED'
            }));
            this.error = undefined;
        } else if (error) {
            this.error = error.body ? error.body.message : error.message;
            this.matches = undefined;
        }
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
