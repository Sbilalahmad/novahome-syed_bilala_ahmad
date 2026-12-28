@IsTest
private class CustomerProductContextTest {
    private static String run(String customerId) {
        CustomerProductContext.Request request = new CustomerProductContext.Request();
        request.customerId = customerId;
        return CustomerProductContext.getContext(
            new List<CustomerProductContext.Request>{ request })[0].Prompt;
    }

    @IsTest
    static void includesWarrantiesAndValue() {
        Contact c = new Contact(FirstName = 'Tom', LastName = 'Nair', Email = 'tom@example.com');
        insert c;
        insert new List<Warranty__c>{
            new Warranty__c(Contact__c = c.Id, Product_Name__c = 'NovaHome Smart Refrigerator',
                Serial_Number__c = 'SN-1', Warranty_End_Date__c = Date.today().addDays(30)),
            new Warranty__c(Contact__c = c.Id, Product_Name__c = 'NovaCool AC',
                Serial_Number__c = 'SN-2', Warranty_End_Date__c = Date.today().addDays(-1))
        };
        GetCustomerValue.mockRows = new List<List<Object>>{ new List<Object>{ 7145, 4, 1786.25 } };

        String prompt = run(c.Id);

        Assert.isTrue(prompt.contains('Today: ' + String.valueOf(Date.today())), prompt);
        Assert.isTrue(prompt.contains('Customer: Tom Nair'), prompt);
        Assert.isTrue(prompt.contains('NovaHome Smart Refrigerator (serial SN-1'), prompt);
        Assert.isTrue(prompt.contains(': active'), prompt);
        Assert.isTrue(prompt.contains('NovaCool AC (serial SN-2'), prompt);
        Assert.isTrue(prompt.contains(': expired'), prompt);
        Assert.isTrue(prompt.contains('Lifetime value (Data 360 insight): 7145'), prompt);
        Assert.isTrue(prompt.contains('High tier'), prompt);
    }

    @IsTest
    static void handlesNoWarrantiesNoEmail() {
        Contact c = new Contact(LastName = 'Nobody');
        insert c;
        String prompt = run(c.Id);
        Assert.isTrue(prompt.contains('Warranties: none on record.'), prompt);
        Assert.isTrue(prompt.contains('Lifetime value: unknown (no email on record).'), prompt);
    }

    @IsTest
    static void handlesMissingCustomer() {
        Assert.isTrue(run(null).contains('No customer record was found.'));
    }
}
