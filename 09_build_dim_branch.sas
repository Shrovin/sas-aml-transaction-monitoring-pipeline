%include "&ROOT./sas/00_setup.sas";

data dw.dim_branch;
    set stage.branches;
    branch_key = _n_;
run;

proc print data=dw.dim_branch;
run;