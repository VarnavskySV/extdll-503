unit Unit1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, MSXML2_TLB;

type
  TForm1 = class(TForm)
    Button1: TButton;
    procedure Button1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.DFM}

procedure TForm1.Button1Click(Sender: TObject);
var str : string;
    xmlDoc
           : IXMLDOMDocument;

    xmlNL  : IXMLDOMNodeList;
    xmlNI  : IXMLDOMNode;
    xmlAN  : IXMLDOMNode;
    xmlAM  : IXMLDOMNamedNodeMap;
    dinu
           : string;
    i      : integer;

begin

str :='<CHECK stationcode="10" restaurantcode="143500001" cashservername="ST10_MIDSERV"  generateddatetime="2016-11-08T09:05:55" '+
' chmode="1" locale="1049"> '+
' <EXTINFO reservation="">  <INTERFACES current="1">    <INTERFACE type="PDS" id="1" mode="1">      '+
' <HOLDERS>        <ITEM cardcode="442357110"/>      </HOLDERS>    </INTERFACE>  </INTERFACES></EXTINFO></CHECK>';
          xmlDoc := CoDOMDocument.Create;
          xmlDoc.async := false;
          xmlDoc.loadXML(str);
          xmlNL := xmlDoc.getElementsByTagName('CHECK');
          for i := 0 to xmlNL.length-1 do
          begin
            xmlNI := xmlNL.nextNode;
            xmlAM := xmlNI.attributes;
            xmlAN := xmlAM.getNamedItem('restaurantcode');
            dinu := xmlAN.text;
          end;

end;

end.
