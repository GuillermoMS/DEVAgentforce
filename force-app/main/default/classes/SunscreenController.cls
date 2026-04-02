public with sharing class SunscreenController {
    public class CatalogFilters {
        @AuraEnabled public Integer minSpf;
        @AuraEnabled public String filterType;
        @AuraEnabled public Decimal maxPrice;
        @AuraEnabled public String brand;
    }

    @AuraEnabled(cacheable=true)
    public static List<Product2> getCatalog(CatalogFilters filters) {
        Integer minSpf = (filters != null) ? filters.minSpf : null;
        Decimal maxPrice = (filters != null) ? filters.maxPrice : null;
        String filterType = (filters != null && String.isNotBlank(filters.filterType)) ? filters.filterType.trim() : null;
        String brand = (filters != null && String.isNotBlank(filters.brand)) ? filters.brand.trim() : null;

        String baseQuery =
            'SELECT Id, Name, Family, Brand__c, SPF__c, Capacity_ml__c, Price__c, Filter_Type__c ' +
            'FROM Product2 ' +
            'WHERE IsActive = true';

        List<String> whereClauses = new List<String>();
        if (minSpf != null) whereClauses.add('SPF__c >= :minSpf');
        if (maxPrice != null) whereClauses.add('Price__c <= :maxPrice');
        if (filterType != null) whereClauses.add('Filter_Type__c = :filterType');
        if (brand != null) whereClauses.add('Brand__c = :brand');

        String soql = baseQuery;
        if (!whereClauses.isEmpty()) soql += ' AND ' + String.join(whereClauses, ' AND ');
        soql += ' ORDER BY SPF__c DESC NULLS LAST, Price__c ASC NULLS LAST LIMIT 100';

        List<Product2> products = Database.query(soql + ' WITH USER_MODE');
        return (List<Product2>) Security.stripInaccessible(AccessType.READABLE, products).getRecords();
    }
}

