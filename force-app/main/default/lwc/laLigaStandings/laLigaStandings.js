import { LightningElement, track, wire } from 'lwc';
import getStandings from '@salesforce/apex/LaLigaController.getStandings';

export default class LaLigaStandings extends LightningElement {
    @track standings;
    @track error;

    @wire(getStandings)
    wiredStandings({ error, data }) {
        if (data) {
            this.standings = data;
            this.error = undefined;
        } else if (error) {
            this.error = error.body ? error.body.message : error.message;
            this.standings = undefined;
        }
    }
}
