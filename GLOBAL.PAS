unit global;

interface

const
  maxpolys      =  5;
  maxpolypoints = 20;

type
  lettertyp = array[1..maxpolys,1..4,1..3] of real;
  matrixtyp = array[1..4,1..4] of real;
  vektortyp = array[1..4] of real;
  vektortab = ^vektorrec;
  vektorrec = record
                vektor : vektortyp;
                next   : vektortab;
              end;
  planetyp  = array[1..maxpolypoints] of byte;
  planetab  = ^planerec;
  planerec  = record
                plane   : planetyp;
                normal  : vektortyp;
                mitte   : vektortyp;
                visible : boolean;
                farbe   : byte;
                next    : planetab;
              end;

const
  e : lettertyp =
    (
     ((-1,1.75,0),(-1,-1.75,0),(-0.5,-1.75,0),(-0.5,1.75,0)),
     ((-0.5,1.75,0),(-0.5,1.25,0),(1,1.25,0),(1,1.75,0)),
     ((-0.5,0.25,0),(-0.5,-0.25,0),(1,-0.25,0),(1,0.25,0)),
     ((-0.5,-1.25,0),(-0.5,-1.75,0),(1,-1.75,0),(1,-1.25,0)),
     ((0,0,0),(0,0,0),(0,0,0),(0,0,0))
    );
  l : lettertyp =
    (
      ((-1  , 1.75, 0),(-1  ,-1.75, 0),(-0.5,-1.75, 0),(-0.5, 1.75, 0)),
      ((-0.5,-1.25, 0),(-0.5,-1.75, 0),( 1,  -1.75, 0),( 1,  -1.25, 0)),
      ((0,0,0),(0,0,0),(0,0,0),(0,0,0)),
      ((0,0,0),(0,0,0),(0,0,0),(0,0,0)),
      ((0,0,0),(0,0,0),(0,0,0),(0,0,0))
    );
  o : lettertyp =
    (
      ((-0.5, 1.75, 0),(-1,   1.25, 0),( 1,   1.25, 0),( 0.5, 1.75, 0)),
      ((-1,   1.25, 0),(-1,  -1.25, 0),(-0.5,-1.25, 0),(-0.5, 1.25, 0)),
      ((-1,  -1.25, 0),(-0.5,-1.75, 0),( 0.5,-1.75, 0),( 1,  -1.25, 0)),
      (( 0.5, 1.25, 0),( 0.5,-1.25, 0),( 1,  -1.25, 0),( 1,   1.25, 0)),
      ((0,0,0),(0,0,0),(0,0,0),(0,0,0))
    );
  s : lettertyp =
    (
      (( 1,   1.75, 0),(-0.5, 1.75, 0),(-1,   1.25, 0),( 1,   1.25, 0)),
      ((-1,   1.25, 0),(-1,   0.25, 0),(-0.5, 0.25, 0),(-0.5, 1.25, 0)),
      ((-1,   0.25, 0),(-0.5,-0.25, 0),( 1,  -0.25, 0),( 0.5, 0.25, 0)),
      (( 0.5,-0.25, 0),( 0.5,-1.25, 0),( 1,  -1.25, 0),( 1,  -0.25, 0)),
      ((-1,  -1.25, 0),(-1,  -1.75, 0),( 0.5,-1.75, 0),( 1,  -1.25, 0))
    );

var
  nofpoints,
  nofpolys,
  polypoints  : word;
  neu_vek,
  anfang_vek,
  aktuell_vek : vektortab;
  neu_pl,
  anfang_pl,
  aktuell_pl  : planetab;
  mittelpunkt : vektortyp;

Procedure Error(Err : Byte;S : String);

implementation

Procedure Error(Err : Byte;S : String);

Begin
  Writeln;
  Case Err of
    1 : Writeln('File : ',S,' not found!');
    2 : Writeln(S, ' isn''t a 3d file!');
    3 : Writeln('Error in line :',S);
    4 : Writeln('No file was indicated');
  End;
  Writeln;
  Halt(Err);
end;

end.