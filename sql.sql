
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO











ALTER            PROCEDURE procCardMessage
   @id_card bigint, @id_shop int = 0, @version int = 406
AS 
  
/* 
Сообщение по карте  
*/ 
 DECLARE @Message char(256), @is_print int, @id int, @summa money, @is_union int, @id_group int, @dt datetime, @id_card_ int, @limit money
 SET @Message = ''
 SELECT @dt = CONVERT(datetime, CONVERT(varchar(10), getdate(),104), 104)
 IF @version < 500 
    SELECT @id_card_ = id, @limit = summa FROM cards WHERE code = @id_card
 ELSE 
    SELECT @id_card_ = id, @limit = summa FROM cards WHERE id = @id_card

 SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED 
/*
 if @limit = 1000
 begin
	IF (select count(*) from cards_check_row cr
	inner join menu m on cr.code = m.code and ISNULL(m.is_deleted,0) = 0
        inner join categ c on c.sifr = m.categ and c.id_ur_shop = 2
        where cr.id_card = @id
          and cr.date_created >= dateadd(ss,-5, getdate())
	  and cr.is_check = 0	
            ) > 0
	set @Message = 'Нельзя пользоваться этой картой'
 end

 IF (SELECT COUNT(id) FROM cards WHERE code = @id_card) = 0 
 BEGIN
	IF OBJECT_ID('tempdb..#user') IS NULL
           create table #user(id int)
	EXEC procInsertCards @id_card, @id_card, 1, 1, 99, 0, 'Автоматически'
 END
*/
 SELECT TOP 1 @Message = message
 FROM people_messages pm
 INNER JOIN people p ON p.id = pm.id_people
 INNER JOIN cards c ON c.id  = @id_card_
 WHERE ( pm.date_op = @dt OR ( DAY(@dt) = pm._day AND MONTH(@dt) = pm._month ) )
 IF LTRIM(@message) <> ''
 BEGIN
	SELECT @Message message, ISNULL(@is_print,0) is_print
	RETURN 0
 END
 SELECT @id_group = id_group FROM cards WHERE id = @id_card_
 IF @id_group IN (10,11)
 BEGIN
	IF @id_group = 10
 		SET @Message = 'Вводите карты для объединения'
	ELSE
 		SET @Message = 'ОТМЕНА ОБЪЕДИНЕНИЯ'
 END
 ELSE
 BEGIN
	SELECT @id = MAX(id) FROM extdll_request WHERE id_shop = @id_shop

	SELECT @summa = summa_o FROM cards c INNER JOIN extdll_request er ON er.code = c.code 
        WHERE er.id = @id AND is_union = 1 AND c.id <> @id_card_

	SELECT @Message = 'Баланс ' + CAST(ISNULL(@summa,0) + summa_o as varchar(100)) FROM cards WHERE id = @id_card_
 END
    SELECT @Message message, ISNULL(@is_print,0) is_print

 IF RTRIM(LTRIM(@message)) = ''
 RETURN -1; 
 ELSE  
 RETURN 0; 











GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO


SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO











CREATE          PROCEDURE procCardMessage2
   @id_card bigint, @id_shop int = 0, @version int = 406
AS 
  
/* 
Сообщение по карте  
*/ 
 DECLARE @Message char(256), @is_print int, @id int, @summa money, @is_union int, @id_group int, @dt datetime, @id_card_ int
 SET @Message = ''
 SELECT @dt = CONVERT(datetime, CONVERT(varchar(10), getdate(),104), 104)
 IF @version < 500 
    SELECT @id_card_ = id FROM cards WHERE code = @id_card
 ELSE 
    SELECT @id_card_ = id FROM cards WHERE id = @id_card

 SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED 
 SELECT TOP 1 @Message = message
 FROM people_messages pm
 INNER JOIN people p ON p.id = pm.id_people
 INNER JOIN cards c ON c.id  = @id_card_
 WHERE ( pm.date_op = @dt OR ( DAY(@dt) = pm._day AND MONTH(@dt) = pm._month ) )
 IF LTRIM(@message) <> ''
 BEGIN
	SELECT @Message message, ISNULL(@is_print,0) is_print
	RETURN 0
 END
 SELECT @Message message, ISNULL(@is_print,0) is_print
  
 RETURN 0; 











GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO


SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO













ALTER                                                                 PROCEDURE procGetCardInfo 
   @id_card bigint = 0, @id_shop int = 0, @restaurant int = 0 , @unit int = 0, @version int = 406, @account int = 0
AS 
  
/* 
Byte        Карта существовала, но была удалена 
            0 - нет, и сейчас есть 
            1 - да, удалена 
            (при вызове если не 0, то это номер запрашивающей кассы) 
  
Byte        Карту надо изъять 
            0 - нет 
            1 - да 
  
Byte        Истек срок действия 
            0 - нет 
            1 - да 
  
Byte        Сейчас карта не действует 
            0 - нет, действует 
            1 - да, не действует 
  
Byte        Нужно ли подтверждение менеджера 
            0 - не нужно 
            1 - нужно 
  
Word        номер скидки 
  
Int64       сумма, доступная для оплаты счета, в копейках 
  
40 байт     Asciiz строка - имя владельца карты 
  
Word        номер бонуса 
  
Byte        Карта заблокирована 
            0 - нет 
            1 - да 
  
40 байт     Asciiz строка - причина блокировки карты - будет показана на кассе 
  
В случае, если касса передала для запроса свой номер, он будет на входе 
в функцию в структуре Info в байте со смещением 02 - сразу после размера 
структуры. 
  
*/ 
 DECLARE @is_deleted int, @is_eject int, @is_exist int, @is_expire int, @is_locked int, @is_manager int
 DECLARE @id_discount int, @id_bonus int, @summa money, @people CHAR(40), @reazon_lock CHAR(40), @DopInfo CHAR(200), @id_people int --, @id_shop int 
 DECLARE @name VARCHAR(256), @is_sms int, @is_restrict int, @limit money
 DECLARE @id_sheduler int 
 DECLARE @id_g_sheduler int 
 DECLARE --@version int, 
         @id int, @id_group int, @DiscLimit int, @DiscRestrict money

-- SET @version = 503

 
 SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED 
 SELECT @id_group = id_group FROM cards WHERE code = @id_card
 IF (@id_card >= 100000 and @id_card <= 199999) OR @id_group IN (10,11)
    EXEC procInsertExtDllRequest @id_card, @id_shop, 1

 IF @id_group IN (12) -- Отправим завершение объединения!
    EXEC procInsertExtDllRequest @id_card, @id_shop, 2, -1, 0

