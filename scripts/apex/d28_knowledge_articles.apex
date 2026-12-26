// D28: creates and publishes the five NovaHome FAQ Knowledge articles used by
// the Knowledge-based Agentforce Data Library. Lightning Knowledge must be on.
// Skips any title that already exists, so running it twice is safe.
List<List<String>> faqs = new List<List<String>>{
    new List<String>{
        'How long is the NovaHome warranty?',
        'The standard NovaHome warranty covers parts and labor for 12 months from the purchase date. Compressors in air conditioners and refrigerators are covered for 5 years.'
    },
    new List<String>{
        'How do I return a NovaHome product?',
        'You can return an unused product within 30 days of delivery for a full refund. Opened products can be returned within 14 days with a 10% restocking fee. Refunds reach your card in 5 to 7 business days.'
    },
    new List<String>{
        'How do NovaHome loyalty points work?',
        'You earn 1 point for every 10 dollars you spend. 500 points give a 25 dollar voucher. Points expire 18 months after you earn them. Gold members earn double points.'
    },
    new List<String>{
        'How long does NovaHome delivery take?',
        'Standard delivery takes 3 to 5 business days and is free for orders over 300 dollars. Express delivery takes 1 to 2 business days and costs 25 dollars. Large appliances include free installation.'
    },
    new List<String>{
        'Does NovaHome offer installation and repair visits?',
        'A technician visit costs 40 dollars and is free while the product is under warranty. Book a visit in the NovaHome app at least 48 hours ahead. Technicians work Monday to Saturday, 9 am to 6 pm.'
    }
};
Set<String> existing = new Set<String>();
for (Knowledge__kav k : [SELECT Title FROM Knowledge__kav WHERE Language = 'en_US']) {
    existing.add(k.Title);
}
List<Knowledge__kav> drafts = new List<Knowledge__kav>();
for (List<String> faq : faqs) {
    if (existing.contains(faq[0])) {
        continue;
    }
    String urlName = 'NovaHome-FAQ-' + faq[0].replaceAll('[^A-Za-z0-9 ]', '').trim().replaceAll(' +', '-');
    drafts.add(new Knowledge__kav(Title = faq[0], UrlName = urlName, Summary = faq[1], Language = 'en_US'));
}
insert drafts;
for (Knowledge__kav k : [SELECT KnowledgeArticleId FROM Knowledge__kav WHERE Id IN :drafts]) {
    KbManagement.PublishingService.publishArticle(k.KnowledgeArticleId, true);
}
System.debug('D28 articles published: ' + drafts.size());
