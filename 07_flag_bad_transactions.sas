%include "&ROOT./sas/00_setup.sas";

data stage.transactions stage.transactions_rejected;
    length reject_reason $60;
    set stage.transactions_dedup;

    reject_reason = "";
    if missing(transaction_date) then reject_reason = catx("; ", reject_reason, "missing transaction_date");
    if amount <= 0 then reject_reason = catx("; ", reject_reason, "non-positive amount");

    if reject_reason = "" then output stage.transactions;
    else output stage.transactions_rejected;
run;

proc print data=stage.transactions_rejected;
run;

proc print data=stage.transactions;
run;