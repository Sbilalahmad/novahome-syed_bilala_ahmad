// D27: gives the seeded Cases realistic descriptions, so a search index on
// Case Description has text worth searching. Only Cases whose Description is
// exactly 'D17 seed' are changed, so running it twice is safe.
// Description is a long text area and cannot be filtered in SOQL.
Map<String, List<String>> textBySubject = new Map<String, List<String>>{
    'Refrigerator not cooling' => new List<String>{
        'The fridge compartment stays at 12 degrees although the dial is on the coldest setting. The freezer still works. Milk went sour overnight.',
        'Refrigerator stopped cooling after a power cut last night. The light turns on but the compressor is silent. Display shows error code RF-21.',
        'Food at the back freezes while the front shelves are warm. The customer cleaned the vents, but nothing changed.',
        'The refrigerator runs all day and never gets cold. The door gasket is torn at the bottom corner and cold air leaks out.',
        'There is a loud clicking noise every few minutes and the fridge is warm inside. The customer stores insulin in it and needs an urgent visit.',
        'New refrigerator, delivered three days ago, has not cooled since installation. The customer wants a replacement instead of a repair.',
        'Water collects under the vegetable drawer and the temperature keeps rising. The customer thinks the drain is blocked.',
        'Cooling is weak since the unit was moved to a new kitchen. It now stands directly against the wall with no gap behind it.',
        'The fridge shows error code RF-07 and the fan does not spin. A technician visited last month for the same problem.'
    },
    'Oven temperature inaccurate' => new List<String>{
        'The oven burns everything. An oven thermometer reads 230 degrees when the display is set to 180.',
        'Cakes stay raw in the middle after an hour. The oven seems about 30 degrees colder than the setting.',
        'The left side of the oven is much hotter than the right, so biscuits brown unevenly. Fan mode makes no difference.',
        'Oven shows error code OV-14 and stops heating after ten minutes. Resetting the power helped only once.',
        'Preheating takes 45 minutes and never reaches the set temperature. The lower heating element does not glow.',
        'Temperature swings up and down during baking. The technician replaced the sensor and the customer confirmed the fix.',
        'The oven door does not close fully and heat escapes. The hinge looks bent, and the kitchen gets very hot.',
        'After self-cleaning, the oven temperature is wrong by about 40 degrees. The customer asked how to calibrate it.',
        'The customer reported undercooked chicken at 200 degrees. Support explained the calibration menu and the issue was solved.'
    }
};
Map<String, Integer> nextIndex = new Map<String, Integer>();
List<Case> toUpdate = new List<Case>();
for (Case c : [
    SELECT Id, Subject, Description
    FROM Case
    WHERE Subject IN :textBySubject.keySet()
    ORDER BY CaseNumber
]) {
    if (c.Description != 'D17 seed') {
        continue;
    }
    List<String> texts = textBySubject.get(c.Subject);
    Integer i = nextIndex.containsKey(c.Subject) ? nextIndex.get(c.Subject) : 0;
    c.Description = texts[Math.mod(i, texts.size())];
    nextIndex.put(c.Subject, i + 1);
    toUpdate.add(c);
}
update toUpdate;
System.debug('D27 cases updated: ' + toUpdate.size());
