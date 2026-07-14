%let ROOT = /home/u64550115/sasuser.v94/sas-aml-pipeline;
%include "&ROOT./sas/00_setup.sas";
%include "&ROOT./sas/20_dq_framework.sas";

%macro log_msg(step, status, message);
    data _log_row;
        length step $40 status $8 message $200 run_time 8;
        format run_time datetime20.;
        step     = "&step";
        status   = "&status";
        message  = "&message";
        run_time = datetime();
    run;

    %if not %sysfunc(exist(audit.pipeline_log)) %then %do;
        data audit.pipeline_log; set _log_row; run;
    %end;
    %else %do;
        proc append base=audit.pipeline_log data=_log_row force; run;
    %end;

    %put NOTE: [PIPELINE] &step -> &status: &message;
%mend log_msg;

%macro run_pipeline;

    %log_msg(step=PIPELINE, status=START, message=Run started);

    /* ---- Source data ---- */
    %include "&ROOT./sas/01_create_customers.sas";
    %include "&ROOT./sas/02_create_accounts.sas";
    %include "&ROOT./sas/03_create_branches.sas";
    %include "&ROOT./sas/04_create_high_risk_countries.sas";
    %include "&ROOT./sas/05_create_transactions.sas";
    %log_msg(step=SOURCE_DATA, status=OK, message=5 raw tables created);

    /* ---- Clean & conform ---- */
    %include "&ROOT./sas/06_clean_transactions.sas";
    %include "&ROOT./sas/07_flag_bad_transactions.sas";
    %include "&ROOT./sas/08_stage_remaining_sources.sas";
    %log_msg(step=CLEAN_CONFORM, status=OK, message=all sources staged, duplicates and bad rows isolated);

    /* ---- Build star schema ---- */