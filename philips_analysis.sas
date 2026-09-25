/* Philips coffee-maker course project. SAS 9.4 / SAS Studio + SAS/STAT.
   Set ROOT to the folder containing coffeemakers.csv.
   Panel latent-class MNL: class membership is constant across 8 tasks/person.
   No alternative intercepts. Original effect coding is retained.
   Predictions are stated-choice shares, not observed market outcomes. */
%let root=/home/YOUR_SAS_USER/philips-coffee-conjoint-sas;
%let maxclasses=4;
%let starts=12;
options nomprint;
ods html path="&root" file="philips_results.html" style=HTMLBlue;

data coffee;
 infile "&root/coffeemakers.csv" dsd dlm=',' firstobs=2 truncover;
 input Respondent Choice_Set Choice
 Philips1 Krups1 Capacity5_1 Capacity10_1 Price59_1 Price79_1 Filter_1 Grinder_1
 Philips2 Krups2 Capacity5_2 Capacity10_2 Price59_2 Price79_2 Filter_2 Grinder_2
 Philips3 Krups3 Capacity5_3 Capacity10_3 Price59_3 Price79_3 Filter_3 Grinder_3;
run;
proc sort data=coffee; by Respondent Choice_Set; run;
data _null_;
 set coffee;
 array v{24} Philips1--Grinder_3;
 if nmiss(of Respondent--Grinder_3)>0 or Choice not in (1,2,3)
 or Choice_Set not in (1,2,3,4,5,6,7,8) then do;
  put 'ERROR: Invalid or missing input.'; abort cancel;
 end;
 do j=1 to 24;
  if v{j} not in (-1,0,1) then do;
   put 'ERROR: Invalid effect code.'; abort cancel;
  end;
 end;
run;
proc sql noprint;
 select count(*),count(distinct Respondent) into :nrows trimmed,:npeople trimmed from coffee;
 create table bad_panels as select Respondent,count(*) as n,
 count(distinct Choice_Set) as nt from coffee group by Respondent
 having calculated n ne 8 or calculated nt ne 8;
 select count(*) into :nbad trimmed from bad_panels;
quit;
%macro check;
 %if &nbad>0 or &nrows ne 1480 or &npeople ne 185 %then %do;
  %put ERROR: Unexpected sample size or repeated/missing tasks.; %abort cancel;
 %end;
%mend; %check;
title 'Data checks and choice frequencies';
proc freq data=coffee; tables Choice Choice_Set; run;

/* One likelihood contribution per respondent, not per choice task. */
data panel_cells;
 set coffee;
 length variable $32;
 array v{3,8} Philips1--Grinder_3;
 variable=cats('y',Choice_Set); value=Choice; output;
 do a=1 to 3; do j=1 to 8;
  variable=cats('x',Choice_Set,'_',a,'_',j); value=v{a,j}; output;
 end; end;
 keep Respondent variable value;
run;
proc transpose data=panel_cells out=panel(drop=_name_);
 by Respondent; id variable; var value;
run;
data panel; set panel; response=1; run;

%macro xlist;
 %do t=1 %to 8; %do a=1 %to 3; %do j=1 %to 8;
  x&t._&a._&j
 %end; %end; %end;
%mend;
%macro blist(k);
 %do c=1 %to &k; %do j=1 %to 8; b&c._&j %end; %end;
%mend;

/* Stable log-sum-exp evaluation of the exact panel mixture likelihood. */
%macro likelihood(k);
 array xx{8,3,8} %xlist;
 array yy{8} y1-y8;
 array bb{&k,8} %blist(&k);
 array ee{&k} eta1-eta&k;
 array lc{&k} lc1-lc&k;
 array uu{3} u1-u3;
 eta&k=0;
 em=eta1; do c=2 to &k; em=max(em,ee{c}); end; es=0;
 do c=1 to &k; es=es+exp(ee{c}-em); end;
 do c=1 to &k;
  lc{c}=ee{c}-em-log(es);
  do t=1 to 8;
   do a=1 to 3;
    uu{a}=0;
    do j=1 to 8; uu{a}=uu{a}+bb{c,j}*xx{t,a,j}; end;
   end;
   um=max(u1,u2,u3);
   lc{c}=lc{c}+uu{yy{t}}-um-log(exp(u1-um)+exp(u2-um)+exp(u3-um));
  end;
 end;
 lm=lc1; do c=2 to &k; lm=max(lm,lc{c}); end; ls=0;
 do c=1 to &k; ls=ls+exp(lc{c}-lm); end;
 ll=lm+log(ls);
