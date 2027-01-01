public with sharing class LoyaltyMemberSummaryGrounding {
    @InvocableMethod(label='Get Loyalty Member Context')
    public static List<Response> getMemberContext(List<Request> requests) {
        Request req = requests[0];
        Response res = new Response();

        // TODO 1: email blank ho to res.Prompt mein message daalo aur return karo
        if(String.isBlank(req.Member_Email)) {
            res.Prompt = 'Email is required.';
            return new List<Response>{ res };
        }

        // TODO 2: SOQL — Loyalty_Member__c jahan Email__c = trimmed email, LIMIT 1
        //         (hint: SOQL ka = comparison case-insensitive hota hai)
        String email = req.Member_Email.trim();
        List<Loyalty_Member__c> members = [
            SELECT Name, First_Name__c, Last_Name__c, Email__c, Phone__c,Membership_Tier__c, Member_Status__c, Loyalty_Points__c,Total_Purchase_Amount__c, Membership_Start_Date__c
            FROM Loyalty_Member__c
            WHERE Email__c = :email
            LIMIT 1
        ];

        // TODO 3: record na mile to "No loyalty member found for ..." return karo
        if(members.isEmpty()){
            res.Prompt = 'No loyalty member found for ' + email;
            return new List<Response>{ res };
        }

        // TODO 4: canRedeem calculate karo (Active AND points > 0)
        Boolean isActive = members[0].Member_Status__c == 'Active';
        Boolean hasPoints = members[0].Loyalty_Points__c > 0;
        
        String canRedeem;
        if(isActive && hasPoints) {
            canRedeem = 'Yes';
        } else if (!isActive) {
            canRedeem = 'No. Member is ' + valueOrMissing(members[0].Member_Status__c) + '.';
        } else {
            canRedeem = 'No. Member has no points.';
        }
        // TODO 5: res.Prompt banao — har field ek line pe, khaali ho to 'Missing'
        //         hint: chhota helper method banao: valueOrMissing(Object v)
        res.Prompt = 'Name: ' + valueOrMissing(members[0].Name) + '\n' +
                     'First Name: ' + valueOrMissing(members[0].First_Name__c) + '\n' +
                     'Last Name: ' + valueOrMissing(members[0].Last_Name__c) + '\n' +
                     'Email: ' + valueOrMissing(members[0].Email__c) + '\n' +
                     'Phone: ' + valueOrMissing(members[0].Phone__c) + '\n' +
                     'Membership Tier: ' + valueOrMissing(members[0].Membership_Tier__c) + '\n' +
                     'Member Status: ' + valueOrMissing(members[0].Member_Status__c) + '\n' +
                     'Loyalty Points: ' + valueOrMissing(members[0].Loyalty_Points__c) + '\n' +
                     'Total Purchase Amount: ' + valueOrMissing(members[0].Total_Purchase_Amount__c) + '\n' +
                     'Membership Start Date: ' + valueOrMissing(members[0].Membership_Start_Date__c) + '\n' +
                     'Can Redeem: ' + canRedeem;
        return new List<Response>{ res };
    }
    private static String valueOrMissing(Object v) {
    return v == null ? 'Missing' : String.valueOf(v);
}

    public class Request {
        @InvocableVariable(required=true)
        public String Member_Email;
    }

    public class Response {
        @InvocableVariable
        public String Prompt;
    }
}