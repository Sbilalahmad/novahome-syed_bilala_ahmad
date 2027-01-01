// D30: check the Get Customer Value action against live Data 360 data.
for (String email : new List<String>{ 'tom@example.com', 'judy@example.com', 'nobody@example.com' }) {
    GetCustomerValue.Request r = new GetCustomerValue.Request();
    r.customerEmail = email;
    System.debug('D30 ' + email + ' ' + JSON.serialize(GetCustomerValue.getValue(new List<GetCustomerValue.Request>{ r })[0]));
}
