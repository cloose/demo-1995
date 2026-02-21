{ Programm: DEMO.PAS v1.1
  Funktion: 2D- UND 3D-ANIMATIONEN
  Sprache : TURBO PASCAL 7.0
  Autor   : CHRISTIAN LOOSE 1995 }

program demo;

USES
  crt,mathe,global,matrix,vektor;

CONST
  dist                          = 2;                { Distanz des Betrachters
                                                      zum Bildschirm }
  vp      : vektortyp           = (0,0,-dist,1);    { Betrachter-Vektor }
  VGA                           = $A000;            { VGA-Segment Adresse }
  ratio                         =    15;            { Größen-Anpassung }
  ymin    : word                =     0;
  ymax    : word                =   199;
  xmin    : word                =     0;
  xmax    : word                =   319;
  starCol : Array[0..2] of Byte = (8, 7, 15);       { Farben der Sterne }

Type
  StarRec = Record
              x : Integer;
              y : Integer;
              d : Integer;  { Tiefe }
            end;
  Point = Record
            x,y,z:real;                { Record für die Punkte der }
          End;                         { Buchstaben }
  Virtual = Array [1..64000] of byte;  { The Größe des Virtuellen Schirms }
  VirtPtr = ^Virtual;                  { Pointer des Virtuellen Schirm }


VAR
  ch         : char;
  i,j        : word;
  x,y        : array [1..8] of integer;
  Vaddr      : word;
  Lines      : Array [1..maxpolys,1..4] of Point;  { Speicher für die
                                                     Buchstaben }
  Translated : Array [1..maxpolys,1..4] of Point;  { Das fertig rotierte 
                                                     Objekt }
  Xoff,Yoff,
  Zoff       : Integer;                     { Variablen für die Bewegung
                                              der Objekte }
  Virscr     : VirtPtr;                     { Zeiger auf den Virtuellen 
                                              Schirm }
  xdeg,ydeg,
  zdeg       : integer;
  temp_vek   : vektortab;
  temp_pl    : planetab;
  stars      : Array[0..31] of StarRec;   { Speichert die Position der Sterne }
  xinc,yinc  : Integer;

{******************** Prozeduren ********************}

Procedure InitStars;

{ Initialisiert den Sternenhimmel }

Var
  i : integer;

begin
  For i := 0 to 31 do
  With stars[i] do
  begin
    x := random(320);
    y := random(200);
    d := random(3);
  end;
end;

{___________________________________________________________________________________}

Procedure SetMCGA; assembler;

{ Versetzt die Grafikkarte in den 320x200x256 Modus }

asm
  mov  ax,0013h
  int  10h
end;

{___________________________________________________________________________________}

Procedure SetText; assembler;

{ Und zurück zum Textmodus }

asm
  mov  ax,0003h
  int  10h
end;

{___________________________________________________________________________________}

Procedure Cls (Where:word;Col : Byte); assembler;

{ Löscht den Bildschirm in einer bestimmten Farbe }

asm
  push    es
  mov     cx, 32000;
  mov     es, [where]
  xor     di,di
  mov     al,[col]
  mov     ah,al
  rep     stosw
  pop     es
End;

{___________________________________________________________________________________}

Procedure SetUpVirtual;

{ Erstellt den Virtuellen Bildschirm im Speicher }

BEGIN
  GetMem (VirScr,64000);
  vaddr := seg (virscr^);
END;

{___________________________________________________________________________________}

Procedure ShutDown;

{ Löscht den Virtuellen Bildschirm aus dem Speicher }

BEGIN
  FreeMem (VirScr,64000);
END;

{___________________________________________________________________________________}

procedure flip(source,dest:Word); assembler;

{ Kopiert den gesamten Speicher von "source" nach "destination" }

asm
  push    ds
  mov     ax, [Dest]
  mov     es, ax
  mov     ax, [Source]
  mov     ds, ax
  xor     si, si
  xor     di, di
  mov     cx, 32000
  rep     movsw
  pop     ds
end;

{___________________________________________________________________________________}

Procedure Pal(Col,R,G,B : Byte); assembler;

  { Ändert die Rot-, Grün- und Blau-Werte einer Farbe }

asm
  mov    dx,3c8h
  mov    al,[col]
  out    dx,al
  inc    dx
  mov    al,[r]
  out    dx,al
  mov    al,[g]
  out    dx,al
  mov    al,[b]
  out    dx,al
