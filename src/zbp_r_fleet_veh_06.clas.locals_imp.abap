CLASS lhc_items DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Items RESULT result.
    METHODS calculatelinetotal FOR DETERMINE ON MODIFY
      IMPORTING keys FOR items~calculatelinetotal.

    METHODS setpartdefaults FOR DETERMINE ON MODIFY
      IMPORTING keys FOR items~setpartdefaults.

    METHODS validatepartcatalog FOR VALIDATE ON SAVE
      IMPORTING keys FOR items~validatepartcatalog.
    METHODS calculateordertotal FOR DETERMINE ON MODIFY
      IMPORTING keys FOR items~calculateordertotal.

ENDCLASS.

CLASS lhc_items IMPLEMENTATION.

  METHOD get_instance_features.

    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE


    ENTITY Items BY \_Order
    FIELDS ( OrderStatus )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_orders)
    LINK DATA(lt_items_to_orders)
    FAILED failed.


    result = VALUE #( FOR key IN keys
            LET lv_order_tky = VALUE #( lt_items_to_orders[ KEY id source-%tky = key-%tky ]-target-%tky OPTIONAL )
                ls_order    = VALUE #( lt_orders[ KEY id %tky = lv_order_tky ] OPTIONAL )
                lv_is_locked = xsdbool( ls_order-OrderStatus = 'CL' )
    IN
    ( %tky = key-%tky
      %update = COND #( WHEN lv_is_locked = abap_true THEN if_abap_behv=>fc-o-disabled ELSE  if_abap_behv=>fc-o-enabled  )
      %delete = COND #( WHEN lv_is_locked = abap_true THEN if_abap_behv=>fc-o-disabled ELSE  if_abap_behv=>fc-o-enabled  )
    )

     ).
  ENDMETHOD.

  METHOD calculateLineTotal.
    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Items
    FIELDS ( Quantity UnitPrice )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_items).

    CHECK lt_items IS NOT INITIAL.

    MODIFY ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Items
    UPDATE FIELDS (  LineTotal )
    WITH VALUE #( FOR item IN lt_items (
                                    %tky = item-%tky
                                    LineTotal = item-Quantity * item-UnitPrice ) ).


  ENDMETHOD.

  METHOD setPartDefaults.
    DATA lt_update_items TYPE TABLE FOR UPDATE zr_fleet_item_06.

    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Items
    FIELDS ( PartCode )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_items).

    DELETE lt_items WHERE PartCode IS INITIAL.
    CHECK lt_items IS NOT INITIAL.


    SELECT  part_code, default_unit, standart_price, currency_code  FROM zfleet_part_t
    FOR ALL ENTRIES IN @lt_items
    WHERE part_code = @lt_items-PartCode
    INTO TABLE @DATA(lt_parts).

    LOOP AT lt_items INTO DATA(ls_item).
      READ TABLE lt_parts INTO DATA(ls_part)
      WITH KEY part_code = ls_item-PartCode.

      IF sy-subrc EQ 0.


        APPEND VALUE #(
            %tky = ls_item-%tky
            currencycode = ls_part-currency_code
            unitcode = ls_part-default_unit
            unitprice = ls_part-standart_price
         ) TO lt_update_items.
      ENDIF.
    ENDLOOP.

    CHECK lt_update_items IS NOT INITIAL.


    MODIFY ENTITIES  OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Items
    UPDATE FIELDS ( CurrencyCode UnitCode UnitPrice )
    WITH lt_update_items.

  ENDMETHOD.

  METHOD validatePartCatalog.

    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Items
    FIELDS ( PartCode Quantity )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_items).

    CHECK lt_items IS NOT INITIAL.

    SELECT part_code  FROM zfleet_part_t
    FOR ALL ENTRIES IN @lt_items
    WHERE part_code = @lt_items-PartCode
    INTO TABLE @DATA(lt_parts).


    LOOP AT lt_items INTO DATA(ls_item).

      APPEND VALUE #( %tky = ls_item-%tky
                      %state_area = 'VALIDATE_PART'
                                                  ) TO reported-items.

      IF ls_item-PartCode IS INITIAL OR
                    NOT line_exists( lt_parts[ part_code = ls_item-PartCode ] ).

        APPEND VALUE #( %tky = ls_item-%tky ) TO failed-items.

        APPEND VALUE  #(
                %tky = ls_item-%tky
                %state_area = 'VALIDATE_PART'
                %msg = new_message(
                         id       = 'ZMC_FLEET_06'
                         number   = '004'
                         severity =  if_abap_behv_message=>severity-error
                         v1       = ls_item-PartCode
                       )
                       %path             = VALUE #(
                                orders-%tky  = VALUE #( %is_draft = ls_item-%is_draft
                                                        VehicleId = ls_item-VehicleId
                                                        OrderId   = ls_item-OrderId )
                                vehicle-%tky = VALUE #( %is_draft = ls_item-%is_draft
                                                        VehicleId = ls_item-VehicleId ) )
                       %element-PartCode = if_abap_behv=>mk-on
         ) TO reported-items.

      ENDIF.


      IF ls_item-Quantity LE 0.
        APPEND VALUE #( %tky = ls_item-%tky ) TO failed-items.

        APPEND VALUE  #(
                        %tky = ls_item-%tky
                        %state_area = 'VALIDATE_PART'
                        %msg = new_message(
                                 id       = 'ZMC_FLEET_06'
                                 number   = '005'
                                 severity =  if_abap_behv_message=>severity-error
                               )
                               %path             = VALUE #(
                                orders-%tky  = VALUE #( %is_draft = ls_item-%is_draft
                                                        VehicleId = ls_item-VehicleId
                                                        OrderId   = ls_item-OrderId )
                                vehicle-%tky = VALUE #( %is_draft = ls_item-%is_draft
                                                        VehicleId = ls_item-VehicleId ) )
                               %element-Quantity = if_abap_behv=>mk-on
                 ) TO reported-items.

      ENDIF.

    ENDLOOP.


  ENDMETHOD.

  METHOD calculateOrderTotal.
    DATA lt_order_keys   TYPE TABLE FOR READ IMPORT zr_fleet_mnt_06.
    DATA lt_update_orders TYPE TABLE FOR UPDATE zr_fleet_mnt_06.

    lt_order_keys = VALUE #( FOR key IN keys (
                               %is_draft = key-%is_draft
                               VehicleId = key-VehicleId
                               OrderId   = key-OrderId ) ).

    SORT lt_order_keys BY %is_draft VehicleId OrderId.
    DELETE ADJACENT DUPLICATES FROM lt_order_keys COMPARING %is_draft VehicleId OrderId.

    CHECK lt_order_keys IS NOT INITIAL.

    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
      ENTITY Orders BY \_Items
        FIELDS ( LineTotal )
        WITH CORRESPONDING #( lt_order_keys )
      RESULT DATA(lt_items).

    LOOP AT lt_order_keys INTO DATA(ls_order_key).
      DATA(lv_total) = CONV zr_fleet_mnt_06-TotalCost( 0 ).

      LOOP AT lt_items INTO DATA(ls_item)
        USING KEY entity
        WHERE VehicleId = ls_order_key-VehicleId
          AND OrderId   = ls_order_key-OrderId.
        lv_total += ls_item-LineTotal.
      ENDLOOP.

      APPEND VALUE #(
        %tky      = ls_order_key-%tky
        TotalCost = lv_total
      ) TO lt_update_orders.
    ENDLOOP.

    CHECK lt_update_orders IS NOT INITIAL.

    MODIFY ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
      ENTITY Orders
        UPDATE FIELDS ( TotalCost )
        WITH lt_update_orders.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_orders DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Orders RESULT result.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR orders RESULT result.

    METHODS completeorder FOR MODIFY
      IMPORTING keys FOR ACTION orders~completeorder RESULT result.



    METHODS setorderdefaults FOR DETERMINE ON MODIFY
      IMPORTING keys FOR orders~setorderdefaults.

    METHODS setvehiclestatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR orders~setvehiclestatus.

    METHODS validatedates FOR VALIDATE ON SAVE
      IMPORTING keys FOR orders~validatedates.

    METHODS validateduplicateorder FOR VALIDATE ON SAVE
      IMPORTING keys FOR orders~validateduplicateorder.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR orders RESULT result.

    METHODS earlynumbering_cba_Items FOR NUMBERING
      IMPORTING entities FOR CREATE Orders\_Items.

