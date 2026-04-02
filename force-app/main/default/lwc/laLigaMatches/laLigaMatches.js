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
                isFinished: match.Status__c === 'FINISHED' || match.Status__c === 'AWARDED',
                badgeClass: this.getBadgeClass(match.Status__c)
            }));
            this.error = undefined;
        } else if (error) {
            this.error = error.body ? error.body.message : error.message;
            this.matches = undefined;
        }
    }

    getBadgeClass(status) {
        let classes = 'slds-badge ';
        switch(status) {
            case 'FINISHED':
            case 'AWARDED':
                return classes + 'badge-finished';
            case 'SCHEDULED':
            case 'TIMED':
                return classes + 'badge-scheduled';
            case 'IN_PLAY':
            case 'PAUSED':
                return classes + 'badge-inplay';
            case 'POSTPONED':
            case 'CANCELLED':
                return classes + 'badge-postponed';
            default:
                return classes + 'badge-default';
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
