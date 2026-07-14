%include "&ROOT./sas/00_setup.sas";

%macro dq_rule(rule_name=, dataset=, bad_where=, severity=FAIL, threshold=0);

    proc sql noprint;
        select count(*) into :bad_n trimmed from &dataset where &bad_where;
        select count(*) into :total_n trimmed from &dataset;
    quit;

    %let bad_n   = %sysfunc(coalescec(&bad_n, 0));
    %let verdict = %sysfunc(ifc(&bad_n > &threshold, &severity, PASS));

    data _dq_row;
        length rule_name $30 dataset $20 verdict $4 checked_at 8 rows_total 8 rows_bad 8;
        format checked_at datetime20.;
        rule_name  = "&rule_name";
        dataset    = "&dataset";
        rows_total = &total_n;
        rows_bad   = &bad_n;
        verdict    = "&verdict";
        checked_at = datetime();
    run;

    %if not %sysfunc(exist(audit.dq_log)) %then %do;
        data audit.dq_log; set _dq_row; run;
    %end;
    %else %do;
        proc append base=audit.dq_log data=_dq_row force; run;
    %end;

    %put NOTE: [DQ CHECK] &rule_name -> &verdict (&bad_n bad / &total_n total);

%mend dq_rule;