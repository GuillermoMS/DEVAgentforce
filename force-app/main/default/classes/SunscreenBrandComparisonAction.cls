public with sharing class SunscreenBrandComparisonAction {
    public class GetBrandComparisonInput {
        @InvocableVariable(label='Brand A' description='First brand to compare.')
        public String brandA;

        @InvocableVariable(label='Brand B' description='Second brand to compare.')
        public String brandB;
    }

    @InvocableMethod(label='GetBrandComparison' description='Compare two brands and return the top matching products.')
    public static List<Product2> GetBrandComparison(List<GetBrandComparisonInput> inputs) {
        GetBrandComparisonInput req = (inputs != null && !inputs.isEmpty()) ? inputs[0] : null;
        String brandA = (req != null && String.isNotBlank(req.brandA)) ? req.brandA.trim() : null;
        String brandB = (req != null && String.isNotBlank(req.brandB)) ? req.brandB.trim() : null;

        if (brandA == null && brandB == null) return new List<Product2>();

        Set<String> brands = new Set<String>();
        if (brandA != null) brands.add(brandA);
        if (brandB != null) brands.add(brandB);

        List<Product2> products = [
            SELECT Id, Name, Family, Brand__c, SPF__c, Capacity_ml__c, Price__c, Filter_Type__c
            FROM Product2
            WHERE IsActive = true
              AND Brand__c IN :brands
            WITH USER_MODE
            ORDER BY SPF__c DESC NULLS LAST, Price__c ASC NULLS LAST
            LIMIT 30
        ];
        return (List<Product2>) Security.stripInaccessible(AccessType.READABLE, products).getRecords();
    }
}

