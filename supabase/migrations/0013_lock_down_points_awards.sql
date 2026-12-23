-- Keep points issuance server-side: clients may purchase, but cannot mint points.
revoke execute on function public.award_study_points(integer,text,text) from authenticated,anon,public;
