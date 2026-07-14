%include "&ROOT./sas/00_setup.sas";

data dw.dim_account;
    set stage.accounts;
    account_key = _n_;
run;

proc print data=dw.dim_account;
run;