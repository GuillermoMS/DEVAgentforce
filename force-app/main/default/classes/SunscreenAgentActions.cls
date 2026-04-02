public with sharing class SunscreenAgentActions {
    public class SearchSunscreensInput {
        @InvocableVariable(label='SPF' description='Minimum SPF (e.g., 30, 50).')
        public Integer spf;

        @InvocableVariable(label='Filter Type' description='Mineral, Chemical, or Hybrid.')
        public String filterType;

        @InvocableVariable(label='Max Price' description='Maximum price.')
        public Decimal maxPrice;
    }

    @InvocableMethod(label='SearchSunscreens' description='Search Product2 sunscreens by SPF, filter type, and max price.')
    public static List<Product2> SearchSunscreens(List<SearchSunscreensInput> inputs) {
        SearchSunscreensInput req = (inputs != null && !inputs.isEmpty()) ? inputs[0] : null;
        Integer minSpf = (req != null && req.spf != null) ? req.spf : null;
        Decimal maxPrice = (req != null) ? req.maxPrice : null;
        String filterType = (req != null && String.isNotBlank(req.filterType)) ? req.filterType.trim() : null;

        String baseQuery =
            'SELECT Id, Name, Family, Brand__c, SPF__c, Capacity_ml__c, Price__c, Filter_Type__c ' +
            'FROM Product2 ' +
            'WHERE IsActive = true';

        List<String> whereClauses = new List<String>();
        if (minSpf != null) whereClauses.add('SPF__c >= :minSpf');
        if (maxPrice != null) whereClauses.add('Price__c <= :maxPrice');
        if (filterType != null) whereClauses.add('Filter_Type__c = :filterType');

        String soql = baseQuery;
        if (!whereClauses.isEmpty()) {
            soql += ' AND ' + String.join(whereClauses, ' AND ');
        }
        soql += ' ORDER BY SPF__c DESC NULLS LAST, Price__c ASC NULLS LAST LIMIT 50';

        List<Product2> products = Database.query(soql + ' WITH USER_MODE');
        return (List<Product2>) Security.stripInaccessible(AccessType.READABLE, products).getRecords();
    }
}

