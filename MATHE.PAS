unit mathe;

interface

var
  ctab : array[-360..360] of real;
  stab : array[-360..360] of real;

procedure initialize;
function sinus(x:integer):real;
function cosinus(x:integer):real;
function acos(x:real):real;

implementation

var
  pi2  : real;

function acos(x:real):real;

begin
  if x=-1.0 then
    acos:=180
  else
    if x=0.0 then
      acos:=90
    else
      if x=1.0 then
        acos:=0
      else
        if abs(x)<=1 then
          acos:=arctan(sqrt((1-x)/(1+x)))*pi2;
end;

Function cosinus(x:integer):real;

begin
 cosinus:=ctab[x];
end;

Function sinus(x:integer):real;

begin
 sinus:=stab[x];
end;

Procedure Initialize;

var
  i:integer;

begin
  pi2:=360/pi;
  for i:=-360 to 360 do
    ctab[i]:=cos(i*PI/180);  
  for i:=-360 to 360 do
    stab[i]:=sin(i*PI/180);
end;

begin
    initialize;
end.