end;

{___________________________________________________________________________________}

Procedure Hline (x1,x2,y:word;col:byte;where:word); assembler;

  { Zeichnet eine horizontale Linie fom x1 bis x2 auf Linie y in der Farbe col }

asm
  mov     ax,where
  mov     es,ax
  mov     ax,y
  mov     di,ax
  shl     ax,8
  shl     di,6
  add     di,ax
  add     di,x1
  mov     al,col
  mov     ah,al
  mov     cx,x2
  sub     cx,x1
  shr     cx,1
  jnc     @start
  stosb
@Start :
  rep     stosw
end;

{___________________________________________________________________________________}

Procedure DrawPoly (x1,y1,x2,y2,x3,y3,x4,y4:integer;color:byte;where:word);

  { Zeichnet ein Polygon mit den 4 Punkten x1,y1 ... x4,y4 in der Farbe col }

var
  x:integer;
  mny,mxy:integer;
  mnx,mxx,yc:integer;
  mul1,div1,
  mul2,div2,
  mul3,div3,
  mul4,div4:integer;

begin
  mny:=y1; mxy:=y1;
  if y2<mny then mny:=y2;
  if y2>mxy then mxy:=y2;
  if y3<mny then mny:=y3;
  if y3>mxy then mxy:=y3;      { Sucht kleinstes und größtes y }
  if y4<mny then mny:=y4;
  if y4>mxy then mxy:=y4;

  if mny<0 then mny:=0;
  if mxy>199 then mxy:=199;
  if mny>199 then exit;
  if mxy<0 then exit;           { Vertikale Bereichsprüfung }

  mul1:=x1-x4; div1:=y1-y4;
  mul2:=x2-x1; div2:=y2-y1;
  mul3:=x3-x2; div3:=y3-y2;
  mul4:=x4-x3; div4:=y4-y3;

  for yc:=mny to mxy do
    begin
      mnx:=320; 
      mxx:=-1;
      if (y4>=yc) or (y1>=yc) then
        if (y4<=yc) or (y1<=yc) then
          if not (y4=y1) then
            begin
              x:=(yc-y4)*mul1 div div1+x4;
              if x<mnx then 
                mnx:=x;
              if x>mxx then 
                mxx:=x;
            end;
      if (y1>=yc) or (y2>=yc) then
        if (y1<=yc) or (y2<=yc) then
          if not (y1=y2) then
            begin
              x:=(yc-y1)*mul2 div div2+x1;
              if x<mnx then
                mnx:=x;
              if x>mxx then
                mxx:=x;
            end;
      if (y2>=yc) or (y3>=yc) then
        if (y2<=yc) or (y3<=yc) then
          if not (y2=y3) then
            begin
              x:=(yc-y2)*mul3 div div3+x2;
              if x<mnx then
                mnx:=x;
              if x>mxx then
                mxx:=x;
            end;
      if (y3>=yc) or (y4>=yc) then
        if (y3<=yc) or (y4<=yc) then
          if not (y3=y4) then
            begin
              x:=(yc-y3)*mul4 div div4+x3;
              if x<mnx then
                mnx:=x;
              if x>mxx then
                mxx:=x;
            end;
      if mnx<0 then
        mnx:=0;
      if mxx>319 then
        mxx:=319;             { Bereichsprüfung für die horizontale Linie }   
      if mnx<=mxx then
        hline (mnx,mxx,yc,color,where);      { Zeichnet die horizontale Linie }
    end;
end;

{___________________________________________________________________________________}

Procedure Putpixel (X,Y : Integer; Col : Byte; where:word); assembler;

  { Schreibt einen Pixel direkt in den Speicher }

Asm
  mov      ax,[where]
  mov      es,ax
  mov      bx,[X]
  mov      dx,[Y]
  mov      di,bx
  mov      bx, dx                 { bx = dx}
  shl      dx, 8
  shl      bx, 6
  add      dx, bx                 { dx = dx + bx (ie y*320) }
  add      di, dx                 { endgültiger Platz}
  mov      al, [Col]
  stosb
end;

{___________________________________________________________________________________}

Procedure RotatePoints (X,Y,Z:Integer);
  { Prozedur, die die Punkte der Buchstaben dreht }

