%include "&ROOT./sas/00_setup.sas";

proc sql;
    create table dw.fact_transactions as
    select
        t.transaction_id,
        d.date_key,
        c.customer_key,
        a.account_key,
        b.branch_key,
        t.transaction_type,
        t.amount,
        t.counterparty_country
    from stage.transactions as t
    inner join dw.dim_account  as a on t.account_id = a.account_id
    inner join dw.dim_customer as c on a.customer_id = c.customer_id and c.is_current = 1
    inner join dw.dim_branch   as b on a.branch_id = b.branch_id
    inner join dw.dim_date     as d on t.transaction_date = d.calendar_date;
quit;

proc print data=dw.fact_transactions (obs=10);
run;