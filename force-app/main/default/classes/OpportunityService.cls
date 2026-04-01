public with sharing class OpportunityService {
    public static void appendAccountNameToOpportunityName(List<Opportunity> opps) {
        Set<Id> accountIds = new Set<Id>();
        for (Opportunity opp : opps) {
            if (opp.AccountId != null) {
                accountIds.add(opp.AccountId);
            }
        }
        
        if (accountIds.isEmpty()) {
            return;
        }
        
        Map<Id, Account> accountMap = new Map<Id, Account>([
            SELECT Id, Name 
            FROM Account 
            WHERE Id IN :accountIds
        ]);
        
        for (Opportunity opp : opps) {
            if (opp.AccountId != null && accountMap.containsKey(opp.AccountId)) {
                Account acc = accountMap.get(opp.AccountId);
                String newName = opp.Name + ' - ' + acc.Name;
                // Opportunity Name maximum length is 120 characters in Salesforce
                if (newName.length() > 120) {
                    newName = newName.substring(0, 120);
                }
                opp.Name = newName;
            }
        }
    }
}
