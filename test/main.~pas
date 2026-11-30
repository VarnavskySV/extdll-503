unit main;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  IdHTTP, IdMultiPartFormData,StdCtrls, ComCtrls, common, IdBaseComponent,
  IdComponent, IdIOHandler, IdIOHandlerSocket, IdSSLOpenSSL;

type

  TGetCardInfo = function ( Card: DWORD; Info: PCardInfo ): Integer; stdcall;
  TTransaction = function ( Card: DWORD; Info: PTransInfo ): Integer; stdcall;
  TGetCardImage = function ( Card: DWORD; Info: PImageInfo ): Integer; stdcall;

  function GetCardImage( Card: DWORD; Info: PImageInfo ): Integer; stdcall; external '..\Extdll.dll';
  function GetCardInfoL( Card: int64; Restaurant, UnitNo: DWORD; Info: PCardInfoL ): Integer;  stdcall; external '..\Extdll.dll';
  function TransactionL( Account: DWORD; Info: PTransInfoL ): Integer; stdcall; external '..\Extdll.dll';
  function TransactionsEx(
  Count: DWORD; List: PTransListEx;
  InpBuf: Pointer; InpLen: DWORD; InpKind: Word;
  var OutBuf: Pointer; var OutLen: DWORD; var OutKind: Word
  ): Integer; stdcall; external '..\Extdll.dll';
  function GetCardInfoEx(
  Card: Int64; Restaurant, UnitNo: DWORD;
  Info: PCardInfoEx;
  InpBuf: Pointer; InpLen: DWORD; InpKind: Word;
  var OutBuf: Pointer; var OutLen: DWORD; var OutKind: Word
  ): Integer; stdcall; external '..\Extdll.dll';