-- SET @id_shop     = 4; 
 SET @is_deleted  = 1; 
 SET @is_eject    = 0; 
 SET @is_expire   = 0; 
 SET @is_exist    = 0; 
 SET @is_manager  = 0; 
 SET @is_locked   = 0; 
 SET @is_sms      = 0; 
 SET @is_restrict = 0; 
  
 SELECT @id_discount = CASE WHEN dateadd(year,(year(getdate())-year(birthday)), birthday) = convert(datetime,convert(varchar,getdate(),104),104) and ISNULL(like_discount,0) > 0
                              THEN ISNULL(like_discount,0)
			      ELSE ISNULL(id_discount,0)
                       END, 

        @id_bonus    = CASE WHEN dateadd(year,(year(getdate())-year(birthday)), birthday) = convert(datetime,convert(varchar,getdate(),104),104) and ISNULL(like_bonus,0) > 0
                              THEN ISNULL(like_bonus,0)
			      ELSE ISNULL(id_bonus,0)
                       END, 
        @reazon_lock = lock_comment, 
        @id_people   = id_people
 -- Проверяем существует ли карта? 
      , @is_deleted  = 0
 -- Проверяем просрочена ли карта? 
      , @is_expire = 
  CASE WHEN date_expire < getdate() THEN 
   1
  ELSE
   0 
  END
      , @limit = ISNULL(summa,0)
      , @summa = 
  CASE WHEN ISNULL(id_card_type,0) > 0 THEN 
   99999900
  ELSE
   CAST((ISNULL(summa,0)+ISNULL(summa_o,0))*100 AS int)
  END
  -- Возьмем из расписания, если оно определено 
      , @id_sheduler = ISNULL(id_sheduler,0)
 -- Здесь будем работать с глобальным расписанием если оно определено 
 -- Алгоритм возьмем расписание в глобальном по подразделению @id_shop 
      , @id_g_sheduler = ISNULL(id_g_sheduler,0)
      , @name = c.name
      , @is_locked = 
  CASE WHEN is_locked <> 0 THEN 
   1
  ELSE
   0 
  END
      , @is_eject = 
  CASE WHEN is_ejected > 0 THEN 
   1
  ELSE
   0 
  END
 
      , @is_sms = 

  CASE WHEN code like '9_______' THEN 
   1
  ELSE
   0 
  END
      , @is_restrict = 
  CASE WHEN id_restriction IS NOT NULL THEN 
   1
  ELSE
   0 
  END
 , @id = c.id
 , @id_card = c.code
 FROM cards c 
 LEFT OUTER JOIN people p on p.id = c.id_people

 WHERE ( @account > 0 AND c.id = @account ) OR
       ( @account = 0 AND c.code = @id_card )
