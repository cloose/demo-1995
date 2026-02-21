unit matrix;

interface

uses global;


PROCEDURE FillMatrix      (VAR matrix    : MATRIXTYP);
PROCEDURE FillVektor      (VAR vektor    : VEKTORTYP);
PROCEDURE AddMatrix       (VAR ergebnis  : MATRIXTYP;
                               matrix1, 
                               matrix2   : MATRIXTYP);
PROCEDURE MatrixMalKonst  (VAR ergebnis  : MATRIXTYP;
                               matrix1   : MATRIXTYP;
                               konstante : REAL);
PROCEDURE MatrixMalMatrix (VAR ergebnis  : MATRIXTYP;
                               matrix1, 
                               matrix2   : MATRIXTYP);
PROCEDURE MatrixMalVektor (VAR ergebnis  : VEKTORTYP;
                               vektor    : VEKTORTYP;
                               matrix    : MATRIXTYP);

implementation

VAR
  hilfe,
  zeile,
  spalte : BYTE;


PROCEDURE FillMatrix (VAR matrix    : MATRIXTYP);

BEGIN
  FOR zeile:=1 TO 4 DO
    FOR spalte:=1 TO 4 DO
      matrix[zeile,spalte]:=0;
END;


PROCEDURE FillVektor (VAR vektor    : VEKTORTYP);

BEGIN
  FOR zeile:=1 TO 4 DO
    vektor[zeile]:=0;
END;

PROCEDURE AddMatrix (VAR ergebnis  : MATRIXTYP;
                         matrix1, 
                         matrix2   : MATRIXTYP);

var
  temp:real;

BEGIN
  FOR zeile:=1 TO 4 DO
    FOR spalte:=1 TO 4 DO
    begin
        temp:=matrix1[zeile,spalte]+matrix2[zeile,spalte];
        ergebnis[zeile,spalte]:=temp;
    end;
END;


PROCEDURE MatrixMalKonst (VAR ergebnis  : MATRIXTYP;
                              matrix1   : MATRIXTYP;
                              konstante : REAL);

BEGIN
  FOR zeile:=1 TO 4 DO
    FOR spalte:=1 TO 4 DO
      ergebnis[zeile,spalte]:=matrix1[zeile,spalte]*
                                      konstante;
END;


PROCEDURE MatrixMalMatrix (VAR ergebnis  : MATRIXTYP;
                               matrix1, 
                               matrix2   : MATRIXTYP);

BEGIN
    FOR zeile:=1 TO 4 DO
      FOR spalte:=1 TO 4 DO
      BEGIN
        ergebnis[zeile,spalte]:=0;
        FOR hilfe:=1 TO 4 DO
          ergebnis[zeile,spalte]:=ergebnis[zeile,spalte]+
                                          matrix1[hilfe,spalte]*
                                          matrix2[zeile,hilfe];
      END;
END;


PROCEDURE MatrixMalVektor (VAR ergebnis  : VEKTORTYP;
                               vektor    : VEKTORTYP;
                               matrix    : MATRIXTYP);
BEGIN
    FOR zeile:=1 TO 4 DO
    BEGIN
        ergebnis[zeile]:=0;
        FOR spalte:=1 TO 4 DO
          ergebnis[zeile]:=ergebnis[zeile]+
                                  matrix[zeile,spalte]*
                                  vektor[spalte];
    END;
END;    

end.