%mend;

data fit_runs; length classes start status npar loglik aic bic 8; stop; run;
%macro fit_all;
 %do k=1 %to &maxclasses;
 %do s=1 %to &starts;
  proc datasets library=work nolist; delete cs pe pl; quit;
  ods exclude all;
  ods output ConvergenceStatus=cs ParameterEstimates=pe;
  proc nlmixed data=panel tech=quanew maxiter=800 gconv=1e-8;
   parms
   %do c=1 %to &k; %do j=1 %to 8;
    b&c._&j=%sysevalf(0.8*%sysfunc(sin(%eval(&s*37+&c*11+&j*7))))
   %end; %end;
   %do c=1 %to %eval(&k-1);
    eta&c=%sysevalf(0.3*%sysfunc(cos(%eval(&s*13+&c*5))))
   %end;
   ;
   %likelihood(&k);
   model response ~ general(ll);
   predict ll out=pl;
  run;
  ods exclude none;
  %if %sysfunc(exist(cs)) and %sysfunc(exist(pe)) and %sysfunc(exist(pl)) %then %do;
   data pe_&k._&s; set pe; run;
   proc sql;
    create table onerun as select &k as classes,&s as start,
     (select max(Status) from cs) as status,
     %eval(9*&k-1) as npar,sum(Pred) as loglik,
     -2*sum(Pred)+2*%eval(9*&k-1) as aic,
     -2*sum(Pred)+log(&npeople)*%eval(9*&k-1) as bic
     from pl having count(Pred)=&npeople;
   quit;
   proc append base=fit_runs data=onerun force; run;
  %end;
 %end;
 %end;
%mend; %fit_all;

title 'All starts: inspect convergence, repeated optima and stability';
proc print data=fit_runs; run;
proc sort data=fit_runs(where=(status=0 and not missing(bic))) out=ranked;
 by classes descending loglik;
