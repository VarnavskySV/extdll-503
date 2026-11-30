object DM: TDM
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Left = 302
  Top = 223
  Height = 479
  Width = 741
  object dSetGetCardInfo: TADODataSet
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=12345;Persist Security Info=True;Us' +
      'er ID=sa;Initial Catalog=cardsDB'
    CommandText = 'procGetCardInfo;1'
    CommandType = cmdStoredProc
    Parameters = <
      item
        Name = '@RETURN_VALUE'
        DataType = ftInteger
        Direction = pdReturnValue
        Precision = 10
        Value = Null
      end
      item
        Name = '@id_card'
        Attributes = [paNullable]
        DataType = ftLargeint
        Precision = 19
        Value = Null
      end
      item
        Name = '@id_shop'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@restaurant'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@unit'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@version'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end>
    Left = 24
    Top = 56
    object dSetGetCardInfois_deleted: TIntegerField
      FieldName = 'is_deleted'
      ReadOnly = True
    end
    object dSetGetCardInfois_ejected: TIntegerField
      FieldName = 'is_ejected'
      ReadOnly = True
    end
    object dSetGetCardInfois_expire: TIntegerField
      FieldName = 'is_expire'
      ReadOnly = True
    end
    object dSetGetCardInfois_exist: TIntegerField
      FieldName = 'is_exist'
      ReadOnly = True
    end
    object dSetGetCardInfois_manager: TIntegerField
      FieldName = 'is_manager'
      ReadOnly = True
    end
    object dSetGetCardInfoid_discount: TIntegerField
      FieldName = 'id_discount'
      ReadOnly = True
    end
    object dSetGetCardInfosumma3: TBCDField
      FieldName = 'summa'
      ReadOnly = True
      Precision = 19
    end
    object dSetGetCardInfosumma2: TBCDField
      FieldName = 'summa3'
      ReadOnly = True
      Precision = 19
    end
    object dSetGetCardInfosumma: TBCDField
      FieldName = 'summa2'
      ReadOnly = True
      Precision = 19
    end
    object dSetGetCardInfopeople: TStringField
      FieldName = 'people'
      ReadOnly = True
      Size = 40
    end
    object dSetGetCardInfoid_bonus: TIntegerField
      FieldName = 'id_bonus'
      ReadOnly = True
    end
    object dSetGetCardInfois_locked: TIntegerField
      FieldName = 'is_locked'
      ReadOnly = True
    end
    object dSetGetCardInforeazon_lock: TStringField
      FieldName = 'reazon_lock'
      ReadOnly = True
      Size = 256
    end
    object dSetGetCardInfoDiscLimit: TIntegerField
      FieldName = 'DiscLimit'
      ReadOnly = True
    end
    object dSetGetCardInfoUnpay: TIntegerField
      FieldName = 'Unpay'
      ReadOnly = True
    end
    object dSetGetCardInfoDopInfo: TStringField
      FieldName = 'DopInfo'
      ReadOnly = True
      FixedChar = True
      Size = 256
    end
    object dSetGetCardInfoAccount: TIntegerField
      FieldName = 'Account'
      ReadOnly = True
    end
  end
  object stpTransaction: TADOStoredProc
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=12345;Persist Security Info=True;Us' +
      'er ID=sa;Initial Catalog=cardsDB;Data Source=.\sqlexpress'
    ProcedureName = 'procTransaction;1'
    Parameters = <
      item
        Name = '@RETURN_VALUE'
        DataType = ftInteger
        Direction = pdReturnValue
        Precision = 10
        Value = Null
      end
      item
        Name = '@id_card'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@id_transaction_type'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@summa'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@id_shop'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@date_op'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@id_kassa'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@id_check'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@version'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@restourant'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end>
    Left = 208
    Top = 64
  end
  object qTemp: TADOQuery
    Parameters = <>
    Left = 96
    Top = 8
  end
  object dSetPeople: TADODataSet
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=12345;Persist Security Info=True;Us' +
      'er ID=sa;Initial Catalog=cardsDB'
    CommandText = 
      'select p.* from v_people p'#13#10'inner join cards c on c.id_people = ' +
      'p.id'#13#10'where (c.code = :@code or c.id = :@account)'#13#10'and picture i' +
      's not null'
    Parameters = <
      item
        Name = '@code'
        DataType = ftInteger
        Precision = 10
        Size = 4
        Value = 0
      end
      item
        Name = '@account'
        Attributes = [paSigned]
        DataType = ftInteger
        Precision = 10
        Size = 4
        Value = 0
      end>
    Left = 24
    Top = 112
  end
  object dSetCardMessage: TADODataSet
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=12345;Persist Security Info=True;Us' +
      'er ID=sa;Initial Catalog=cardsDB'
    CommandText = 'procCardMessage;1'
    CommandType = cmdStoredProc
    Parameters = <
      item
        Name = '@RETURN_VALUE'
        DataType = ftInteger
        Direction = pdReturnValue
        Precision = 10
        Value = Null
      end
      item
        Name = '@id_card'
        Attributes = [paNullable]
        DataType = ftLargeint
        Precision = 19
        Value = Null
      end
      item
        Name = '@id_shop'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@version'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end>
    Left = 168
    Top = 8
  end
  object stpSaveCheck: TADOStoredProc
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=12345;Persist Security Info=True;Us' +
      'er ID=sa;Initial Catalog=cardsDB'
    ProcedureName = 'procSaveCheckXML;1'
    Parameters = <
      item
        Name = '@RETURN_VALUE'
        DataType = ftInteger
        Direction = pdReturnValue
        Precision = 10
        Value = Null
      end
      item
        Name = '@id_card'
        Attributes = [paNullable]
        DataType = ftLargeint
        Precision = 19
        Value = Null
      end
      item
        Name = '@txt'
        Attributes = [paNullable]
        DataType = ftFixedChar
        Size = 1073741823
        Value = Null
      end
      item
        Name = '@version'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@type'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end>
    Left = 216
    Top = 120
  end
  object dSetCardMessage2: TADODataSet
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=12345;Persist Security Info=True;Us' +
      'er ID=sa;Initial Catalog=cardsDB'
    CommandText = 'procCardMessage2;1'
    CommandType = cmdStoredProc
    Parameters = <
      item
        Name = '@RETURN_VALUE'
        DataType = ftInteger
        Direction = pdReturnValue
        Precision = 10
        Value = Null
      end
      item
        Name = '@id_card'
        Attributes = [paNullable]
        DataType = ftLargeint
        Precision = 19
        Value = Null
      end
      item
        Name = '@id_shop'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end
      item
        Name = '@version'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end>
    Left = 280
    Top = 8
  end
  object dSetFindEmail: TADODataSet
    ConnectionString = 
      'Provider=SQLOLEDB.1;Password=Qaz123456;Persist Security Info=Tru' +
      'e;User ID=sa;Initial Catalog=cardsDB;Data Source=212.164.63.102,' +
      '8050'
    CommandText = 'procGetCardEmail'
    CommandType = cmdStoredProc
    Parameters = <
      item
        Name = '@RETURN_VALUE'
        DataType = ftInteger
        Direction = pdReturnValue
        Precision = 10
        Value = 0
      end
      item
        Name = '@email'
        Attributes = [paNullable]
        DataType = ftFixedChar
        Size = 256
        Value = Null
      end
      item
        Name = '@id_shop'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 10
        Value = Null
      end>
    Left = 40
    Top = 192
    object dSetFindEmailAccount: TIntegerField
      FieldName = 'Account'
      ReadOnly = True
    end
    object dSetFindEmailCard64: TLargeintField
      FieldName = 'Card64'
      ReadOnly = True
    end
    object dSetFindEmailName: TStringField
      FieldName = 'Name'
      ReadOnly = True
      Size = 4
    end
  end
end