VAR loop1,loop2:integer;
    temp:point;

BEGIN
  For loop1:=1 to maxpolys do BEGIN
    For loop2:=1 to 4 do BEGIN
      temp.x:=lines[loop1,loop2].x;
      temp.y:=ctab[x]*lines[loop1,loop2].y - stab[x]*lines[loop1,loop2].z;
      temp.z:=stab[x]*lines[loop1,loop2].y + ctab[x]*lines[loop1,loop2].z;

      translated[loop1,loop2]:=temp;

      If y >0 then BEGIN
        temp.x:=ctab[y]*translated[loop1,loop2].x - stab[y]*translated[loop1,loop2].y;
        temp.y:=stab[y]*translated[loop1,loop2].x + ctab[y]*translated[loop1,loop2].y;
        temp.z:=translated[loop1,loop2].z;
        translated[loop1,loop2]:=temp;
      END;

      If z >0 then BEGIN
        temp.x:=ctab[z]*translated[loop1,loop2].x + stab[z]*translated[loop1,loop2].z;
        temp.y:=translated[loop1,loop2].y;
        temp.z:= -stab[z]*translated[loop1,loop2].x + ctab[z]*translated[loop1,loop2].z;
        translated[loop1,loop2]:=temp;
      END;
    END;
  END;
END;
      
{___________________________________________________________________________________}

Procedure DrawPoints;

  { Zeichnet das veränderte Objekt in den Virtuellen Speicher }

VAR loop1:Integer;
    nx,ny,nx2,ny2,nx3,ny3,nx4,ny4:integer;
    temp:integer;

BEGIN
  For loop1:=1 to maxpolys do BEGIN
    If (translated[loop1,1].z+zoff<0) and (translated[loop1,2].z+zoff<0) and
       (translated[loop1,3].z+zoff<0) and (translated[loop1,4].z+zoff<0) then BEGIN
      temp:=round(translated[loop1,1].z+zoff);
      nx :=round (2000*translated[loop1,1].X) div -temp+xoff;
      ny :=yoff-round(2000*translated[loop1,1].Y) div -temp;
      temp:=round (translated[loop1,2].z+zoff);
      nx2:=round (2000*translated[loop1,2].X) div -temp+xoff;
      ny2:=yoff-round(2000*translated[loop1,2].Y) div -temp;
      temp:=round (translated[loop1,3].z+zoff);
      nx3:=round (2000*translated[loop1,3].X) div -temp+xoff;
      ny3:=yoff-round(2000*translated[loop1,3].Y) div -temp;
      temp:=round (translated[loop1,4].z+zoff);
      nx4:=round (2000*translated[loop1,4].X) div -temp+xoff;
      ny4:=yoff-round(2000*translated[loop1,4].Y) div -temp;
      drawpoly (nx,ny,nx2,ny2,nx3,ny3,nx4,ny4,13,vaddr);
    END;
  END;
END;

{___________________________________________________________________________________}

Procedure MoveStars;

{ Bewegt die Sterne }

Var
  i : Integer;

begin
  For i := 0 to 31 do
  With stars[i] do
  begin
    putpixel(x,y,0,vga);
    x := x + xinc * (d + 1);
    if (x < 0) then
      x := x + xmax;
    if (x > xMax) then
      x := x - xmax;
    y := y + yinc * (d + 1);
    if (y < 0) then
      y := y + ymax;
    if (y > yMax) then
      y := y - yMax;
    PutPixel(x, y, starCol[d],vga);
  end;
end;

{___________________________________________________________________________________}

Procedure MoveAround;

  { Bewegt die Buchstaben }

VAR deg,loop1,loop2:integer;
    ch:char;

  Procedure Whizz (sub:boolean);
  VAR loop1:integer;
  BEGIN
    For loop1:=-64 to -5 do BEGIN
      zoff:=loop1*8;
      if sub then xoff:=xoff-7 else xoff:=xoff+7;
      RotatePoints (deg,deg,deg);
      DrawPoints;
      flip (vaddr,vga);
      Cls (vaddr,0);
      deg:=(deg+5) mod 360;
    END;
  END;

  Procedure Whizz2 (chl:byte);
  VAR loop1:integer;
  BEGIN
    rotatepoints(0,0,chl);
    drawpoints;
  END;

