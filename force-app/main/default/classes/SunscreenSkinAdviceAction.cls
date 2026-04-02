public with sharing class SunscreenSkinAdviceAction {
    public class GetSkinAdviceInput {
        @InvocableVariable(label='Skin Type' description='Examples: Oily, Dry, Sensitive, Combination.')
        public String skinType;
    }

    @InvocableMethod(label='GetSkinAdvice' description='Return recommended sunscreens for a given skin type.')
    public static List<Product2> GetSkinAdvice(List<GetSkinAdviceInput> inputs) {
        String skinType = (inputs != null && !inputs.isEmpty() && String.isNotBlank(inputs[0].skinType))
            ? inputs[0].skinType.trim().toLowerCase()
            : '';

        Integer minSpf = 30;
        Set<String> allowedFilterTypes = new Set<String>();
        if (skinType.contains('sens')) {
            allowedFilterTypes.add('Mineral');
            minSpf = 50;
        } else if (skinType.contains('oily') || skinType.contains('acne')) {
            allowedFilterTypes.addAll(new List<String>{ 'Chemical', 'Hybrid' });
            minSpf = 30;
        } else if (skinType.contains('dry')) {
            allowedFilterTypes.addAll(new List<String>{ 'Hybrid', 'Mineral' });
            minSpf = 50;
        } else {
            allowedFilterTypes.addAll(new List<String>{ 'Mineral', 'Chemical', 'Hybrid' });
            minSpf = 30;
        }

        List<Product2> products = [
            SELECT Id, Name, Family, Brand__c, SPF__c, Capacity_ml__c, Price__c, Filter_Type__c
            FROM Product2
            WHERE IsActive = true
              AND SPF__c >= :minSpf
              AND Filter_Type__c IN :allowedFilterTypes
            WITH USER_MODE
            ORDER BY SPF__c DESC NULLS LAST, Price__c ASC NULLS LAST
            LIMIT 25
        ];
        return (List<Product2>) Security.stripInaccessible(AccessType.READABLE, products).getRecords();
    }
}

