@isTest
private class OpportunityTriggerTest {
    
    @testSetup
    static void setupTestData() {
        Account testAcc = new Account(Name = 'Test Account for Opp');
        insert testAcc;
    }
    
    @isTest
    static void testAppendAccountNameToOpportunityName() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            AccountId = acc.Id
        );
        
        Test.startTest();
        insert opp;
        Test.stopTest();
        
        Opportunity insertedOpp = [SELECT Id, Name FROM Opportunity WHERE Id = :opp.Id];
        Assert.areEqual('Test Opportunity - Test Account for Opp', insertedOpp.Name, 'The Account Name should be appended to the Opportunity Name.');
    }
    
    @isTest
    static void testLongNameTruncation() {
        Account acc = [SELECT Id, Name FROM Account LIMIT 1];
        acc.Name = 'Very Long Account Name '.repeat(5);
        update acc;
        
        Opportunity opp = new Opportunity(
            Name = 'Very Long Opportunity Name '.repeat(3),
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            AccountId = acc.Id
        );
        
        Test.startTest();
        insert opp;
        Test.stopTest();
        
        Opportunity insertedOpp = [SELECT Id, Name FROM Opportunity WHERE Id = :opp.Id];
        Assert.isTrue(insertedOpp.Name.length() <= 120, 'The Opportunity Name should not exceed 120 characters.');
    }
    
    @isTest
    static void testWithoutAccount() {
        Opportunity opp = new Opportunity(
            Name = 'Isolated Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30)
        );
        
        Test.startTest();
        insert opp;
        Test.stopTest();
        
        Opportunity insertedOpp = [SELECT Id, Name FROM Opportunity WHERE Id = :opp.Id];
        Assert.areEqual('Isolated Opportunity', insertedOpp.Name, 'The name should remain unchanged if no Account is associated.');
    }
}