run;
data best_per_k; set ranked; by classes; if first.classes; run;
proc sort data=best_per_k; by bic; run;
title 'Model comparison: BIC uses 185 independent respondent panels';
proc print data=best_per_k; run;
proc sql noprint; select count(*) into :nconverged trimmed from best_per_k; quit;
%macro finish;
 %if &nconverged=0 %then %do;
  %put ERROR: No converged model. Do not report estimates or predictions.; %return;
 %end;
 data _null_; set best_per_k(obs=1);
  call symputx('bestk',classes,'g'); call symputx('bests',start,'g');
 run;
 title 'Selected estimates: check standard errors and gradients before use';
 proc print data=pe_&bestk._&bests; run;
 proc transpose data=pe_&bestk._&bests out=theta(drop=_name_);
  id Parameter; var Estimate;
 run;
 data segments;
  set theta;
  array b{&bestk,8} %blist(&bestk);
  array e{&bestk} eta1-eta&bestk;
  eta&bestk=0; m=eta1; do c=2 to &bestk; m=max(m,e{c}); end; den=0;
  do c=1 to &bestk; den=den+exp(e{c}-m); end;
  do segment=1 to &bestk;
   weight=exp(e{segment}-m)/den;
   Philips=b{segment,1}; Krups=b{segment,2}; Cuisinart=-Philips-Krups;
   Cup5=b{segment,3}; Cup10=b{segment,4}; Cup15=-Cup5-Cup10;
   Price59=b{segment,5}; Price79=b{segment,6}; Price99=-Price59-Price79;
   FilterYes=b{segment,7}; FilterNo=-FilterYes;
   GrinderYes=b{segment,8}; GrinderNo=-GrinderYes;
   BrandRange=max(Philips,Krups,Cuisinart)-min(Philips,Krups,Cuisinart);
   CapacityRange=max(Cup5,Cup10,Cup15)-min(Cup5,Cup10,Cup15);
   PriceRange=max(Price59,Price79,Price99)-min(Price59,Price79,Price99);
   FilterRange=2*abs(FilterYes); GrinderRange=2*abs(GrinderYes);
   TotalRange=sum(BrandRange,CapacityRange,PriceRange,FilterRange,GrinderRange);
   BrandImportance=BrandRange/TotalRange; CapacityImportance=CapacityRange/TotalRange;
   PriceImportance=PriceRange/TotalRange; FilterImportance=FilterRange/TotalRange;
   GrinderImportance=GrinderRange/TotalRange;
   output;
  end;
  keep segment weight Philips Krups Cuisinart Cup5 Cup10 Cup15 Price59 Price79 Price99
   FilterYes FilterNo GrinderYes GrinderNo BrandImportance CapacityImportance
   PriceImportance FilterImportance GrinderImportance;
 run;
 title 'Segment weights and effect-coded part-worths';
 proc print data=segments; run;

 /* New Philips candidates: 3 capacities x 3 prices x 2 x 2 = 36.
    Evaluate ADD and REPLACE strategies against the five case products.
    Exclude the exact existing Philips configuration (35 distinct designs).
    Maximize Philips share only: no cost data is supplied for profit ranking. */
 data candidates;
  id=0;
  do cups=5,10,15; do price=59,79,99; do filter=-1,1; do grinder=-1,1;
   id+1;
   if not(cups=10 and price=79 and filter=-1 and grinder=-1) then output;
  end; end; end; end;
 run;
 proc sql; create table designs as select * from candidates,segments; quit;
 data segment_scenarios;
  set designs;
  array u{6} u1-u6; array p{6} p1-p6;
  u1=Krups+Cup5+Price59+FilterNo+GrinderNo;
  u2=Krups+Cup10+Price79+FilterNo+GrinderNo;
  u3=Cuisinart+Cup10+Price99+FilterNo+GrinderYes;
  u4=Cuisinart+Cup15+Price79+FilterNo+GrinderNo;
  u5=Philips+Cup10+Price79+FilterNo+GrinderNo;
  u6=Philips;
  if cups=5 then u6+Cup5; else if cups=10 then u6+Cup10; else u6+Cup15;
  if price=59 then u6+Price59; else if price=79 then u6+Price79; else u6+Price99;
  u6=u6+filter*FilterYes+grinder*GrinderYes;
  bm=max(of u1-u5); bd=0;
  do a=1 to 5; bd=bd+exp(u{a}-bm); end;
  baseline=exp(u5-bm)/bd;
  length strategy $7;
  do mode=1 to 2;
   if mode=1 then strategy='ADD'; else strategy='REPLACE';
   m=max(of u1-u6); den=0;
   do a=1 to 6;
    if mode=1 or a ne 5 then den=den+exp(u{a}-m);
   end;
   do a=1 to 6;
    if mode=2 and a=5 then p{a}=0; else p{a}=exp(u{a}-m)/den;
   end;
   total_philips=p5+p6; incremental=total_philips-baseline;
   own_loss=baseline-p5;
   output;
  end;
 run;
 proc sql;
  create table scenarios as select id,strategy,cups,price,filter,grinder,
   sum(weight*baseline) as baseline_philips format=percent8.2,
   sum(weight*p6) as new_product_share format=percent8.2,
   sum(weight*p5) as existing_philips_share format=percent8.2,
   sum(weight*total_philips) as total_philips_share format=percent8.2,
   sum(weight*incremental) as incremental_share format=percent8.2,
   sum(weight*own_loss) as existing_share_loss format=percent8.2,
   sum(weight*p1) as krups5_share format=percent8.2,
   sum(weight*p2) as krups10_share format=percent8.2,
   sum(weight*p3) as cuisinart10_share format=percent8.2,
   sum(weight*p4) as cuisinart15_share format=percent8.2
  from segment_scenarios group by id,strategy,cups,price,filter,grinder;
 quit;
 proc sort data=scenarios; by strategy descending total_philips_share; run;
 title 'Candidate designs ranked by simulated Philips share';
 proc print data=scenarios; run;
 proc export data=fit_runs outfile="&root/model_runs.csv" dbms=csv replace; run;
 proc export data=segments outfile="&root/segments.csv" dbms=csv replace; run;
 proc export data=scenarios outfile="&root/product_scenarios.csv" dbms=csv replace; run;
%mend; %finish;
ods html close;
title;
/* Review warnings, singular Hessians, gradients, tiny segments, and whether
   multiple starts repeat the best likelihood before accepting BIC selection.
   Rerun with more starts if maxima are not replicated. Share improvements are
   projections conditional on the case market, with no outside/no-buy option.
   Normal likelihood-ratio tests do not apply naively to mixture class counts. */