BEGIN
  deg:=0;
  ch:=#0;
  Yoff:=100;
  Xoff:=350;
  Cls (vaddr,0);
  For loop1:=1 to maxpolys do
    For loop2:=1 to 4 do BEGIN
      Lines [loop1,loop2].x:=l [loop1,loop2,1];
      Lines [loop1,loop2].y:=l [loop1,loop2,2];
      Lines [loop1,loop2].z:=l [loop1,loop2,3];
    end;
  Whizz (TRUE);

  For loop1:=1 to maxpolys do
    For loop2:=1 to 4 do BEGIN
      Lines [loop1,loop2].x:=o [loop1,loop2,1];
      Lines [loop1,loop2].y:=o [loop1,loop2,2];
      Lines [loop1,loop2].z:=o [loop1,loop2,3];
    end;
  Whizz (FALSE);

  For loop1:=1 to maxpolys do
    For loop2:=1 to 4 do BEGIN
      Lines [loop1,loop2].x:=o [loop1,loop2,1];
      Lines [loop1,loop2].y:=o [loop1,loop2,2];
      Lines [loop1,loop2].z:=o [loop1,loop2,3];
    end;
  Whizz (TRUE);

  For loop1:=1 to maxpolys do
    For loop2:=1 to 4 do BEGIN
      Lines [loop1,loop2].x:=s [loop1,loop2,1];
      Lines [loop1,loop2].y:=s [loop1,loop2,2];
      Lines [loop1,loop2].z:=s [loop1,loop2,3];
    end;
  Whizz (FALSE);

  For loop1:=1 to maxpolys do
    For loop2:=1 to 4 do BEGIN
      Lines [loop1,loop2].x:=e [loop1,loop2,1];
      Lines [loop1,loop2].y:=e [loop1,loop2,2];
      Lines [loop1,loop2].z:=e [loop1,loop2,3];
    end;
  Whizz (TRUE);

  cls (vaddr,0);
  cls (vga,0);

  zoff:=-100;
  xinc:=1;
  yinc:=0;
  initstars;
  for i:=1 to 90 do
  begin
    xoff:=60;
    For loop1:=1 to maxpolys do
      For loop2:=1 to 4 do BEGIN
        Lines [loop1,loop2].x:=l [loop1,loop2,1];
        Lines [loop1,loop2].y:=l [loop1,loop2,2];
        Lines [loop1,loop2].z:=l [loop1,loop2,3];
      END;
    Whizz2 (i);

  xoff:=110;
  For loop1:=1 to maxpolys do
    For loop2:=1 to 4 do BEGIN
      Lines [loop1,loop2].x:=o [loop1,loop2,1];
      Lines [loop1,loop2].y:=o [loop1,loop2,2];
      Lines [loop1,loop2].z:=o [loop1,loop2,3];
    END;
  Whizz2 (i);
  xoff:=160;
  For loop1:=1 to maxpolys do
    For loop2:=1 to 4 do BEGIN
      Lines [loop1,loop2].x:=o [loop1,loop2,1];
      Lines [loop1,loop2].y:=o [loop1,loop2,2];
      Lines [loop1,loop2].z:=o [loop1,loop2,3];
    END;
  Whizz2 (i);
  xoff:=210;
  For loop1:=1 to maxpolys do
    For loop2:=1 to 4 do BEGIN
      Lines [loop1,loop2].x:=s [loop1,loop2,1];
      Lines [loop1,loop2].y:=s [loop1,loop2,2];
      Lines [loop1,loop2].z:=s [loop1,loop2,3];
    END;
  Whizz2 (i);
  xoff:=260;
  For loop1:=1 to maxpolys do
    For loop2:=1 to 4 do BEGIN
      Lines [loop1,loop2].x:=e [loop1,loop2,1];
      Lines [loop1,loop2].y:=e [loop1,loop2,2];
      Lines [loop1,loop2].z:=e [loop1,loop2,3];
    END;
  Whizz2 (i);
  MoveStars;
  flip (vaddr,vga);
  cls(vaddr,0);
  end;
  cls (vga,0);
END;

{___________________________________________________________________________________}

procedure loadfile(name : string);

 { Lädt die Objekt-Datei "name" }

var
  f : text;
  s,s1 : string;
  comma : integer;
  linenum :word;

