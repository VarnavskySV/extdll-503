object Form1: TForm1
  Left = 741
  Top = 242
  Width = 710
  Height = 190
  Caption = 'Form1'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  PixelsPerInch = 96
  TextHeight = 13
  object Label1: TLabel
    Left = 14
    Top = 6
    Width = 45
    Height = 13
    Caption = '№ карты'
  end
  object Label2: TLabel
    Left = 14
    Top = 30
    Width = 26
    Height = 13
    Caption = 'Дата'
  end
  object Label3: TLabel
    Left = 14
    Top = 50
    Width = 37
    Height = 13
    Caption = '№ чека'
  end
  object Label4: TLabel
    Left = 14
    Top = 74
    Width = 31
    Height = 13
    Caption = 'Касса'
  end
  object Label5: TLabel
    Left = 14
    Top = 98
    Width = 34
    Height = 13
    Caption = 'Сумма'
  end
  object Label6: TLabel
    Left = 14
    Top = 122
    Width = 19
    Height = 13
    Caption = 'Тип'
  end
  object iCode: TEdit
    Left = 64
    Top = 4
    Width = 81
    Height = 21
    TabOrder = 0
    Text = '139481833'
  end
  object Button4: TButton
    Left = 168
    Top = 40
    Width = 75
    Height = 25
    Caption = 'Ingo L'
    TabOrder = 1
    OnClick = Button4Click
  end
  object Button5: TButton
    Tag = 1
    Left = 256
    Top = 40
    Width = 75
    Height = 25
    Caption = 'TransactL'
    TabOrder = 2
    OnClick = Button4Click
  end
  object Button6: TButton
    Left = 168
    Top = 72
    Width = 75
    Height = 25
    Caption = 'InfoEx'
    TabOrder = 3
    OnClick = Button6Click
  end
  object Button7: TButton
    Left = 256
    Top = 72
    Width = 75
    Height = 25
    Caption = 'TransactEx'
    TabOrder = 4
    OnClick = Button7Click
  end
  object iDate: TDateTimePicker
    Left = 64
    Top = 24
    Width = 81
    Height = 21
    CalAlignment = dtaLeft
    Date = 42247.6090775694
    Time = 42247.6090775694
    DateFormat = dfShort
    DateMode = dmComboBox
    Kind = dtkDate
    ParseInput = False
    TabOrder = 5
  end
  object iCheck: TEdit
    Left = 64
    Top = 48
    Width = 81
    Height = 21
    TabOrder = 6
    Text = '1'
  end
  object iKassa: TEdit
    Left = 64
    Top = 72
    Width = 81
    Height = 21
    TabOrder = 7
    Text = '99'
  end
  object iSumma: TEdit
    Left = 64
    Top = 96
    Width = 81
    Height = 21
    TabOrder = 8
    Text = '114'
  end
  object iType: TComboBox
    Left = 64
    Top = 120
    Width = 81
    Height = 21
    ItemHeight = 13
    TabOrder = 9
    Text = '11'
    Items.Strings = (
      'Платеж'
      'Скидка'
      'Бонус'
      'Оплата наличными')
  end
  object btnCheck: TButton
    Left = 264
    Top = 112
    Width = 75
    Height = 25
    Caption = 'btnCheck'
    TabOrder = 10
    OnClick = btnCheckClick
  end
  object IdSSLIOHandler: TIdSSLIOHandlerSocket
    SSLOptions.Method = sslvTLSv1
    SSLOptions.Mode = sslmClient
    SSLOptions.VerifyMode = [sslvrfClientOnce]
    SSLOptions.VerifyDepth = 0
    Left = 392
    Top = 64
  end
end
