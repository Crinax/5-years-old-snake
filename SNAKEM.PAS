unit SnakeM;

interface
 const RIGHT:word=0;
       UP:word=90;
       LEFT:word=180;
       DOWN:word=270;
  type segment = ^part;
       part = record
                prev:segment;
                x, y:integer;
                index:integer;
                next:segment;
              end;
       Snake = object
                 private
                 hp:array[(be, en)] of segment;
                 snak:segment;
                 ind, cx, cy:integer;
                 public
                 constructor Init(x, y:integer);
                 procedure NewSeg(x, y:integer);
                 procedure SetPos(x, y:integer);
                 procedure SetDir(direction:integer);
                 procedure ToSeg(num:integer);
                 procedure NextSeg;
                 procedure PrevSeg;
                 procedure UpdateHead;
                 procedure UpdateFields;
                 function eos:boolean;
                 function bos:boolean;
                 function GetX:integer;
                 function GetY:integer;
                 function GetIndex:integer;
                 function GetLength:integer;
                 function Getcx:integer;
                 function Getcy:integer;
                 destructor Deinit;
               end;
implementation
  constructor Snake.Init;
    begin
      ind:=0;
      SetDir(RIGHT);
      new(snak);
      snak^.x:=-1;
      snak^.y:=-1;
      snak^.index:=ind;
      snak^.prev:=nil;
      snak^.next:=nil;
      hp[be]:=snak;
      hp[en]:=snak;
      NewSeg(x, y);
    end;
  procedure Snake.NewSeg;
    begin
      new(snak);
      inc(ind);
      snak^.x:=x;
      snak^.y:=y;
      snak^.index:=ind;
      snak^.prev:=hp[en];
      snak^.next:=nil;
      hp[en]^.next:=snak;
      hp[en]:=snak;
      ToSeg(1);
    end;
  procedure Snake.SetPos;
    begin
      snak^.x:=x;
      snak^.y:=y;
    end;
  procedure Snake.SetDir;
    begin
      ToSeg(1);
      case direction of
        0:if cx=0 then begin
            cx:=1;
            cy:=0;
          end;
        90:if cy=0 then begin
             cx:=0;
             cy:=-1;
           end;
        180:if cx=0 then begin
              cx:=-1;
              cy:=0;
            end;
        270:if cy=0 then begin
              cx:=0;
              cy:=1;
            end;
      end;
    end;
  procedure Snake.ToSeg;
    begin
      if num<snak^.index then
        while (num<snak^.index) and (not bos) do PrevSeg
      else if num>snak^.index then
        while (num>snak^.index) and (not eos) do NextSeg;
    end;
  procedure Snake.NextSeg;
    begin
      if not eos then snak:=snak^.next;
    end;
  procedure Snake.PrevSeg;
    begin
      if not bos then snak:=snak^.prev;
    end;
  procedure Snake.UpdateHead;
    begin
      ToSeg(1);
      SetPos(snak^.x+cx, snak^.y+cy);
      if GetX < 1 then SetPos(25, snak^.y)
      else if GetX > 25 then SetPos(1, snak^.y);
      if GetY < 1 then SetPos(snak^.x, 25)
      else if GetY > 25 then SetPos(snak^.x, 1);
    end;
  procedure Snake.UpdateFields;
    begin
      snak:=hp[en];
      if snak^.index<>1 then repeat
        writeln('===BEFORE===');
        writeln('DEBUG2(X,Y): ', snak^.prev^.x, ', ', snak^.prev^.y);
        writeln('DEBUG1(X,Y): ', snak^.x, ', ', snak^.y);
        writeln('DEBUG(INDEX): ', snak^.index);
        SetPos(snak^.prev^.x, snak^.prev^.y);
        writeln('===AFTER===');
        writeln('DEBUG2(X,Y): ', snak^.prev^.x, ', ', snak^.prev^.y);
        writeln('DEBUG1(X,Y): ', snak^.x, ', ', snak^.y);
        writeln('DEBUG(INDEX): ', snak^.index);
        PrevSeg;
      until snak^.index < 2;
      UpdateHead;
    end;
  function Snake.eos;
    begin
      if snak^.next=nil then eos:=true else eos:=false;
    end;
  function Snake.bos;
    begin
      if (snak^.prev=nil) or (snak^.prev^.index=0) then bos:=true else bos:=false;
    end;
  function Snake.GetX;
    begin
      GetX:=snak^.x;
    end;
  function Snake.GetY;
    begin
      GetY:=snak^.y;
    end;
  function Snake.GetIndex;
    begin
      GetIndex:=snak^.index;
    end;
  function Snake.GetLength;
    begin
      GetLength:=ind;
    end;
  function Snake.Getcx;
    begin
      Getcx:=cx;
    end;
  function Snake.Getcy;
    begin
      Getcy:=cy;
    end;
  destructor Snake.Deinit;
    begin
      dispose(hp[be]);
    end;
begin

end.