begin
  anfang_vek:=nil;
  aktuell_vek:=nil;
  anfang_pl:=nil;
  aktuell_pl:=nil;
  Assign(F,Name);
  {$I-}
  Reset(f);
  {$I+}
  If IoResult<>0 then Error(1,Name);
  Readln(F,S);
  If S<>'; 3D-Objektdatei' then Error(2,Name);
  while (s[1]=';') or (s='') do
    readln(f,s);
  linenum:=1;
  val(s,nofpoints,comma);
  If Comma<>0 then
  Begin
    Close(F);
    Str(LineNum:4,S);
    Error(3,S);
  end;
  readln(f,s);
  inc(linenum);
  val(s,nofpolys,comma);
  If Comma<>0 then
  Begin
    Close(F);
    Str(LineNum:4,S);
    Error(3,S);
  end;
  readln(f,s);
  inc(linenum);
  val(s,polypoints,comma);
  If Comma<>0 then
  Begin
    Close(F);
    Str(LineNum:4,S);
    Error(3,S);
  end;
  readln(f,s);
  while Pos(' ',S)<>0 do
    Delete(S,Pos(' ',S),1);
  inc(linenum);
  for i:=1 to 4 do
  begin
    comma:=pos(',',s);
    If Comma=0 then
    Begin
      Close(F);
      Str(LineNum:4,S);
      Error(3,S);
    End;
    S1:=Copy(S,1,Comma-1);
    Delete(S,1,Comma);
    Val(S1,mittelpunkt[i],Comma);
    If Comma<>0 then
    Begin
      Close(F);
      Str(LineNum:4,S);
      Error(3,S);
    End;
  end;
  readln(f,s);
  If S<>'; Vektor-Tabelle' then Error(3,'4');
  while (not eof(f)) and (s<>';Ebenen-Tabelle') do
  begin
    inc(linenum);
    readln(f,s);
    while Pos(' ',S)<>0 do
      Delete(S,Pos(' ',S),1);
    If (S<>'') and (S[1]<>';') then
    begin
      new(neu_vek);
      for i:=1 to 4 do
      begin
        comma:=pos(',',s);
        If Comma=0 then
        Begin
          Close(F);
          Str(LineNum:4,S);
          Error(3,S);
        End;
        S1:=Copy(S,1,Comma-1);
        Delete(S,1,Comma);
        Val(S1,neu_vek^.vektor[i],Comma);
        If Comma<>0 then
        Begin
          Close(F);
          Str(LineNum:4,S);
          Error(3,S);
        End;
      end;
      neu_vek^.next:=nil;
      If anfang_vek=nil then
      begin
        anfang_vek:=neu_vek;
        aktuell_vek:=anfang_vek;
      end
      else
      begin
        aktuell_vek^.next:=neu_vek;
        aktuell_vek:=neu_vek;
      end;
    end;
  end;
  while not eof(f) do
  begin
    inc(linenum);
    readln(f,s);
    while Pos(' ',S)<>0 do
      Delete(S,Pos(' ',S),1);
    If (S<>'') and (S[1]<>';') then
    begin
      new(neu_pl);
      for i:=1 to polypoints do
      begin
        comma:=pos(',',s);
        If Comma=0 then
        Begin
          Close(F);
          Str(LineNum:4,S);
          Error(3,S);
        End;
        S1:=Copy(S,1,Comma-1);
        Delete(S,1,Comma);
        Val(S1,neu_pl^.plane[i],Comma);
        If Comma<>0 then Begin
          Close(F);
          Str(LineNum:4,S);
          Error(3,S);
        End;
      end;
      neu_pl^.visible:=true;
      neu_pl^.next:=nil;
      inc(linenum);
      readln(f,s);
      for i:=1 to 4 do
      begin
        comma:=pos(',',s);
        If Comma=0 then
        Begin
          Close(F);
          Str(LineNum:4,S);
          Error(3,S);
        End;
        S1:=Copy(S,1,Comma-1);
        Delete(S,1,Comma);
        Val(S1,neu_pl^.mitte[i],Comma);
        If Comma<>0 then Begin
          Close(F);
          Str(LineNum:4,S);
          Error(3,S);
        End;
      end;
      if anfang_pl=nil then
      begin
        anfang_pl:=neu_pl;
        aktuell_pl:=anfang_pl;
      end
      else
      begin
        aktuell_pl^.next:=neu_pl;
        aktuell_pl:=neu_pl;
      end;
    end;
  end;
  close(f);
