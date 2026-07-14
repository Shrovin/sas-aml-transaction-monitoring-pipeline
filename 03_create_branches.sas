%include "&ROOT./sas/00_setup.sas";

data raw.branches;
    infile datalines dlm=',';
    length branch_id $6 branch_name $30 region $15;
    input branch_id $ branch_name $ region $;
    datalines;
BR01,Downtown Branch,Northeast
BR02,Uptown Branch,Northeast
BR03,Harbor Branch,West
BR04,Central Branch,Midwest
;
run;

proc print data=raw.branches;
run;