--dateadd(year,(year(getdate())-year(birthday)), birthday)  
  
 IF ISNULL(@id_g_sheduler,0) > 0 
 BEGIN 
     -- 
     select @id_sheduler = ISNULL(id_sheduler,0) from g_shedule_steps gs 
     inner join sheduler s on s.id = gs.id_sheduler 
     where id_g_sheduler = @id_g_sheduler 
     and s.id_shop = @id_shop 
     IF @id_sheduler <=0 
     BEGIN 
          select @id_sheduler = ISNULL(id_sheduler,0) from g_shedule_steps gs 
          inner join sheduler s on s.id = gs.id_sheduler 
          where id_g_sheduler = @id_g_sheduler 
          and s.id_shop IS NULL 
     END 
 
 END; 
 
 DECLARE @day_of_week int 
 
 SET DATEFIRST 1 
 
 SELECT @day_of_week=DATEPART(dw, GETDATE()) 
  
 DECLARE @dd datetime; 
 
 SELECT @dd = convert(datetime, CAST(DATEPART(hour, GETDATE()) AS VARCHAR)+':'+CAST(DATEPART(minute, GETDATE()) AS VARCHAR)+':00',108) 
 
 IF @id_discount <= 0 
 BEGIN 
    DECLARE @l int, @ld int, @d int 
  
 SELECT TOP 1 @d = id_discount, @ld = lock_discount, @l = is_locked 
 FROM 
        ( SELECT id_discount, lock_discount, is_locked, day_of_week 
          FROM shedule_steps 
          WHERE id_sheduler = @id_sheduler 
            AND convert(datetime, CAST(DATEPART(hour, time_beg) AS VARCHAR)+':'+CAST(DATEPART(minute, time_beg) AS VARCHAR)+':00',108) <= @dd 
            AND @dd <= convert(datetime, CAST(DATEPART(hour, time_end) AS VARCHAR)+':'+CAST(DATEPART(minute, time_end) AS VARCHAR)+':00',108) 
            AND convert(varchar(10),date_op,104) = convert(varchar(10),getdate(),104) 
          UNION 
          SELECT id_discount, lock_discount, is_locked, day_of_week 
          FROM shedule_steps 
          WHERE id_sheduler = @id_sheduler 
            AND convert(datetime, CAST(DATEPART(hour, time_beg) AS VARCHAR)+':'+CAST(DATEPART(minute, time_beg) AS VARCHAR)+':00',108) <= @dd 
            AND @dd <= convert(datetime, CAST(DATEPART(hour, time_end) AS VARCHAR)+':'+CAST(DATEPART(minute, time_end) AS VARCHAR)+':00',108) 
            AND (day_of_week IS NULL OR day_of_week = @day_of_week) 
        ) R 
 ORDER BY day_of_week desc , lock_discount desc 
        IF @ld > 0 OR @l > 0 
  SET @id_discount = 0 
        ELSE 
  SET @id_discount = @d 
 END 
 
 IF @id_bonus <= 0 
 BEGIN 
    DECLARE @lb int, @ldb int, @db int 
 SELECT TOP 1 @db = id_bonus, @ldb = lock_bonus, @lb = is_locked 
  
 FROM 
        ( SELECT id_bonus, lock_bonus, is_locked , day_of_week 
          FROM shedule_steps 
          WHERE id_sheduler = @id_sheduler 
            AND convert(datetime, CAST(DATEPART(hour, time_beg) AS VARCHAR)+':'+CAST(DATEPART(minute, time_beg) AS VARCHAR)+':00',108)  <= @dd 
            AND @dd <= convert(datetime, CAST(DATEPART(hour, time_end) AS VARCHAR)+':'+ CAST(DATEPART(minute, time_end) AS VARCHAR)+':00',108) 
            AND convert(varchar(10),date_op,104) = convert(varchar(10),getdate(),104) 
          UNION 
          SELECT id_bonus, lock_bonus, is_locked, day_of_week 
          FROM shedule_steps 
          WHERE id_sheduler = @id_sheduler 
            AND convert(datetime, CAST(DATEPART(hour, time_beg) AS VARCHAR)+':'+CAST(DATEPART(minute, time_beg) AS VARCHAR)+':00',108) <= @dd 
            AND @dd <= convert(datetime, CAST(DATEPART(hour, time_end) AS VARCHAR)+':'+CAST(DATEPART(minute, time_end)AS VARCHAR)+':00',108) 
            AND (day_of_week IS NULL OR day_of_week = @day_of_week) 
        ) R 
 ORDER BY day_of_week desc, lock_bonus desc 
  
        IF @ldb > 0 OR @lb > 0 
  SET @id_bonus = 0 
        ELSE 
  SET @id_bonus = @db 
 END 
 -- Проверим не запрещена ли продажа по данной карте в магазине @id_shop 
 IF ( SELECT COUNT(*) 
      FROM 
      ( 
          SELECT ss.id 
          FROM shedule_steps s, shedule_steps_shop ss 
          WHERE s.id = ss.id_shedule_steps 
            AND id_sheduler = @id_sheduler 
       AND ss.id_shop = @id_shop 
            AND convert(datetime, CAST(DATEPART(hour, time_beg) AS VARCHAR)+':'+CAST(DATEPART(minute, time_beg) AS VARCHAR)+':00',108) <= @dd 
            AND @dd <= convert(datetime, CAST(DATEPART(hour, time_end) AS VARCHAR)+':'+CAST(DATEPART(minute, time_end) AS VARCHAR)+':00',108) 
            AND (day_of_week IS NULL OR day_of_week = @day_of_week) 
          UNION 
          SELECT ss.id 
          FROM shedule_steps s, shedule_steps_shop ss 
          WHERE s.id = ss.id_shedule_steps 
            AND id_sheduler = @id_sheduler 
            AND convert(datetime, CAST(DATEPART(hour, time_beg) AS VARCHAR)+':'+CAST(DATEPART(minute, time_beg) AS VARCHAR)+':00',108) <= @dd 
            AND @dd <= convert(datetime, CAST(DATEPART(hour, time_end) AS VARCHAR)+':'+CAST(DATEPART(minute, time_end) AS VARCHAR)+':00',108) 
            AND convert(varchar(10),date_op,104) = convert(varchar(10),getdate(),104) 
       ) R 
   ) > 0 
   BEGIN 
     SET @is_exist = 1; 
     SET @is_locked = 1; 
     SET @reazon_lock = 'Запрещена расписанием продажа в этом подразделении'; 
   END 

  
 DECLARE @t decimal(10,2) 
 SET @t = @summa/100.0; 

 IF @summa = 99999900
    SELECT @t = SUM(summa)
    FROM transactions 
    WHERE id_card = @id
      AND id_transaction_type = 5
      AND CONVERT(datetime, CONVERT(varchar(10),date_created,104), 104) between convert(datetime,convert(varchar, getdate(),104),104) - datepart(dd,getdate()) + 1 and getdate()

 IF @is_sms > 0 
  SELECT @people = '('+ ISNULL(CAST(@t AS VARCHAR),0) + ') '+@name
 ELSE   
  SELECT @people = '('+ ISNULL(CAST(@t AS VARCHAR),0) + ') '+name from people where id=@id_people 
  
 IF @is_locked <= 0 AND @is_restrict > 0 
 BEGIN 
      SELECT @reazon_lock = dbo.fGetRestriction (@id_card, -1, getdate(),0)

     IF @reazon_lock IS NOT NULL 
     BEGIN 
          SET @is_locked = 1; 
          SET @id_discount = 0; 
          SET @id_bonus = 0; 
          SET @is_eject = 0;     
          SET @is_exist = 1; 
     END       
 END; 
 SET @DiscLimit = 0
 IF @is_restrict > 0 
 BEGIN
	 DECLARE @rest money
	 SELECT @rest = dbo.fGetRestrictionPay(@id_card, getdate(), 0)
	 IF ISNULL(@rest,0) <> 0
	 BEGIN
            SET @summa = @rest
            SET @reazon_lock = 'Остаток установлен ограничением'; 		
         END
	 -- Проверим ограничение на скидку и если есть установим лимит с учетом потрат 
	 SELECT @DiscRestrict = summa FROM restriction_steps 
	 WHERE id = @is_restrict
           AND id_transaction_type = 1
	 SELECT @DiscLimit = SUM(summa)
	 FROM transactions
	 WHERE id_card = @id
	   AND id_transaction_type = 1
	 SELECT @DiscLimit = ( ISNULL(@DiscRestrict,0) - ISNULL(@DiscLimit,0) )
	 IF @DiscLimit < 0 
	 BEGIN 
          SET @is_locked = 1; 
          SET @id_discount = 0; 
          SET @id_bonus = 0; 
          SET @is_eject = 0;     
      	  SET @is_exist = 1; 
     	 END
	 ELSE
          SET @DiscLimit = @DiscLimit * 100
 END
 SET @is_exist = @is_locked 
 -- Надо сделать проверку на оплату бара для карты с лимитов 1000, если есть то обнуляем

 if @limit = 1000
 begin
	IF (select count(*) from cards_check_row cr
	inner join menu m on cr.code = m.code and ISNULL(m.is_deleted,0) = 0
        inner join categ c on c.sifr = m.categ and c.id_ur_shop = 2
        where cr.id_card = @id
          and cr.date_created >= dateadd(ss,-5, getdate())
	  and cr.is_check = 0	
            ) > 0
	set @summa = 0
 end

 declare @schema int

 SET @schema = 1

 if @version > 500 
    SELECT ISNULL(@is_deleted,0) is_deleted, ISNULL(@is_eject,0) is_ejected, ISNULL(@is_expire,0) is_expire, ISNULL(@is_exist,0) is_exist, ISNULL(@is_manager,0) is_manager, ISNULL(@id_discount,0) id_discount, ISNULL(@summa,0) summa, ISNULL(@people,'') people, ISNULL(@id_bonus,0) id_bonus, @is_locked is_locked, ISNULL(@reazon_lock,'') reazon_lock, @DiscLimit DiscLimit, 0 Unpay, ISNULL(@DopInfo,'') DopInfo, ISNULL(@id,0) Account, @id_card code, @schema schem, ISNULL(@summa,0) balance 
 else if @version > 300 
    SELECT ISNULL(@is_deleted,0) is_deleted, ISNULL(@is_eject,0) is_ejected, ISNULL(@is_expire,0) is_expire, ISNULL(@is_exist,0) is_exist, ISNULL(@is_manager,0) is_manager, ISNULL(@id_discount,0) id_discount, ISNULL(@summa,0) summa, ISNULL(@people,'') people, ISNULL(@id_bonus,0) id_bonus, @is_locked is_locked, ISNULL(@reazon_lock,'') reazon_lock, @DiscLimit DiscLimit, 0 Unpay, ISNULL(@DopInfo,'') DopInfo, ISNULL(@id,0) Account, @id_card code, @schema schem, ISNULL(@summa,0) balance 
 else
    SELECT ISNULL(@is_deleted,0) is_deleted, ISNULL(@is_eject,0) is_ejected, ISNULL(@is_expire,0) is_expire, ISNULL(@is_exist,0) is_exist, ISNULL(@is_manager,0) is_manager, ISNULL(@id_discount,0) id_discount, ISNULL(@summa,0) summa, ISNULL(@people,'') people, ISNULL(@id_bonus,0) id_bonus, @is_locked is_locked, ISNULL(@reazon_lock,'') reazon_lock, ISNULL(@id,0) Account , @id_card code, @schema schem, ISNULL(@summa,0) balance 
  
 RETURN 0; 
  

































GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO


SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO


















ALTER                                          PROCEDURE procTransaction
   @id_card int, @id_transaction_type int, @summa int, @id_shop int, @date_op int, @id_kassa int, @id_check int, @version int = 406
AS 
 
/*
function Transaction( Card: DWORD; Info: PTransInfo ): Integer; stdcall;
 проводит транзакцию для карты
 
 входные параметры:
 
Card - номер карты
Info - адрес структуры, содержащей информацию о транзакции
 
 результат
 
 0 - без ошибок
 1 - транзакция не проведена
 
  Структура, на которую указывает Info:
 
Word        размер структуры = 60 байт
 
Byte        Тип транзакции
            0 - платеж
            1 - скидка
            2 - бонус
 
Int64       сумма, в копейках,
              для типа 0 (платеж):
                оплата снятием денег с карты  - отрицательная сумма,
                отмена оплаты - положительная сумма;
              для типа 1 (скидка):
                скидка клиенту - отрицательная сумма,
                отмена скидки - положительная сумма;
              для типа 2 (бонус):
                клиенту начисляется бонус  - положительная сумма,
                отмена бонуса - отрицательная сумма;
Word        код ресторана
DWORD       кассовая дата ( 0 -> 30/12/1899 )
Byte        номер кассы
Word        номер чека
   далее информация о НДС по налогам A B C D
Int64       сумма с налогом A 
Word        размер налога A в процентах * 100  (1500 -> 15.00%)
Int64       сумма с налогом B 
Word        размер налога B в процентах * 100  
Int64       сумма с налогом C 
Word        размер налога C в процентах * 100  
Int64       сумма с налогом D 
Word        размер налога D в процентах * 100  
 
*/ 
IF @id_card = 0 RETURN 0

 DECLARE @id_card_ int, @date_op_ datetime, @summa_ money, @id_sheduler INT, @id_shop_kassa int, @id_restrict int
 DECLARE @dt datetime,  @reazon_lock VARCHAR(256) , @rest money, @id_card__ bigint, @id_group int
 DECLARE @id_parent int
 create table #user(id int)
 SET @date_op_ = CONVERT(datetime,'30.12.1899',104) + @date_op
