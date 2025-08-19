Unit Parser;

interface
 uses Dos;
 const VOID:byte = 0;
       WALL:byte = 1;
  type point = record
                 x, y:integer;
               end;
       foodType = ^fT;
       fT = record
              prev:foodType;
              x, y:integer;
              ID:byte;
              next:foodType;
            end;
       portalType = ^pT;
       pT = record
              prev:portalType;
              ID:byte;
              enterPortal:point;
              exitPortal:point;
              lifeTime:integer;
              next:portalType;
            end;
       endLvlType = record
                      ID:byte;
                      x, y:integer;
                      nextLevel:string[8];
                    end;
       lvlType = object
                   private
                   attr:word;
                   index:integer;
                   currentFile:searchRec;
                   lvlFile:text;
                   foodTrigger, tpTrigger:boolean;
                   CODE:integer;
                   foodHelp:array[(be, en)] of foodType;
                   tpHelp:array[(b, e)] of portalType;
                   function curStr(num:integer):string;
                   public
                   name, temp, dir:string;
                   speed:byte;
                   map:array[1..25, 1..25] of byte;
                   foodNumber:byte;
                   food:foodType;
                   tpNumber:byte;
                   teleport:portalType;
                   endLevel:endLvlType;
                   status:string;

                   constructor Init(mask:string; attributes:word);
                   destructor DeInit;
                   function CheckExist(mask:string; attributes:word):boolean;
                   procedure ReadLvl;
                   procedure SaveLvl;
                   procedure CreateNewLvl(fileName, nextLevel:string; lvlName:string);
                   procedure ChangeFile(fileName:string);
                   procedure ToNextFile;
                   procedure ToPrevFile;
                   procedure WriteLvls;
                   function getFileName:string;
                   function getPath:string;
                   function getLvlName:string;
                   function getLevelsNumber:integer;
                   function getIndex:integer;
                   {food}
                   procedure NewFood(x, y:integer; num:byte);
                   procedure DelFood(num:byte);
                   procedure MoveOnFood(num:byte);
                   procedure NextFood;
                   procedure PrevFood;
                   procedure SortFood;
                   procedure SwapFood(a, b:foodType);
                   function eolFood:boolean;
                   function bolFood:boolean;
                   {teleport}
                   procedure NewPortal(x1, y1, x2, y2, lifeT:integer; num:byte);
                   procedure DelPortal(num:byte);
                   procedure MoveOnPortal(num:byte);
                   procedure NextPortal;
                   procedure PrevPortal;
                   procedure SortPortal;
                   procedure SwapPortal(a, b:portalType);
                   function eolPortal:boolean;
                   function bolPortal:boolean;
                 end;
