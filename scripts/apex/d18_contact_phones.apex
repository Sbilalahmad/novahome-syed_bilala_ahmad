// D18: give seeded NovaHome Contacts (example.com emails) Phone + MobilePhone so Contact Point Phone DMO has data.
// Run: sf apex run -f scripts/apex/d18_contact_phones.apex
List<Contact> cs = [SELECT Id FROM Contact WHERE Email LIKE '%@example.com' ORDER BY Email];
Integer i = 0;
for (Contact c : cs) {
    String n = String.valueOf(1000 + i).right(3);
    c.Phone = '+1 415 555 0' + n;
    c.MobilePhone = '+1 628 555 0' + n;
    i++;
}
update cs;
System.debug('PHONES updated=' + cs.size());
