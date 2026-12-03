CLASS zcl_fleet_seed_06 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_fleet_seed_06 IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.


   DATA: lt_plants   TYPE STANDARD TABLE OF zfleet_plant_t,
          lt_parts    TYPE STANDARD TABLE OF zfleet_part_t,
          lt_vehicles TYPE STANDARD TABLE OF zfleet_veh_06,
          lt_orders   TYPE STANDARD TABLE OF zfleet_mnt_06,
          lt_items    TYPE STANDARD TABLE OF zfleet_item_06.

    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).
    GET TIME STAMP FIELD DATA(lv_ts).

    " 1. Mevcut verileri temizle (Alttan üste doğru)
    DELETE FROM zfleet_item_06.
    DELETE FROM zfleet_mnt_06.
    DELETE FROM zfleet_veh_06.
    DELETE FROM zfleet_part_t.
    DELETE FROM zfleet_plant_t.

    " 2. Master Data: Tesisler (zfleet_plant_t)
    lt_plants = VALUE #(
      ( plant = '1000' plant_name = 'Istanbul Marmara'  region = 'Marmara' )
      ( plant = '2000' plant_name = 'Ankara Ic Anadolu' region = 'Ic Anadolu' )
      ( plant = '3000' plant_name = 'Izmir Ege'         region = 'Ege' )
      ( plant = '4000' plant_name = 'Bursa Uretim'      region = 'Marmara' )
    ).

    " 3. Master Data: Yedek Parça ve İşçilik Kataloğu (zfleet_part_t)
    lt_parts = VALUE #(
      ( part_code = 'OIL-5W30'  part_desc = 'Tam Sentetik Motor Yagi 5W30' default_unit = 'L'  standart_price = '450.00'  currency_code = 'TRY' )
      ( part_code = 'FLT-OIL01' part_desc = 'Yag Filtresi (Agir Vasita)'   default_unit = 'PC' standart_price = '850.00'  currency_code = 'TRY' )
      ( part_code = 'FLT-AIR01' part_desc = 'Hava Filtresi'                default_unit = 'PC' standart_price = '1100.00' currency_code = 'TRY' )
      ( part_code = 'BRK-PAD02' part_desc = 'On Fren Balata Takimi'        default_unit = 'PC' standart_price = '3200.00' currency_code = 'TRY' )
      ( part_code = 'TIRE-225'  part_desc = 'Ticari Lastik 225/75 R16'     default_unit = 'PC' standart_price = '6500.00' currency_code = 'TRY' )
      ( part_code = 'BAT-24V01' part_desc = '24V Agir Hizmet Akusu'        default_unit = 'PC' standart_price = '7400.00' currency_code = 'TRY' )
      ( part_code = 'CLU-KIT01' part_desc = 'Debriyaj Baskı Balata Seti'   default_unit = 'PC' standart_price = '9800.00' currency_code = 'TRY' )
      ( part_code = 'LAB-MECH'  part_desc = 'Mekanik Bakim Isciligi'       default_unit = 'H'  standart_price = '1200.00' currency_code = 'TRY' )
      ( part_code = 'LAB-ELEC'  part_desc = 'Elektrik Ariza Isciligi'      default_unit = 'H'  standart_price = '1400.00' currency_code = 'TRY' )
    ).

    " 4. Root: Araçlar (zfleet_veh_06) - 10 Araç
    lt_vehicles = VALUE #(
      ( vehicle_id = 'VHC-00001' plate_number = '34 IST 101' vehicle_type = 'TRUCK' plant = '1000' current_km = 142500 status = 'AV'
        created_by = lv_user created_at = lv_ts last_changed_by = lv_user last_changed_at = lv_ts local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00002' plate_number = '34 IST 202' vehicle_type = 'VAN'   plant = '1000' current_km = 68400  status = 'MT'
        created_by = lv_user created_at = lv_ts last_changed_by = lv_user last_changed_at = lv_ts local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00003' plate_number = '06 ANK 303' vehicle_type = 'TRUCK' plant = '2000' current_km = 215000 status = 'MT'
        created_by = lv_user created_at = lv_ts last_changed_by = lv_user last_changed_at = lv_ts local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00004' plate_number = '06 ANK 404' vehicle_type = 'SEDAN' plant = '2000' current_km = 41200  status = 'AV'
        created_by = lv_user created_at = lv_ts last_changed_by = lv_user last_changed_at = lv_ts local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00005' plate_number = '35 IZM 505' vehicle_type = 'TRUCK' plant = '3000' current_km = 310800 status = 'OO'
        created_by = lv_user created_at = lv_ts last_changed_by = lv_user last_changed_at = lv_ts local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00006' plate_number = '35 IZM 606' vehicle_type = 'VAN'   plant = '3000' current_km = 89500  status = 'MT'
        created_by = lv_user created_at = lv_ts last_changed_by = lv_user last_changed_at = lv_ts local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00007' plate_number = '16 BRS 707' vehicle_type = 'TRUCK' plant = '4000' current_km = 176300 status = 'AV'
        created_by = lv_user created_at = lv_ts last_changed_by = lv_user last_changed_at = lv_ts local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00008' plate_number = '16 BRS 808' vehicle_type = 'VAN'   plant = '4000' current_km = 52100  status = 'AV'
        created_by = lv_user created_at = lv_ts last_changed_by = lv_user last_changed_at = lv_ts local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00009' plate_number = '34 IST 909' vehicle_type = 'SEDAN' plant = '1000' current_km = 29400  status = 'AV'
        created_by = lv_user created_at = lv_ts last_changed_by = lv_user last_changed_at = lv_ts local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00010' plate_number = '06 ANK 010' vehicle_type = 'TRUCK' plant = '2000' current_km = 198700 status = 'AV'
        created_by = lv_user created_at = lv_ts last_changed_by = lv_user last_changed_at = lv_ts local_last_changed_at = lv_ts )
    ).

    " 5. Child: Bakım İş Emirleri (zfleet_mnt_06)
    lt_orders = VALUE #(
      ( vehicle_id = 'VHC-00001' order_id = 'ORD-00001' maint_type = 'PERIODIC'
        planned_date = '20261110' completion_date = '20261111'
        closing_note = '140 bin km periyodik bakimi tamamlandi.'
        total_cost = '6850.00' currency_code = 'TRY' order_status = 'CL' local_last_changed_at = lv_ts )

      ( vehicle_id = 'VHC-00002' order_id = 'ORD-00002' maint_type = 'TIRE'
        planned_date = '20261205'
        total_cost = '28400.00' currency_code = 'TRY' order_status = 'OP' local_last_changed_at = lv_ts )

      ( vehicle_id = 'VHC-00003' order_id = 'ORD-00003' maint_type = 'BREAKDOWN'
        planned_date = '20261202'
        total_cost = '16600.00' currency_code = 'TRY' order_status = 'IP' local_last_changed_at = lv_ts )

      ( vehicle_id = 'VHC-00006' order_id = 'ORD-00004' maint_type = 'PERIODIC'
        planned_date = '20261208'
        total_cost = '8750.00' currency_code = 'TRY' order_status = 'OP' local_last_changed_at = lv_ts )

      ( vehicle_id = 'VHC-00007' order_id = 'ORD-00005' maint_type = 'BREAKDOWN'
        planned_date = '20261120' completion_date = '20261121'
        closing_note = 'Aku degisimi ve sarj dinamosu kontrolu yapildi.'
        total_cost = '10200.00' currency_code = 'TRY' order_status = 'CL' local_last_changed_at = lv_ts )
    ).

    " 6. Grandchild: Yedek Parça ve İşçilik Kalemleri (zfleet_item_06)
    lt_items = VALUE #(
      " ORD-00001 (Toplam: 3600 + 850 + 2400 = 6850.00 TRY)
      ( vehicle_id = 'VHC-00001' order_id = 'ORD-00001' item_no = '0010' part_code = 'OIL-5W30'
        quantity = '8.00' unit_code = 'L'  unit_price = '450.00'  line_total = '3600.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00001' order_id = 'ORD-00001' item_no = '0020' part_code = 'FLT-OIL01'
        quantity = '1.00' unit_code = 'PC' unit_price = '850.00'  line_total = '850.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00001' order_id = 'ORD-00001' item_no = '0030' part_code = 'LAB-MECH'
        quantity = '2.00' unit_code = 'H'  unit_price = '1200.00' line_total = '2400.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )

      " ORD-00002 (Toplam: 26000 + 2400 = 28400.00 TRY)
      ( vehicle_id = 'VHC-00002' order_id = 'ORD-00002' item_no = '0010' part_code = 'TIRE-225'
        quantity = '4.00' unit_code = 'PC' unit_price = '6500.00' line_total = '26000.00' currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00002' order_id = 'ORD-00002' item_no = '0020' part_code = 'LAB-MECH'
        quantity = '2.00' unit_code = 'H'  unit_price = '1200.00' line_total = '2400.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )

      " ORD-00003 (Toplam: 9800 + 3200 + 3600 = 16600.00 TRY)
      ( vehicle_id = 'VHC-00003' order_id = 'ORD-00003' item_no = '0010' part_code = 'CLU-KIT01'
        quantity = '1.00' unit_code = 'PC' unit_price = '9800.00' line_total = '9800.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00003' order_id = 'ORD-00003' item_no = '0020' part_code = 'BRK-PAD02'
        quantity = '1.00' unit_code = 'PC' unit_price = '3200.00' line_total = '3200.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00003' order_id = 'ORD-00003' item_no = '0030' part_code = 'LAB-MECH'
        quantity = '3.00' unit_code = 'H'  unit_price = '1200.00' line_total = '3600.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )

      " ORD-00004 (Toplam: 2250 + 1100 + 3000 + 2400 = 8750.00 TRY)
      ( vehicle_id = 'VHC-00006' order_id = 'ORD-00004' item_no = '0010' part_code = 'OIL-5W30'
        quantity = '5.00' unit_code = 'L'  unit_price = '450.00'  line_total = '2250.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00006' order_id = 'ORD-00004' item_no = '0020' part_code = 'FLT-AIR01'
        quantity = '1.00' unit_code = 'PC' unit_price = '1100.00' line_total = '1100.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00006' order_id = 'ORD-00004' item_no = '0030' part_code = 'BRK-PAD02'
        quantity = '1.00' unit_code = 'PC' unit_price = '3000.00' line_total = '3000.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00006' order_id = 'ORD-00004' item_no = '0040' part_code = 'LAB-MECH'
        quantity = '2.00' unit_code = 'H'  unit_price = '1200.00' line_total = '2400.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )

      " ORD-00005 (Toplam: 7400 + 2800 = 10200.00 TRY)
      ( vehicle_id = 'VHC-00007' order_id = 'ORD-00005' item_no = '0010' part_code = 'BAT-24V01'
        quantity = '1.00' unit_code = 'PC' unit_price = '7400.00' line_total = '7400.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = 'VHC-00007' order_id = 'ORD-00005' item_no = '0020' part_code = 'LAB-ELEC'
        quantity = '2.00' unit_code = 'H'  unit_price = '1400.00' line_total = '2800.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
    ).

    " 7. Veritabanına Yazma (Üstten alta doğru)
    INSERT zfleet_plant_t FROM TABLE @lt_plants.
    INSERT zfleet_part_t  FROM TABLE @lt_parts.
    INSERT zfleet_veh_06  FROM TABLE @lt_vehicles.
    INSERT zfleet_mnt_06  FROM TABLE @lt_orders.
    INSERT zfleet_item_06 FROM TABLE @lt_items.

    COMMIT WORK.

    out->write( |Smart Fleet Seed tamamlandi:| ).
    out->write( |Tesisler (zfleet_plant_t) : { lines( lt_plants ) }| ).
    out->write( |Parcalar (zfleet_part_t)  : { lines( lt_parts ) }| ).
    out->write( |Araclar  (zfleet_veh_06)  : { lines( lt_vehicles ) }| ).
    out->write( |Emirler  (zfleet_mnt_06)  : { lines( lt_orders ) }| ).
    out->write( |Kalemler (zfleet_item_06) : { lines( lt_items ) }| ).



  ENDMETHOD.
ENDCLASS.
