// D24: seed NovaHome warranties for the example.com customers so Data Cloud can
// compute "Warranty Expiring 60d" (window counted from 2026-12-20).
// Expiring within 60 days: tom, judy, eve, zack, mike, steve, irene, bob, jack.
// Expiring later: leo, william, amber, hugo, alice, quinn, paul. Expired: frank, karen, wanda, tina.
// Re-runnable: deletes earlier D24 seed rows (serial numbers NH-SN-24xxx) first.
// Run: sf apex run -f scripts/apex/d24_seed_warranties.apex
delete [SELECT Id FROM Warranty__c WHERE Serial_Number__c LIKE 'NH-SN-24%'];

List<List<String>> plan = new List<List<String>>{
    // email, product, end date, type
    new List<String>{'tom@example.com',     'NovaHome Smart Refrigerator',      '2026-12-28', 'Extended'},
    new List<String>{'judy@example.com',    'NovaHome Smart Oven',              '2027-01-05', 'Standard'},
    new List<String>{'eve@example.com',     'NovaHome Front-Load Washer',       '2027-01-12', 'Premium'},
    new List<String>{'zack@example.com',    'NovaHome Smart Refrigerator',      '2027-01-19', 'Standard'},
    new List<String>{'mike@example.com',    'NovaHome Robot Vacuum',            '2027-01-26', 'Standard'},
    new List<String>{'steve@example.com',   'NovaHome Smart Oven',              '2027-02-02', 'Standard'},
    new List<String>{'irene@example.com',   'NovaHome Front-Load Washer',       '2027-02-09', 'Extended'},
    new List<String>{'bob@example.com',     'NovaHome Robot Vacuum',            '2027-02-14', 'Standard'},
    new List<String>{'jack@example.com',    'NovaHome Smart Refrigerator',      '2027-01-01', 'Standard'},
    new List<String>{'leo@example.com',     'NovaHome Smart Oven',              '2027-06-30', 'Extended'},
    new List<String>{'william@example.com', 'NovaHome Front-Load Washer',       '2027-09-15', 'Standard'},
    new List<String>{'amber@example.com',   'NovaHome Smart Refrigerator',      '2028-03-01', 'Premium'},
    new List<String>{'hugo@example.com',    'NovaHome Robot Vacuum',            '2027-04-20', 'Standard'},
    new List<String>{'alice@example.com',   'NovaHome Smart Oven',              '2027-11-11', 'Extended'},
    new List<String>{'quinn@example.com',   'NovaHome Front-Load Washer',       '2027-05-05', 'Standard'},
    new List<String>{'paul@example.com',    'NovaHome Smart Refrigerator',      '2028-01-20', 'Standard'},
    new List<String>{'frank@example.com',   'NovaHome Robot Vacuum',            '2026-08-31', 'Standard'},
    new List<String>{'karen@example.com',   'NovaHome Smart Oven',              '2026-10-15', 'Standard'},
    new List<String>{'wanda@example.com',   'NovaHome Front-Load Washer',       '2026-11-30', 'Extended'},
    new List<String>{'tina@example.com',    'NovaHome Smart Refrigerator',      '2026-09-20', 'Standard'}
};

Map<String, Id> contactByEmail = new Map<String, Id>();
for (Contact c : [SELECT Id, Email FROM Contact WHERE Email LIKE '%@example.com']) contactByEmail.put(c.Email.toLowerCase(), c.Id);

Date asOfDate = Date.newInstance(2026, 12, 20);
List<Warranty__c> ws = new List<Warranty__c>();
Integer n = 1;
for (List<String> p : plan) {
    Date endDate = Date.valueOf(p[2]);
    Integer years = p[3] == 'Standard' ? 2 : 3;
    Date startDate = endDate.addYears(-years);
    ws.add(new Warranty__c(
        Contact__c = contactByEmail.get(p[0]),
        Customer_Email__c = p[0],
        Product_Name__c = p[1],
        Serial_Number__c = 'NH-SN-24' + String.valueOf(1000 + n).right(3),
        Warranty_Type__c = p[3],
        Warranty_Start_Date__c = startDate,
        Purchase_Date__c = startDate,
        Warranty_End_Date__c = endDate,
        Warranty_Status__c = endDate < asOfDate ? 'Expired' : 'Active',
        Warranty_Description__c = 'D24 seed: ' + years + '-year ' + p[3].toLowerCase() + ' warranty'
    ));
    n++;
}
insert ws;
System.debug('WARRANTIES inserted=' + ws.size() + ' missingContact=' + (ws.size() - [SELECT COUNT() FROM Warranty__c WHERE Id IN :ws AND Contact__c != null]));
