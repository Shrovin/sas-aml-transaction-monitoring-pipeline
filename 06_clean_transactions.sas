%include "&ROOT./sas/00_setup.sas";

proc sort data=raw.transactions out=stage.transactions_dedup nodupkey dupout=stage.transactions_duplicates;
    by transaction_id account_id transaction_date transaction_type amount counterparty_country;
run;

proc print data=stage.transactions_duplicates;
run;