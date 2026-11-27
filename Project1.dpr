program Unit_TSTs;

uses
  windows,
  messages,
  kol;

type
  PQuestion=^TQuestion;
  TQuestion=record
   Name: String[255];
   ResultCount:Integer;
   ResiltText: array[0..10] of String[255];
   ResiltValue: array[0..10] of boolean;
  end;

//  procedure SaveFile(Sender: PControl);  //Метод сохранения в файла
//  procedure LoadFile(filename:string);   //Метод загрузки из файла
//  Функция: "Имя файла(путь) -> "содержимое" в список"
//  function file2test(filename:string): plist;
//  Событие на кнопку Открыть
//  procedure Open(dummy:pointer;Sender:PControl; var mouse:TMouseEventData);
//  Событие объединить тесты в один с имненем "Unitsum.tst"
//  procedure UnitTests(dummy:pointer;Sender:PControl; var mouse:TMouseEventData);
//  И Основная программа Main
//  Main Begin End.

{$R *.res}
var
form,button,
Button1:pControl;
Dialog:pOpenSaveDialog; k: Integer;
 a: array[ 0..MAX_PATH ] of string; //260
 //BiletName:String;
 MainList:plist;
 MyList:plist;

{Метод сохранения в файла}
procedure SaveFile(Sender: PControl);
var
 f:file;
 FileName:String;
 fs:PStream;
 i,Count:Integer;
 Str:String[5];
 ProjectName:String[255];
begin
//showmessage('save something')
//Создаю новый файл. Если он уже существовал, то его
 //содержимое будет уничтожено
 FileName:= GetUniqueFilename(GetStartDir +'Unitsum.tst');
  assign(f,FileName);
 fs:=NewWriteFileStream(FileName);
 //Сохраняю в начале файла текст "Тест", чтобы по нему потом
 //определить к чему относиться данный файл.
 Str:='Тест';
 fs.write(Str, SizeOf(Str));
   //Записать имя проекта
   ProjectName:='UnitTest';
   fs.write(ProjectName, sizeof(ProjectName));
   try
   Count:=MainList.Count;
    //Записать количество вопросов
    fs.write(Count, sizeof( Count));
  // for i:=0 to Count-1 do showmessage(string(QuestionList.Items[i]));
  //Запускаю цикл, в котором сохраняються все вопросы.
  for i:=0 to Count-1 do
   fs.Write(MainList.Items[i]^, sizeof(TQuestion));
   finally
    //Закрываю файл
    fs.Free;
   end;//finally end
end;
{Метод загрузки из файла}
procedure LoadFile(filename:string);
var
 fs:PStream;
 i:Integer;
 Str:String[5];
 ProjectName:String[255];
 NewQuest:PQuestion;
 Count:integer;
begin
 MyList.Clear;
 //Открыть файл для чтения
 fs:=NewReadFileStream( Filename );

 //Перейти в начало файла и прочитать заголовок
 fs.Seek( 0, spBegin );
 fs.read(Str, SizeOf(Str));

 //Если заголовок равен тексу "Тест", значит это "вопрос-
 //варианты ответов".
 if Str='Тест' then
  begin
   //Прочитать имя проекта
   fs.Read(ProjectName, sizeof(ProjectName));
   form.Caption :=ProjectName;
   //BiletName:=ProjectName;
   try
    //Прочитать количество вопросов
    fs.Read(Count, sizeof(Count));

    //Запустить цикл чтения вопросов
    for i:=0 to Count-1 do
     begin
      //Создаю новую структуру в памяти для вопроса
      NewQuest:=New(PQuestion);
      //Читаю структуру
      fs.Read(NewQuest^, sizeof(TQuestion));
       // msgok('s2 '+s2);
      //Добавляю структуру в контейнер
      MyList.Add(NewQuest);
     end;
   finally
    //Закрываю файл
    fs.Free;
   end;
  end;
end;

{Функция: "Имя файла(путь) > содержимое"
  вход: "Имя, путь"
  выход: Список, содержимое файла теста"
}
function file2test(filename:string): plist;
var f:file;
begin
result := nil;
if fileexists(filename) then
   begin
  // msgok('filename'+filename);
   assignfile(f,filename);
   LoadFile(filename);
   result := MyList;

   end;
end;

//область для процедур

procedure Open(dummy:pointer;Sender:PControl; var mouse:TMouseEventData);
var s: String;

begin
Dialog := NewOpenSaveDialog( '',FileFullPath('Project1.exe'), [ OSFileMustExist, OSHideReadonly, OSAllowMultiSelect, OSOverwritePrompt, OSPathMustExist ] );
dialog.Filter := '*.tst|*.tst|все|*.*';
Dialog.OpenDialog := true;

  if Dialog.Execute then //else exit;
s:=Dialog.Filename;  k:=-1;
while s <> '' do
                   begin
                         inc(k);
                         a[k]:=Trim( Parse( s, #13 ) );
                         s := Trim( s );
           end;

form.Caption:=int2str(k);
Form.Add2AutoFree(Dialog );
end;

{Событие объединить тесты в один с имненем "Unitsum.tst"}
procedure UnitTests(dummy:pointer;Sender:PControl; var mouse:TMouseEventData);
 var
      i:integer;
      j:integer;
begin
 MainList.Clear;
for i:=1 to k do
  for J := 0 to file2test(a[0]+'\'+a[i]).Count-1 do
  MainList.Add(file2test(a[0]+'\'+a[i]).Items[J]);

 // msgok('MainList.Count '+Int2Str(MainList.Count))
SaveFile(Sender);
//   //MainList.Clear;
end;

{Основная программа}
Begin
form:=NewForm(Applet,'UnitTest'+#39+'s').SetClientSize(300,200).setposition(330,300);
Button:=NewButton(form,'Unit').SetClientSize(90,30).SetPosition(25,75);
Button1:=NewButton(form,'Open').SetClientSize(90,30).SetPosition(25,40);
//Delbtn:=NewButton(form,'Удалить Sum').SetPosition(20,110).autosize(true);
//Delbtn.Visible:=false;
//.centeronparent.Tabulate;
//область для работы
Button1.OnClick:=TonEvent(MakeMethod(nil,@Open));
Button.OnClick:=TonEvent(MakeMethod(nil,@UnitTests));
//Delbtn.OnClick:=TonEvent(MakeMethod(nil,@clickDelbtn));
MyList:= NewList;
Form.Add2AutoFree(MyList );
MainList:= NewList;
Form.Add2AutoFree(MainList );
Run(form);
//DeleteFile2Recycle( s ) - удаляет указанный файл (или список файлов, перечисленных с разделителем #13) в корзину (в отличие от функции API DeleteFile( s ));
//DeleteFiles( s ) - удаляет файлы по маске (как обычно, разрешаются символы '*' и '?' при задании шаблона маски;

end.

