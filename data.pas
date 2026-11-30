unit data;

interface

uses
  Forms, ADODB, Db, Classes, Windows, SysUtils;
type
  TDM = class(TDataModule)
    dSetGetCardInfo: TADODataSet;
    stpTransaction: TADOStoredProc;
    dSetGetCardInfois_deleted: TIntegerField;
    dSetGetCardInfois_expire: TIntegerField;
    dSetGetCardInfois_exist: TIntegerField;
    dSetGetCardInfois_manager: TIntegerField;
    dSetGetCardInfoid_discount: TIntegerField;
    dSetGetCardInfosumma: TBCDField;
    dSetGetCardInfopeople: TStringField;
    dSetGetCardInfoid_bonus: TIntegerField;
    dSetGetCardInfois_locked: TIntegerField;
    dSetGetCardInforeazon_lock: TStringField;
    dSetGetCardInfois_ejected: TIntegerField;
    qTemp: TADOQuery;
    dSetGetCardInfoDiscLimit: TIntegerField;
    dSetGetCardInfoUnpay: TIntegerField;
    dSetGetCardInfoDopInfo: TStringField;
    dSetPeople: TADODataSet;
    dSetCardMessage: TADODataSet;
    stpSaveCheck: TADOStoredProc;
    dSetGetCardInfoAccount: TIntegerField;
    dSetCardMessage2: TADODataSet;
    dSetFindEmail: TADODataSet;
    dSetFindEmailAccount: TIntegerField;
    dSetFindEmailCard64: TLargeintField;
    dSetFindEmailName: TStringField;
    dSetGetCardInfosumma2: TBCDField;
    dSetGetCardInfosumma3: TBCDField;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    id_shop, version, xml_nodecode, add_code, utf8_2_ansi
            : integer;
    v_conn, v_conn_r, v_prefix, url, curr_dir, send_info, send_transact, url_check
    , LogFilesPath, logformat
            : string;
    omnom_s, omnom_e : integer;
    //procedure ExecSQL(sql:string);
    lstUrlP, lstUrlV, lstXMLStr
            : TStringList;
    Log     : text;

    function TranslateCode( Card: DWORD ): DWORD;
    function CheckCodeOmnom( Card: DWORD ): boolean;
  end;

var
  DM: TDM;


implementation
{$R *.DFM}
{
procedure TDM.ExecSQL(sql:string);
begin
  DM.qTemp.Close;
  DM.qTemp.ConnectionString           := DM.v_conn;
  DM.qTemp.SQL.Clear;
  DM.qTemp.SQL.Add(sql);
  DM.qTemp.ExecSQL;
end;
}
function TDM.TranslateCode( Card: DWORD ): DWORD;
var v_code, l_prefix
      : string;

begin
        if v_prefix = '' then
           TranslateCode := Card
        else
        begin
                v_code   := IntToStr(Card);
                l_prefix := Copy(v_code,1,Length(dm.v_prefix));
                if l_prefix = DM.v_prefix then
                   v_code   := Copy(v_code,Length(DM.v_prefix)+1,Length(v_code));
                TranslateCode := StrToInt(v_code);
        end;
end;
function TDM.CheckCodeOmnom( Card: DWORD ): boolean;

begin
        CheckCodeOmnom := false;
        if (Card >= omnom_s) and (Card <= omnom_e) then
            CheckCodeOmnom := true;
end;

procedure TDM.DataModuleCreate(Sender: TObject);
begin
        lstUrlP   := TStringList.Create();
        lstUrlV   := TStringList.Create();
        lstXMLStr := TStringList.Create();
end;

procedure TDM.DataModuleDestroy(Sender: TObject);
begin
  if (TTextRec(DM.Log).Mode <> fmClosed ) and (TTextRec(DM.Log).Mode <> 0) then
     System.Close(DM.Log);
end;

end.