-- IF @id_shop = 0 SET @id_shop = NULL
-- SET @id_shop = 1
 SEt @summa_ = CAST(@summa / 100.0 AS money);
 IF @version > 500
	 SELECT @id_card_ = id, @id_sheduler = ISNULL(id_sheduler,0), @id_restrict = id_restriction, @id_card__ = code, @id_group = id_group
	 FROM cards WHERE id = @id_card
 ELSE
	 SELECT @id_card_ = id, @id_sheduler = ISNULL(id_sheduler,0), @id_restrict = id_restriction, @id_card__ = code, @id_group = id_group
	 FROM cards WHERE code = @id_card

 SET @dt = getdate()
 BEGIN TRAN
 IF (@id_transaction_type = 0) AND (@summa <> 0) 
 BEGIN

    DECLARE @res int
    -- Определим код подразделения в котором находится касса
    SELECT @id_shop_kassa = id_shop 
    FROM kassa 
    WHERE code = @id_kassa
 
    EXEC @res = procCheckShopBySheduler @id_sheduler, @id_shop_kassa
    IF ISNULL(@res,-1) > 0 
    BEGIN	
	 ROLLBACK TRAN
	 RETURN -1;
    END
    SELECT @res = dbo.fGetPayBonus (@id_card, @id_check, @id_kassa, @id_shop, -1*@summa_, getdate())
    IF ISNULL(@res,-1) > 0 
    BEGIN	
	 ROLLBACK TRAN
	 RETURN -1;
    END
