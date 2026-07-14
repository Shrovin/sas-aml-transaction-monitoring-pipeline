%include "&ROOT./sas/00_setup.sas";
%include "&ROOT./sas/20_dq_framework.sas";

%dq_rule(rule_name=FACT_ORPHAN_CUSTOMER_KEY, dataset=dw.fact_transactions,
         bad_where=%str(customer_key not in (select customer_key from dw.dim_customer)),
         severity=FAIL, threshold=0);

%dq_rule(rule_name=FACT_ORPHAN_ACCOUNT_KEY, dataset=dw.fact_transactions,
         bad_where=%str(account_key not in (select account_key from dw.dim_account)),
         severity=FAIL, threshold=0);

%dq_rule(rule_name=FACT_NONPOSITIVE_AMOUNT, dataset=dw.fact_transactions,
         bad_where=%str(amount <= 0),
         severity=FAIL, threshold=0);

%dq_rule(rule_name=DIM_CUSTOMER_DUPLICATE_CURRENT, dataset=dw.dim_customer,
         bad_where=%str(customer_id in (select customer_id from dw.dim_customer where is_current=1 group by customer_id having count(*) > 1) and is_current = 1),
         severity=FAIL, threshold=0);

proc print data=audit.dq_log;
run;