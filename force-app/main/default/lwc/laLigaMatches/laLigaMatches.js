import { LightningElement, track, wire } from 'lwc';
import getMatches from '@salesforce/apex/LaLigaController.getMatches';
import triggerSync from '@salesforce/apex/LaLigaController.triggerSync';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import TITLE_Partidos_La_Liga from '@salesforce/label/c.TITLE_Partidos_La_Liga';
import COL_Fecha from '@salesforce/label/c.COL_Fecha';
import COL_Local from '@salesforce/label/c.COL_Local';
import COL_Resultado from '@salesforce/label/c.COL_Resultado';
import COL_Visitante from '@salesforce/label/c.COL_Visitante';
import COL_Estado from '@salesforce/label/c.COL_Estado';
import ERR_Cargar_Partidos from '@salesforce/label/c.ERR_Cargar_Partidos';
import BTN_Sincronizar from '@salesforce/label/c.BTN_Sincronizar';
import TOAST_Sinc_Iniciada from '@salesforce/label/c.TOAST_Sinc_Iniciada';
import TOAST_Sinc_Iniciada_Msg from '@salesforce/label/c.TOAST_Sinc_Iniciada_Msg';
import TOAST_Sinc_Error from '@salesforce/label/c.TOAST_Sinc_Error';

export default class LaLigaMatches extends LightningElement {
    labels = {
        TITLE_Partidos_La_Liga,
        COL_Fecha,
        COL_Local,
        COL_Resultado,
        COL_Visitante,
        COL_Estado,
        ERR_Cargar_Partidos,
        BTN_Sincronizar
    };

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
                        title: TOAST_Sinc_Iniciada,
                        message: TOAST_Sinc_Iniciada_Msg,
                        variant: 'success'
                    })
                );
            })
            .catch(error => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: TOAST_Sinc_Error,
                        message: error.body ? error.body.message : error.message,
                        variant: 'error'
                    })
                );
            });
    }
}
