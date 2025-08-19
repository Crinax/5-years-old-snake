uses Crt, Graph, Dos, Parser, SnakeM;
  var Gd, Gm, x, y, i, secretVar:integer;
      iStr:string;
 procedure logo;
  var col:byte;
      oldStyle:textSettingsType;
   begin
     col:=getColor;
     getTextSettings(oldStyle);
     setColor(2);
     setTextJustify(CenterText, CenterText);
     setTextStyle(TriplexFont, 0, 8);
     OutTextXY(201, 201, 'Snake!');
     OutTextXY(200, 201, 'Snake!');
     OutTextXY(199, 201, 'Snake!');
     OutTextXY(199, 200, 'Snake!');
     OutTextXY(199, 199, 'Snake!');
     OutTextXY(200, 199, 'Snake!');
     OutTextXY(201, 199, 'Snake!');
     setColor(0);
     OutTextXY(200, 200, 'Snake!');
     setColor(col);
     with oldStyle do begin
       setTextJustify(horiz, vert);
       setTextStyle(font, direction, charSize);
     end;
   end;
 procedure borders;
  var col:byte;

   begin
     col:=getColor;
     setColor(8);
     line(400, 0, 400, 400);
     line(0, 400, 400, 400);
     setColor(15);
     line(401, 0, 401, 401);
     line(0, 401, 401, 401);
     setColor(8);
     line(0, 401, 0, 0);
     line(0, 0, 401, 0);
     setColor(col);
   end;
 procedure grid;
  var col:byte;
   begin
     col:=getColor;
     setColor(8);
     for i:=1 to 24 do begin
       line(16*i, 1, 16*i, 399);
       line(1, 16*i, 399, 16*i);
     end;
     setColor(col);
   end;
 procedure fillSqr(column, row, pattern, color:byte);
  var oldFillStyle:fillSettingsType;
   begin
     getFillSettings(oldFillStyle);
     setFillStyle(pattern, color);
     FloodFill(16*column-8, 16*row-8, 8);
     setFillStyle(oldFillStyle.pattern, oldFillStyle.color);
   end;
 function getClr(column, row:integer):byte;
   begin
     getClr:=getPixel(16*column-8, 16*row-8);
   end;
 procedure cursor(column, row, color, fillColor:integer);
  var col:integer;
      oldFillStyle:fillSettingsType;
   begin
     col:=getColor;
     getFillSettings(oldFillStyle);
     setColor(color);
     setFillStyle(1, fillColor);
     rectangle(16*column-16, 16*row-16, 16*column, 16*row);
     floodFill(16*column-8, 16*row-8, color);
     setColor(col);
     with oldFillStyle do setFillStyle(Pattern, Color);
   end;
 procedure hotKeys;
  var col:integer;
      oldTextStyle:textSettingsType;
   begin
     col:=getColor;
     setColor(15);
     getTextSettings(oldTextStyle);
     setTextJustify(leftText, topText);
     setTextStyle(0, 0, 1);
     outTextXY(410, 5, '<Arrows> - move cursor');
     outTextXY(410, 5+textHeight('A')+2, '"W" - select wall');
     outTextXY(410, 5+textHeight('A')*2+4, '"F" - select food');
     outTextXY(410, 5+textHeight('A')*3+6, '"P" - select teleport');
     outTextXY(410, 5+textHeight('A')*4+8, '"E" - select end of level');
     outTextXY(410, 5+textHeight('A')*5+10, '"R" - select eraser');
     outTextXY(410, 5+textHeight('A')*6+12, '"N" - next slide');
     outTextXY(410, 5+textHeight('A')*7+14, '"B" - previous slide');
     outTextXY(410, 5+textHeight('A')*8+16, '<Space> - put object');
     outTextXY(410, 5+textHeight('A')*9+18, '"S" - save level');
     outTextXY(410, 5+textHeight('A')*10+20, '<Esc> - close without saving');
     setColor(col);
   end;
 procedure statusMenuImage(score:real);
  var col:byte;
      oldTextStyle:textSettingsType;
      txtScore:string;
   begin
     col:=getColor;
     getTextSettings(oldTextStyle);

     setFillStyle(0, 0);
     setColor(0);
     bar(0, 405, GetMaxX-100, 480);

     setColor(15);
     setTextStyle(0, 0, 2);

     str(score:0:2, txtScore);
     outTextXY(textWidth('S'), 400+textHeight('S'), 'Score: ' + txtScore);
     str(secretVar, txtScore);
     outTextXY(textWidth('S'), 400+textHeight('S')*2, 'Length: '+ txtScore);

     setColor(col);
     with oldTextStyle do begin
       setTextJustify(horiz, vert);
       setTextStyle(font, direction, charSize);
     end;
   end;
 function lvlChoose:string;
  var i, j:integer;
      ch:char;
      lvl:lvlType;
      col:byte;
      oldTextStyle:textSettingsType;
      oldFillStyle:fillSettingsType;
   begin
     ClearDevice;
     lvl.Init('levels\*.pas', anyFile);
     {===
     restoreCrtMode;
     writeln(lvl.getLevelsNumber);
     writeln(lvl.getIndex);
     lvl.toNextFile;
     writeln(DosError);
     writeln(lvl.getIndex);
     writeln(lvl.getPath, '; ', lvl.temp);
     lvl.WriteLvls;
     lvl.toPrevFile;
     writeln(lvl.getIndex);
     readln;
     setGraphMode(getGraphMode);
     ===}
     col:=getColor;
     getTextSettings(oldTextStyle);
     getFillSettings(oldFillStyle);
     setColor(15);
     setTextStyle(0, 0, 2);
     setColor(10);
     outTextXY(230, 20, 'Choose level!');
     setColor(15);
     setTextJustify(centerText, centerText);
     outTextXY(320, 215, chr(30));
     outTextXY(320, 265, chr(31));
     setTextStyle(0, 0, 2);
     setFillStyle(0, 0);

     ch:=')';
     while ch<>#27 do begin
       bar(0, 220, getMaxX, 260);
       outTextXY(320, 215, chr(30));
       outTextXY(320, 265, chr(31));
       if length(lvl.getLvlName)<>0 then outTextXY(320, 240, lvl.getLvlName+' ('+lvl.getPath+')')
       else begin
         case ch of
           #72:lvl.ToPrevFile;
           #80:lvl.ToNextFile;
         end;
         continue;
       end;
       ch:=readkey;
       case ch of {#72, #80}
         #72:lvl.ToPrevFile;
         #80:lvl.ToNextFile;
         #13:begin
               lvlChoose:=lvl.getPath;
               lvl.DeInit;
               ch:=#27;
             end;
       end;
     end;
     setColor(col);
     with oldTextStyle do begin
       setTextJustify(horiz, vert);
       setTextStyle(font, direction, charSize);
     end;
     ClearDevice;
   end;
 procedure modifyLvl;
   begin

   end;
 procedure play;
  var Level:lvlType;
      Player:Snake;
      c:char;
      upd:integer;
      path:string;
   begin
     path:=lvlChoose;
     {ClearDevice;
     borders;
     grid;}
     Level.Init(path, AnyFile);
     Level.ReadLvl;
     Player.Init(5, 5);
     Player.NewSeg(4, 5);
     c:='[';
     upd:=0;
     while c<>#27 do begin
       c:='[';
       {secretVar:=Player.GetX;
       statusMenuImage(Player.GetY);}
       Player.ToSeg(1);
       {cursor(Player.GetX, Player.GetY, 8, 15);}
       {repeat
         fillSqr(Player.GetX, Player.GetY, 1, 15);
         Player.NextSeg;
       until Player.eos;}
       if keypressed then c:=readkey;
       case c of
         #72:Player.SetDir(UP);
         #75:Player.SetDir(LEFT);
         #77:Player.SetDir(RIGHT);
         #80:Player.SetDir(DOWN);
       end;
       Player.UpdateFields;
       {while not Player.eos do Player.NextSeg;
       fillSqr(Player.GetX, Player.GetY, 1, 0);}
       delay(500);
     end;
     ClearDevice;
     Player.DeInit;
     Level.DeInit;
   end;
 procedure settings;
 label 1, 2;
  var curX, curY, choosedClr:integer;
      c:char;
      clr, i, j, slide, xp, yp, lt:integer;

      lvl:lvlType; {Смотрите модуль parser.pas}
      fileName, lvlName, nextLvl:string;
      hpstr:string;
      foodL:boolean;                    {Присутствует ли еда на данном слайде}
      portalL:boolean;                  {Присутствует ли портал на данном слайде}
      portalPut:boolean;                {Поставлена ли первая часть портала}
      endLvlPut:boolean;                {Поставлен ли конец уровня}
   begin
     ClearDevice;

     restoreCrtMode;
     writeln('"1" - изменить существующий уровень');
     writeln('"2" - создать новый"');
     write('Выберите операцию: ');
     readln(c);
     writeln;
     if c='1' then modifyLvl;
     write('Введите имя файла уровня без расширения (макс. 8 символов): ');
     readln(fileName);
     lvl.Init('levels\*.pas', anyFile);
     write('Введите название уровня: ');
     readln(lvlName);
     writeln;
     writeln('"Y" - имеется');
     writeln('"N" - отсутствует');
     write('Возможность перехода на другой уровень: ');
     nextLvl:='';
     repeat
       readln(c);
     until (c='Y') or (c='N');
     if c='Y' then begin
       write('Введите имя файла уровня без расширения (макс. 8 символов): ');
       readln(nextLvl);
       lvl.CreateNewLvl(fileName, nextLvl, lvlName);
     end
     else lvl.CreateNewLvl(fileName, '', lvlName);
     ClrScr;
     setGraphMode(getGraphMode);

     borders;
     grid;
     hotKeys;

     c:=')';
     clr:=getClr(1, 1);
     cursor(1, 1, 10, 0);
     curX:=1;
     curY:=1;
     slide:=1;
     for i:=1 to 25 do for j:=1 to 25 do lvl.map[i, j]:=0;
     foodL:=false;
     portalL:=false;
     portalPut:=false;
     endLvlPut:=false;
     lt:=1;
     while c<>#27 do begin
       if choosedClr=14 then begin
         setColor(12);
         outTextXY(10+textWidth('P'), 410, 'Put the second part of the portal!');
         setColor(15);
         str(lt, hpstr);
         outTextXY(10+textWidth('P'), 410+textHeight('P')+5, '"K"<-- Life time: ' + hpstr + ' -->"L"');
       end;
       c:=readkey;
       setFillStyle(1, 0);
       bar(10, 405, 640, 480);
       setFillStyle(1, 15);
       case c of
         'S', 's', 'ы', 'Ы':begin
           if lvl.endLevel.x > 0 then begin
             RestoreCrtMode;
             textColor(10);
             lvl.SaveLvl;
             if lvl.status='OK' then writeln('Уровень успешно сохранен!')
             else begin
               textColor(4);
               writeln(lvl.status);
             end;
             readln;
             c:=#27;
             setGraphMode(getGraphMode);
           end
           else begin
             setColor(12);
             outTextXY(20, getMaxY-textHeight('Qq'), 'End level not found!');
             setColor(15);
           end;
         end;
         #72:begin
               if curY>1 then begin
                 cursor(curX, curY, 8, clr);
                 dec(curY);
                 clr:=getClr(curX, curY);
                 cursor(curX, curY, 10, choosedClr);
               end;
             end;
         #75:begin
               if curX>1 then begin
                 cursor(curX, curY, 8, clr);
                 dec(curX);
                 clr:=getClr(curX, curY);
                 cursor(curX, curY, 10, choosedClr);
               end;
             end;
         #77:begin
               if curX<25 then begin
                 cursor(curX, curY, 8, clr);
                 inc(curX);
                 clr:=getClr(curX, curY);
                 cursor(curX, curY, 10, choosedClr);
               end;
             end;
         #80:begin
               if curY<25 then begin
                 cursor(curX, curY, 8, clr);
                 inc(curY);
                 clr:=getClr(curX, curY);
                 cursor(curX, curY, 10, choosedClr);
               end;
             end;
         ' ':begin
               {clr:=choosedClr;}
               case choosedClr of
                 0:begin
                     case clr of
                       1:begin
                           lvl.endLevel.x:=-1;
                           lvl.endLevel.y:=-1;
                           endLvlPut:=false;
                         end;
                       4:begin
                           foodL:=false;
                           lvl.DelFood(slide);
                         end;
                       6:lvl.map[curY, curX]:=0;
                       11, 14:begin
                                if (lvl.teleport^.enterPortal.x = curX)
                                   and (lvl.teleport^.enterPortal.y = curY) then
                                  cursor(lvl.teleport^.exitPortal.x, lvl.teleport^.exitPortal.y, 8, 0)
                                else cursor(lvl.teleport^.enterPortal.x, lvl.teleport^.enterPortal.y, 8, 0);
                                cursor(curX, curY, 10, choosedClr);
                                lvl.DelPortal(slide);
                                portalL:=false;
                              end;
                     end;
                     clr:=choosedClr;
                   end;
                 1:begin
                     if not endLvlPut then begin
                       case clr of
                         4:begin
                             foodL:=false;
                             lvl.DelFood(slide);
                           end;
                         6:lvl.map[curY, curX]:=0;
                         11, 14:begin
                                  portalL:=false;
                                  if (lvl.teleport^.enterPortal.x = curX)
                                     and (lvl.teleport^.enterPortal.y = curY) then
                                    cursor(lvl.teleport^.exitPortal.x, lvl.teleport^.exitPortal.y, 8, 0)
                                  else cursor(lvl.teleport^.enterPortal.x, lvl.teleport^.enterPortal.y, 8, 0);
                                  cursor(curX, curY, 10, choosedClr);
                                  lvl.DelPortal(slide);
                                end;
                       end;
                       lvl.endLevel.ID:=slide;
                       lvl.endLevel.x:=curX;
                       lvl.endLevel.y:=curY;
                       clr:=choosedClr;
                       endLvlPut:=true;
                     end
                     else begin
                       setColor(12);
                       outTextXY(10+textHeight('T'), 410, 'There can be no more than one on one level!');
                       setColor(15);
                     end;
                   end;
                 4:begin
                     if foodL then begin
                       setColor(12);
                       outTextXY(10+textHeight('T'), 410, 'There can be no more than one on one slide!');
                       setColor(15);
                     end
                     else begin
                       case clr of
                         1:begin
                             lvl.endLevel.x:=-1;
                             lvl.endLevel.y:=-1;
                             endLvlPut:=false;
                           end;
                         6:lvl.map[curY, curX]:=0;
                         11, 14:begin
                                  portalL:=false;
                                  if (lvl.teleport^.enterPortal.x = curX)
                                     and (lvl.teleport^.enterPortal.y = curY) then
                                    cursor(lvl.teleport^.exitPortal.x, lvl.teleport^.exitPortal.y, 8, 0)
                                  else cursor(lvl.teleport^.enterPortal.x, lvl.teleport^.enterPortal.y, 8, 0);
                                  cursor(curX, curY, 10, choosedClr);
                                  lvl.DelPortal(slide);
                                end;
                       end;
                       lvl.NewFood(curX, curY, slide);
                       foodL:=true;
                       inc(lvl.foodNumber);
                       clr:=choosedClr;
                     end;
                   end;
                 6:begin
                     lvl.map[curY, curX]:=1;
                     case clr of
                       1:begin
                           lvl.endLevel.x:=-1;
                           lvl.endLevel.y:=-1;
                           endLvlPut:=false;
                         end;
                       4:begin
                           foodL:=false;
                           lvl.DelFood(slide);
                         end;
                       11, 14:begin
                                portalL:=false;
                                if (lvl.teleport^.enterPortal.x = curX)
                                   and (lvl.teleport^.enterPortal.y = curY) then
                                  cursor(lvl.teleport^.exitPortal.x, lvl.teleport^.exitPortal.y, 8, 0)
                                else cursor(lvl.teleport^.enterPortal.x, lvl.teleport^.enterPortal.y, 8, 0);
                                cursor(curX, curY, 10, choosedClr);
                                lvl.DelPortal(slide);
                              end;
                     end;
                     clr:=choosedClr;
                   end;
                 11:begin
                      if not portalL then begin
                        portalPut:=true;
                        case clr of
                          1:begin
                              lvl.endLevel.x:=-1;
                              lvl.endLevel.y:=-1;
                              endLvlPut:=false;
                            end;
                          4:begin
                              foodL:=false;
                              lvl.DelFood(slide);
                            end;
                          6:lvl.map[curY, curX]:=0;
                        end;
                        clr:=choosedClr;
                        choosedClr:=14;
                        xp:=curX;
                        yp:=curY;
                        cursor(curX, curY, 10, choosedClr);
                      end
                      else begin
                        setColor(12);
                        outTextXY(10+textHeight('T'), 410, 'There can be no more than one on one slide!');
                        setColor(15);
                      end;
                    end;
                 14:begin
                      case clr of
                        1:begin
                            lvl.endLevel.x:=-1;
                            lvl.endLevel.y:=-1;
                            endLvlPut:=false;
                          end;
                        4:begin
                            foodL:=false;
                            lvl.DelFood(slide);
                          end;
                        6:lvl.map[curY, curX]:=0;
                      end;
                      if clr<>11 then begin
                        clr:=choosedClr;
                        portalPut:=false;
                        portalL:=true;
                        choosedClr:=0;
                        lvl.NewPortal(xp, yp, curX, curY, lt, slide);
                        cursor(curX, curY, 10, choosedClr);
                      end;
                      inc(lvl.tpNumber);
                      {if lvl.tpNumber>1 then lvl.SortPortal;}
                    end;

               end;
             end;
         'W', 'w', 'ц', 'Ц':begin
           if not portalPut then choosedClr:=6;
         end;
         'F', 'f', 'а', 'А':begin
           if not portalPut then choosedClr:=4;
         end;
         'C', 'c', 'с', 'С':begin
           if not portalPut then choosedClr:=0;
         end;
         'P', 'p', 'з', 'З':begin
           if not portalPut then choosedClr:=11;
         end;
         'E', 'e', 'у', 'У':begin
           if not portalPut then choosedClr:=1;
         end;
         'L', 'l', 'д', 'Д':begin
           if (portalPut) and (lt < 225) then inc(lt);
         end;
         'K', 'k', 'л', 'Л':begin
           if (portalPut) and (lt > 1) then dec(lt);
         end;
         'N', 'n', 'т', 'Т':begin
           if not endLvlPut then begin
             {Осталось 7 попыток}
             if foodL then begin
               foodL:=false;
               cursor(lvl.food^.x, lvl.food^.y, 8, 0);
               cursor(curX, curY, 10, choosedClr);
               if (curX=lvl.food^.x) and (curY=lvl.food^.y) then clr:=0;
               cursor(curX, curY, 10, choosedClr);
               if lvl.foodNumber>1 then lvl.SortFood;
             end
             else begin
                 setColor(12);
                 outTextXY(20, getMaxY-textHeight('Qq'),
                 'You cannot go to the next slide, because you didn''t put food yet!');
                 setColor(15);
               goto 1;
             end;
             while lvl.food^.prev<>nil do lvl.food:=lvl.food^.prev;

             portalL:=false;
             lvl.MoveOnPortal(1);
             while lvl.teleport^.next<>nil do begin
               if slide >= lvl.teleport^.ID+lvl.teleport^.lifeTime then begin
                 with lvl.teleport^ do begin
                   cursor(enterPortal.x, enterPortal.y, 8, 0);
                   cursor(exitPortal.x, exitPortal.y, 8, 0);
                   if (enterPortal.x = curX) and (enterPortal.y = curY)
                      or (exitPortal.x = curX) and (exitPortal.y = curY) then clr:=0;
                   cursor(curX, curY, 10, choosedClr);
                 end;
               end;
               lvl.NextPortal;
             end;
             lvl.MoveOnPortal(1);
             if lvl.tpNumber>1 then lvl.SortPortal;
             inc(slide);
             if slide-1=lvl.foodNumber then lvl.MoveOnFood(slide-1)
             else lvl.MoveOnFood(slide);
             if lvl.food^.ID=slide then begin
               cursor(lvl.food^.x, lvl.food^.y, 8, 4);
               if (lvl.food^.x=curX) and (lvl.food^.y=curY) then clr:=4;
               cursor(curX, curY, 10, choosedClr);
               foodL:=true;
             end;
             if lvl.teleport^.next<>nil then begin
               while (lvl.teleport^.next<>nil) or (lvl.teleport^.next^.ID<=slide) do begin
                 if lvl.teleport^.ID = slide then begin
                   with lvl.teleport^ do begin
                     cursor(enterPortal.x, enterPortal.y, 8, 11);
                     cursor(exitPortal.x, exitPortal.y, 8, 14);
                     if (enterPortal.x=curX) and (enterPortal.y=curY) then clr:=11;
                     if (exitPortal.x=curX) and (exitPortal.y=curY) then clr:=14;
                   end;
                   cursor(curX, curY, 10, choosedClr);
                 end;
                 if slide >= lvl.teleport^.ID+lvl.teleport^.lifeTime then begin
                   with lvl.teleport^ do begin
                     cursor(enterPortal.x, enterPortal.y, 8, 0);
                     cursor(exitPortal.x, exitPortal.y, 8, 0);
                     if (enterPortal.x=curX) and (enterPortal.y=curY) or
                        (exitPortal.x=curX) and (exitPortal.y=curY) then clr:=11;
                   end;
                   cursor(curX, curY, 10, choosedClr);
                 end;
                 lvl.NextPortal;
               end;
             end;
             if lvl.teleport^.ID=slide then portalL:=true;

           1:end
           else begin
             setColor(12);
             outTextXY(20, getMaxY-textHeight('Qq'), 'This is end of level!');
             setColor(15);
           end;
         end;
         {'B', 'b', 'и', 'И':begin
           if slide > 1 then begin
             if foodL then begin
               foodL:=false;
               cursor(lvl.food^.x, lvl.food^.y, 8, 0);
               cursor(curX, curY, 10, choosedClr);
               if (curX=lvl.food^.x) and (curY=lvl.food^.y) then clr:=0;
               cursor(curX, curY, 10, choosedClr);
             end;
             while lvl.food^.prev<>nil do lvl.food:=lvl.food^.prev;

             portalL:=false;
             while lvl.teleport^.prev<>nil do begin
               if (slide < lvl.teleport^.ID) or
                  (slide >= lvl.teleport^.ID+lvl.teleport^.lifeTime) then begin
                 with lvl.teleport^ do begin
                   cursor(enterPortal.x, enterPortal.y, 8, 0);
                   cursor(exitPortal.x, exitPortal.y, 8, 0);
                   if (enterPortal.x = curX) and (enterPortal.y = curY)
                      or (exitPortal.x = curX) and (exitPortal.y = curY) then clr:=0;
                   cursor(curX, curY, 10, choosedClr);
                 end;
               end;
               lvl.teleport:=lvl.teleport^.prev;
             end;
             lvl.teleport:=lvl.teleport^.next;
             dec(slide);
             if lvl.food^.next<>nil then begin
               while (lvl.food^.next<>nil) or (lvl.food^.next^.ID <= slide) do begin
                 if lvl.food^.next=nil then break;
                 lvl.food:=lvl.food^.next;
                 if lvl.food^.next=nil then break;
               end;
             end;
             if lvl.food^.ID=slide then begin
               cursor(lvl.food^.x, lvl.food^.y, 8, 4);
               if (lvl.food^.x=curX) and (lvl.food^.y=curY) then clr:=4;
               cursor(curX, curY, 10, choosedClr);
               foodL:=true;
             end;
             if lvl.teleport^.next<>nil then begin
               tpHelp[1]:=lvl.teleport;
               while (lvl.teleport^.next<>nil) or (lvl.teleport^.next^.ID<=slide) do begin
                 if (slide > lvl.teleport^.ID) and
                    (slide <= lvl.teleport^.ID+lvl.teleport^.lifeTime) then begin
                   with lvl.teleport^ do begin
                     cursor(enterPortal.x, enterPortal.y, 8, 11);
                     cursor(exitPortal.x, exitPortal.y, 8, 14);
                     if (enterPortal.x=curX) and (enterPortal.y=curY) then clr:=11;
                     if (exitPortal.x=curX) and (exitPortal.y=curY) then clr:=14;
                   end;
                   cursor(curX, curY, 10, choosedClr);
                 end;
                 if (slide < lvl.teleport^.ID) or
                    (slide >= lvl.teleport^.ID+lvl.teleport^.lifeTime) then begin
                   with lvl.teleport^ do begin
                     cursor(enterPortal.x, enterPortal.y, 8, 0);
                     cursor(exitPortal.x, exitPortal.y, 8, 0);
                     if (enterPortal.x=curX) and (enterPortal.y=curY) or
                        (exitPortal.x=curX) and (exitPortal.y=curY) then clr:=11;
                   end;
                   cursor(curX, curY, 10, choosedClr);
                 end;
                 lvl.teleport:=lvl.teleport^.next;
               end;
             end;
             if lvl.teleport^.ID=slide then portalL:=true;
           end
           else begin
             setColor(12);
             outTextXY(20, getMaxY-textHeight('Qq'), 'This is begining of level!');
             setColor(15);
           end;
         end;}

       end;
       cursor(curX, curY, 10, choosedClr);

     end;
     ClearDevice;
     lvl.DeInit;
   end;
 procedure lineAnim(x1, y1, x2, y2, changeX, changeY, qua, ms:integer);
  var i:integer;
   begin
     while (x1 <> x2) or (y1 <> y2) do begin
       for i:=0 to qua-1 do line(x1, y1+i, x1+changeX, y1+changeY+i);
       x1:=x1+changeX;
       y1:=y1+changeY;
       delay(ms);
     end;
   end;
 procedure typingEffect(x, y:integer; text:string; ms:word);
  var i:integer;
   begin
     outTextXY(x, y, text[1]);
     delay(10);
     for i:=2 to length(text) do begin
       Inc(x, textWidth(text[i]));
       OutTextXY(x, y, text[i]);
       delay(ms);
     end;
   end;
 procedure menuImage;
  var oldTextStyle:textSettingsType;
      col:byte;
   begin
     col:=getColor;
     getTextSettings(oldTextStyle);

     setColor(15);
     setTextStyle(0, 0, 2);
     OutTextXY(410, 10, chr(16)+' Play');
     OutTextXY(410+textWidth(chr(16)), 30, ' Editor');
     OutTextXY(410+textWidth(chr(16)), 50, ' How to play?');
     OutTextXY(410+textWidth(chr(16)), 70, ' Exit');

     setColor(col);
     with oldTextStyle do begin
       setTextJustify(horiz, vert);
       setTextStyle(font, direction, charSize);
     end;
   end;
 procedure tips(code:integer);
  var col:byte;
      oldTextStyle:textSettingsType;
   begin
     col:=getColor;
     getTextSettings(oldTextStyle);

     setColor(15);
     setTextStyle(0, 0, 2);
     OutTextXY(410, 10, 'Press: '+chr(code));

     setColor(col);
     with oldTextStyle do begin
       setTextJustify(horiz, vert);
       setTextStyle(font, direction, charSize);
     end;
   end;

 procedure tipsv2;
   begin
     setColor(15);
     OutTextXY(410, 10+textHeight('P')*3+7, 'The Snake controlled');
     OutTextXY(410, 10+textHeight('P')*4+7, 'by arrows:'+chr(24)+chr(25)+chr(26)+chr(27));
     setColor(4);
     OutTextXY(410, 10+textHeight('P')*5+7, 'Red square');
     setColor(15);
     OutTextXY(410+textWidth('Red square'), 10+textHeight('P')*5+7, ' - food');
     setColor(1);
     OutTextXY(410, 10+textHeight('P')*6+7, 'Dark blue square');
     setColor(15);
     OutTextXY(410+textWidth('Dark blue square'), 10+textHeight('P')*6+7, ' - go to');
     OutTextXY(410, 10+textHeight('P')*7+7, 'the next level,if it exists');
     setColor(11);
     OutTextXY(410, 10+textHeight('P')*8+7, 'Light blue square');
     setColor(15);
     OutTextXY(410+textWidth('Light blue square'), 10+textHeight('P')*8+7, ' -');
     OutTextXY(410, 10+textHeight('P')*9+7, 'teleport: entrance');
     setColor(14);
     outTextXY(410, 10+textHeight('P')*10+7, 'Yellow square');
     setColor(15);
     OutTextXY(410+textWidth('Yellow square'), 10+textHeight('P')*10+7, ' -');
     OutTextXY(410, 10+textHeight('P')*11+7, 'teleport: exit');
     setColor(6);
     outTextXY(410, 10+textHeight('P')*12+7, 'Brown square');
     setColor(15);
     outTextXY(410+textWidth('Brown square'), 10+textHeight('P')*12+7, ' - wall');
   end;
 
 procedure guide(slide:byte);
  var c:char;
      oldTextStyle:textSettingsType;
      oldFillStyle:fillSettingsType;
      col:byte;
      i:integer;
   begin
     clearDevice;
     borders;
     grid;
     col:=getColor;
     getTextSettings(oldTextStyle);
     getFillSettings(oldFillStyle);

     setColor(3);
     setTextStyle(0, 0, 1);

     lineAnim(300, 300, 450, 450, 1, 1, 2, 10);
     lineAnim(450, 450, 555, 450, 1, 0, 2, 10);
     typingEffect(450, 450-textHeight('P'), 'Playing field', 20);
     delay(2000);

     clearDevice;
     borders;
     grid;
     menuImage;

     lineAnim(455, 100, 455, 200, 0, 1, 1, 10);
     lineAnim(455, 200, 630, 200, 1, 0, 1, 10);
     typingEffect(460, 200-textHeight('M')*3, 'Menu', 20);
     typingEffect(460, 200-textHeight('M')*2, '(controlled by arrows', 20);
     typingEffect(460, 200-textHeight('M'), 'and Enter)', 20);
     delay(2000);

     clearDevice;
     borders;
     grid;
     menuImage;
     statusMenuImage(4000.00);

     lineAnim(5, 405, 400, 405, 1, 0, 1, 5);
     lineAnim(400, 405, 400, 475, 0, 1, 1, 5);
     lineAnim(400, 475, 5, 475, -1, 0, 1, 5);
     lineAnim(5, 475, 5, 405, 0, -1, 1, 5);
     lineAnim(400, 441, 450, 441, 1, 0, 1, 5);
     setTextJustify(leftText, centerText);
     typingEffect(455, 441, 'Information bar', 20);
     setTextJustify(leftText, topText);
     delay(2000);

     clearDevice;
     borders;
     grid;
     tips(27);
     statusMenuImage(4000.00);

     setColor(3);
     setTextStyle(0, 0, 1);
     lineAnim(450, 30, 450, 130, 0, 1, 1, 10);
     lineAnim(450, 130, 630, 130, 1, 0, 1, 10);
     typingEffect(455, 130-textHeight('T')*2, 'Tips will be displayed', 20);
     typingEffect(455, 130-textHeight('T'), 'here during training', 20);
     delay(2000);

     clearDevice;
     borders;
     grid;
     tips(25);
     statusMenuImage(0.00);
     fillSqr(20, 10, 1, 15);
     fillSqr(20, 11, 1, 15);

     lineAnim(312, 152, 422, 207, 2, 1, 1, 20);
     lineAnim(422, 207, 470, 207, 1, 0, 1, 10);
     typingEffect(424, 207-textHeight('S'), 'Snake', 20);
     delay(2000);

     clearDevice;
     borders;
     grid;
     tips(25);
     statusMenuImage(0.00);
     fillSqr(20, 10, 1, 15);
     fillSqr(20, 11, 1, 15);
     setColor(15);
     typingEffect(410, 10+textHeight('P')*3+7, 'The Snake controlled', 10);
     typingEffect(410, 10+textHeight('P')*4+7, 'by arrows:'+chr(24)+chr(25)+chr(26)+chr(27), 10);
     setColor(4);
     typingEffect(410, 10+textHeight('P')*5+7, 'Red square', 20);
     setColor(15);
     typingEffect(410+textWidth('Red square'), 10+textHeight('P')*5+7, ' - food', 20);
     setColor(1);
     typingEffect(410, 10+textHeight('P')*6+7, 'Dark blue square', 20);
     setColor(15);
     typingEffect(410+textWidth('Dark blue square'), 10+textHeight('P')*6+7, ' - go to', 20);
     typingEffect(410, 10+textHeight('P')*7+7, 'the next level,if it exists', 20);
     setColor(11);
     typingEffect(410, 10+textHeight('P')*8+7, 'Light blue square', 20);
     setColor(15);
     typingEffect(410+textWidth('Light blue square'), 10+textHeight('P')*8+7, ' -', 20);
     typingEffect(410, 10+textHeight('P')*9+7, 'teleport: entrance', 20);
     setColor(14);
     typingEffect(410, 10+textHeight('P')*10+7, 'Yellow square', 20);
     setColor(15);
     typingEffect(410+textWidth('Yellow square'), 10+textHeight('P')*10+7, ' -', 20);
     typingEffect(410, 10+textHeight('P')*11+7, 'teleport: exit', 20);
     setColor(6);
     typingEffect(410, 10+textHeight('P')*12+7, 'Brown square', 20);
     setColor(15);
     typingEffect(410+textWidth('Brown square'), 10+textHeight('P')*12+7, ' - wall', 20);
     delay(2000);

     setTextJustify(centerText, centerText);
     setTextStyle(0, 0, 7);
     typingEffect(80, 240, 'Let'+chr(39)+'s try!', 20);
     delay(1000);

     setTextStyle(0, 0, 1);
     setTextJustify(leftText, topText);

     clearDevice;
     borders;
     grid;
     tips(32);
     tipsv2;
     statusMenuImage(0.00);

     fillSqr(15, 7, 1, 4);
     for i:=10 downto 7 do begin
       fillSqr(20, i, 1, 15);
       fillSqr(20, i+1, 1, 15);
       fillSqr(20, i+2, 1, 0);
       delay(500);
     end;
     tips(27);
     c:=' ';
     setTextJustify(centerText, centerText);
     setTextStyle(0, 0, 7);
     typingEffect(80, 240, 'Press: '+chr(27), 20);
     while c<>#75 do c:=readkey;

     setTextStyle(0, 0, 1);
     setTextJustify(leftText, topText);
     clearDevice;
     borders;
     grid;
     tips(32);
     tipsv2;
     statusMenuImage(0.00);

     fillSqr(15, 7, 1, 4);
     fillSqr(20, 8, 1, 15);
     fillSqr(20, 7, 1, 15);
     fillSqr(20, 8, 1, 0);
     fillSqr(19, 7, 1, 15);
     for i:=19 downto 15 do begin
       delay(500);
       fillSqr(i, 7, 1, 15);
       fillSqr(i+1, 7, 1, 15);
       fillSqr(i+2, 7, 1, 0);
     end;
     fillSqr(17, 7, 1, 15);
     setTextJustify(centerText, centerText);
     setTextStyle(0, 0, 7);
     typingEffect(150, 240, 'Great!', 20);
     delay(500);

     setTextJustify(leftText, topText);
     setTextStyle(0, 0, 1);
     clearDevice;
     borders;
     grid;
     tips(32);
     tipsv2;
     statusMenuImage(25.00);

     for i:=15 to 17 do fillSqr(i, 7, 1, 15);
     for i:=1 to 25 do fillSqr(10, i, 1, 6);
     for i:=1 to 25 do fillSqr(20, i, 1, 6);
     fillSqr(11, 9, 1, 11);
     fillSqr(21, 9, 1, 14);
     fillSqr(21, 15, 1, 1);

     for i:=15 downto 11 do begin
       delay(500);
       fillSqr(i, 7, 1, 15);
       fillSqr(i+1, 7, 1, 15);
       fillSqr(i+2, 7, 1, 15);
       fillSqr(i+3, 7, 1, 0);
     end;
     tips(25);
     c:=' ';
     setTextJustify(centerText, centerText);
     setTextStyle(0, 0, 7);
     typingEffect(80, 240, 'Press: '+chr(25), 20);
     while c<>#80 do c:=readkey;

     setTextStyle(0, 0, 1);
     setTextJustify(leftText, topText);
     clearDevice;
     borders;
     grid;
     tips(32);
     tipsv2;
     statusMenuImage(25.00);

     for i:=1 to 25 do fillSqr(10, i, 1, 6);
     for i:=1 to 25 do fillSqr(20, i, 1, 6);
     fillSqr(11, 9, 1, 11);
     fillSqr(21, 9, 1, 14);
     fillSqr(21, 15, 1, 1);

     fillSqr(11, 8, 1, 15);
     fillSqr(11, 7, 1, 15);
     fillSqr(12, 7, 1, 15);
     delay(500);
     fillSqr(21, 10, 1, 15);
     fillSqr(11, 8, 1, 15);
     fillSqr(11, 7, 1, 15);
     fillSqr(12, 7, 1, 0);
     delay(500);
     fillSqr(21, 11, 1, 15);
     fillSqr(21, 10, 1, 15);
     fillSqr(11, 8, 1, 15);
     fillSqr(11, 7, 1, 0);
     delay(500);
     fillSqr(21, 12, 1, 15);
     fillSqr(21, 11, 1, 15);
     fillSqr(21, 10, 1, 15);
     fillSqr(11, 8, 1, 0);
     delay(500);
     for i:=13 to 15 do begin
       fillSqr(21, i, 1, 15);
       fillSqr(21, i-1, 1, 15);
       fillSqr(21, i-2, 1, 15);
       fillSqr(21, i-3, 1, 0);
       delay(500);
     end;

     setTextJustify(centerText, centerText);
     setTextStyle(0, 0, 7);
     typingEffect(80, 140, 'Congrula-', 20);
     typingEffect(80, 240, 'tion!', 20);
     delay(1000);

     setTextStyle(0, 0, 1);
     setTextJustify(leftText, topText);
     clearDevice;
     borders;
     grid;
     tips(32);
     tipsv2;
     statusMenuImage(25.00);

     setTextJustify(centerText, centerText);
     setTextStyle(0, 0, 7);
     typingEffect(80, 140, 'Training', 20);
     typingEffect(80, 240, 'completed!', 20);
     delay(1000);

     setTextStyle(0, 0, 1);
     setTextJustify(leftText, topText);
     clearDevice;
   end;
 procedure menu(item:byte);
  var c:char;
      oldTextStyle:textSettingsType;
      oldFillStyle:fillSettingsType;
      col:byte;
   begin
     getFillSettings(oldFillStyle);
     getTextSettings(oldTextStyle);
     col:=getColor;
     setTextStyle(0, 0, 2);
     setFillStyle(1, 0);
     bar(405, 5, 800, 90);
     case item of
       1:begin
           setTextStyle(0, 0, 2);
           setFillStyle(1, 0);
           OutTextXY(410, 10, chr(16)+' Play');
           OutTextXY(410+textWidth(chr(16)), 30, ' Editor');
           OutTextXY(410+textWidth(chr(16)), 50, ' How to play?');
           OutTextXY(410+textWidth(chr(16)), 70, ' Exit');
         end;
       2:begin
           OutTextXY(410+textWidth(chr(16)), 10, ' Play');
           OutTextXY(410, 30, chr(16)+' Editor');
           OutTextXY(410+textWidth(chr(16)), 50, ' How to play?');
           OutTextXY(410+textWidth(chr(16)), 70, ' Exit');
         end;
       3:begin
           OutTextXY(410+textWidth(chr(16)), 10, ' Play');
           OutTextXY(410+textWidth(chr(16)), 30, ' Editor');
           OutTextXY(410, 50, chr(16)+' How to play?');
           OutTextXY(410+textWidth(chr(16)), 70, ' Exit');
         end;
       4:begin
           OutTextXY(410+textWidth(chr(16)), 10, ' Play');
           OutTextXY(410+textWidth(chr(16)), 30, ' Editor');
           OutTextXY(410+textWidth(chr(16)), 50, ' How to play?');
           OutTextXY(410, 70, chr(16)+' Exit');
         end;
     end;
     c:=readkey;
     if c=#72 then dec(item);
     if c=#80 then inc(item);
     if item<1 then item:=4;
     if item>4 then item:=1;
     if c<>#13 then menu(item) else begin
       case item of
         1:play;
         2:settings;
         3:guide(1);
         4:halt;
       end;
     end;
     with oldFillStyle do setFillStyle(pattern, color);
     with oldTextStyle do begin
       setTextJustify(horiz, vert);
       setTextStyle(font, direction, charSize);
     end;
     setColor(col);
   end;

begin
  ClrScr;
  Gd:=Detect;
  InitGraph(Gd, Gm, '');
  if GraphResult <> grOk then halt;

  while true do begin
    borders;
    logo;
    menu(1);
  end;

  readln;
  CloseGraph;
  {}
  {}
  {}
  {}
end.