/*
    IF ISNULL(@id_restrict,-1) > 0 
       SELECT @rest = dbo.fGetRestrictionPay(@id_card_, getdate(), -1*@summa_)
    IF ISNULL(@rest,0) <> 0
    BEGIN	
	 ROLLBACK TRAN
	 RETURN -1;
    END

	IF @summa_ > 0 
	BEGIN
		declare @dc datetime
		SELECT @dc = date_created FROM dbo.fGetCardActiveOperation(@id_card__)
		IF (SELECT COUNT(*) 
		    FROM transactions 
			WHERE id_card = @id_card_ 
			  and id_transaction_type = 5 
			  AND id_check = @id_check 
			  and summa = @summa_
			  AND date_created >= @dc
			) = 0
		    BEGIN	
				ROLLBACK TRAN
				RETURN -1;
			END
	END
*/
    INSERT INTO transactions ( date_op, id_shop, kassa, id_check,id_transaction_type, id_card, summa, comment) 
    SELECT @date_op_, @id_shop, @id_kassa, @id_check,5, @id_card_, -1*@summa_, 'Произведена оплата от ' + CAST(getdate() as VARCHAR);
/*
    SET @id_parent = @@IDENTITY
    DECLARE @summa_rest money, @id_tran int, @summa_tran money
    SET @summa_rest = -1*@summa_
    DECLARE cur CURSOR LOCAL FOR SELECT id, t.summa
                       FROM transactions t
                       WHERE id_parent IS NULL
			AND id_transaction_type IN (2, 6) -- Бонус
			AND id_card = @id_card_
	OPEN cur
	FETCH cur INTO @id_tran, @summa_tran
	WHILE @@FETCH_STATUS = 0 AND @summa_rest <> 0
	BEGIN
		IF @summa_tran <= @summa_rest
		BEGIN
			UPDATE transactions SET id_parent = @id_parent WHERE id = @id_tran
			SET @summa_rest = @summa_rest - @summa_tran
		END
		ELSE
		BEGIN
			UPDATE transactions SET id_parent = @id_parent WHERE id = @id_tran
			INSERT INTO transactions ( date_op, id_shop, kassa, id_check,id_transaction_type, id_card, summa, comment,id_parent) 
			SELECT @date_op_, @id_shop, @id_kassa, @id_check, 5, @id_card_, (@summa_tran - @summa_rest), 'Произведена сторнирование бонуса от ' + CAST(getdate() as VARCHAR), @id_parent;
			SET @summa_rest = 0
		END
		FETCH cur INTO @id_tran, @summa_tran
	END
	CLOSE cur
	DEALLOCATE cur
*/
    -- Если акция у подразделения сделаем транзакцию начисления денег и уменьшим карман.
