public with sharing class OpportunityTriggerHandler {
    public static void beforeInsert(List<Opportunity> newList) {
        OpportunityService.appendAccountNameToOpportunityName(newList);
    }
}
