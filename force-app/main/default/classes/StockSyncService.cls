public with sharing class StockSyncService {
    private static final String API_KEY = 'YOUR_FINNHUB_API_KEY';
    private static final String BASE_URL = 'https://finnhub.io/api/v1/quote?symbol=';

    @future(callout=true)
    public static void checkStockPrices(List<String> symbols, Decimal targetUp, Decimal targetDown) {
        List<Stock_Alert__e> alertsToPublish = new List<Stock_Alert__e>();

        Http http = new Http();
        for (String symbol : symbols) {
            HttpRequest req = new HttpRequest();
            // Petición a la API (Ej: symbol=AAPL)
            req.setEndpoint(BASE_URL + symbol + '&token=' + API_KEY);
            req.setMethod('GET');

            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                Map<String, Object> results = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                // 'c' representa el Precio Actual (Current price) en la API de Finnhub
                Decimal currentPrice = (Decimal) results.get('c');

                if (currentPrice != null) {
                    // Evaluamos si el precio cruzó nuestro umbral superior o inferior
                    if (currentPrice >= targetUp) {
                        alertsToPublish.add(new Stock_Alert__e(
                            Stock_Symbol__c = symbol,
                            Current_Price__c = currentPrice,
                            Trend__c = 'UP'
                        ));
                    } else if (currentPrice <= targetDown) {
                        alertsToPublish.add(new Stock_Alert__e(
                            Stock_Symbol__c = symbol,
                            Current_Price__c = currentPrice,
                            Trend__c = 'DOWN'
                        ));
                    }
                }
            }
        }

        // Si se encontraron alertas, publicar los Platform Events
        if (!alertsToPublish.isEmpty()) {
            List<Database.SaveResult> results = EventBus.publish(alertsToPublish);
            for (Database.SaveResult sr : results) {
                if (!sr.isSuccess()) {
                    for(Database.Error err : sr.getErrors()) {
                        System.debug('Error devolviendo evento: ' + err.getStatusCode() + ' - ' + err.getMessage());
                    }
                }
            }
        }
    }
}