/*
    DECLARE @date_expire datetime, @summa_act money
    SELECT @date_expire = CONVERT(datetime, address, 104) from shops where id = @id_shop and address like '__.__.____'
    IF @date_expire IS NOT NULL AND CONVERT(datetime,CONVERT(varchar,getdate(),104),104) <= @date_expire
    BEGIN
	SELECT @summa_act = summa FROM cards WHERE id = @id_card_
	IF @summa_act > 0
	BEGIN
		IF -1*@summa_ < @summa_act SET @summa_act = -1*@summa_
		UPDATE cards SET summa = summa - @summa_act WHERE id = @id_card_
    		INSERT INTO transactions ( date_op, id_shop, kassa, id_check,id_transaction_type, id_card, summa, comment) 
		SELECT @date_op_, @id_shop, @id_kassa, @id_check,10, @id_card_, @summa_act, 'Произведен бонус по акции от ' + CAST(getdate() as VARCHAR);
	END
    END
*/
 END
 IF (@id_transaction_type = 1) AND (@summa <> 0) 
 BEGIN
/*
    IF ISNULL(@id_restrict,-1) > 0 
       SELECT @reazon_lock = dbo.fGetRestriction (@id_card__, @id_transaction_type, getdate(), -1*@summa_)
    IF @reazon_lock IS NOT NULL  RETURN -1;
*/
    INSERT INTO transactions ( date_op, id_shop, kassa, id_check,id_transaction_type, id_card, summa, comment) 
    SELECT @date_op_, @id_shop, @id_kassa, @id_check,@id_transaction_type, @id_card_, -1*@summa_, 'Произведена скидка от ' + CAST(getdate() as VARCHAR);
 END
 IF (@id_transaction_type = 2) AND (@summa <> 0) 
 BEGIN

/*
    IF ISNULL(@id_restrict,-1) > 0 
       SELECT @reazon_lock = dbo.fGetRestriction (@id_card__, @id_transaction_type, getdate(), @summa_)
    IF @reazon_lock IS NOT NULL  RETURN -1;
*/
    INSERT INTO transactions ( date_op, id_shop, kassa, id_check,id_transaction_type, id_card, summa, comment) 
    SELECT @date_op_, @id_shop, @id_kassa, @id_check,@id_transaction_type, @id_card_, @summa_, 'Произведен бонус от ' + CAST(getdate() as VARCHAR);
 END
 IF (@id_transaction_type = 3) AND (@summa <> 0) 
 BEGIN
    INSERT INTO transactions ( date_op, id_shop, kassa, id_check,id_transaction_type, id_card, summa, comment) 
    SELECT @date_op_, @id_shop, @id_kassa, @id_check,7, @id_card_, @summa_, 'Произведена оплата наличными от ' + CAST(getdate() as VARCHAR);
 END
 DECLARE @id int
 SET @id= @@IDENTITY

 -- Если ошибка возвращаем -1 , не удача.
 IF @@ERROR <> 0 
 BEGIN 
    ROLLBACK TRAN
    RETURN -1;
 END
 COMMIT TRAN
/*
 IF ((getdate() - @dt) > 9.0/(24*60*60))
 BEGIN
    DELETE FROM transactions WHERE ID = @id 
    RETURN -1;
 END;
*/
/*
 IF (( @id_card >= 100000 and @id_card <= 199999 ) OR @id_group IN (10,11)) AND @id_transaction_type = 0
 BEGIN
    EXEC procInsertExtDllRequest @id_card, @id_shop, 2, @id_transaction_type, @summa
 END
*/
 RETURN 0;
 











GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