ENDCLASS.

CLASS lhc_orders IMPLEMENTATION.

  METHOD get_instance_features.

    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE

    ENTITY Orders
    FIELDS ( OrderStatus )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_orders)

    ENTITY Orders BY \_Vehicle
    FIELDS ( VehicleId Status  )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_vehicles)
    LINK DATA(lt_order_to_vehicle)
    FAILED failed.

    "KEY ID PERFORMANS ICIN EKLENDI.SORTED SECONDARY KEY

    result = VALUE  #( FOR key IN keys
        LET lv_vehicle_tky = VALUE #( lt_order_to_vehicle[ KEY id source-%tky = key-%tky ]-target-%tky OPTIONAL )
             ls_vehicle = VALUE #( lt_vehicles[ KEY id %tky = lv_vehicle_tky ] OPTIONAL )
             lv_is_locked = xsdbool( ls_vehicle-Status = 'OO'  )
             IN
             ( %tky = key-%tky

              %update               = COND #( WHEN lv_is_locked = abap_true THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
              %delete               = COND #( WHEN lv_is_locked = abap_true THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
              %action-completeOrder = COND #( WHEN lv_is_locked = abap_true THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
              ) ).

    LOOP AT lt_orders INTO DATA(ls_order).
      APPEND VALUE  #(
          %tky = ls_order-%tky
          %delete = COND #( WHEN ls_order-OrderStatus = 'CL' THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
          %action-completeOrder = COND #( WHEN ls_order-OrderStatus = 'CL' THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
          %assoc-_Items = COND #( WHEN ls_order-OrderStatus = 'CL' THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
       ) TO result.
    ENDLOOP.


  ENDMETHOD.

  METHOD earlynumbering_cba_Items.
    LOOP AT entities INTO DATA(ls_entity).

      SELECT MAX( item_no ) FROM zfleet_item_06
      WHERE vehicle_id = @ls_entity-VehicleId
      AND  order_id = @ls_entity-OrderId
      INTO @DATA(lv_max_active).


      SELECT MAX( itemno ) FROM zfleet_item_06_d
      WHERE vehicleid = @ls_entity-VehicleId
      AND  orderid = @ls_entity-OrderId
      INTO @DATA(lv_max_draft).

      DATA(lv_max_id) = nmax( val1 = CONV i( lv_max_active )
                                     val2 = CONV i( lv_max_draft ) ).
      LOOP AT ls_entity-%target INTO DATA(ls_target).
        lv_max_id += 10.

        APPEND VALUE #(
             %cid = ls_target-%cid
             %is_draft = ls_target-%is_draft
             VehicleId = ls_target-VehicleId
             OrderId = ls_target-OrderId
             ItemNo = |{ lv_max_id WIDTH = 4 ALIGN = RIGHT PAD = '0' }|
        ) TO mapped-items.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.

  ENDMETHOD.



  METHOD setOrderDefaults.

    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Orders
    FIELDS ( OrderStatus CurrencyCode PlannedDate )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_orders).

    DATA  lt_update_orders TYPE  TABLE FOR UPDATE zr_fleet_mnt_06.
    DATA(lv_today) = cl_abap_context_info=>get_system_date(  ).

    LOOP AT lt_orders INTO DATA(ls_order).

      APPEND VALUE #(
                  %tky = ls_order-%tky
                  OrderStatus = COND  #( WHEN ls_order-OrderStatus IS INITIAL THEN 'OP' ELSE ls_order-OrderStatus  )
                  CurrencyCode = COND #( WHEN ls_order-CurrencyCode IS INITIAL THEN 'TRY' ELSE ls_order-CurrencyCode )
                  PlannedDate = COND #( WHEN ls_order-PlannedDate IS INITIAL THEN lv_today ELSE ls_order-PlannedDate )
       ) TO lt_update_orders.

    ENDLOOP.

    CHECK lt_update_orders IS NOT INITIAL.

    MODIFY ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Orders
    UPDATE FIELDS ( OrderStatus CurrencyCode PlannedDate )
    WITH lt_update_orders.

  ENDMETHOD.

  METHOD completeOrder.

    DATA(lv_today) = cl_abap_context_info=>get_system_date(  ).

    MODIFY ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Orders
    UPDATE FIELDS ( OrderStatus CompletionDate ClosingNote )
    WITH VALUE #( FOR key IN keys (
                          %tky = key-%tky
                          OrderStatus = 'CL'
                          CompletionDate = key-%param-completion_date
                          ClosingNote = key-%param-closing_note
                                       ) ).


    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Orders
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_update_orders).


    result = VALUE #( FOR ls_update_order IN lt_update_orders (
                            %tky = ls_update_order-%tky
                            %param = ls_update_order
                            ) ).
  ENDMETHOD.

  METHOD setVehicleStatus.

    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Orders BY \_Vehicle
    FIELDS ( VehicleId Status  )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_vehicles).

    CHECK : lt_vehicles IS NOT INITIAL.

    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Vehicle BY \_Orders
    FIELDS ( OrderStatus )
    WITH CORRESPONDING #( lt_vehicles )
    RESULT DATA(lt_all_orders).

    DATA lt_update_vehicle TYPE TABLE FOR UPDATE zr_fleet_veh_06.

    LOOP AT lt_vehicles INTO DATA(ls_vehicle).
      DATA(lv_has_open_order) = abap_false.


      LOOP AT lt_all_orders INTO DATA(ls_order)
              USING KEY entity
              WHERE VehicleId = ls_vehicle-VehicleId.

        IF ls_order-OrderStatus <> 'CL'.
          lv_has_open_order = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.


      DATA(lv_new_status) = COND #( WHEN lv_has_open_order = abap_false THEN 'AV' ELSE 'MT' ).
      IF ls_vehicle-Status <> lv_new_status.
        APPEND VALUE #(
            %tky = ls_vehicle-%tky
            status = lv_new_status
         ) TO lt_update_vehicle.

      ENDIF.

    ENDLOOP.

    CHECK : lt_update_vehicle IS NOT INITIAL.

    MODIFY ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Vehicle
    UPDATE FIELDS ( Status )
    WITH lt_update_vehicle.


  ENDMETHOD.

  METHOD validateDuplicateOrder.


    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY orders
    FIELDS ( VehicleId OrderId MaintType PlannedDate OrderStatus  )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_orders).

    CHECK : lt_orders IS NOT INITIAL.

    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Orders BY \_Vehicle
    FIELDS ( VehicleId )
    WITH CORRESPONDING #( lt_orders )
    RESULT DATA(lt_vehicles).


    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Vehicle BY \_Orders
    FIELDS (  VehicleId OrderId MaintType PlannedDate OrderStatus )
    WITH CORRESPONDING #( lt_vehicles )
    RESULT DATA(lt_sibling_orders).

    LOOP AT lt_orders INTO DATA(ls_order).
      APPEND VALUE #(
      %tky = ls_order-%tky
      %state_area = 'VALIDATE_DUP_ORDER'
      ) TO reported-orders.


      LOOP AT lt_sibling_orders INTO DATA(ls_sibling_order)
      USING KEY entity
      WHERE VehicleId = ls_order-VehicleId
      AND OrderId <> ls_order-OrderId
      AND MaintType = ls_order-MaintType
      AND PlannedDate = ls_order-PlannedDate
      AND OrderStatus <> 'CL'.

        APPEND VALUE #( %tky = ls_order-%tky ) TO failed-orders.
        APPEND VALUE #(
              %tky                 = ls_order-%tky
              %state_area          = 'VALIDATE_DUP_ORDER'
              %msg                 = new_message(
                                       id       = 'ZMC_FLEET_06'
                                       number   = '002'
                                       v1 = ls_order-VehicleId
                                       v2 = ls_order-PlannedDate
                                       severity = if_abap_behv_message=>severity-error )
              %path = VALUE #( vehicle-%tky = VALUE #( %is_draft = ls_order-%is_draft
                                                            VehicleID = ls_order-VehicleId ) )
              %element-MaintType   = if_abap_behv=>mk-on
              %element-PlannedDate = if_abap_behv=>mk-on
            ) TO reported-orders.
        EXIT.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.


  METHOD validateDates.
    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Orders
    FIELDS ( VehicleId PlannedDate CompletionDate )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_orders).

    LOOP AT lt_orders INTO DATA(ls_order).
      APPEND VALUE #( %tky = ls_order-%tky
                      %state_area = 'VALIDATE_DATES' ) TO reported-orders.

      IF ls_order-CompletionDate IS NOT INITIAL
              AND ls_order-CompletionDate < ls_order-PlannedDate.

        APPEND VALUE  #( %tky = ls_order-%tky ) TO failed-orders.

        APPEND VALUE #(
                %tky = ls_order-%tky
                %state_area = 'VALIDATE_DATES'
                %msg = new_message(
                         id       = 'ZMC_FLEET_06'
                         number   = '003'
                         severity = if_abap_behv_message=>severity-error
                       )
                       %path = VALUE #( vehicle-%tky = VALUE #( %is_draft = ls_order-%is_draft
                                                                 VehicleId = ls_order-VehicleId ) )
                %element-CompletionDate = if_abap_behv=>mk-on
                %element-PlannedDate = if_abap_behv=>mk-on
         ) TO reported-orders.

      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD get_global_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_Vehicle DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Vehicle RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR vehicle RESULT result.
    METHODS copyvehicle FOR MODIFY
      IMPORTING keys FOR ACTION vehicle~copyvehicle.

    METHODS setoutofservice FOR MODIFY
      IMPORTING keys FOR ACTION vehicle~setoutofservice RESULT result.

    METHODS setvehicledefaults FOR DETERMINE ON MODIFY
      IMPORTING keys FOR vehicle~setvehicledefaults.

    METHODS validatemileage FOR VALIDATE ON SAVE
      IMPORTING keys FOR vehicle~validatemileage.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR vehicle RESULT result.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE vehicle.

    METHODS earlynumbering_cba_orders FOR NUMBERING
      IMPORTING entities FOR CREATE vehicle\_orders.

