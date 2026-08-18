/* jenner-check bundle: t003_love_none_lines
   Source: love.sas (the %love macro, unmodified) + run_love_example.sas
   (the published-data caller, sortchoice=original so table itself is used
   directly -- see table_original below). Inlined here so the bundle is
   self-contained; the %include of love.sas and the working_directory path
   are the only things adapted for a portable, non-interactive run — see
   meta.json. */

options mprint mlogic;

%macro love(working_directory, sortchoice, method, threshold=.1, horizontal=bands);
	%let gpath="&working_directory"; %let path=&working_directory; %let dpi=300;
	%if &method = w or &method = W %then %let method = Weighted; %else %if &method = m or &method = M %then %let method = Matched;
	%if &horizontal = bands %then %let horizontal2 = colorbands=even colorbandsattrs=(color=black transparency=0.95);
	%else %if &horizontal = lines %then %let horizontal2 = grid;
	%else %if &horizontal =  %then %let horizontal2 = ;
	data _null_; call symputx('timestamp', put(datetime(), B8601DT.)); run;
	ods graphics / reset noborder imagename="love_&sortchoice._&method._&threshold._&horizontal._&timestamp"; ods html close; ods listing gpath=&gpath image_dpi=&dpi;

	data table_original; set table; abscrude = abs(crude); abspost = abs(post); maxabs10 = max(abspost,abscrude)*10; ulimit = ceil(maxabs10)/10; llimit = ulimit*(-1); run;
	proc sql noprint; select min(llimit) into :lowerbound from table_original; select max(ulimit) into :upperbound from table_original;	quit;
	proc sort data=table_original out=table_sorted; by descending crude; run;

	%if &method = n or &method = N or method = none %then %do;
		%if &threshold ne 0 %then %do;
			proc sgplot data=table_&sortchoice noborder;
				refline -&threshold &threshold / name="reflines" legendlabel = "Thresholds" axis=x lineattrs=(pattern=dot color=black);
				refline 0 / axis=x lineattrs=(color=black);
				scatter y=covariate x=crude / name="scatter1" legendlabel="Crude data" markerattrs=(symbol=diamond color=black) markeroutlineattrs=(color=black thickness=2);
				yaxistable covariate / location=outside position=left valuejustify=left valueattrs=(size=7) nolabel labelattrs=(size=8);
				xaxis min=&lowerbound max=&upperbound values=(&lowerbound to &upperbound by .2) label='Standardized mean difference' ;
				yaxis &horizontal2 fitpolicy=none valueattrs=(size=7) reverse display=none;
				keylegend "scatter1" "scatter2" "reflines" / location=inside position=bottomright outerpad=15 opaque down=3;
				run;
			%end;
		%else %if &threshold = 0 %then %do;
			proc sgplot data=table_&sortchoice noborder;
				refline 0 / axis=x lineattrs=(color=black);
				scatter y=covariate x=crude / name="scatter1" legendlabel="Crude data" markerattrs=(symbol=diamond color=black) markeroutlineattrs=(color=black thickness=2);
				yaxistable covariate / location=outside position=left valuejustify=left valueattrs=(size=7) nolabel labelattrs=(size=8);
				xaxis min=&lowerbound max=&upperbound values=(&lowerbound to &upperbound by .2) label='Standardized mean difference' ;
				yaxis &horizontal fitpolicy=none valueattrs=(size=7) reverse display=none;
				keylegend "scatter1" "scatter2" / location=inside position=bottomright outerpad=15 opaque down=3;
				run;
			%end;
		%end;
	 %else %if &method = w or &method = W or &method = Weighted or &method = m or &method = M or &method = Matched %then %do;
		%if &threshold ne 0 %then %do;
			proc sgplot data=table_&sortchoice noborder;
				refline -&threshold &threshold / name="reflines" legendlabel = "Thresholds" axis=x lineattrs=(pattern=dot color=black);
				refline 0 / axis=x lineattrs=(color=black);
				scatter y=covariate x=crude / name="scatter1" legendlabel="Crude" markerattrs=(symbol=diamond color=black) markeroutlineattrs=(color=black thickness=2);
				scatter y=covariate x=post / name="scatter2" legendlabel="&method" markerattrs=(symbol=circlefilled color=black);
				yaxistable covariate / location=outside position=left valuejustify=left valueattrs=(size=7) nolabel labelattrs=(size=8);
				xaxis min=&lowerbound max=&upperbound values=(&lowerbound to &upperbound by .2) label='Standardized mean difference' ;
				yaxis &horizontal2 fitpolicy=none valueattrs=(size=7) reverse display=none;
				keylegend "scatter1" "scatter2" "reflines" / location=inside position=bottomright outerpad=15 opaque down=3;
				run;
			%end;
		%else %if &threshold = 0 %then %do;
			proc sgplot data=table_&sortchoice noborder;
				refline 0 / axis=x lineattrs=(color=black);
				scatter y=covariate x=crude / name="scatter1" legendlabel="Crude" markerattrs=(symbol=diamond color=black) markeroutlineattrs=(color=black thickness=2);
				scatter y=covariate x=post / name="scatter2" legendlabel="&method" markerattrs=(symbol=circlefilled color=black);
				yaxistable covariate / location=outside position=left valuejustify=left valueattrs=(size=7) nolabel labelattrs=(size=8);
				xaxis min=&lowerbound max=&upperbound values=(&lowerbound to &upperbound by .2) label='Standardized mean difference' ;
				yaxis &horizontal fitpolicy=none valueattrs=(size=7) reverse display=none;
				keylegend "scatter1" "scatter2" / location=inside position=bottomright outerpad=15 opaque down=3;
				run;
			%end;
		%end;
%mend;

/* Caller: adapted from run_love_example.sas. Data is the published
   standardized-mean-difference table from Mitchell AP, Kinlaw AC,
   Peacock-Hinton S, Dusetzina SB, Sanoff HK, Lund JL. Use of High-Cost
   Cancer Treatments in Academic and Nonacademic Practice. Oncologist.
   2019:theoncologist.2019-0338. doi:10.1634/theoncologist.2019-0338
   (aggregate published data, not individual-level records). */
data table;
input covariate $ 1-25 crude 27-32 post 34-39;
cards;
Female gender             0.007  0.065
Age                       0.112  -0.03
Nonwhite race             0.197  -0.088
Poverty prevalence        0.289  -0.015
Year of diagnosis         -0.394 -0.011
Type of insurance         -0.286 -0.055
Cancer type               0.199  0.067
Outpatient treatment      0.744  0.07
No. of contraindications  0.066  0.023
Recent surgery            0.092  -0.002
Gastrointestinal bleed    -0.066 -0.062
Brain metastasis          -0.056 -0.078
No. of frailty indicators 0.179  0.112
;run;

/* Original-order, crude-only figure (method=n: no matching/weighting was
   done) using eye-guide lines instead of bands. Not one of the three
   example calls shipped in run_love_example.sas (those are all method=w/m)
   -- built from the parameter set the README documents for method=n, to
   exercise the macro's single-scatter-series code path. */
%love(working_directory = .,
	  sortchoice = original,
	  method = n,
	  horizontal = lines);
