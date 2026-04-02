@IsTest
private class SunscreenAgentActionsTest {
    @TestSetup
    static void setupData() {
        List<Product2> products = new List<Product2>{
            new Product2(
                Name = 'Test Mineral SPF50',
                IsActive = true,
                Brand__c = 'Isdin',
                SPF__c = 50,
                Capacity_ml__c = 50,
                Price__c = 25.99,
                Filter_Type__c = 'Mineral'
            ),
            new Product2(
                Name = 'Test Chemical SPF30',
                IsActive = true,
                Brand__c = 'La Roche-Posay',
                SPF__c = 30,
                Capacity_ml__c = 50,
                Price__c = 18.50,
                Filter_Type__c = 'Chemical'
            )
        };
        insert products;
    }

    @IsTest
    static void searchSunscreens_filtersCorrectly() {
        SunscreenAgentActions.SearchSunscreensInput input = new SunscreenAgentActions.SearchSunscreensInput();
        input.spf = 30;
        input.filterType = 'Mineral';
        input.maxPrice = 30;

        Test.startTest();
        List<Product2> result = SunscreenAgentActions.SearchSunscreens(new List<SunscreenAgentActions.SearchSunscreensInput>{ input });
        Test.stopTest();

        System.assert(!result.isEmpty(), 'Should return at least one product.');
        for (Product2 p : result) {
            System.assertEquals(true, p.IsActive, 'Returned products must be active.');
            System.assertEquals('Mineral', p.Filter_Type__c, 'Must match filter type.');
            System.assert(p.SPF__c >= 30, 'Must meet min SPF.');
            System.assert(p.Price__c <= 30, 'Must be within max price.');
        }
    }

    @IsTest
    static void getSkinAdvice_sensitive_prefersMineralHighSpf() {
        SunscreenSkinAdviceAction.GetSkinAdviceInput input = new SunscreenSkinAdviceAction.GetSkinAdviceInput();
        input.skinType = 'Sensitive';

        Test.startTest();
        List<Product2> result = SunscreenSkinAdviceAction.GetSkinAdvice(new List<SunscreenSkinAdviceAction.GetSkinAdviceInput>{ input });
        Test.stopTest();

        System.assert(!result.isEmpty(), 'Should return recommendations.');
        for (Product2 p : result) {
            System.assertEquals('Mineral', p.Filter_Type__c, 'Sensitive should prefer mineral.');
            System.assert(p.SPF__c >= 50, 'Sensitive should get SPF 50+.');
        }
    }

    @IsTest
    static void getBrandComparison_returnsOnlyRequestedBrands() {
        SunscreenBrandComparisonAction.GetBrandComparisonInput input =
            new SunscreenBrandComparisonAction.GetBrandComparisonInput();
        input.brandA = 'Isdin';
        input.brandB = 'La Roche-Posay';

        Test.startTest();
        List<Product2> result = SunscreenBrandComparisonAction.GetBrandComparison(
            new List<SunscreenBrandComparisonAction.GetBrandComparisonInput>{ input }
        );
        Test.stopTest();

        System.assert(!result.isEmpty(), 'Should return comparison products.');
        for (Product2 p : result) {
            System.assert(
                p.Brand__c == 'Isdin' || p.Brand__c == 'La Roche-Posay',
                'Must be one of the requested brands.'
            );
        }
    }
}

