Library Extdll;

{Пример DLL для FarCards}

uses
  Windows,
  IniFiles,
  SysUtils,
  ActiveX,
  FileCtrl,
  Classes,
  IdHTTP,
  ShellAPI,
  MSXML2_TLB,
  DB,
  ADODB,
  IdMultiPartFormData,
  data in 'data.pas' {DM: TDataModule},
  common in '..\COMMON\common.pas'
  ;

var LogDate:TDateTime;
    con : TAdoConnection;
    Log : System.Text;

function GetName:string;
var Buffer: array [0..260] of Char;
begin
  SetString(Result, Buffer, GetModuleFileName(HInstance, Buffer, SizeOf(Buffer)))
end;

function CheckCon : boolean;
begin
        try
            if not Assigned(con) then
            begin
               con   := TAdoConnection.Create(nil);
               con.LoginPrompt := false;
               con.ConnectionString := DM.v_conn;
            end;
            if not con.Connected then con.Connected := true;
            CheckCon := con.Connected;
        except on e: exception do
            WriteLog('CheckCon:'+e.message);
        end;
end;
function ReplaceXMLStr(p_str: string): string;
var i: integer;
begin
    if DM.lstXMLStr.Count > 0 then
    begin
        for i:=0 to DM.lstXMLStr.Count - 1 do
            p_str := StringReplace(p_str,DM.lstXMLStr[i],'',[rfReplaceAll]);
    end;
    ReplaceXMLStr := p_str;
    result := p_str;
end;
procedure ExecSQL(sql:string);
begin
  WriteLog(sql);
  DM.qTemp.Close;
  DM.qTemp.ConnectionString           := DM.v_conn;
  DM.qTemp.SQL.Clear;
  DM.qTemp.SQL.Add(sql);
  WriteLog(DM.qTemp.ConnectionString);
  DM.qTemp.ExecSQL;
end;

function TransactByUrl(p_code : DWORD; var Info: PTransInfoL) : integer;
var
  Res   : TFileStream;
  nm_file_res, v_text, v_data, v_url
        : string;
    Par : TStringList;
   i    : integer;
request : TIdHttp;
 xmlDoc : IXMLDOMDocument;
 xmlNL  : IXMLDOMNodeList;
 xmlNI  : IXMLDOMNode;
 xmlAN  : IXMLDOMNode;
 xmlAM  : IXMLDOMNamedNodeMap;