end;

{___________________________________________________________________________________}

procedure kopieretabs;

 { Erstellt eine Sicherheitskopie der geladenen Werte }

var
  help : vektortab;
  help2:planetab;

begin
  temp_vek:=nil;
  new(neu_vek);
  aktuell_vek:=anfang_vek^.next;
  for i:=1 to 4 do
    neu_vek^.vektor[i]:=anfang_vek^.vektor[i];
  neu_vek^.next:=nil;
  temp_vek:=neu_vek;
    help:=temp_vek;
    for i:=2 to nofpoints do
    begin
      new(neu_vek);
      for j:=1 to 4 do
        neu_vek^.vektor:=aktuell_vek^.vektor;
      neu_vek^.next:=nil;
      help^.next:=neu_vek;
      help:=neu_vek;
      aktuell_vek:=aktuell_vek^.next;
    end;
    aktuell_vek:=temp_vek;
    temp_pl:=nil;
    new(neu_pl);
    aktuell_pl:=anfang_pl^.next;
    for i:=1 to polypoints do
        neu_pl^.plane[i]:=anfang_pl^.plane[i];
    neu_pl^.mitte:=anfang_pl^.mitte;
    neu_pl^.next:=nil;
    neu_pl^.visible:=true;
    temp_pl:=neu_pl;
    help2:=temp_pl;
    for i:=2 to nofpolys do
    begin
      new(neu_pl);
      for j:=1 to polypoints do
        neu_pl^.plane:=aktuell_pl^.plane;
      neu_pl^.mitte:=aktuell_pl^.mitte;
      neu_pl^.next:=nil;
      neu_pl^.visible:=true;
      help2^.next:=neu_pl;
      help2:=neu_pl;
      aktuell_pl:=aktuell_pl^.next;
    end;
    aktuell_pl:=temp_pl;
end;

{___________________________________________________________________________________}

procedure install_normals;

 { Berechnet die Normal-Vektoren }

var
  k     : word;
  z1,
  z2    : vektortab;

begin
  aktuell_pl:=temp_pl;
  for i:=1 to nofpolys do
  begin
    with aktuell_pl^ do
    begin
      fillvektor(normal);
      aktuell_vek:=temp_vek;
      z1:=temp_vek;
      z2:=temp_vek;
      for k:=1 to plane[1]-1 do
        aktuell_vek:=aktuell_vek^.next;
      for k:=1 to plane[2]-1 do
        z1:=z1^.next;
      for k:=1 to plane[3]-1 do
        z2:=z2^.next;
      normal[1]:=((aktuell_vek^.vektor[2]-z1^.vektor[2])*
                  (aktuell_vek^.vektor[3]-z2^.vektor[3])-
                  (aktuell_vek^.vektor[3]-z1^.vektor[3])*
                  (aktuell_vek^.vektor[2]-z2^.vektor[2]));
      normal[2]:=((aktuell_vek^.vektor[1]-z1^.vektor[1])*
                  (aktuell_vek^.vektor[3]-z2^.vektor[3])-
                  (aktuell_vek^.vektor[3]-z1^.vektor[3])*
                  (aktuell_vek^.vektor[1]-z2^.vektor[1]));
      normal[3]:=((aktuell_vek^.vektor[1]-z1^.vektor[1])*
                  (aktuell_vek^.vektor[2]-z2^.vektor[2])-
                  (aktuell_vek^.vektor[2]-z1^.vektor[2])*
                  (aktuell_vek^.vektor[1]-z2^.vektor[1]));
      normal[4]:=1;
      aktuell_pl:=aktuell_pl^.next;
    end;
  end;
end;

{___________________________________________________________________________________}

procedure install;

var
  mode,
  driver : integer;

begin
  loadfile('cube.3d');
  kopieretabs;
  install_normals;
  j:=63;
  for I:=1 to 61 do
  begin
    pal(i,j,0,0);               { Installiert die Farbpallete für den Würfel }
    dec(j);
  end;
end;

{___________________________________________________________________________________}

procedure trans(x,y,z:real);

 { Bringt für die Rotation und Skalierung das Objekt zum Mittelpunkt }

