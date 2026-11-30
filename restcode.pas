      try
      begin
          xmlDoc := CoDOMDocument.Create;
          xmlNew := CoDOMDocument.Create;
          xmlDoc.async := false;
          try
            xmlDoc.load(f_name);
          except on e:Exception do
          begin
               WriteLog(LogFilesPath, e.Message);
               exit;
          end;
          end;
          stylesheet := CoDOMDocument.Create;
          stylesheet.async := false;
          stylesheet.load(StringReplace(f_name,'xml','xsl',[rfReplaceAll]));
          if (stylesheet.parseError.errorCode <> 0) then
                WriteLog(LogFilesPath, stylesheet.parseError.reason)
          else
              xmlDoc.transformNodeToObject(stylesheet, xmlNew);
          WriteLog(LogFilesPath,xmlDoc.transformNode(stylesheet));
          xmlNL := xmlNew.getElementsByTagName(rootEl+'/'+el);
          for i := 0 to xmlNL.length-1 do
          begin
            xmlNI := xmlNL.nextNode;
            xmlAM := xmlNI.attributes;
            xmlAN := xmlAM.getNamedItem('dinu');
            dinu := xmlAN.text;
            xmlAN := xmlAM.getNamedItem('id_discount');
            id_discount := xmlAN.text;
            if Assigned(p_lst1) then
            begin
             p_lst1.Find(id_discount, j);
             if (j > 0) and Assigned(p_lst2) then
                id_discount := p_lst2[j];
            end;
            xmlAN := xmlAM.getNamedItem('name');
            name := xmlAN.text;
            f_result.dinu        := StrToInt(dinu);
            f_result.discount_id := StrToInt(id_discount);
            // Если пердали строку соединения запишем данные в базу иначе вернем результат.
            if conn_str <> '' then
            begin
            v_res := GetQueryField(LogFilesPath,'cnt', 'SELECT count(*) as cnt FROM cards WHERE code = '+IntToStr(p_code), conn_str);
            if VarIsNull(v_res) or (Integer(v_res) <= 0) then
            begin
                    ExecSQL(LogFilesPath,
                    ' INSERT INTO cards (code, dinu, name, id_discount, date_modified)'+
                    ' VALUES ('+IntToStr(p_code)+', '+dinu+','''+name+''', '+id_discount+', now())'
                    , conn_str);
                    if p_delta_ins > 0 then sleep(p_delta_ins);
            end
            else
                    ExecSQL(LogFilesPath,
                    ' UPDATE cards SET name = '''+name+''''+
                    '   , id_discount  = '+id_discount+
                    '   , dinu         = '+dinu+
                    '   , date_modified = Now()'+
                    ' WHERE code = '+IntToStr(p_code)
                    , conn_str);
            // Загрузка картинки...
            xmlAN := xmlAM.getNamedItem('picture');
            picture := xmlAN.text;
            if ( picture <> '') and (p_load_pic = 1) then // Загрузим картинку.
            begin
                    res := TFileStream.Create(p_curr_dir+ 'picture.dat', fmCreate);
                    Par := TStringList.Create();
                    request := TIdHttp.Create(nil);
                    request.Post(picture,par,res);
                    FreeAndNil(res);
                    FreeAndNil(request);

                    Par.Text := StringReplace(picture,'/',#13#10,[rfReplaceAll]);

                    q := OpenQuery('SELECT * FROM cards WHERE code = '+IntToStr(p_code), LogFilesPath, conn_str);
                    q.Edit;
                    q.FieldByName('picture_name').Value := Par[Par.Count-1];
                    TBlobField(q.FieldByName('picture')).LoadFromFile(p_curr_dir+ 'picture.dat');
                    q.Post;
                    q.Close;
            end;
            end; // Конец conn_str
          end;
      end;
      except on e:Exception do
        WriteLog(LogFilesPath, e.Message);
      end;
