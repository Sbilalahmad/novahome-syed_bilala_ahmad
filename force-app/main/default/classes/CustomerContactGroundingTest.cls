@IsTest
private class CustomerContactGroundingTest {
    private static void mock(List<Object> values) {
        ConnectApi.CdpQueryOutputV2 output = new ConnectApi.CdpQueryOutputV2();
        output.data = new List<ConnectApi.CdpQueryV2Row>();
        if (values != null) {
            ConnectApi.CdpQueryV2Row row = new ConnectApi.CdpQueryV2Row();
            row.rowData = values;
            output.data.add(row);
        }
        CustomerContactGrounding.mockOutput = output;
    }

    private static String run(String individualId) {
        CustomerContactGrounding.Request req = new CustomerContactGrounding.Request();
        req.Individual_Id = individualId;
        return CustomerContactGrounding.getContactContext(
            new List<CustomerContactGrounding.Request>{ req }
        )[0].Prompt;
    }

    @IsTest
    static void returnsAllFiveFields() {
        mock(new List<Object>{ 'Test', 'Person', 'test@example.com', '+1 415 555 0100', '+14155550100' });
        Assert.areEqual(
            'First Name: Test\nLast Name: Person\nEmail Address: test@example.com' +
            '\nTelephone Number: +1 415 555 0100\nFormatted E164 Phone Number: +14155550100',
            run('003000000000001AAA')
        );
        Assert.isTrue(
            CustomerContactGrounding.lastSql.contains('i.ssot__Id__c = \'003000000000001AAA\''),
            'The query must filter on the supplied Individual Id'
        );
    }

    @IsTest
    static void showsMissingForBlankValues() {
        mock(new List<Object>{ 'Test', 'Person', null, null, null });
        Assert.isTrue(run('003000000000001AAA').contains('Email Address: missing'));
    }

    @IsTest
    static void reportsUnknownCustomer() {
        mock(null);
        Assert.areEqual('No customer found for the supplied Individual Id.', run('003000000000001AAA'));
    }

    @IsTest
    static void rejectsUnsafeOrBlankIds() {
        Assert.areEqual('No valid Individual Id was provided.', run('x\' OR 1=1 --'));
        Assert.areEqual('No valid Individual Id was provided.', run(null));
        Assert.isNull(CustomerContactGrounding.lastSql, 'No query may run for a rejected Id');
    }
}