var
  help,
  help2:matrixtyp;
  t:matrixtyp;

begin
  transmatrix(t,x,y,z);
  aktuell_vek:=temp_vek;
  for i:=1 to nofpoints do
  begin
    for j:=1 to 3 do
      help[j,4]:=aktuell_vek^.vektor[j];
    addmatrix(help,t,help);
    for j:=1 to 3 do
      aktuell_vek^.vektor[j]:=help[j,4];
    aktuell_vek:=aktuell_vek^.next;
  end;
  aktuell_pl:=temp_pl;
  for i:=1 to nofpolys do
  begin
    for j:=1 to 3 do
    begin
      help[j,4]:=aktuell_pl^.normal[j];
      help2[j,4]:=aktuell_pl^.mitte[j];
    end;
    addmatrix(help,t,help);
    addmatrix(help2,t,help2);
    for j:=1 to 3 do
    begin
      aktuell_pl^.normal[j]:=help[j,4];
      aktuell_pl^.mitte[j]:=help2[j,4];
    end;
    aktuell_pl:=aktuell_pl^.next;
  end;
end;

{___________________________________________________________________________________}

procedure skalierung(x,y,z:real);

var
  t,
  s:matrixtyp;

begin
  skalamatrix(s,x,y,z);
  trans(-mittelpunkt[1],-mittelpunkt[2],-mittelpunkt[3]);
  aktuell_vek:=temp_vek;
  for i:=1 to nofpoints do
  begin
    matrixmalvektor(aktuell_vek^.vektor,aktuell_vek^.vektor,s);
    aktuell_vek:=aktuell_vek^.next;
  end;
  aktuell_pl:=temp_pl;
  for i:=1 to nofpolys do
  begin
    matrixmalvektor(aktuell_pl^.normal,aktuell_pl^.normal,s);
    matrixmalvektor(aktuell_pl^.mitte,aktuell_pl^.mitte,s);
    aktuell_pl:=aktuell_pl^.next;
  end;
  trans(mittelpunkt[1],mittelpunkt[2],mittelpunkt[3]);
end;

{___________________________________________________________________________________}

procedure translation(x,y,z:real);

var
  help,
  help2:matrixtyp;
  t:matrixtyp;

begin
  transmatrix(t,x,y,z);
  aktuell_vek:=temp_vek;
  for i:=1 to nofpoints do
  begin
    for j:=1 to 3 do
      help[j,4]:=aktuell_vek^.vektor[j];
    addmatrix(help,t,help);
    for j:=1 to 3 do
      aktuell_vek^.vektor[j]:=help[j,4];
    aktuell_vek:=aktuell_vek^.next;
  end;
  aktuell_pl:=temp_pl;
  for i:=1 to nofpolys do
  begin
    for j:=1 to 3 do
    begin
      help[j,4]:=aktuell_pl^.normal[j];
      help2[j,4]:=aktuell_pl^.mitte[j];
    end;
    addmatrix(help,t,help);
    addmatrix(help2,t,help2);
    for j:=1 to 3 do
    begin
      aktuell_pl^.normal[j]:=help[j,4];
      aktuell_pl^.mitte[j]:=help2[j,4];
    end;
    aktuell_pl:=aktuell_pl^.next;
  end;
  for j:=1 to 3 do
    help[j,4]:=mittelpunkt[j];
  addmatrix(help,t,help);
  for j:=1 to 3 do
    mittelpunkt[j]:=help[j,4];
end;

{___________________________________________________________________________________}

procedure rotation(pitch,yaw,roll:integer);

var
  r:matrixtyp;

begin
  rotamatrix(r,pitch,yaw,roll);
  trans(-mittelpunkt[1],-mittelpunkt[2],-mittelpunkt[3]);
  aktuell_vek:=temp_vek;
  for i:=1 to nofpoints do
  begin
    matrixmalvektor(aktuell_vek^.vektor,aktuell_vek^.vektor,r);
    aktuell_vek:=aktuell_vek^.next;
  end;
  aktuell_pl:=temp_pl;
  for i:=1 to nofpolys do
  begin
    matrixmalvektor(aktuell_pl^.normal,aktuell_pl^.normal,r);
    matrixmalvektor(aktuell_pl^.mitte,aktuell_pl^.mitte,r);
    aktuell_pl:=aktuell_pl^.next;
  end;
  trans(mittelpunkt[1],mittelpunkt[2],mittelpunkt[3]);  