ENDCLASS.

CLASS lhc_Vehicle IMPLEMENTATION.

  METHOD get_instance_authorizations.

    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
       ENTITY Vehicle
         FIELDS ( VehicleId Plant )
         WITH CORRESPONDING #( keys )
       RESULT DATA(lt_vehicles)
       FAILED failed.

    CHECK lt_vehicles IS NOT INITIAL.

    LOOP AT lt_vehicles INTO DATA(ls_vehicle).
      " Henüz Plant girilmemiş yeni draft kayıtlarda kullanıcının formu doldurabilmesi için izin ver
      IF ls_vehicle-Plant IS INITIAL.
        APPEND VALUE #(
          %tky                    = ls_vehicle-%tky
          %update                 = if_abap_behv=>auth-allowed
          %delete                 = if_abap_behv=>auth-allowed
          %action-setOutOfService = if_abap_behv=>auth-allowed
        ) TO result.
        CONTINUE.
      ENDIF.

      DATA(lv_update_auth) = if_abap_behv=>auth-allowed.
      DATA(lv_delete_auth) = if_abap_behv=>auth-allowed.
      DATA(lv_oos_auth)    = if_abap_behv=>auth-allowed.

      IF requested_authorizations-%update = if_abap_behv=>mk-on.
        AUTHORITY-CHECK OBJECT 'ZAO_FLEET'
          ID 'ACTVT'      FIELD '02'
          ID 'Z_AF_PLANT' FIELD ls_vehicle-Plant.
        IF sy-subrc <> 0.
          lv_update_auth = if_abap_behv=>auth-unauthorized.
        ENDIF.
      ENDIF.

      IF requested_authorizations-%delete = if_abap_behv=>mk-on.
        AUTHORITY-CHECK OBJECT 'ZAO_FLEET'
          ID 'ACTVT'      FIELD '06'
          ID 'Z_AF_PLANT' FIELD ls_vehicle-Plant.
        IF sy-subrc <> 0.
          lv_delete_auth = if_abap_behv=>auth-unauthorized.
        ENDIF.
      ENDIF.

      IF requested_authorizations-%action-setOutOfService = if_abap_behv=>mk-on.
        AUTHORITY-CHECK OBJECT 'ZAO_FLEET'
          ID 'ACTVT'      FIELD '02'
          ID 'Z_AF_PLANT' FIELD ls_vehicle-Plant.
        IF sy-subrc <> 0.
          lv_oos_auth = if_abap_behv=>auth-unauthorized.
        ENDIF.
      ENDIF.

      APPEND VALUE #(
        %tky                    = ls_vehicle-%tky
        %update                 = lv_update_auth
        %delete                 = lv_delete_auth
        %action-setOutOfService = lv_oos_auth
      ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Vehicle
    FIELDS ( Status )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_vehicles).



    result = VALUE #( FOR ls_vehicle IN lt_vehicles (
        %tky = ls_vehicle-%tky
        %update = COND #( WHEN ls_vehicle-Status = 'OO'
                          THEN if_abap_behv=>fc-o-disabled
                          ELSE if_abap_behv=>fc-o-enabled )
        %delete = COND #( WHEN ls_vehicle-status = 'OO'
                          OR ls_vehicle-Status = 'MT'
                          THEN if_abap_behv=>fc-o-disabled
                          ELSE if_abap_behv=>fc-o-enabled )
        %action-setOutOfService = COND #( WHEN ls_vehicle-Status = 'OO'
                                          THEN if_abap_behv=>fc-o-disabled
                                          ELSE if_abap_behv=>fc-o-enabled )
        %action-CopyVehicle = COND #( WHEN ls_vehicle-Status = 'OO'
                                          THEN if_abap_behv=>fc-o-disabled
                                          ELSE if_abap_behv=>fc-o-enabled )
        %assoc-_Orders = COND #( WHEN ls_vehicle-Status = 'OO'
                                 THEN if_abap_behv=>fc-o-disabled
                                 ELSE if_abap_behv=>fc-o-enabled )
     ) ).

  ENDMETHOD.

  METHOD earlynumbering_create.

    SELECT MAX( vehicle_id )
    FROM zfleet_veh_06
    WHERE vehicle_id IS NOT INITIAL
    INTO @DATA(lv_max_active).

    SELECT MAX( vehicleid )
    FROM zfleet_veh_06_d
    WHERE vehicleid >= '0000000000'
    INTO @DATA(lv_max_draft).

    DATA(lv_max_id) = nmax( val1 = CONV i( lv_max_active )
                            val2 = CONV i( lv_max_draft ) ).

    LOOP AT entities INTO DATA(ls_entity).
      IF ls_entity-VehicleId IS INITIAL.
        lv_max_id += 1.
      ENDIF.

      APPEND VALUE #(
          %cid = ls_entity-%cid
          %is_draft = ls_entity-%is_draft
          vehicleid = |{ lv_max_id WIDTH = 10 ALIGN = RIGHT PAD = '0' }|
      ) TO mapped-vehicle.
    ENDLOOP.

  ENDMETHOD.

  METHOD earlynumbering_cba_Orders.
    LOOP  AT entities INTO DATA(ls_entity).
      SELECT MAX( order_id ) FROM zfleet_mnt_06
      WHERE vehicle_id = @ls_entity-VehicleId
      INTO @DATA(lv_max_active).

      SELECT MAX( orderid ) FROM zfleet_mnt_06_d
      WHERE vehicleid = @ls_entity-VehicleId
      INTO @DATA(lv_max_draft).

      DATA(lv_max_id) = nmax( val1 = CONV i( lv_max_active )
                               val2 = CONV i( lv_max_draft ) ).


      LOOP AT ls_entity-%target INTO DATA(ls_target).
        lv_max_id += 1.
        APPEND VALUE  #(
            %cid = ls_target-%cid
            %is_draft = ls_target-%is_draft
            VehicleId = ls_target-VehicleId
            OrderId = |{ lv_max_id WIDTH = 10 ALIGN = RIGHT PAD = '0' }|
        ) TO mapped-orders.
      ENDLOOP.

    ENDLOOP.


  ENDMETHOD.

  METHOD CopyVehicle.
    DATA : lt_veh_create TYPE TABLE FOR CREATE zr_fleet_veh_06.

    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Vehicle
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_vehicles).

    LOOP AT lt_vehicles INTO DATA(ls_vehicle).
      DATA(lv_cid) = keys[ 1 ]-%cid.

      APPEND VALUE #(
        %cid = lv_cid
        %is_draft = if_abap_behv=>mk-on
        PlateNumber = |{ ls_vehicle-PlateNumber }-COPY|
        Status = 'AV'
        CurrentKm = 0
       ) TO lt_veh_create.

    ENDLOOP.

    MODIFY ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Vehicle
    CREATE FIELDS ( PlateNumber VehType Plant CurrentKm Status )
    WITH lt_veh_create
    MAPPED DATA(ls_mapped)
    FAILED failed
    REPORTED reported.

    mapped-vehicle = ls_mapped-vehicle.

  ENDMETHOD.

  METHOD setOutOfService.

    MODIFY ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Vehicle
    UPDATE FIELDS ( Status )
    WITH VALUE #( FOR key IN keys ( %tky = key-%tky Status = 'OO' ) ).

    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Vehicle
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_update_vehicles).

    result = VALUE #( FOR ls_update_vehicle IN lt_update_vehicles ( %tky = ls_update_vehicle-%tky
                                                                    %param = ls_update_vehicle ) ).


  ENDMETHOD.

  METHOD setVehicleDefaults.
    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Vehicle
    FIELDS ( status )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_vehicles).

    DELETE lt_vehicles WHERE Status IS NOT INITIAL.
    CHECK lt_vehicles IS NOT INITIAL.


    MODIFY ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Vehicle
    UPDATE FIELDS ( status )
    WITH VALUE #( FOR key IN keys ( %tky = key-%tky Status = 'AV') ).

  ENDMETHOD.

  METHOD validateMileage.

    READ ENTITIES OF zr_fleet_veh_06 IN LOCAL MODE
    ENTITY Vehicle
    FIELDS ( CurrentKm )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_vehicles_draft).

    CHECK lt_vehicles_draft IS NOT INITIAL.

    SELECT vehicle_id, current_km FROM zfleet_veh_06
    FOR ALL ENTRIES IN @lt_vehicles_draft
    WHERE vehicle_id = @lt_vehicles_draft-VehicleId
    INTO TABLE @DATA(lt_vehicles_active).

    LOOP AT lt_vehicles_draft INTO DATA(ls_vehicle_draft).
      APPEND VALUE #( %tky = ls_vehicle_draft-%tky
                      %state_area = 'VALIDATE_MILEAGE')
                                              TO reported-vehicle.

      IF ls_vehicle_draft-CurrentKm LT 0.
        APPEND VALUE #( %tky = ls_vehicle_draft-%tky ) TO failed-vehicle.

        APPEND VALUE #( %tky = ls_vehicle_draft-%tky
                        %state_area = 'VALIDATE_MILEAGE'
                        %msg = new_message(
                                 id       = 'ZMC_FLEET_06'
                                 number   = '009'
                                 severity = if_abap_behv_message=>severity-error
                               )
                               %element-CurrentKm = if_abap_behv=>mk-on
                               ) TO reported-vehicle.
        CONTINUE.
      ENDIF.

      READ TABLE lt_vehicles_active INTO DATA(ls_vehicle_active)
            WITH KEY vehicle_id = ls_vehicle_draft-VehicleId.


      IF sy-subrc EQ 0
                  AND ls_vehicle_active-current_km > ls_vehicle_draft-CurrentKm.

        APPEND VALUE #( %tky = ls_vehicle_draft-%tky ) TO failed-vehicle.

        APPEND VALUE #( %tky = ls_vehicle_draft-%tky
                        %state_area = 'VALIDATE_MILEAGE'
                        %msg = new_message(
                                 id       = 'ZMC_FLEET_06'
                                 number   = '001'
                                 severity =  if_abap_behv_message=>severity-error
                                 v1       =  ls_vehicle_active-current_km
                               )
               %element-CurrentKm = if_abap_behv=>mk-on
                               )  TO reported-vehicle.

      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_global_authorizations.
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      AUTHORITY-CHECK OBJECT 'ZAO_FLEET'
      ID 'ACTVT' FIELD '01'
      ID 'Z_AF_PLANT' DUMMY.

      result-%create = COND #( WHEN sy-subrc EQ 0
                               THEN if_abap_behv=>auth-allowed
                               ELSE if_abap_behv=>auth-unauthorized ).

    ENDIF.
  ENDMETHOD.

ENDCLASS.
