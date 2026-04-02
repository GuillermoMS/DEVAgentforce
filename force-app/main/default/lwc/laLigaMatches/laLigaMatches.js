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

    @track allMatches = [];
<<<<<<< HEAD
    @track sortDirection = 'asc';
    @track sortedBy;
=======
>>>>>>> feature/point5-filter-buttons

    @wire(getMatches)
    wiredMatches({ error, data }) {
        if (data) {
            this.allMatches = data.map(match => ({
                ...match,
                isFinished: match.Status__c === 'FINISHED' || match.Status__c === 'AWARDED',
                badgeClass: this.getBadgeClass(match.Status__c)
            }));
<<<<<<< HEAD
            const now = Date.now();
            let mapData = [...this.allMatches];
            mapData.sort((a, b) => {
                const diffA = Math.abs(new Date(a.Match_Date__c).getTime() - now);
                const diffB = Math.abs(new Date(b.Match_Date__c).getTime() - now);
                return diffA - diffB;
            });
            this.matches = mapData;
=======
            this.matches = [...this.allMatches];
>>>>>>> feature/point5-filter-buttons
            this.error = undefined;
        } else if (error) {
            this.error = error.body ? error.body.message : error.message;
            this.matches = undefined;
            this.allMatches = [];
        }
    }

<<<<<<< HEAD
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
=======
    showUpcomingMatches() {
        const now = Date.now();
        let upcoming = this.allMatches.filter(m => !m.isFinished);
        upcoming.sort((a, b) => {
            const diffA = Math.abs(new Date(a.Match_Date__c).getTime() - now);
            const diffB = Math.abs(new Date(b.Match_Date__c).getTime() - now);
            return diffA - diffB;
        });
        this.matches = upcoming;
    }

    showRecentFinishedMatches() {
        let finished = this.allMatches.filter(m => m.isFinished);
        finished.sort((a, b) => {
            return new Date(b.Match_Date__c).getTime() - new Date(a.Match_Date__c).getTime();
        });
        this.matches = finished;
>>>>>>> feature/point5-filter-buttons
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
