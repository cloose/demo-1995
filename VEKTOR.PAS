unit vektor;

interface

USES
  mathe,global,matrix;

PROCEDURE TransMatrix (VAR ergebnis : MATRIXTYP;
                           tx,ty,tz : REAL);
PROCEDURE SkalaMatrix (VAR ergebnis : MATRIXTYP;
                           sx,sy,sz : REAL);
PROCEDURE RotaMatrix  (VAR ergebnis : MATRIXTYP;
                           yaw,
                           roll,
                           pitch    : integer);

implementation

PROCEDURE TransMatrix (VAR ergebnis : MATRIXTYP;
                           tx,ty,tz : REAL);

{ Ergebnis :
    1       0       0       Tx
    0       1       0       Ty
    0       0       1       Tz
    0       0       0        1 
                               }

BEGIN
  FillMatrix(ergebnis);
  ergebnis[1,1]:=1;
  ergebnis[1,4]:=tx;
  ergebnis[2,2]:=1;
  ergebnis[2,4]:=ty;
  ergebnis[3,3]:=1;
  ergebnis[3,4]:=tz;
  ergebnis[4,4]:=1;
END;


PROCEDURE SkalaMatrix (VAR ergebnis : MATRIXTYP;
                           sx,sy,sz : REAL);

{ Ergebnis :
    Sx      0       0       0
    0       Sy      0       0
    0       0       Sz      0
    0       0       0       1 
                               }

BEGIN
  FillMatrix(ergebnis);
  ergebnis[1,1]:=sx;
  ergebnis[2,2]:=sy;
  ergebnis[3,3]:=sz;
  ergebnis[4,4]:=1;
END;

PROCEDURE RotaMatrix  (VAR ergebnis : MATRIXTYP;
                           yaw,
                           roll,
                           pitch    : integer);

BEGIN
  FillMatrix(ergebnis);
  ergebnis[1,1]:=cosinus(yaw)*cosinus(pitch)+sinus(yaw)*sinus(roll)*sinus(pitch);
  ergebnis[1,2]:=cosinus(roll)*sinus(pitch);
  ergebnis[1,3]:=-cosinus(pitch)*sinus(yaw)+cosinus(yaw)*sinus(roll)*sinus(pitch);
  ergebnis[2,1]:=-cosinus(yaw)*sinus(pitch)+cosinus(pitch)*sinus(yaw)*sinus(roll);
  ergebnis[2,2]:=cosinus(roll)*cosinus(pitch);
  ergebnis[2,3]:=sinus(yaw)*sinus(pitch)+cosinus(yaw)*cosinus(pitch)*sinus(roll);
  ergebnis[3,1]:=cosinus(roll)*sinus(yaw);
  ergebnis[3,2]:=-sinus(roll);
  ergebnis[3,3]:=cosinus(yaw)*cosinus(roll);
  ergebnis[4,4]:=1;
END;

end.