public with sharing class LaLigaController {
    
    @AuraEnabled(cacheable=true)
    public static List<LaLiga_Match__c> getMatches() {
        return [
            SELECT Id, Home_Team__c, Away_Team__c, Match_Date__c, Home_Score__c, Away_Score__c, Status__c
            FROM LaLiga_Match__c
            ORDER BY Match_Date__c DESC
            LIMIT 100
        ];
    }
    
    @AuraEnabled(cacheable=true)
    public static List<LaLiga_Standing__c> getStandings() {
        return [
            SELECT Id, Team_Name__c, Position__c, Points__c, Played_Games__c, Won__c, Drawn__c, Lost__c
            FROM LaLiga_Standing__c
            ORDER BY Position__c ASC
        ];
    }
    
    @AuraEnabled
    public static void triggerSync() {
        // Enforce limits and avoid duplicate jobs in a real environment
        LaLigaSyncService.syncMatches();
        LaLigaSyncService.syncStandings();
    }
}
