public with sharing class LaLigaSyncService {
    // Configuración obtenida desde Custom Metadata Type (API_Config__mdt)
    private static final String CONFIG_DEVELOPER_NAME = 'LaLiga_Football_Data';
    private static final String API_KEY;
    private static final String BASE_URL;

    // Bloque estático para inicializar las variables desde Custom Metadata
    static {
        API_Config__mdt config = API_Config__mdt.getInstance(CONFIG_DEVELOPER_NAME);
        API_KEY = config.API_Key__c;
        BASE_URL = config.Base_URL__c;
    }


    @future(callout=true)
    public static void syncMatches() {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(BASE_URL + 'matches');
        req.setMethod('GET');
        req.setHeader('X-Auth-Token', API_KEY);

        Http http = new Http();
        HttpResponse res = http.send(req);

        if (res.getStatusCode() == 200) {
            Map<String, Object> results = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            List<Object> matches = (List<Object>) results.get('matches');

            List<LaLiga_Match__c> matchesToUpsert = new List<LaLiga_Match__c>();

            for (Object matchObj : matches) {
                Map<String, Object> matchMap = (Map<String, Object>) matchObj;
                Map<String, Object> homeTeam = (Map<String, Object>) matchMap.get('homeTeam');
                Map<String, Object> awayTeam = (Map<String, Object>) matchMap.get('awayTeam');
                Map<String, Object> score = (Map<String, Object>) matchMap.get('score');
                Map<String, Object> fullTime = score != null ? (Map<String, Object>) score.get('fullTime') : null;

                LaLiga_Match__c newMatch = new LaLiga_Match__c();
                newMatch.External_Id__c = String.valueOf(matchMap.get('id'));
                newMatch.Home_Team__c = (String) homeTeam.get('name');
                newMatch.Away_Team__c = (String) awayTeam.get('name');
                
                // Conversión segura de fecha y hora
                String dateStr = (String)matchMap.get('utcDate');
                if(dateStr != null) {
                    dateStr = dateStr.replace('T', ' ').replace('Z', '');
                    // Cast a Date porque el campo en la org parece ser de tipo Date
                    newMatch.Match_Date__c = DateTime.valueOfGmt(dateStr).dateGmt();
                }
                
                newMatch.Status__c = (String) matchMap.get('status');

                if (fullTime != null && fullTime.get('home') != null) {
                    newMatch.Home_Score__c = (Integer) fullTime.get('home');
                    newMatch.Away_Score__c = (Integer) fullTime.get('away');
                }

                matchesToUpsert.add(newMatch);
            }

            if (!matchesToUpsert.isEmpty()) {
                upsert matchesToUpsert External_Id__c;
            }
        }
    }

    @future(callout=true)
    public static void syncStandings() {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(BASE_URL + 'standings');
        req.setMethod('GET');
        req.setHeader('X-Auth-Token', API_KEY);

        Http http = new Http();
        HttpResponse res = http.send(req);

        if (res.getStatusCode() == 200) {
            Map<String, Object> results = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            List<Object> standingsList = (List<Object>) results.get('standings');
            if(standingsList.isEmpty()) return;

            Map<String, Object> firstStanding = (Map<String, Object>) standingsList[0];
            List<Object> table = (List<Object>) firstStanding.get('table');

            List<LaLiga_Standing__c> standingsToUpsert = new List<LaLiga_Standing__c>();

            for (Object rowObj : table) {
                Map<String, Object> rowMap = (Map<String, Object>) rowObj;
                Map<String, Object> team = (Map<String, Object>) rowMap.get('team');

                LaLiga_Standing__c st = new LaLiga_Standing__c();
                st.External_Id__c = String.valueOf(team.get('id'));
                st.Team_Name__c = (String) team.get('name');
                st.Position__c = (Integer) rowMap.get('position');
                st.Points__c = (Integer) rowMap.get('points');
                st.Played_Games__c = (Integer) rowMap.get('playedGames');
                st.Won__c = (Integer) rowMap.get('won');
                st.Drawn__c = (Integer) rowMap.get('draw');
                st.Lost__c = (Integer) rowMap.get('lost');

                standingsToUpsert.add(st);
            }

            if (!standingsToUpsert.isEmpty()) {
                upsert standingsToUpsert External_Id__c;
            }
        }
    }
}
