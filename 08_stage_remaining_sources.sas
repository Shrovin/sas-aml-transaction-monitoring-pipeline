%include "&ROOT./sas/00_setup.sas";

data stage.customers;
    set raw.customers;
run;

data stage.accounts;
    set raw.accounts;
run;

data stage.branches;
    set raw.branches;
run;

data stage.high_risk_countries;
    set raw.high_risk_countries;
run;