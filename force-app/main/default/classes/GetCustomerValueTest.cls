@IsTest
private class GetCustomerValueTest {
    private static GetCustomerValue.Result run(String email) {
        GetCustomerValue.Request request = new GetCustomerValue.Request();
        request.customerEmail = email;
        return GetCustomerValue.getValue(new List<GetCustomerValue.Request>{ request })[0];
    }

    @IsTest
    static void returnsValueAndTier() {
        GetCustomerValue.mockRows = new List<List<Object>>{ new List<Object>{ 7145, 4, 1786.25 } };
        GetCustomerValue.Result result = run('Tom@Example.com');
        Assert.isTrue(result.found);
        Assert.areEqual(7145.00, result.lifetimeValue);
        Assert.areEqual(4, result.orderCount);
        Assert.areEqual(1786.25, result.avgOrderValue);
        Assert.areEqual('High', result.valueTier);
    }

    @IsTest
    static void mediumAndStandardTiers() {
        GetCustomerValue.mockRows = new List<List<Object>>{ new List<Object>{ 2647, 2, 1323.5 } };
        Assert.areEqual('Medium', run('a@example.com').valueTier);
        GetCustomerValue.mockRows = new List<List<Object>>{ new List<Object>{ 249, 1, 249 } };
        Assert.areEqual('Standard', run('a@example.com').valueTier);
    }

    @IsTest
    static void notFound() {
        GetCustomerValue.Result result = run('nobody@example.com');
        Assert.isFalse(result.found);
        Assert.areEqual('No customer value found for that email.', result.message);
    }

    @IsTest
    static void rejectsBadEmail() {
        GetCustomerValue.Result result = run('x\' OR 1=1 --');
        Assert.isFalse(result.found);
        Assert.areEqual('Please provide a valid email address.', result.message);
    }
}
