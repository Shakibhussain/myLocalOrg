public class AccountTriggerHandler {
    public void beforeDelete(List<Account> oldAccounts, Map<Id, Account> oldAccountMap){
        AccountTriggerHelper.preventActiveAccountDeletion(oldAccounts, oldAccountMap);
    }

}