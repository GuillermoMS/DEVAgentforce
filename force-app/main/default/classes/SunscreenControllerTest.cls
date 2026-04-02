@IsTest
private class SunscreenControllerTest {
    @TestSetup
    static void setupData() {
        insert new List<Product2>{
            new Product2(
                Name = 'Catalog Test Mineral SPF50',
                IsActive = true,
                Brand__c = 'Isdin',
                SPF__c = 50,
                Capacity_ml__c = 50,
                Price__c = 25.99,
                Filter_Type__c = 'Mineral'
            ),
            new Product2(
                Name = 'Catalog Test Hybrid SPF30',
                IsActive = true,
                Brand__c = 'Heliocare',
                SPF__c = 30,
                Capacity_ml__c = 50,
                Price__c = 22.00,
                Filter_Type__c = 'Hybrid'
            )
        };
    }

    @IsTest
    static void getCatalog_filtersWork() {
        SunscreenController.CatalogFilters f = new SunscreenController.CatalogFilters();
        f.minSpf = 50;
        f.filterType = 'Mineral';
        f.maxPrice = 30;
        f.brand = 'Isdin';

        Test.startTest();
        List<Product2> results = SunscreenController.getCatalog(f);
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return the single matching product.');
        System.assertEquals('Isdin', results[0].Brand__c);
        System.assertEquals('Mineral', results[0].Filter_Type__c);
        System.assert(results[0].SPF__c >= 50);
        System.assert(results[0].Price__c <= 30);
    }
}

