program test_pr;

uses
  Forms,
  main in 'main.pas' {Form1},
  data in '..\data.pas' {DM: TDataModule},
  common in '..\..\COMMON\common.pas';

{$R *.RES}

begin
  Application.Initialize;
  Application.CreateForm(TForm1, Form1);
  //Application.CreateForm(TDM, DM);
  Application.Run;
end.
