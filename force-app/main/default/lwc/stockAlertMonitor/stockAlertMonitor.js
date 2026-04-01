import { LightningElement, track } from 'lwc';
import { subscribe, unsubscribe, onError, setDebugFlag } from 'lightning/empApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class StockAlertMonitor extends LightningElement {
    @track recentAlerts = [];
    channelName = '/event/Stock_Alert__e';
    subscription = {};

    connectedCallback() {
        // Al cargar el componente en pantalla, nos suscribimos al canal de eventos
        this.handleSubscribe();
        this.registerErrorListener();
    }

    disconnectedCallback() {
        this.handleUnsubscribe();
    }

    handleSubscribe() {
        // Para empezar a leer desde este momento en adelante
        const messageCallback = (response) => {
            this.handleEventReceived(response);
        };

        subscribe(this.channelName, -1, messageCallback).then((response) => {
            console.log('Suscrito con éxito a : ', JSON.stringify(response.channel));
            this.subscription = response;
        });
    }

    handleEventReceived(response) {
        // Los datos del evento plataforma vienen en 'payload'
        const payload = response.data.payload;

        const trend = payload.Trend__c; // UP o DOWN
        const symbol = payload.Stock_Symbol__c;
        const price = payload.Current_Price__c;

        const isUp = trend === 'UP';
        const title = isUp ? `📈 ¡Acción en subida: ${symbol}!` : `📉 Atención: ${symbol} a la baja`;
        const message = isUp ? `El precio de ${symbol} ha saltado a $${price}.` : `El precio de ${symbol} ha caído a $${price}.`;
        const variant = isUp ? 'success' : 'error';

        // 1. Mostrar notificación emergente instantánea (Toast)
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant,
                mode: 'sticky' // Requiere que el usuario la cierre manualmente
            })
        );

        // 2. Añadir a la lista de historial reciente visible en el componente
        const newAlert = {
            id: Date.now() + Math.random(),
            symbol: symbol,
            price: price,
            message: isUp ? 'subió rápidamente' : 'cayó bruscamente',
            icon: isUp ? 'utility:trending' : 'utility:down'
        };

        this.recentAlerts = [newAlert, ...this.recentAlerts].slice(0, 5); // Guardar los  últimos 5
    }

    handleUnsubscribe() {
        // Desuscribirse cuando el LWC sea removido de la pantalla
        unsubscribe(this.subscription, (response) => {
            console.log('Suscripción cancelada.');
        });
    }

    registerErrorListener() {
        onError((error) => {
            console.error('EmpApi error: ', JSON.stringify(error));
        });
    }
}