type
  TForm1 = class(TForm)
    iCode: TEdit;
    Button4: TButton;
    Button5: TButton;
    Button6: TButton;
    Button7: TButton;
    Label1: TLabel;
    Label2: TLabel;
    iDate: TDateTimePicker;
    Label3: TLabel;
    iCheck: TEdit;
    Label4: TLabel;
    iKassa: TEdit;
    Label5: TLabel;
    iSumma: TEdit;
    Label6: TLabel;
    iType: TComboBox;
    btnCheck: TButton;
    IdSSLIOHandler: TIdSSLIOHandlerSocket;
    procedure btnFileClick(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Button6Click(Sender: TObject);
    procedure Button7Click(Sender: TObject);
    procedure Button8Click(Sender: TObject);
    procedure Button9Click(Sender: TObject);
    procedure btnCheckClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    is_load : integer;
  end;

var
  Form1         : TForm1;
  CardInfoL     : PCardInfoL;
  Info          : PCardInfoEx;

implementation


{$R *.DFM}


procedure TForm1.btnFileClick(Sender: TObject);
var v_handle:HWND;
begin
  v_handle := FindWindow('TfMain',nil);
  v_handle := FindWindow(nil,'fMain');
  v_handle := $FFFF;
  if v_handle > 0 then
     PostMessage(v_handle,wm_user+8,0,StrToInt(iCode.Text));
end;

procedure TForm1.Button2Click(Sender: TObject);
var
    CardInfo     : PCardInfo;
    ProcTransact : PTransInfo;
    ImageInfo    : PImageInfo;

begin
        if is_load = 0 then
        begin
           LoadLibrary('..\Extdll.dll');
           is_load := 1;
        end;
        if TButton(Sender).Tag = 0 then
        begin

        CardInfo := new (PCardInfo);
        end
        else
        begin
        ProcTransact := new (PTransInfo);
        ProcTransact.Kind := iType.ItemIndex;
        ProcTransact.Summa := StrToFloat(iSumma.Text) * 100;
        ProcTransact.Restaurant := StrToInt(iKassa.Text);
        ProcTransact.RKDate := Trunc(iDate.Date);
        ProcTransact.RKUnit := StrToInt(iKassa.Text);
        ProcTransact.RKCheck:= StrToInt(iCheck.Text);
        //Transaction(StrToInt(iCode.Text),ProcTransact);
        end;
end;

procedure TForm1.Button4Click(Sender: TObject);
var
    ProcTransact : PTransInfoL;
    ImageInfo    : PImageInfo;

begin
        if is_load = 0 then
        begin
           LoadLibrary('..\Extdll.dll');
           is_load := 1;
        end;
        if TButton(Sender).Tag = 0 then
        begin
        if not Assigned(CardInfoL) then
           CardInfoL := new (PCardInfol);
        GetCardInfol(StrToInt64(iCode.Text), 0,0,CardInfoL);
        end
        else
        begin
        if not Assigned(CardInfoL) then
           CardInfoL := new (PCardInfol);
        GetCardInfol(StrToInt(iCode.Text), 0,0,CardInfoL);
        ProcTransact := new (PTransInfol);
        ProcTransact.Kind := iType.ItemIndex;
        ProcTransact.Summa := StrToFloat(iSumma.Text) * 100;
        ProcTransact.Restaurant := StrToInt(iKassa.Text);
        ProcTransact.RKDate := Trunc(iDate.Date);
        ProcTransact.RKUnit := StrToInt(iKassa.Text);
        ProcTransact.RKCheck:= StrToInt(iCheck.Text);
        Transactionl(CardInfoL.Account,ProcTransact);
        end;
end;

procedure TForm1.Button6Click(Sender: TObject);
var
  Card: Int64;
  Restaurant, UnitNo: DWORD;
  //Info: PCardInfoEx;
  InpBuf: Pointer;
  InpLen: DWORD; InpKind: Word;
  OutBuf: Pointer;
  OutLen: DWORD;
  OutKind: Word;
  s, s1  : string;
begin
        if is_load = 0 then
        begin
           LoadLibrary('..\Extdll.dll');
           is_load := 1;
        end;
        if not Assigned(Info) then
           Info := new (PCardInfoEx);
         s := '';

         s1:= '';
        InpBuf := PChar(s);
        InpLen := Length(s);
        OutBuf := PChar(s1);
        GetCardInfoEx( StrToInt64(iCode.Text),0, StrToInt(iKassa.Text), Info, InpBuf, InpLen, 0, OutBuf,OutLen,OutKind);
        //s1 := PChar(OutBuf);
        //ShowMessage(s1);
end;

procedure TForm1.Button7Click(Sender: TObject);
var
  Count: DWORD;
  List: PTransListEx;
  InpBuf: Pointer;
  InpLen: DWORD;
  InpKind: Word;
  OutBuf: Pointer;
  OutLen: DWORD;
  OutKind: Word;
  s     : string;
begin
        Button6.Click();
        List := new (PTransListEx);
        List.Info := new(PTransInfoEx);
        List.Info.Account       := Info.Account;
        List.Info.Kind          := iType.ItemIndex;
        List.Info.Summa         := StrToFloat(iSumma.Text) * 100;
        List.Info.Restaurant    := StrToInt(iKassa.Text);
        List.Info.RKDate        := Trunc(iDate.Date);
        List.Info.RKUnit        := StrToInt(iKassa.Text);
        List.Info.RKCheck       := StrToInt(iCheck.Text);
        InpBuf := PChar(s);
        InpLen := Length(s);
        TransactionsEx(1, List, InpBuf, InpLen, InpKind, OutBuf,OutLen,OutKind  );
        //Dispose( Info );

end;

procedure TForm1.Button8Click(Sender: TObject);
var
  List : PTransListEx;
  pEl  : PTransListEx;
  pTI  : PTransInfoEx;
  InpBuf: Pointer;
  InpLen: DWORD;
  InpKind: Word;
  OutBuf: Pointer;
  OutLen: DWORD;
  OutKind: Word;
  s     : string;
  aTransInfo: array[0..1] of TTransInfoEx;
  aTransList: array[0..1] of TTransListEx;
begin
{
        List := new(PTransListEx);
        pEl := PTransListEx(Cardinal(Pointer(List)));

        pEl.Account            := StrToInt(Edit1.Text);
        pEl.Info := new(PTransInfoEx);
        pEl.Info.Account       := StrToInt(Edit1.Text);
        pEl.Info.Kind          := 0;
        pEl.Info.Summa         := 12300;
        pEl.Info.Restaurant    := 99;
        pEl.Info.RKDate        := 47000;
        pEl.Info.RKUnit        := 99;
        pEl.Info.RKCheck       := 99;

        //List[1] := new (PTransListEx);
        //List[1].Info := new(PTransInfoEx);
        //List[1].Account            := StrToInt(Edit1.Text);
        //List[1].Info.Kind          := 1;
        //List[1].Info.Summa         := 12300;
        //List[1].Info.Restaurant    := 99;
        //List[1].Info.RKDate        := 47000;
        //List[1].Info.RKUnit        := 99;
        //List[1].Info.RKCheck       := 99;

        TransactionsEx(1, List, InpBuf, InpLen, InpKind, OutBuf,OutLen,OutKind  );
}
        InpBuf := PChar(s);
        InpLen := Length(s);
        pTI := new(PTransInfoEx);
        pTI.Account       := StrToInt(iCode.Text);

        pTI.Kind          := 0;

        pTI.Summa         := 12300;

        pTI.Restaurant    := 99;

        pTI.RKDate        := 47000;

        pTI.RKUnit        := 99;

        pTI.RKCheck       := 99;
        pTI.Size       := sizeof(TTransInfoEx);
        pTI.Card       := 0;
        pTI.HolderId   := 0;
        pTI.VatSumA    :=0;
        pTI.VatPrcA    :=0;
        pTI.VatSumB    :=0;
        pTI.VatPrcB    :=0;
        pTI.VatSumC    :=0;
        pTI.VatPrcC    :=0;
        pTI.VatSumD    :=0;
        pTI.VatPrcD    :=0;
        pTI.VatSumE    :=0;
        pTI.VatPrcE    :=0;
        pTI.VatSumF    :=0;
        pTI.VatPrcF    :=0;
        pTI.VatSumG    :=0;
        pTI.VatPrcG    :=0;
        pTI.VatSumH    :=0;
        pTI.VatPrcH    :=0;

        aTransList[0].Info    := pTI;
        //aTransList[0].Account := StrToInt(Edit1.Text);


        aTransInfo[1].Account       := StrToInt(iCode.Text);

        aTransInfo[1].Kind          := 1;

        aTransInfo[1].Summa         := 12300;

        aTransInfo[1].Restaurant    := 99;

        aTransInfo[1].RKDate        := 47000;

        aTransInfo[1].RKUnit        := 99;

        aTransInfo[1].RKCheck       := 99;



        //aTransList[1].Account := aTransInfo[1].Account;

        aTransList[1].Info    := @aTransInfo[1];




        List := @aTransList[0];

        pEl := PTransListEx(Cardinal(Pointer(List)) + 0*sizeof(TTransListEx));
        //ShowMessage(IntToStr(pEl.Account));
        pEl := PTransListEx(Cardinal(Pointer(List)) + 1*sizeof(TTransListEx));

        //ShowMessage(IntToStr(pEl.Account));

        TransactionsEx(High(aTransList) + 1, @aTransList, InpBuf, InpLen, InpKind, OutBuf,OutLen,OutKind );
end;

procedure TForm1.Button9Click(Sender: TObject);
var i: integer;
begin
        i := StrToInt(iCode.Text);
        ShowMessage(Format('%.10d',[i]));
end;

procedure TForm1.btnCheckClick(Sender: TObject);
var
    Res : TFileStream;
 IdHTTP : TIdHttp;
nm_file_res, v_url
        : string;
xml     : TextFile;
  data  : TIdMultiPartFormDataStream;
  i     : integer;

begin
    Res  := TFileStream.Create('result.log', fmCreate);
    data := TIdMultiPartFormDataStream.Create;
    data.AddFile('file','test.xml','text');
    IdHTTP := TidHttp.Create(nil);
    IdHTTP.IOHandler := IdSSLIOHandler;
    try
           IdHTTP.Post('https://test.wintech24.ru/rkeeper/check?apikey=0fd0f2M42584681f81weK00wKe1abc9f3e',data, res);
           WriteLog(Format('отправка IdHTTP.Post %s',[nm_file_res]));
    except on e:Exception do
    begin
               WriteLog(Format('ошибка при IdHTTP.Post %s',[e.message]));
               FreeAndNil(res);
               FreeAndNil(data);
               FreeAndNil(IdHTTP);
    end;
    end;
    FreeAndNil(res);
    FreeAndNil(data);
    FreeAndNil(IdHTTP);

end;

end.