end;

{___________________________________________________________________________________}

procedure plane_eli;

 { Prüft, ob die Fläche sichtbar ist }

var
  a_b:real;
  n_betrag,
  v_betrag : real;
  winkel:real;

begin
  aktuell_pl:=temp_pl;
  for i:=1 to nofpolys do
  begin
    with aktuell_pl^ do
    begin
      a_b:=(normal[3]*vp[3]);
      n_betrag:=sqrt(sqr(normal[1])+sqr(normal[2])+sqr(normal[3]));
      v_betrag:=2;
      winkel:=a_b/(n_betrag*v_betrag);
      winkel:=acos(winkel);
      if winkel>=90 then
        visible:=false
      else
      begin
        farbe:=round(winkel*2/3)+1;
        if farbe=0 then farbe:=1;
        visible:=true;
      end;
      aktuell_pl:=aktuell_pl^.next;
    end;
  end;
end;

{___________________________________________________________________________________}

procedure fillpoly;

 { Füllt ein Polygon }

var
  color:byte;
  ax,ay,bx,by,cx,cy,dx,dy:integer;
begin
  aktuell_pl:=temp_pl;
  for i:=1 to nofpolys do
  begin
    if aktuell_pl^.visible then
    begin
      ax:=x[aktuell_pl^.plane[1]];
      ay:=y[aktuell_pl^.plane[1]];
      bx:=x[aktuell_pl^.plane[2]];
      by:=y[aktuell_pl^.plane[2]];
      cx:=x[aktuell_pl^.plane[3]];
      cy:=y[aktuell_pl^.plane[3]];
      dx:=x[aktuell_pl^.plane[4]];
      dy:=y[aktuell_pl^.plane[4]];
      drawpoly(ax,ay,bx,by,cx,cy,dx,dy,aktuell_pl^.farbe,vaddr);
    end;
    aktuell_pl:=aktuell_pl^.next;
  end;
end;

{___________________________________________________________________________________}

procedure draw;

{ Parallel-Transformation }

var
  x_mitte,
  y_mitte  : integer;
  zaehler,
  zaehler1 : word;
  x1,y1,
  x2,y2 : word;

begin
  x_mitte:=xmax shr 1;
  y_mitte:=ymax shr 1;
  plane_eli;
  aktuell_vek:=temp_vek;
  for zaehler:=1 to nofpoints do
  begin
    x[zaehler]:=round(dist*ratio*aktuell_vek^.vektor[1])+x_mitte;
    y[zaehler]:=(ymax-y_mitte)-(round(dist*ratio*aktuell_vek^.vektor[2]));
    aktuell_vek:=aktuell_vek^.next;
  end;
  fillpoly;
end;

{*************** Hauptprogramm ****************}

BEGIN
  SetUpVirtual;
  clrscr;
  SetMCGA;
  MoveAround;
  install;
  xdeg:=1;
  ydeg:=1;
  zdeg:=1;
  repeat
    draw;
    flip(vaddr,vga);
    rotation(xdeg,ydeg,zdeg);
    cls(vaddr,0);
    if keypressed then
    begin
      ch:=readkey;
      if ch<>#0 then
        case ch of
          '+'  : skalierung(1.1,1.1,1.1);
          '-'  : skalierung(0.9,0.9,0.9);
          'x'  : inc(xdeg);
          'y'  : inc(ydeg);
          'z'  : inc(zdeg);
        end
      else
      begin
        ch:=readkey;
        case ch of
          #75  : begin
                   translation(-0.1,0,0);
                 end;
          #77  : begin
                   translation(0.1,0,0);
                 end;
          #72  : begin
                   translation(0,0.1,0);
                 end;
          #80  : begin
                   translation(0,-0.1,0);
                 end;
          #45  : dec(xdeg);
          #21  : dec(ydeg);
          #44  : dec(zdeg);
        end;
      end;
    end;
  until ch=#27;
  SetText;
  ShutDown;
  dispose(anfang_vek);
  dispose(anfang_pl);
  dispose(temp_vek);
  dispose(temp_pl);
  dispose(neu_vek);
  dispose(neu_pl);
END.

 { THE END }