begin
    result := 1;
    if DM.url = '' then
    begin
       WriteLog('Не указан url для сервера запросов');
       result := 1;
       Exit;
    end;
    Par := TStringList.Create;
    v_text := DM.send_transact;
    v_text := StringReplace(v_text,'#unit#',IntToStr(info.RKUnit),[rfReplaceAll]);
    v_text := StringReplace(v_text,'#code#',IntToStr(p_code),[rfReplaceAll]);
    v_text := StringReplace(v_text,'#pTrType#',IntToStr(info.Kind),[rfReplaceAll]);
    v_text := StringReplace(v_text,'#summa#',FloatToStr(info.Summa),[rfReplaceAll]);
    v_text := StringReplace(v_text,'#id_shop#',IntToStr(DM.id_shop),[rfReplaceAll]);
    v_text := StringReplace(v_text,'#pDate#',IntToStr(info.RKDate),[rfReplaceAll]);
    v_text := StringReplace(v_text,'#check#',IntToStr(info.RKCheck),[rfReplaceAll]);
    v_url  := DM.url;
    if Pos('?',v_text) > 0 then
    begin
            Par.Clear;
            Par.Text := StringReplace(v_text,'?',#13#10,[rfReplaceAll]);
            v_url := v_url + Par.Strings[0];
            v_text:= Par.Strings[1];
    end;

    Par.Clear;
    Par.Text := StringReplace(v_text,'&',#13#10,[rfReplaceAll]);
    if not DirectoryExists(DM.curr_dir + 'Results\') then CreateDir(DM.curr_dir + 'Results\');
    nm_file_res
        := DM.curr_dir+ 'Results\';
    nm_file_res := nm_file_res + FormatDateTime('yyyymmdd',Date);
    nm_file_res := nm_file_res + FormatDateTime('hhmmsszzz',Time)+'_t.xml';
    Res := TFileStream.Create(nm_file_res, fmCreate);

    request := TIdHttp.Create(nil);
    try
    request.Post(v_url,Par, res);
    except on e:exception do
    begin
        WriteLog(e.Message);
        result := 1;
        Exit;
    end;
    end;
    if request.ResponseCode <> 200 then
    begin
        WriteLog(request.ResponseText);
        result := 1;
        Exit;
    end;
    FreeAndNil(res);
    FreeAndNil(Par);
    try
    begin
          xmlDoc := CoDOMDocument.Create;
          xmlDoc.async := false;
          try
            xmlDoc.load(nm_file_res);
          except on e:Exception do
          begin
               WriteLog(e.Message);
               result := 1;
               Exit;
          end;
          end;
          xmlNL := xmlDoc.getElementsByTagName('root/info');
          for i := 0 to xmlNL.length-1 do
          begin
            xmlNI := xmlNL.nextNode;
            xmlAM := xmlNI.attributes;
            xmlAN := xmlAM.getNamedItem('result');
            result:= StrToInt(xmlAN.text);
          end;
    end;
    except on e:Exception do
    begin
        WriteLog(e.Message);
        result := 1;
    end;
    end;
end;

procedure GetDataByCard(p_code : DWORD; InfoL : PCardInfoL; p_unit : DWORD = 0);
var
  Res   : TFileStream;
  nm_file_res, v_text, v_data, nm_file_xsl, v_url
        : string;
    Par : TStringList;
   i,j,k
        : integer;
request : TIdHttp;
 xmlDoc, stylesheet, xmlNew
        : IXMLDOMDocument;
 xmlNL  : IXMLDOMNodeList;
 xmlNI  : IXMLDOMNode;
 xmlAN  : IXMLDOMNode;
 xmlAM  : IXMLDOMNamedNodeMap;

begin
    if DM.url = '' then
    begin
       WriteLog('Не указан url для сервера запросов');
       Exit;
    end;
    Par := TStringList.Create;
    v_text := DM.send_info;
    if p_unit > 0 then
      v_text := StringReplace(v_text,'#unit#',IntToStr(p_unit),[rfReplaceAll])
    else
      v_text := StringReplace(v_text,'#unit#',IntToStr(infol.deleted),[rfReplaceAll]);

    v_text := StringReplace(v_text,'#code#',IntToStr(p_code),[rfReplaceAll]);
    v_url  := DM.url;
    if Pos('?',v_text) > 0 then
    begin
            Par.Clear;
            Par.Text := StringReplace(v_text,'?',#13#10,[rfReplaceAll]);
            v_url := v_url + Par.Strings[0];
            v_text:= Par.Strings[1];
    end;
    Par.Clear;
    Par.Text := StringReplace(v_text,'&',#13#10,[rfReplaceAll]);
    if not DirectoryExists(DM.curr_dir + 'Results\') then CreateDir(DM.curr_dir + 'Results\');
    nm_file_res
        := DM.curr_dir+ 'Results\';
    nm_file_res := nm_file_res + FormatDateTime('yyyymmdd',Date);
    nm_file_res := nm_file_res + FormatDateTime('hhmmsszzz',Time)+'_i.xml';
    Res := TFileStream.Create(nm_file_res, fmCreate);
    request := TIdHttp.Create(nil);
    InfoL.Seize    := 0;
    InfoL.StopDate := 0;
    InfoL.Holy     := 0;
    InfoL.Manager  := 0;
    InfoL.Discount := 0;
    InfoL.Summa    := 0;
    InfoL.Holder   := '';
    InfoL.Bonus    := 0;
    InfoL.Locked   := 0;
    InfoL.WhyLock  := '';
    InfoL.DiscLimit:= 0;
    InfoL.Unpay    := 0;
    InfoL.DopInfo  := '';
    try
      request.Post(v_url,Par, res);
    except on e:Exception do
          begin
               WriteLog(e.Message);
               InfoL.Deleted := 1;
               FreeAndNil(res);
               FreeAndNil(Par);
               Exit;
          end;
    end;
    FreeAndNil(res);
    FreeAndNil(Par);
    if request.ResponseCode <> 200 then
    begin
        WriteLog(request.ResponseText);
        InfoL.Deleted := 1;
        Exit;
    end;

    try
    begin
          xmlDoc := CoDOMDocument.Create;
          xmlNew := CoDOMDocument.Create;
          xmlDoc.async := false;
          try
            xmlDoc.load(nm_file_res);
          except on e:Exception do
          begin
               WriteLog(e.Message);
               InfoL.Deleted := 1;
               Exit;
          end;
          end;
          nm_file_xsl := DM.curr_dir+ 'Results\result.xsl';
          if FileExists(nm_file_xsl) then
          begin
                  stylesheet := CoDOMDocument.Create;
                  stylesheet.async := false;
                  stylesheet.load(nm_file_xsl);
                  if (stylesheet.parseError.errorCode <> 0) then
                        WriteLog(stylesheet.parseError.reason)
                  else
                  begin
                      xmlDoc.transformNodeToObject(stylesheet, xmlNew);
                      //WriteLog(xmlDoc.transformNode(stylesheet));
                  end;

          end;
          xmlNL := xmlNew.getElementsByTagName('root/info');
          for i := 0 to xmlNL.length-1 do
          begin
            xmlNI := xmlNL.nextNode;
            xmlAM := xmlNI.attributes;
            xmlAN := xmlAM.getNamedItem('is_deleted');
            InfoL.Deleted := StrToInt(xmlAN.text);
            xmlAN := xmlAM.getNamedItem('id_discount');
            InfoL.Discount := StrToInt(xmlAN.text);
            xmlAN := xmlAM.getNamedItem('is_ejected');
            InfoL.Seize   := StrToInt(xmlAN.text);
            xmlAN := xmlAM.getNamedItem('is_expire');
            InfoL.StopDate:= StrToInt(xmlAN.text);
            xmlAN := xmlAM.getNamedItem('is_exist');
            InfoL.Holy    := StrToInt(xmlAN.text);
            xmlAN := xmlAM.getNamedItem('is_manager');
            InfoL.Manager := StrToInt(xmlAN.text);
            xmlAN := xmlAM.getNamedItem('summa');
            InfoL.Summa   := StrToFloat(xmlAN.text);
            xmlAN  := xmlAM.getNamedItem('people');
            v_data := Trim(xmlAN.text);
            k := 39-length(v_data);
            for j:=0 to k-1 do
               v_data := v_data + ' ';

            for j:=0 to 39 do
              if v_data = '' then InfoL.Holder[j] := chr(32) else InfoL.Holder[j] := v_data[j+1];
            xmlAN  := xmlAM.getNamedItem('id_bonus');
            InfoL.Bonus   := StrToInt(xmlAN.text);
            xmlAN  := xmlAM.getNamedItem('is_locked');
            InfoL.Locked  := StrToInt(xmlAN.text);
            xmlAN  := xmlAM.getNamedItem('reason_lock');
            v_data := Trim(xmlAN.text);
            k := 39-length(v_data);
            for j:=0 to k-1 do
               v_data := v_data + ' ';

            for j:=0 to 39 do
                 if v_data = '' then InfoL.WhyLock[j] := chr(32) else InfoL.WhyLock[j] := v_data[j+1];
            xmlAN  := xmlAM.getNamedItem('disclimit');
            InfoL.DiscLimit   := StrToFloat(xmlAN.text);
            xmlAN  := xmlAM.getNamedItem('unpay');
            InfoL.Unpay       := StrToInt(xmlAN.text);

            xmlAN  := xmlAM.getNamedItem('dopinfo');
            v_data := Trim(xmlAN.text);
            k := 199-length(v_data);
            for j:=0 to k-1 do
               v_data := v_data + ' ';
            for j:=0 to 199 do
                if v_data = '' then InfoL.DopInfo[j] := chr(32) else InfoL.DopInfo[j] := v_data[j+1];

            xmlAN  := xmlAM.getNamedItem('account');

            //if sizeof(InfoL) = sizeof(TCardInfoL) then
            InfoL.Account := StrToInt(xmlAN.text);

          end;
    end;
    except on e:Exception do
    begin
        WriteLog(e.Message);
        InfoL.Deleted := 1;
    end;
    end;

end;

function TranslateCode( Card: int64 ): int64;
var v_code
      : int64;

begin
        v_code := Card;
        if DM.add_code <> 0 then v_code := v_code + DM.add_code;
        TranslateCode := v_code;
end;

function GetCardInfo( Card: DWORD; Info: PCardInfo ): Integer; stdcall; export;
var i     : integer;
    s     : string;
    v_card: DWORD;
    InfoL : PCardInfoL;
begin
  result:=1;
  WriteLog('___________________________________________________________________________________________________');
  CoInitialize(nil);
  WriteLog('CoInitialize');
  WriteLog('After connect');
  try
    v_card:=TranslateCode(Card);
    WriteLog('Setting param id_card = '+IntToStr(v_Card));
    WriteLog('unit = '+IntToStr(Info.Deleted));
    InfoL := new (PCardInfoL);

    if DM.CheckCodeOmnom(v_card) then
    begin
       GetDataByCard(v_card, InfoL);
    end
    else
    begin
            if not CheckCon then Exit;
            if Assigned(con) then
               DM.dSetGetCardInfo.Connection := con;
            GetCardInfoSQL(v_card, InfoL);
    end;
    Info.Deleted := InfoL.Deleted;
    Info.Seize   := InfoL.Seize;
    Info.StopDate:= InfoL.StopDate;
    Info.Holy    := InfoL.Holy;
    Info.Manager := InfoL.Manager;
    Info.Discount:= InfoL.Discount;
    Info.Summa   := InfoL.Summa;
    for i:=0 to 39 do
        Info.Holder[i] := InfoL.Holder[i];
    Info.Bonus   := InfoL.Bonus;
    Info.Locked  := InfoL.Locked;
    for i:=0 to 39 do
           Info.WhyLock[i] := InfoL.WhyLock[i];
    Info.DiscLimit   := InfoL.DiscLimit;
    Info.Unpay       := InfoL.Unpay;
    for i:=0 to 199 do
        Info.DopInfo[i] := InfoL.DopInfo[i];

    WriteLog('Result = 0');
    WriteLog('Filling Info');
    WriteLog('is_deleted = '+IntToStr(Info.deleted));
    WriteLog('is_ejected = '+IntToStr(Info.Seize));
    WriteLog('is_expire = '+IntToStr(Info.StopDate));
    WriteLog('is_exist = '+IntToStr(Info.Holy));
    WriteLog('is_manager = '+IntToStr(Info.manager));
    WriteLog('id_discount = '+IntToStr(Info.discount));
    WriteLog('summa = '+FloatToStr(Info.summa));
    WriteLog('people = '+Info.Holder);
    WriteLog('id_bonus = '+IntToStr(Info.Bonus));
    WriteLog('is_locked = '+IntToStr(Info.Locked));
    WriteLog('reazon_lock = '+Info.WhyLock);
    WriteLog('DiscLimit = '+FloatToStr(Info.DiscLimit));
    WriteLog('Unpay = '+IntToStr(Info.Unpay));
    WriteLog('DopInfo = '+Info.DopInfo);
    WriteLog('id_shop = '+IntToStr(DM.id_shop));

    result := 0;
  finally
    WriteLog('DM.dSetGetCardInfo.Close');
    WriteLog('DM.conServer.Close');
    WriteLog('___________________________________________________________________________________________________');
  end;
end;

function Transaction( Card: DWORD; Info: PTransInfo ): Integer; stdcall; export;
var v_card : dword;
begin
  result:=1;
  WriteLog('___________________________________________________________________________________________________');
  CoInitialize(nil);
  WriteLog('CoInitialize');
  WriteLog('After connect');
  try
    v_card:=TranslateCode(Card);
    WriteLog('Setting param id_card');
    WriteLog('@id_card = '+IntToStr(v_Card));
    WriteLog('@id_transaction_type = '+IntToStr(Info.Kind));
    WriteLog('@summa = '+FloatToStr(Info.Summa));
    WriteLog('@id_shop = '+IntToStr(DM.id_shop));
    WriteLog('@date_op = '+IntToStr(Info.RKDate));
    WriteLog('@id_kassa = '+IntToStr(Info.RKUnit));
    WriteLog('@id_check = '+IntToStr(Info.RKCheck));
    if DM.CheckCodeOmnom(v_Card) then
    begin
            result := TransactByUrl(Card, PTransInfoL(Info));
            WriteLog('result ='+IntToStr(result));
    end
    else
    begin
            if not CheckCon then Exit;
            if Assigned(con) then
               DM.stpTransaction.Connection := con;
            result := TransactionSQL(v_card, PTransInfoL(Info));
            WriteLog('result ='+IntToStr(result));
    end;
    finally
      WriteLog('DM.conServer.Close');
      WriteLog('___________________________________________________________________________________________________');
    end;
end;
function GetCardMessage( Card: DWORD; Info: PMsgInfo ): Integer; stdcall; export;
var i : integer;
v_card: dword;
begin
  WriteLog('___________________________________________________________________________________________________');
  WriteLog('GetCardMessage');
  Result := 0;
  CoInitialize(nil);
  WriteLog('CoInitialize');

  {
  if not connect then
  begin
     result:=1;
     Exit;
  end;
}
  WriteLog('After connect');
  v_card:=TranslateCode(Card);
  //if DM.url <> '' then Exit;
  if DM.CheckCodeOmnom(v_Card) then Exit;


try
  WriteLog('Setting param id_card');
  DM.dSetCardMessage.Close;
  if not CheckCon then Exit;
  if Assigned(con) then
     DM.dSetCardMessage.Connection := con;

  result := CardMessageSQL(v_Card, Info);

   WriteLog('result ='+IntToStr(result));
  finally
    WriteLog('DM.conServer.Close');
    DM.dSetCardMessage.Close;
    WriteLog('___________________________________________________________________________________________________');
  end;
end;
procedure CheckInfoSend(p_xml : string; p_code: integer);
var
    Res, sXml
     : TFileStream;
 IdHTTP : TIdHttp;
nm_file_res, v_url
        : string;
xml     : TextFile;
  data  : TIdMultiPartFormDataStream;
  i     : integer;
ss      : TStringStream;
begin
    if DM.url_check = '' then
    begin
       WriteLog('Не указан url для сервера запросов');
       Exit;
    end;
try
    if not DirectoryExists(DM.curr_dir + 'Results\') then CreateDir(DM.curr_dir + 'Results\');
    nm_file_res
        := DM.curr_dir+ 'Results\';
    nm_file_res := nm_file_res + FormatDateTime('yyyymmdd',Date);
    nm_file_res := nm_file_res + FormatDateTime('hhmmsszzz',Time)+'_c.xml';

  System.Assign(xml,nm_file_res);
  Rewrite(xml);
  WriteLn(xml, p_xml);
  System.Close(xml);
except on e:Exception do
begin
          WriteLog(Format('ошибка при записи файла %s  %s',[nm_file_res, e.message]));
          Exit;
end;
end;
    v_url := DM.url_check;
    Res  := TFileStream.Create('result.log', fmCreate);
    ss := TStringStream.Create('');
    ss.WriteString(trim(p_xml));
    v_url := StringReplace(v_url, '#code#', IntToStr(p_code), [rfReplaceAll]);
    IdHTTP := TidHttp.Create(nil);
    try
           IdHTTP.Request.ContentType := 'text/html';
           IdHTTP.Request.Accept := 'text/html';
           IdHTTP.Post(v_url,ss, res);
           WriteLog(Format('отправка IdHTTP.Post %s на адрес %s',[nm_file_res, v_url]));
    except on e:Exception do
    begin
               WriteLog(Format('ошибка при IdHTTP.Post %s %s %s',[e.message, v_url, ss.DataString]));
               FreeAndNil(res);
               if Assigned(ss) then FreeAndNil(ss);
               FreeAndNil(IdHTTP);
    end;
    end;
    FreeAndNil(res);
    FreeAndNil(IdHTTP);
    if Assigned(ss) then FreeAndNil(ss);

end;
function CheckInfo( Card: DWORD; Info: Pointer; Size: DWORD ): Integer; stdcall;
var
    str    : string;
    v_card : dword;
    wtxt   : WideString;
begin
  Result := 0;
  v_card:=TranslateCode(Card);
  WriteLog('CheckInfo for Card ='+IntToStr(v_Card));
  if Size > 0 then
  begin
  SetString(str, PChar(Info), Size);
  if DM.xml_nodecode = 0 then
     OEMToAnsi(PChar(str),PChar(str));
  end;
  WriteLog('str ='+str);
  if str = '' then
     exit;

  str := ReplaceXMLStr(str);
  if DM.utf8_2_ansi > 0 then
     str := Utf8ToAnsi(str);
  CoInitialize(nil);
  Result := 0;
  WriteLog('CoInitialize');
  //if DM.url <> '' then Exit;
  if DM.CheckCodeOmnom(v_Card) then Exit;

  if not CheckCon then Exit;
  if Assigned(con) then
     DM.stpSaveCheck.Connection := con;
     
  CheckInfoCommon( v_Card, str);

  if DM.url_check <> '' then
     CheckInfoSend(str, card);

  Result := 0;
end;
function GetCardImage( Card: DWORD; Info: PImageInfo ): Integer; stdcall; export;
var v_file_name : string;
    attrib      : word;
    i, FileAttrs
                : integer;
    v_card      : dword;
    sr          : TSearchRec;
begin
  WriteLog('___________________________________________________________________________________________________');
  WriteLog('GetCardImage');
  CoInitialize(nil);
  WriteLog('CoInitialize');
  Result := 0;
  v_card:=TranslateCode(Card);
  if DM.CheckCodeOmnom(v_Card) then Exit;

  WriteLog('After connect');
  try
    WriteLog('Setting param id_card');
    if not CheckCon then Exit;
    if Assigned(con) then
       DM.dSetPeople.Connection := con;
    result := GetCardImageSQL(v_card, Info);
  finally
    WriteLog('DM.conServer.Close');
    DM.dSetPeople.Close;
    WriteLog('___________________________________________________________________________________________________');
  end;
  WriteLog('___________________________________________________________________________________________________');
end;

function GetDiscLevelInfo( Card: DWORD; Info: PDLInfo ): Integer; stdcall; export;
begin
  WriteLog('___________________________________________________________________________________________________');
  WriteLog('GetDiscLevelInfo');
  Result := 0;
end;
{получить дополнительную информацию о карте}
Function GetDopInfo( Card: Integer; var Info: TDopInfo ): BOOL; stdcall; export;
var v_code : string;
begin
  WriteLog('___________________________________________________________________________________________________');
  WriteLog('GetDopInfo');
  //Info.BirthDay : Longint; //день рождения (0 -> 30/12/1899)
  v_code := IntToStr(card);
  Move( v_code[1], Info.Tel1, Length(v_code));
  Move( v_code[1], Info.Tel2, Length(v_code));
  Result := true;
end;

function GetCardInfoL( Card: int64; Restaurant, UnitNo: DWORD; Info: PCardInfoL ): Integer; stdcall; export;
var i     : integer;
    s     : string;
    v_card:int64;
begin
  result:=1;
  WriteLog('___________________________________________________________________________________________________');
  CoInitialize(nil);
  WriteLog('CoInitialize');
  try
    v_card:=TranslateCode(Card);
    WriteLog('Setting param id_card = '+FloatToStr(v_Card));
    WriteLog('unit = '+IntToStr(UnitNo));
    WriteLog('Restaurant = '+IntToStr(Restaurant));
    if DM.CheckCodeOmnom(Card) then
       GetDataByCard(v_Card, Info, UnitNo )
    else
    begin
            if not CheckCon then Exit;
            DM.dSetGetCardInfo.Close;
            if Assigned(con) then
               DM.dSetGetCardInfo.Connection := con;
            GetCardInfoSQL(Card, Info, UnitNo);

    end;
    WriteLog('Result = 0');
    WriteLog('Filling Info');
    WriteLog('is_deleted = '+IntToStr(Info.deleted));
    WriteLog('is_ejected = '+IntToStr(Info.Seize));
    WriteLog('is_expire = '+IntToStr(Info.StopDate));
    WriteLog('is_exist = '+IntToStr(Info.Holy));
    WriteLog('is_manager = '+IntToStr(Info.manager));
    WriteLog('id_discount = '+IntToStr(Info.discount));
    WriteLog('summa = '+FloatToStr(Info.summa));
    WriteLog('people = '+Info.Holder);
    WriteLog('id_bonus = '+IntToStr(Info.Bonus));
    WriteLog('is_locked = '+IntToStr(Info.Locked));
    WriteLog('reazon_lock = '+Info.WhyLock);
    WriteLog('DiscLimit = '+FloatToStr(Info.DiscLimit));
    WriteLog('Unpay = '+IntToStr(Info.Unpay));
    WriteLog('DopInfo = '+Info.DopInfo);
    WriteLog('id_shop = '+IntToStr(DM.id_shop));
    WriteLog('Account = '+IntToStr(Info.Account));

    result := 0;
  finally
    if assigned(DM.dSetGetCardInfo.Connection) then
    begin
       DM.dSetGetCardInfo.Connection.Close;
       DM.dSetGetCardInfo.Connection := nil;
    end;
    WriteLog('DM.dSetGetCardInfo.Close');
    WriteLog('DM.conServer.Close');
    WriteLog('___________________________________________________________________________________________________');
  end;
end;

function TransactionL( Account: DWORD; Info: PTransInfoL ): Integer; stdcall; export;
begin
  result:=1;
  WriteLog('___________________________________________________________________________________________________');
  CoInitialize(nil);
  WriteLog('CoInitialize');
  WriteLog('Before connect');
  try
    WriteLog('Setting param id_card');
    //if DM.url <> '' then
    if DM.CheckCodeOmnom(Account) then
    begin
            result := TransactByUrl(Account, Info);
            WriteLog('@id_card = '+IntToStr(Account));
            WriteLog('@id_transaction_type = '+IntToStr(Info.Kind));
            WriteLog('@summa = '+FloatToStr(Info.Summa));
            WriteLog('@id_shop = '+IntToStr(DM.id_shop));
            WriteLog('@date_op = '+IntToStr(Info.RKDate));
            WriteLog('@id_kassa = '+IntToStr(Info.RKUnit));
            WriteLog('@id_check = '+IntToStr(Info.RKCheck));
            WriteLog('result ='+IntToStr(result));
    end
    else
    begin
        if not CheckCon then Exit;
        if Assigned(con) then
                DM.stpTransaction.Connection := con;
        WriteLog('@id_card = '+IntToStr(Account));
        WriteLog('@id_transaction_type = '+IntToStr(Info.Kind));
        WriteLog('@summa = '+FloatToStr(Info.Summa));
        WriteLog('@id_shop = '+IntToStr(DM.id_shop));
        WriteLog('@date_op = '+IntToStr(Info.RKDate));
        WriteLog('@id_kassa = '+IntToStr(Info.RKUnit));
        WriteLog('@id_check = '+IntToStr(Info.RKCheck));

        result := TransactionSQL(Account,Info);
    end;
  finally
    WriteLog('DM.conServer.Close');
    WriteLog('___________________________________________________________________________________________________');
  end;
end;

function GetCardMessage2L( Account: DWORD; Info: PMsgInfo ): Integer; stdcall;
var i : integer;
begin
  WriteLog('___________________________________________________________________________________________________');
  WriteLog('GetCardMessage2L');
  Result := 0;
  //if DM.url <> '' then Exit;
  if DM.CheckCodeOmnom(Account) then Exit;

  CoInitialize(nil);
  WriteLog('CoInitialize');
  WriteLog('Before connect');
try
  WriteLog('Setting param id_card');
  if not CheckCon then Exit;
  if Assigned(con) then
     DM.dSetCardMessage2.Connection := con;
     result := GetCardMessage2LSQL( Account, Info);
     WriteLog('result ='+IntToStr(result));
  finally
    WriteLog('___________________________________________________________________________________________________');
  end;
  Result := 0;
end;

function GetCardMessageL( Account: DWORD; Info: PMsgInfo ): Integer; stdcall; export;
var i : integer;
begin
  WriteLog('___________________________________________________________________________________________________');
  WriteLog('GetCardMessageL');
  Result := 0;
  //if DM.url <> '' then Exit;
  if DM.CheckCodeOmnom(Account) then Exit;

  CoInitialize(nil);
  WriteLog('CoInitialize');
  WriteLog('Before connect');
try
  WriteLog('Setting param id_card');
  if not CheckCon then Exit;
  if Assigned(con) then
     DM.dSetCardMessage.Connection := con;

    result := CardMessageSQL(Account, Info);
    WriteLog('result ='+IntToStr(result));
  finally
    WriteLog('___________________________________________________________________________________________________');
  end;
end;

function CheckInfoL( Account: DWORD; Info: Pointer; Size: DWORD ): Integer; stdcall;
var
    str    : string;
    xmlDoc : IXMLDOMDocument;
begin
  WriteLog('CheckInfoL for Account ='+IntToStr(Account));
  if Size > 0 then
  begin
  SetString(str, PChar(Info), Size);
  if DM.xml_nodecode = 0 then
     OEMToAnsi(PChar(str),PChar(str));
  end;
  Result := 0;
  if str = '' then
     exit;
  str := ReplaceXMLStr(str);
  if DM.utf8_2_ansi > 0 then
     str := Utf8ToAnsi(str);

  WriteLog('str ='+str);
  //if DM.url <> '' then
  if DM.CheckCodeOmnom(Account) then
  begin
        CheckInfoSend(str, Account);
        Exit;
  end;
  CoInitialize(nil);
  WriteLog('CoInitialize');
  if not CheckCon then Exit;
  if Assigned(con) then
     DM.stpSaveCheck.Connection := con;

  CheckInfoCommon(Account, str);
  if DM.url_check <> '' then
     CheckInfoSend(str, Account);

  Result := 0;
end;

function GetCardImageL( Account: DWORD; Info: PImageInfo ): Integer; stdcall; export;
var v_file_name : string;
    attrib      : word;
    i, FileAttrs
                : integer;
    sr          : TSearchRec;
begin
  WriteLog('___________________________________________________________________________________________________');
  WriteLog('GetCardImageL');
  CoInitialize(nil);
  WriteLog('CoInitialize');
  WriteLog('Before connect');
  //if DM.url <> '' then Exit;
  if DM.CheckCodeOmnom(Account) then Exit;
  try
    WriteLog('Setting param id_card');
   if not CheckCon then Exit;
   if Assigned(con) then
      DM.dSetPeople.Connection := con;

    result := GetCardImageSQL(Account, Info);
  finally
    WriteLog('___________________________________________________________________________________________________');
  end;
  WriteLog('___________________________________________________________________________________________________');
end;

function GetDiscLevelInfoL( Account: DWORD; Info: PDLInfo ): Integer; stdcall; export;
begin
  WriteLog('___________________________________________________________________________________________________');
  WriteLog('GetDiscLevelInfo');
  Result := 0;
end;

function TransactionPacketL( Count: Integer; List: PTransList ): Integer; stdcall;
var i : integer;
   pEl: PTransList;
begin
  Result := 1;
  WriteLog('___________________________________________________________________________________________________');
  WriteLog('TransactionPacketL');
  for i:= 0 to Count-1 do
  begin
      pEl := PTransList(Cardinal(Pointer(List)) + i*sizeof(TTransList));
      Result := TransactionL( pEl.Account, pEl.Info);
      if Result <> 0 then Exit;
  end;
end;
function GetCardInfoEx(
  Card: Int64; Restaurant, UnitNo: DWORD;
  Info: PCardInfoEx;
  InpBuf: Pointer; InpLen: DWORD; InpKind: Word;
  var OutBuf: Pointer; var OutLen: DWORD; var OutKind: Word
  ): Integer; stdcall;

var i  : integer;
 str   : string;
 v_card:int64;
 InfoL : PCardInfoL;
begin

  result:=1;
  WriteLog('___________________________________________________________________________________________________');
  CoInitialize(nil);
  WriteLog('CoInitialize');
  try
    v_card:=TranslateCode(Card);
    WriteLog('Setting param id_card = '+FloatToStr(v_Card));
    WriteLog('unit = '+IntToStr(UnitNo));
    WriteLog('Restaurant = '+IntToStr(Restaurant));
    WriteLog('InpKind = '+IntToStr(InpKind));
    if InpLen > 0 then
    begin
    SetString(str, PChar(InpBuf), InpLen);
    if DM.xml_nodecode = 0 then
       OEMToAnsi(PChar(str),PChar(str));
    end;
    if Assigned(OutBuf) then
    begin
       OutBuf := PChar(str);
       OutLen := InpLen;
       OutKind:= InpKind;
    end;
    // Запишем xml в базу.
    if str <> '' then
    begin
        if not CheckCon then Exit;
        str := ReplaceXMLStr(str);
        if DM.utf8_2_ansi > 0 then
           str := Utf8ToAnsi(str);

        WriteLog('str ='+str);
        if Assigned(con) then
        DM.stpSaveCheck.Connection := con;

        DM.stpSaveCheck.Close;
        DM.stpSaveCheck.Parameters.ParamByName('@id_card').Value             := FloatToStr(v_Card);
        DM.stpSaveCheck.Parameters.ParamByName('@txt').Value                 := str;
        DM.stpSaveCheck.Parameters.ParamByName('@type').Value                := 1;
        // Здесь прилетает код карты - надо в процедуре это указать
        if DM.version > 0 then
           DM.stpSaveCheck.Parameters.ParamByName('@version').Value := 403;
        try
                DM.stpSaveCheck.ExecProc;
        except on e: exception do
                WriteLog(Format('Ошибка при выполнении процедуры %s ',[e.Message]));
        end;
    end;
    Info.Deleted := 1;
    Info.Seize   := 1;
    Info.StopDate:= 1;
    Info.Holy    := 1;
    Info.Manager := 0;
    Info.Discount:= 0;
    Info.Summa   := 0;
    for i:=0 to 39 do
        Info.Holder[i] := chr(32);
    Info.Bonus   := 0;
    Info.Locked  := 1;
    for i:=0 to 255 do
        Info.WhyLock[i] := chr(32);
    Info.DiscLimit   := 0;
    Info.Unpay       := 0;
    for i:=0 to 255 do
        Info.DopInfo[i] := chr(32);
    Info.Account      := 0;

    InfoL := new(PCardInfoL);

    //if DM.url <> '' then
    if DM.CheckCodeOmnom(v_Card) then
    begin
       GetDataByCard(Card, InfoL);
    end
    else
    begin
            if not CheckCon then Exit;
            DM.dSetGetCardInfo.Close;
            if Assigned(con) then
               DM.dSetGetCardInfo.Connection := con;
            GetCardInfoSQL(v_card, InfoL, UnitNo);

    end;
    Info.Deleted := InfoL.Deleted;
    Info.Seize   := InfoL.Seize;
    Info.StopDate:= InfoL.StopDate;
    Info.Holy    := InfoL.Holy;
    Info.Manager := InfoL.Manager;
    Info.Discount:= InfoL.Discount;
    Info.Summa   := InfoL.Summa;
    for i:=0 to 39 do
              Info.Holder[i] := InfoL.Holder[i];
    Info.Bonus   := InfoL.Bonus;
    Info.Locked  := InfoL.Locked;
    for i:=0 to 255 do
              Info.WhyLock[i] := InfoL.WhyLock[i];

    Info.DiscLimit   := InfoL.DiscLimit;
    Info.Unpay       := InfoL.Unpay;
    for i:=0 to 255 do
              Info.DopInfo[i] := InfoL.DopInfo[i];
    Info.Account      := InfoL.Account;

    Info.Sums[2] := InfoL.Sums[2];
    Info.Sums[3] := InfoL.Sums[3];

    WriteLog('Result = 0');
    WriteLog('Filling Info');
    WriteLog('is_deleted = '+IntToStr(Info.deleted));
    WriteLog('is_ejected = '+IntToStr(Info.Seize));
    WriteLog('is_expire = '+IntToStr(Info.StopDate));
    WriteLog('is_exist = '+IntToStr(Info.Holy));
    WriteLog('is_manager = '+IntToStr(Info.manager));
    WriteLog('id_discount = '+IntToStr(Info.discount));
    WriteLog('summa = '+FloatToStr(Info.summa));
    WriteLog('people = '+Info.Holder);
    WriteLog('id_bonus = '+IntToStr(Info.Bonus));
    WriteLog('is_locked = '+IntToStr(Info.Locked));
    WriteLog('reazon_lock = '+Info.WhyLock);
    WriteLog('DiscLimit = '+FloatToStr(Info.DiscLimit));
    WriteLog('Unpay = '+IntToStr(Info.Unpay));
    WriteLog('DopInfo = '+Info.DopInfo);
    WriteLog('id_shop = '+IntToStr(DM.id_shop));
    WriteLog('Account = '+IntToStr(Info.Account));
    WriteLog('Summa2 = '+FloatToStr(Info.Sums[2]));
    WriteLog('Summa3 = '+FloatToStr(Info.Sums[3]));
    result := 0;
  finally
    Dispose(InfoL);
    if assigned(DM.dSetGetCardInfo.Connection) then
    begin
       DM.dSetGetCardInfo.Connection.Close;
       DM.dSetGetCardInfo.Connection := nil;
    end;
    WriteLog('DM.dSetGetCardInfo.Close');
    WriteLog('DM.conServer.Close');
    WriteLog('___________________________________________________________________________________________________');
  end;

end;
function TransactionsEx(
  Count: DWORD; List: PTransListEx;
  InpBuf: Pointer; InpLen: DWORD; InpKind: Word;
  var OutBuf: Pointer; var OutLen: DWORD; var OutKind: Word
  ): Integer; stdcall;
var i : integer;
   pEl : PTransListEx;
   Info: PTransInfoL;
   str: string;
begin
  Result := 1;
  if Count = 0 then Exit;
  WriteLog('___________________________________________________________________________________________________');
  WriteLog('TransactionsEx');
  if InpLen > 0 then
  begin
    SetString(str, PChar(InpBuf), InpLen);
    if DM.xml_nodecode = 0 then
       OEMToAnsi(PChar(str),PChar(str));
  end;
  for i:= 0 to Count-1 do
  begin
      pEl := PTransListEx(Cardinal(Pointer(List)) + i*sizeof(TTransListEx));
      Info:= new(PTransInfoL);
      Info.Kind         := pEl.Info.Kind;
      Info.Summa        := pEl.Info.Summa;
      Info.Restaurant   := pEl.Info.Restaurant;
      Info.RKDate       := pEl.Info.RKDate;
      Info.RKUnit       := pEl.Info.RKUnit;
      Info.RKCheck      := pEl.Info.RKCheck;
      Info.Size         := SizeOf(Info);
      Result := TransactionL( pEl.Info.Account, Info);
      Dispose( Info );
      //if Result <> 0 then Exit;
  end;
  // Запишем xml в базу.
  if str <> '' then
  begin
        if Assigned(pEl) then
        begin
        if not CheckCon then Exit;
        str := ReplaceXMLStr(str);
        if DM.utf8_2_ansi > 0 then
           str := Utf8ToAnsi(str);

        WriteLog('str ='+str);
        if Assigned(con) then
        DM.stpSaveCheck.Connection := con;

        DM.stpSaveCheck.Close;
        DM.stpSaveCheck.Parameters.ParamByName('@id_card').Value             := FloatToStr(pEl.Info.Account);
        DM.stpSaveCheck.Parameters.ParamByName('@txt').Value                 := str;
        DM.stpSaveCheck.Parameters.ParamByName('@type').Value                := 2;
        if DM.version > 0 then
           DM.stpSaveCheck.Parameters.ParamByName('@version').Value := DM.version;
        try
                DM.stpSaveCheck.ExecProc;
        except on e: exception do
                WriteLog(Format('Ошибка при выполнении процедуры %s ',[e.Message]));
        end;
        end;
        if DM.url_check <> '' then
           CheckInfoSend(str, pEl.Info.Account);
  end;

end;
function GetCardImageEx( Card: Int64; Info: Pointer ): Integer; stdcall;
begin
  Result := 1;
  WriteLog('___________________________________________________________________________________________________');
  WriteLog('GetCardImageEx');
end;

function CQFindA(Kind: Byte;StringSize: Byte; StringData: string; ErrorCode: Byte; var Account: integer;
        var CardData: int64; var HolderSize: byte; var HolderText: string): Integer; stdcall;
begin
  WriteLog('___________________________________________________________________________________________________');
  WriteLog('CQFindA');
  Account := 0;
  CardData := 0;
  HolderSize := 0;
  HolderText := '';
  result := 0;
end;

function FindEmail( Email: PAnsiChar; Info: PEmailInfo ): Integer; stdcall;
var i : integer;
    name : string;
begin
  WriteLog('___________________________________________________________________________________________________');
  WriteLog('FindEmail: ' + Email);

  if Assigned(con) then
     DM.dSetFindEmail.Connection := con;
  GetEmailSQL(Email, Info);

  for i:=0 to Length(name) do
  begin
     Info.name[i] := name[i];
  end;
  WriteLog('Account: ' + IntToStr(Info.Account));
  WriteLog('Card64: ' + IntToStr(Info.Card64));
  WriteLog('Name: ' + name);

  result := 0;
end;
exports
  GetCardInfo,
  Transaction,
  GetCardImage,
  GetCardMessage,
  CheckInfo,
  GetDiscLevelInfo,
  GetDopInfo,
  GetCardInfoL,
  TransactionL,
  GetCardMessage2L,
  GetCardMessageL,
  CheckInfoL,
  GetCardImageL,
  GetDiscLevelInfoL,
  TransactionPacketL,
  GetCardInfoEx,
  TransactionsEx,
  GetCardImageEx,
  CQFindA,
  FindEmail
  ;

var ini : TIniFile;
    FileName, s, v_list
        : String;
    lstTest : TStringList;
begin
  WriteLog('___________________________________________________________________________________________________');
  WriteLog('Loading...');
  CoInitialize(nil);
  WriteLog('CoInitialize');
  try
  FileName := GetName;
  WriteLog(FileName);
  FileName := ExtractFileName(FileName);
  if Length(FileName) > 0 then
     SetLength(FileName,Length(FileName)-3);
  FileName := ExtractFilePath(GetName)+FileName+'ini';
  WriteLog(FileName);
  DM  := TDM.Create(nil);
  WriteLog('Перед считыванием ini');
  ini := TIniFile.Create(FileName);
  WriteLog('ini = '+FileName);
  except on e:exception do
  begin
        WriteLog('Ошибка '+e.Message);
  end;
  end;
  try
    if ini.ReadInteger('settings','version',403) > 500 then
      {$DEFINE VER503}
    WriteLog('Reading connection string');
    DM.curr_dir := ExtractFilePath(GetName);
    //DM.LogFilesPath := DM.curr_dir+'LogFiles\';
    DM.v_conn   := ini.ReadString('settings','connection','');
    DM.v_conn_r := ini.ReadString('settings','connection_r','');
    DM.id_shop                    := ini.ReadInteger('settings','id_shop',0);

    DM.xml_nodecode               := ini.ReadInteger('settings','xml_nodecode',0);
    DM.utf8_2_ansi                := ini.ReadInteger('settings','utf8_2_ansi',0);
    DM.dSetGetCardInfo.ConnectionString := DM.v_conn;
    DM.qTemp.ConnectionString           := DM.v_conn;
    DM.dSetCardMessage.ConnectionString := DM.v_conn;
    DM.dSetCardMessage2.ConnectionString:= DM.v_conn;
    DM.dSetPeople.ConnectionString      := DM.v_conn;
    DM.stpTransaction.ConnectionString  := DM.v_conn;
    DM.stpSaveCheck.ConnectionString    := DM.v_conn;
    DM.dSetFindEmail.ConnectionString   := DM.v_conn;

    DM.url                              := ini.ReadString('settings','url','');
    DM.send_info                        := ini.ReadString('settings','send_info','');
    DM.send_transact                    := ini.ReadString('settings','send_transact','');
    DM.version                          := ini.ReadInteger('settings','version', 406);
    DM.add_code                         := ini.ReadInteger('settings','ADD_CODE', 0);
    DM.url_check                        := ini.ReadString ('Settings', 'URL_CHECK'  , '');
    DM.logformat                        := ini.ReadString ('Settings', 'logformat'  , '');
    v_list
                := ini.ReadString ('Settings', 'URL_PARAMS'        , '');
    if v_list <> '' then
       DM.lstUrlP.Text
                  := StringReplace(v_list,',',#13#10,[rfReplaceAll]);
    v_list
                := ini.ReadString ('Settings', 'URL_VALUES'        , '');
    if v_list <> '' then
       DM.lstUrlV.Text
                  := StringReplace(v_list,',',#13#10,[rfReplaceAll]);
    v_list
                := ini.ReadString ('Settings', 'CODE_OMNOM'        , '');

    if v_list <> '' then
    begin
        lstTest := TStringList.Create;
        lstTest.Text
                  := StringReplace(v_list,'-',#13#10,[rfReplaceAll]);

        DM.omnom_s := StrToInt(lstTest[0]);
        DM.omnom_e := StrToInt(lstTest[1]);
        WriteLog('DM.omnom_s = '+IntToStr(DM.omnom_s));
        WriteLog('DM.omnom_e = '+IntToStr(DM.omnom_e));

        FreeAndNil(lstTest);
    end;
    v_list
                := ini.ReadString ('Settings', 'replace_str'        , '');
    if v_list <> '' then
       DM.lstXMLStr.Text
                  := StringReplace(v_list,',',#13#10,[rfReplaceAll]);

    WriteLog('DM.conServer.ConnectionString = '+DM.v_conn);
    WriteLog('Finish reading connection string');
    WriteLog('___________________________________________________________________________________________________');

    s := DM.curr_dir +'\test.bat';
    if FileExists(DM.curr_dir +'\test.bat') then
       ShellExecute(0,'open',PChar(s),nil,nil,SW_SHOW);
  finally
    FreeAndNil(ini);
  end;

end.