implementation
 const LVLCODE:integer=3161;
 function lvlType.curStr;
  var d:string;
   begin
     str(num, d);
     curStr:=d;
   end;
  function lvlType.eolFood;
    begin
      if food^.next=nil then eolFood:=true else eolFood:=false;
    end;
  function lvlType.eolPortal;
    begin
      if teleport^.next=nil then eolPortal:=true else eolPortal:=false;
    end;
  function lvlType.bolFood;
    begin
      if food^.prev=nil then bolFood:=true else bolFood:=false;
    end;
  function lvlType.bolPortal;
    begin
      if teleport^.prev=nil then bolPortal:=true else bolPortal:=false;
    end;
  constructor lvlType.Init;
   var i:integer;
    begin
      CODE:=LVLCODE;
      status:='OK';
      foodTrigger:=false;
      tpTrigger:=false;
      temp:=mask;
      attr:=attributes;
      speed:=1;
      foodNumber:=0;
      tpNumber:=0;
      findFirst(temp, attr, currentFile);
      for i:=length(temp) downto 1 do begin
        if temp[i]='\' then break;
      end;
      if i<>1 then begin
        dir:=copy(temp, 1, i);
      end;
      assign(lvlFile, fExpand(dir+currentFile.name));
      index:=1;

      {new(foodHelp[1]);
      foodHelp[1]^.x:=-1;
      foodHelp[1]^.y:=-1;
      foodHelp[1]^.ID:=0;
      foodHelp[1]^.prev:=nil;
      foodHelp[1]^.next:=nil;
      food:=foodHelp[1];
      foodHelp[2]:=foodHelp[1];

      new(tpHelp[1]);
      tpHelp[1]^.ID:=0;
      tpHelp[1]^.enterPortal.x:=-1;
      tpHelp[1]^.enterPortal.y:=-1;
      tpHelp[1]^.exitPortal.x:=-3;
      tpHelp[1]^.exitPortal.y:=-3;
      tpHelp[1]^.lifeTime:=0;
      tpHelp[1]^.prev:=nil;
      tpHelp[1]^.next:=nil;
      teleport:=tpHelp[1];
      tpHelp[2]:=tpHelp[1];}
      new(food);
      food^.x:=-1;
      food^.y:=-1;
      food^.ID:=0;
      food^.next:=nil;
      food^.prev:=nil;
      foodHelp[be]:=food;
      foodHelp[en]:=food;

      new(teleport);
      teleport^.enterPortal.x:=-1;
      teleport^.enterPortal.y:=-1;
      teleport^.exitPortal.x:=-3;
      teleport^.exitPortal.y:=-3;
      teleport^.lifeTime:=0;
      teleport^.ID:=0;
      teleport^.next:=nil;
      teleport^.prev:=nil;
      tpHelp[b]:=teleport;
      tpHelp[e]:=teleport;
    end;
  destructor lvlType.DeInit;
    begin
      {if food<>nil then dispose(food) else} dispose(foodHelp[be]);
      {if teleport<>nil then dispose(teleport) else} dispose(tpHelp[b]);
    end;
  function lvlType.CheckExist;
   var s:searchRec;
    begin
      findFirst(mask, attributes, s);
      if DosError=0 then CheckExist:=true else CheckExist:=false;
    end;
  procedure lvlType.ReadLvl;
   var i, j, x1, y1, x2, y2, idp, lft, strNum:integer;
       hp:string;
    begin
      status:='OK';
      reset(lvlFile);
      strNum:=0;
      readln(lvlFile, CODE);
      inc(strNum);
      if CODE=LVLCODE then begin
        readln(lvlFile, name);
        inc(strNum);
        readln(lvlFile, speed);
        inc(strNum);
        if (speed < 1) or (speed > 100) then begin
          status:='Ошибка в структуре файла: скорость змейки ('+curStr(strNum);
          status:=status+' строка) должен находиться в диапазоне от 1 до 100.';
          exit;
        end;
        for i:=1 to 25 do begin
          inc(strNum);
          for j:=1 to 25 do begin
            read(lvlFile, map[i, j]);
            if (map[i, j]<>WALL) and (map[i, j]<>VOID) then begin
              status:='Ошибка в структуре файла: карта может состоять только из 0 (пустота) и 1 (стена). ';
              status:=status+'Строка '+curStr(strNum);
              exit;
            end;
          end;
          readln(lvlFile);
        end;
        readln(lvlFile, foodNumber);
        inc(strNum);
        if foodNumber < 1 then begin
          status:='Ошибка в структуре файла: количество еды ('+curStr(strNum);
          status:=status+' строка) должно быть больше 0.';
          exit;
        end;
        i:=1;
        while i<=foodNumber do begin
          readln(lvlFile, x1, y1);
          inc(strNum);
          if (x1 < 1) or (x1 > 25) or (y1 < 1) or (y1 > 25) then begin
            status:='Ошибка в структуре файла: координаты ('+curStr(strNum);
            status:=status+' строка) должны находиться в предлах размера карты (от 0 до 25).';
            exit;
          end;
          NewFood(x1, y1, i);
          inc(i);
        end;
        readln(lvlFile, tpNumber);
        i:=1;
        if tpNumber<>0 then while i<=tpNumber do begin
          readln(lvlFile, idp, x1, y1, x2, y2, lft);
          if idp < 1 then begin
            status:='Ошибка в структуре файла: номер слайда ('+curStr(strNum);
            status:=status+' строка) должен быть больше 0.';
            exit;
          end;
          if (x1 < 1) or (x1 > 25) or (y1 < 1) or (y1 > 25)
             or (x2 < 1) or (x2 > 25) or (y2 < 1) or (y2 > 25) then begin
           status:='Ошибка в структуре файла: координаты ('+curStr(strNum);
           status:=status+' строка) должны находиться в предлах размера карты (от 0 до 25).';
           exit;
          end;
          if lft < 1 then begin
            status:='Ошибка в структуре файла: время жизни портала ('+curStr(strNum);
            status:=' строка) должно быть больше 0.';
            exit;
          end;
          NewPortal(x1, y1, x2, y2, lft, idp);
          inc(i);
          inc(strNum);
        end;
        read(lvlFile, endLevel.ID, endLevel.x, endLevel.y);
        if endLevel.ID < 1 then begin
          status:='Ошибка в структуре файла: номер слайда ('+curStr(strNum);
          status:=' строка) должен быть больше 0.';
          exit;
        end;
        if (endLevel.x < 1) or (endLevel.x > 25) or (endLevel.y < 1) or (endLevel.y > 25) then begin
          status:='Ошибка в структуре файла: координаты ('+curStr(strNum);
          status:=status+' строка) должны находиться в предлах размера карты (от 0 до 25).';
          exit;
        end;
        if not eof(lvlFile) then readln(lvlFile, endLevel.nextLevel);
      end;
      close(lvlFile);
    end;
  procedure lvlType.SaveLvl;
   var i, j:integer;
    begin
      status:='OK';
      rewrite(lvlFile);
      writeln(lvlFile, CODE);
      writeln(lvlFile, name);
      writeln(lvlFile, speed);
      for i:=1 to 25 do begin
        for j:=1 to 25 do write(lvlFile, map[j, i], ' ');
        writeln(lvlFile);
      end;
      writeln(lvlFile, foodNumber);
      if foodNumber<>0 then begin
        MoveOnFood(0);
        if food^.next<>nil then NextFood;
        for i:=1 to foodNumber do begin
          writeln(lvlFile, food^.x, ' ', food^.y);
          NextFood;
        end;
      end
      else begin
        status:='Вы не можете сохранить уровень, в котором нет еды';
        exit;
      end;
      writeln(lvlFile, tpNumber);
      if tpNumber<>0 then begin
        MoveOnPortal(0);
        if teleport^.next<>nil then NextPortal;
        for i:=1 to tpNumber do begin
          writeln(lvlFile, teleport^.ID, ' ',
                           teleport^.enterPortal.x, ' ', teleport^.enterPortal.y, ' ',
                           teleport^.exitPortal.x, ' ', teleport^.exitPortal.y, ' ',
                           teleport^.lifeTime);
          NextPortal;
        end;
      end;
      write(lvlFile, endLevel.ID, ' ',
                     endLevel.x, ' ',
                     endLevel.y, ' ');
      if length(endLevel.nextLevel)<>0 then writeln(lvlFile, endLevel.nextLevel);
      close(lvlFile);
    end;
  procedure lvlType.CreateNewLvl;
    begin
      assign(lvlFile, dir + fileName + '.pas');
      rewrite(lvlFile);
      close(lvlFile);
      if length(nextLevel)<>0 then endLevel.nextLevel:=nextLevel;
      name:=lvlName;
    end;
  procedure lvlType.ChangeFile;
    begin
      assign(lvlFile, dir+fileName+'.pas');
    end;
  procedure lvlType.ToNextFile;
    begin
      if DosError=0 then begin
        findNext(currentFile);
        inc(index);
      end;
    end;
  procedure lvlType.ToPrevFile;
   var i:integer;
    begin
      if index > 1 then begin
        findFirst(temp, attr, currentFile);
        i:=1;
        while i < index-1 do begin
          findNext(currentFile);
          inc(i);
        end;
        dec(index);
      end;
    end;
  procedure lvlType.WriteLvls;
   var f:text;
       first, i:integer;
       second:string;
    begin
      findFirst(temp, attr, currentFile);
      assign(f, fExpand(dir + currentFile.name));
      reset(f);
      readln(f, first);
      if first=LVLCODE then begin
        readln(f, second);
        writeln(currentFile.name, ' - ', second);
      end;
      close(f);
      while DosError=0 do begin
        findNext(currentFile);
        assign(f, fExpand(dir + currentFile.name));
        reset(f);
        readln(f, first);
        if first=LVLCODE then begin
          readln(f, second);
          writeln(currentFile.name, ' - ', second);
        end;
        close(f);
      end;
      findFirst(temp, attr, currentFile);
      for i:=1 to index do findNext(currentFile);
    end;
  function lvlType.getFileName;
    begin
      getFileName:=currentFile.name;
    end;
  function lvlType.getPath;
    begin
      getPath:=dir+getFileName;
    end;
  function lvlType.getLvlName;
   var s:string;
       f:text;
       cod:integer;
    begin
      assign(f, getPath);
      reset(f);
      readln(f, cod);
      if cod=3161 then begin
        read(f, s);
        getLvlName:=s;
      end
      else getLvlName:='';
      close(f);
    end;
  function lvlType.getIndex;
    begin
      getIndex:=index;
    end;
  function lvlType.getLevelsNumber;
   var s:searchRec;
       i:integer;
    begin
      findFirst(temp, attr, s);
      i:=1;
      while DosError=0 do begin
        FindNext(s);
        inc(i);
      end;
      getLevelsNumber:=i;
      findFirst(temp, attr, s);
    end;
  {food}
  procedure lvlType.NewFood;
   var r:foodType;
    begin
      {while not eolFood do begin
        writeln(eolFood);
        NextFood;
      end;}
      new(food);
      food^.x:=x;
      food^.y:=y;
      food^.ID:=num;
      food^.next:=nil;
      food^.prev:=foodHelp[en];
      foodHelp[en]^.next:=food;
      foodHelp[en]:=food;
    end;
  procedure lvlType.NextFood;
    begin
      if food^.next<>nil then food:=food^.next;
    end;
  procedure lvlType.PrevFood;
    begin
      if food^.prev<>nil then food:=food^.prev;
    end;
  procedure lvlType.MoveOnFood;
   var i, j:integer;
    begin {TODO: запретить пропускать слайды, на которых нет еды}
      status:='OK';
      if food=nil then begin
        status:='Ошибка перемещения: список пуст.';
        exit;
      end;
      if num<0 then begin
        status:='Ошибка перемещения: индекс вышел за границы массива';
        exit;
      end;
      j:=food^.ID;
      if num<food^.ID then
        while (num<food^.ID) and (not bolFood) do PrevFood
        {for i:=0 to j-num do PrevFood}
      else if num>food^.ID then
        while (num>food^.ID) and (not eolFood) do NextFood;
        {for i:=0 to num-j do NextFood;}
    end;
  procedure lvlType.DelFood;
   var r:foodType;
    begin
      status:='OK';
      if num > 0 then begin
        MoveOnFood(num);
        r:=food;
        food^.prev^.next:=r^.next;
        if food^.next<>nil then food^.next^.prev:=r^.prev else foodHelp[en]:=food^.prev;
        food:=food^.prev;
        r^.prev:=nil;
        r^.next:=nil;
        dec(foodNumber);
        dispose(r);
      end
      else status:='Ошибка удаления: индекс вышел за границы массива.';
    end;
  procedure lvlType.SortFood;
   var i, j, posx, posy:integer;
       id:byte;
    begin
      if foodNumber<>0 then begin
        MoveOnFood(1);
        if foodNumber=2 then begin
          if food^.ID > food^.next^.ID then SwapFood(food, food^.next);
        end
        else for i:=1 to foodNumber do begin
          for j:=1 to foodNumber-i do begin
            if food^.ID > food^.next^.ID then begin
              SwapFood(food, food^.next);
            end;
            NextFood;
          end;
          MoveOnFood(1);
        end;
      end;
    end;
  procedure lvlType.SwapFood;
   var id:byte;
       posx, posy:integer;
    begin
      id:=a^.ID;
      posx:=a^.x;
      posy:=a^.y;
      a^.ID:=b^.ID;
      a^.x:=b^.x;
      a^.y:=b^.y;
      b^.ID:=id;
      b^.x:=posx;
      b^.y:=posy;
    end;
  procedure lvlType.NewPortal;
    begin
      {while not eolPortal do NextPortal;}
      new(teleport);
      teleport^.enterPortal.x:=x1;
      teleport^.enterPortal.y:=y1;
      teleport^.exitPortal.x:=x2;
      teleport^.exitPortal.y:=y2;
      teleport^.ID:=num;
      teleport^.lifeTime:=lifeT;
      teleport^.next:=nil;
      teleport^.prev:=tpHelp[e];
      tpHelp[e]^.next:=teleport;
      tpHelp[e]:=teleport;
    end;
  procedure lvlType.NextPortal;
    begin
      if teleport^.next<>nil then teleport:=teleport^.next;
    end;
  procedure lvlType.PrevPortal;
    begin
      if teleport^.prev<>nil then teleport:=teleport^.prev;
    end;
  procedure lvlType.MoveOnPortal;
   var i, j:integer;
    begin
      status:='OK';
      if teleport=nil then begin
        status:='Ошибка перемещения: конец списка, либо список пуст.';
        exit;
      end;
      if num<0 then begin
        status:='Ошибка перемещения: индекс вышел за границы массива';
        exit;
      end;
      j:=teleport^.ID;
      if num<teleport^.ID then
        while (num<teleport^.ID) and (not bolPortal) do PrevPortal
        {for i:=0 to j-num do PrevPortal}
      else if num>teleport^.ID then
        while (num>teleport^.ID) and (not eolPortal) do NextPortal;
        {for i:=0 to num-j do NextPortal;}
    end;
  procedure lvlType.DelPortal;
   var r:portalType;
    begin
      status:='OK';
      if tpNumber=0 then begin
        status:='Ошибка удаления: список пуст.';
        exit;
      end;
      if num > 0 then begin
        MoveOnPortal(num);
        r:=teleport;
        teleport^.prev^.next:=r^.next;
        if teleport^.next<>nil then teleport^.next^.prev:=r^.prev else tpHelp[e]:=teleport^.prev;
        teleport:=teleport^.prev;
        r^.prev:=nil;
        r^.next:=nil;
        dec(tpNumber);
        dispose(r);
      end
      else status:='Ошибка удаления: индекс вышел за границы массива.';
    end;
  procedure lvlType.SortPortal;
   var i, j:integer;
    begin
      if tpNumber<>0 then begin
        MoveOnPortal(1);
        if tpNumber=2 then begin
          if teleport^.ID > teleport^.next^.ID then SwapPortal(teleport, teleport^.next);
        end
        else for i:=1 to tpNumber do begin
          for j:=1 to tpNumber-i do begin
            if teleport^.ID > teleport^.next^.ID then begin
              SwapPortal(teleport, teleport^.next);
            end;
            NextPortal;
          end;
          MoveOnPortal(1);
        end;
        MoveOnPortal(1);
      end;
    end;
  procedure lvlType.SwapPortal;
   var x1, x2, y1, y2, lt:integer;
       id:byte;
    begin
      id:=a^.ID;
      x1:=a^.enterPortal.x;
      y1:=a^.enterPortal.y;
      x2:=a^.exitPortal.x;
      y2:=a^.exitPortal.y;
      lt:=a^.lifeTime;
      a^.ID:=b^.ID;
      a^.enterPortal.x:=b^.enterPortal.x;
      a^.enterPortal.y:=b^.enterPortal.y;
      a^.exitPortal.x:=b^.exitPortal.x;
      a^.exitPortal.y:=b^.exitPortal.y;
      a^.lifeTime:=b^.lifeTime;
      b^.ID:=id;
      b^.enterPortal.x:=x1;
      b^.enterPortal.y:=y1;
      b^.exitPortal.x:=x2;
      b^.exitPortal.y:=y2;
      b^.lifeTime:=lt;
    end;
begin

end.