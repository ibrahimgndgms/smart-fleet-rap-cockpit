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
    GET TIME STAMP FIELD DATA(lv_ts).
    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).

    " -----------------------------------------------------------------
    " 1. Mevcut Test ve Draft Verilerini Temizle (Alttan Üste)
    " -----------------------------------------------------------------
    DELETE FROM zfleet_item_06   WHERE vehicle_id IS NOT INITIAL.
    DELETE FROM zfleet_mnt_06    WHERE vehicle_id IS NOT INITIAL.
    DELETE FROM zfleet_veh_06    WHERE vehicle_id IS NOT INITIAL.
    DELETE FROM zfleet_part_t    WHERE part_code  IS NOT INITIAL.
    DELETE FROM zfleet_plant_t   WHERE plant      IS NOT INITIAL.

    DELETE FROM zfleet_item_06_d WHERE vehicleid >= '0000000000'.
    DELETE FROM zfleet_mnt_06_d  WHERE vehicleid >= '0000000000'.
    DELETE FROM zfleet_veh_06_d  WHERE vehicleid >= '0000000000'.
    " 2. Sistemdeki Geçerli Birim Kodlarını Bul (I_UnitOfMeasureStdVH)
    " -----------------------------------------------------------------
    SELECT UnitOfMeasure
      FROM i_unitofmeasurestdvh
      WHERE UnitOfMeasure IN ( 'EA', 'PC', 'ADT', 'PCE', 'H', 'HUR', 'L', 'LTR' )
      INTO TABLE @DATA(lt_all_uoms).

    DATA(lv_piece_uom) = COND zfleet_item_06-unit_code(
                           WHEN line_exists( lt_all_uoms[ UnitOfMeasure = 'EA' ] )  THEN 'EA'
                           WHEN line_exists( lt_all_uoms[ UnitOfMeasure = 'PC' ] )  THEN 'PC'
                           WHEN line_exists( lt_all_uoms[ UnitOfMeasure = 'ADT' ] ) THEN 'ADT'
                           WHEN line_exists( lt_all_uoms[ UnitOfMeasure = 'PCE' ] ) THEN 'PCE'
                           WHEN lt_all_uoms IS NOT INITIAL                     THEN lt_all_uoms[ 1 ]-UnitOfMeasure
                           ELSE 'EA' ).

    DATA(lv_hour_uom)  = COND zfleet_item_06-unit_code(
                           WHEN line_exists( lt_all_uoms[ UnitOfMeasure = 'H' ] )   THEN 'H'
                           WHEN line_exists( lt_all_uoms[ UnitOfMeasure = 'HUR' ] ) THEN 'HUR'
                           ELSE lv_piece_uom ).

    DATA(lv_liter_uom) = COND zfleet_item_06-unit_code(
                           WHEN line_exists( lt_all_uoms[ UnitOfMeasure = 'L' ] )   THEN 'L'
                           WHEN line_exists( lt_all_uoms[ UnitOfMeasure = 'LTR' ] ) THEN 'LTR'
                           ELSE lv_piece_uom ).

    " -----------------------------------------------------------------
    " 3. Tesis / Bölge Value Help Tablosu (zfleet_plant_t) - 4 Tesis
    " -----------------------------------------------------------------
    DATA lt_plants TYPE TABLE OF zfleet_plant_t.
    lt_plants = VALUE #(
      ( plant = '1000' plant_name = 'Ankara Merkez Lojistik'   region = 'İç Anadolu' )
      ( plant = '2000' plant_name = 'İstanbul Marmara Filo'    region = 'Marmara'    )
      ( plant = '3000' plant_name = 'İzmir Ege Dağıtım Üssü'   region = 'Ege'        )
      ( plant = '4000' plant_name = 'Bursa Üretim & Sevkiyat'  region = 'Marmara'    )
    ).
    INSERT zfleet_plant_t FROM TABLE @lt_plants.

    " -----------------------------------------------------------------
    " 4. Yedek Parça ve İşçilik Kataloğu (zfleet_part_t) - 10 Kalem
    " -----------------------------------------------------------------
    DATA lt_parts TYPE TABLE OF zfleet_part_t.
    lt_parts = VALUE #(
      ( part_code = '100001' part_desc = 'Sentetik Motor Yağı 5W-30'       default_unit = lv_liter_uom standart_price = '320.00'  currency_code = 'TRY' )
      ( part_code = '100002' part_desc = 'Yağ Filtresi Orijinal'           default_unit = lv_piece_uom standart_price = '450.00'  currency_code = 'TRY' )
      ( part_code = '100003' part_desc = 'Hava ve Polen Filtre Seti'       default_unit = lv_piece_uom standart_price = '780.00'  currency_code = 'TRY' )
      ( part_code = '100004' part_desc = 'Ön Fren Balata ve Disk Takımı'   default_unit = lv_piece_uom standart_price = '3400.00' currency_code = 'TRY' )
      ( part_code = '100005' part_desc = 'Dört Mevsim Ağır Vasıta Lastiği' default_unit = lv_piece_uom standart_price = '9200.00' currency_code = 'TRY' )
      ( part_code = '100006' part_desc = 'Hafif Ticari Kışlık Lastik'      default_unit = lv_piece_uom standart_price = '4100.00' currency_code = 'TRY' )
      ( part_code = '100007' part_desc = 'Ağır Hizmet Akü 12V 180Ah'       default_unit = lv_piece_uom standart_price = '6500.00' currency_code = 'TRY' )
      ( part_code = '100008' part_desc = 'Triger Kayışı ve Devirdaim Seti' default_unit = lv_piece_uom standart_price = '5800.00' currency_code = 'TRY' )
      ( part_code = '200001' part_desc = 'Periyodik Bakım Mekanik İşçilik' default_unit = lv_hour_uom  standart_price = '750.00'  currency_code = 'TRY' )
      ( part_code = '200002' part_desc = 'Arıza Tespit & Elektrik İşçilik' default_unit = lv_hour_uom  standart_price = '900.00'  currency_code = 'TRY' )
    ).
    INSERT zfleet_part_t FROM TABLE @lt_parts.

    " -----------------------------------------------------------------
    " 5. Araç Filosu Ana Tablosu (zfleet_veh_06) - 10 Araç
    "    Statü Kuralları: Açık/İşlemde emri olanlar MT, diğerleri AV, hurda/arızalı OO
    " -----------------------------------------------------------------
    DATA lt_vehicles TYPE TABLE OF zfleet_veh_06.
    lt_vehicles = VALUE #(
      ( vehicle_id = '0000000001' plate_number = '06 ANK 101' vehicle_type = 'TRUCK' plant = '1000' current_km = 148500 status = 'MT'
        created_by = sy-uname created_at = lv_ts last_changed_by = sy-uname last_changed_at = lv_ts local_last_changed_at = lv_ts )

      ( vehicle_id = '0000000002' plate_number = '34 IST 202' vehicle_type = 'VAN'   plant = '2000' current_km = 68200  status = 'AV'
        created_by = sy-uname created_at = lv_ts last_changed_by = sy-uname last_changed_at = lv_ts local_last_changed_at = lv_ts )

      ( vehicle_id = '0000000003' plate_number = '35 IZM 303' vehicle_type = 'TRUCK' plant = '3000' current_km = 215400 status = 'MT'
        created_by = sy-uname created_at = lv_ts last_changed_by = sy-uname last_changed_at = lv_ts local_last_changed_at = lv_ts )

      ( vehicle_id = '0000000004' plate_number = '16 BRS 404' vehicle_type = 'SEDAN' plant = '4000' current_km = 42300  status = 'AV'
        created_by = sy-uname created_at = lv_ts last_changed_by = sy-uname last_changed_at = lv_ts local_last_changed_at = lv_ts )

      ( vehicle_id = '0000000005' plate_number = '06 ANK 505' vehicle_type = 'VAN'   plant = '1000' current_km = 95800  status = 'AV'
        created_by = sy-uname created_at = lv_ts last_changed_by = sy-uname last_changed_at = lv_ts local_last_changed_at = lv_ts )

      ( vehicle_id = '0000000006' plate_number = '34 IST 606' vehicle_type = 'TRUCK' plant = '2000' current_km = 312000 status = 'OO'
        created_by = sy-uname created_at = lv_ts last_changed_by = sy-uname last_changed_at = lv_ts local_last_changed_at = lv_ts )

      ( vehicle_id = '0000000007' plate_number = '35 IZM 707' vehicle_type = 'SEDAN' plant = '3000' current_km = 54900  status = 'AV'
        created_by = sy-uname created_at = lv_ts last_changed_by = sy-uname last_changed_at = lv_ts local_last_changed_at = lv_ts )

      ( vehicle_id = '0000000008' plate_number = '16 BRS 808' vehicle_type = 'TRUCK' plant = '4000' current_km = 179600 status = 'MT'
        created_by = sy-uname created_at = lv_ts last_changed_by = sy-uname last_changed_at = lv_ts local_last_changed_at = lv_ts )

      ( vehicle_id = '0000000009' plate_number = '06 ANK 909' vehicle_type = 'SEDAN' plant = '1000' current_km = 28400  status = 'AV'
        created_by = sy-uname created_at = lv_ts last_changed_by = sy-uname last_changed_at = lv_ts local_last_changed_at = lv_ts )

      ( vehicle_id = '0000000010' plate_number = '34 IST 010' vehicle_type = 'VAN'   plant = '2000' current_km = 188900 status = 'OO'
        created_by = sy-uname created_at = lv_ts last_changed_by = sy-uname last_changed_at = lv_ts local_last_changed_at = lv_ts )
    ).
    INSERT zfleet_veh_06 FROM TABLE @lt_vehicles.

    " -----------------------------------------------------------------
    " 6. Bakım İş Emirleri Tablosu (zfleet_mnt_06) - 14 İş Emri
    " -----------------------------------------------------------------
    DATA lt_orders TYPE TABLE OF zfleet_mnt_06.
    lt_orders = VALUE #(
      " Araç 01 (MT - 1 Açık Periyodik Bakım + 1 Kapalı Geçmiş Bakım)
      ( vehicle_id = '0000000001' order_id = '0000000001' maint_type = 'PERIODIC'
        planned_date = lv_today total_cost = '5830.00' currency_code = 'TRY' order_status = 'OP' local_last_changed_at = lv_ts )

      ( vehicle_id = '0000000001' order_id = '0000000002' maint_type = 'TIRE'
        planned_date = lv_today - 45 completion_date = lv_today - 44
        closing_note = 'Arka dingil 4 adet ağır vasıta lastiği yenilendi.'
        total_cost = '38300.00' currency_code = 'TRY' order_status = 'CL' local_last_changed_at = lv_ts )

      " Araç 02 (AV - 2 Kapalı Geçmiş Bakım)
      ( vehicle_id = '0000000002' order_id = '0000000001' maint_type = 'BREAKDOWN'
        planned_date = lv_today - 12 completion_date = lv_today - 10
        closing_note = 'Ön fren balata ve disk değişimi yapıldı, yol testi onaylandı.'
        total_cost = '4900.00' currency_code = 'TRY' order_status = 'CL' local_last_changed_at = lv_ts )

      ( vehicle_id = '0000000002' order_id = '0000000002' maint_type = 'TIRE'
        planned_date = lv_today - 30 completion_date = lv_today - 29
        closing_note = 'Kış sezonu öncesi 4 adet lastik değişimi ve balans ayarı tamamlandı.'
        total_cost = '17900.00' currency_code = 'TRY' order_status = 'CL' local_last_changed_at = lv_ts )

      " Araç 03 (MT - 1 İşlemde Ağır Bakım + 1 Kapalı Bakım)
      ( vehicle_id = '0000000003' order_id = '0000000001' maint_type = 'BREAKDOWN'
        planned_date = lv_today - 1 total_cost = '14100.00' currency_code = 'TRY' order_status = 'IP' local_last_changed_at = lv_ts )

      ( vehicle_id = '0000000003' order_id = '0000000002' maint_type = 'PERIODIC'
        planned_date = lv_today - 60 completion_date = lv_today - 59
        closing_note = '200.000 km genel sıvı ve filtre bakımı yapıldı.'
        total_cost = '4550.00' currency_code = 'TRY' order_status = 'CL' local_last_changed_at = lv_ts )

      " Araç 04 (AV - 1 Kapalı Periyodik Bakım)
      ( vehicle_id = '0000000004' order_id = '0000000001' maint_type = 'PERIODIC'
        planned_date = lv_today - 20 completion_date = lv_today - 20
        closing_note = '40.000 km periyodik yağ ve filtre değişimi sorunsuz tamamlandı.'
        total_cost = '3260.00' currency_code = 'TRY' order_status = 'CL' local_last_changed_at = lv_ts )

      " Araç 05 (AV - 2 Kapalı Bakım)
      ( vehicle_id = '0000000005' order_id = '0000000001' maint_type = 'PERIODIC'
        planned_date = lv_today - 18 completion_date = lv_today - 17
        closing_note = 'Triger kayışı, devirdaim ve motor yağı yenilendi.'
        total_cost = '9900.00' currency_code = 'TRY' order_status = 'CL' local_last_changed_at = lv_ts )

      ( vehicle_id = '0000000005' order_id = '0000000002' maint_type = 'BREAKDOWN'
        planned_date = lv_today - 40 completion_date = lv_today - 39
        closing_note = 'Şarj dinamosu ve akü bağlantıları kontrol edildi.'
        total_cost = '900.00' currency_code = 'TRY' order_status = 'CL' local_last_changed_at = lv_ts )

      " Araç 06 (OO - Hizmet Dışı / Kapalı Son Arıza Kaydı)
      ( vehicle_id = '0000000006' order_id = '0000000001' maint_type = 'BREAKDOWN'
        planned_date = lv_today - 25 completion_date = lv_today - 22
        closing_note = 'Motor blok çatlağı tespit edildi, filo dışına ayrılmasına karar verildi.'
        total_cost = '1800.00' currency_code = 'TRY' order_status = 'CL' local_last_changed_at = lv_ts )

      " Araç 07 (AV - 1 Kapalı Bakım)
      ( vehicle_id = '0000000007' order_id = '0000000001' maint_type = 'PERIODIC'
        planned_date = lv_today - 8 completion_date = lv_today - 8
        closing_note = '50.000 km standart periyodik bakım tamamlandı.'
        total_cost = '3260.00' currency_code = 'TRY' order_status = 'CL' local_last_changed_at = lv_ts )

      " Araç 08 (MT - 1 Açık Lastik & Akü Bakımı)
      ( vehicle_id = '0000000008' order_id = '0000000001' maint_type = 'TIRE'
        planned_date = lv_today + 1 total_cost = '25800.00' currency_code = 'TRY' order_status = 'OP' local_last_changed_at = lv_ts )

      " Araç 09 (AV - 1 Kapalı İlk Bakım)
      ( vehicle_id = '0000000009' order_id = '0000000001' maint_type = 'PERIODIC'
        planned_date = lv_today - 35 completion_date = lv_today - 35
        closing_note = '25.000 km garanti kapsamı periyodik bakımı yapıldı.'
        total_cost = '2810.00' currency_code = 'TRY' order_status = 'CL' local_last_changed_at = lv_ts )

      " Araç 10 (OO - Hizmet Dışı / Kapalı Kayıt)
      ( vehicle_id = '0000000010' order_id = '0000000001' maint_type = 'BREAKDOWN'
        planned_date = lv_today - 50 completion_date = lv_today - 48
        closing_note = 'Şanzıman arızası sonrası ekonomik onarım sınırı aşıldığı için pasife alındı.'
        total_cost = '1800.00' currency_code = 'TRY' order_status = 'CL' local_last_changed_at = lv_ts )
    ).
    INSERT zfleet_mnt_06 FROM TABLE @lt_orders.

    " -----------------------------------------------------------------
    " 7. Yedek Parça ve İşçilik Kalemleri (zfleet_item_06) - 26 Kalem
    " -----------------------------------------------------------------
    DATA lt_items TYPE TABLE OF zfleet_item_06.
    lt_items = VALUE #(
      " Araç 01 - Emir 01 (Toplam: 3200 + 450 + 780 + 1400 = 5830.00)
      ( vehicle_id = '0000000001' order_id = '0000000001' item_no = '0010' part_code = '100001' quantity = 10 unit_code = lv_liter_uom unit_price = '320.00'  line_total = '3200.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000001' order_id = '0000000001' item_no = '0020' part_code = '100002' quantity = 1  unit_code = lv_piece_uom unit_price = '450.00'  line_total = '450.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000001' order_id = '0000000001' item_no = '0030' part_code = '100003' quantity = 1  unit_code = lv_piece_uom unit_price = '780.00'  line_total = '780.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000001' order_id = '0000000001' item_no = '0040' part_code = '200001' quantity = 2  unit_code = lv_hour_uom  unit_price = '700.00'  line_total = '1400.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )

      " Araç 01 - Emir 02 (Toplam: 36800 + 1500 = 38300.00)
      ( vehicle_id = '0000000001' order_id = '0000000002' item_no = '0010' part_code = '100005' quantity = 4  unit_code = lv_piece_uom unit_price = '9200.00' line_total = '36800.00' currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000001' order_id = '0000000002' item_no = '0020' part_code = '200001' quantity = 2  unit_code = lv_hour_uom  unit_price = '750.00'  line_total = '1500.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )

      " Araç 02 - Emir 01 (Toplam: 3400 + 1500 = 4900.00)
      ( vehicle_id = '0000000002' order_id = '0000000001' item_no = '0010' part_code = '100004' quantity = 1  unit_code = lv_piece_uom unit_price = '3400.00' line_total = '3400.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000002' order_id = '0000000001' item_no = '0020' part_code = '200001' quantity = 2  unit_code = lv_hour_uom  unit_price = '750.00'  line_total = '1500.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )

      " Araç 02 - Emir 02 (Toplam: 16400 + 1500 = 17900.00)
      ( vehicle_id = '0000000002' order_id = '0000000002' item_no = '0010' part_code = '100006' quantity = 4  unit_code = lv_piece_uom unit_price = '4100.00' line_total = '16400.00' currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000002' order_id = '0000000002' item_no = '0020' part_code = '200001' quantity = 2  unit_code = lv_hour_uom  unit_price = '750.00'  line_total = '1500.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )

      " Araç 03 - Emir 01 (Toplam: 6500 + 5800 + 1800 = 14100.00)
      ( vehicle_id = '0000000003' order_id = '0000000001' item_no = '0010' part_code = '100007' quantity = 1  unit_code = lv_piece_uom unit_price = '6500.00' line_total = '6500.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000003' order_id = '0000000001' item_no = '0020' part_code = '100008' quantity = 1  unit_code = lv_piece_uom unit_price = '5800.00' line_total = '5800.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000003' order_id = '0000000001' item_no = '0030' part_code = '200002' quantity = 2  unit_code = lv_hour_uom  unit_price = '900.00'  line_total = '1800.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )

      " Araç 03 - Emir 02 (Toplam: 3200 + 450 + 900 = 4550.00)
      ( vehicle_id = '0000000003' order_id = '0000000002' item_no = '0010' part_code = '100001' quantity = 10 unit_code = lv_liter_uom unit_price = '320.00'  line_total = '3200.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000003' order_id = '0000000002' item_no = '0020' part_code = '100002' quantity = 1  unit_code = lv_piece_uom unit_price = '450.00'  line_total = '450.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000003' order_id = '0000000002' item_no = '0030' part_code = '200002' quantity = 1  unit_code = lv_hour_uom  unit_price = '900.00'  line_total = '900.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )

      " Araç 04 - Emir 01 (Toplam: 1280 + 450 + 780 + 750 = 3260.00)
      ( vehicle_id = '0000000004' order_id = '0000000001' item_no = '0010' part_code = '100001' quantity = 4  unit_code = lv_liter_uom unit_price = '320.00'  line_total = '1280.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000004' order_id = '0000000001' item_no = '0020' part_code = '100002' quantity = 1  unit_code = lv_piece_uom unit_price = '450.00'  line_total = '450.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000004' order_id = '0000000001' item_no = '0030' part_code = '100003' quantity = 1  unit_code = lv_piece_uom unit_price = '780.00'  line_total = '780.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000004' order_id = '0000000001' item_no = '0040' part_code = '200001' quantity = 1  unit_code = lv_hour_uom  unit_price = '750.00'  line_total = '750.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )

      " Araç 05 - Emir 01 (Toplam: 5800 + 2600 + 1500 = 9900.00)
      ( vehicle_id = '0000000005' order_id = '0000000001' item_no = '0010' part_code = '100008' quantity = 1  unit_code = lv_piece_uom unit_price = '5800.00' line_total = '5800.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000005' order_id = '0000000001' item_no = '0020' part_code = '100001' quantity = 8  unit_code = lv_liter_uom unit_price = '325.00'  line_total = '2600.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000005' order_id = '0000000001' item_no = '0030' part_code = '200001' quantity = 2  unit_code = lv_hour_uom  unit_price = '750.00'  line_total = '1500.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )

      " Araç 05 - Emir 02 (Toplam: 900.00)
      ( vehicle_id = '0000000005' order_id = '0000000002' item_no = '0010' part_code = '200002' quantity = 1  unit_code = lv_hour_uom  unit_price = '900.00'  line_total = '900.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )

      " Araç 06 - Emir 01 (Toplam: 1800.00)
      ( vehicle_id = '0000000006' order_id = '0000000001' item_no = '0010' part_code = '200002' quantity = 2  unit_code = lv_hour_uom  unit_price = '900.00'  line_total = '1800.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )

      " Araç 07 - Emir 01 (Toplam: 1280 + 450 + 780 + 750 = 3260.00)
      ( vehicle_id = '0000000007' order_id = '0000000001' item_no = '0010' part_code = '100001' quantity = 4  unit_code = lv_liter_uom unit_price = '320.00'  line_total = '1280.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000007' order_id = '0000000001' item_no = '0020' part_code = '100002' quantity = 1  unit_code = lv_piece_uom unit_price = '450.00'  line_total = '450.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000007' order_id = '0000000001' item_no = '0030' part_code = '100003' quantity = 1  unit_code = lv_piece_uom unit_price = '780.00'  line_total = '780.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000007' order_id = '0000000001' item_no = '0040' part_code = '200001' quantity = 1  unit_code = lv_hour_uom  unit_price = '750.00'  line_total = '750.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )

      " Araç 08 - Emir 01 (Toplam: 18400 + 6500 + 900 = 25800.00)
      ( vehicle_id = '0000000008' order_id = '0000000001' item_no = '0010' part_code = '100005' quantity = 2  unit_code = lv_piece_uom unit_price = '9200.00' line_total = '18400.00' currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000008' order_id = '0000000001' item_no = '0020' part_code = '100007' quantity = 1  unit_code = lv_piece_uom unit_price = '6500.00' line_total = '6500.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000008' order_id = '0000000001' item_no = '0030' part_code = '200002' quantity = 1  unit_code = lv_hour_uom  unit_price = '900.00'  line_total = '900.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )

      " Araç 09 - Emir 01 (Toplam: 1280 + 780 + 750 = 2810.00)
      ( vehicle_id = '0000000009' order_id = '0000000001' item_no = '0010' part_code = '100001' quantity = 4  unit_code = lv_liter_uom unit_price = '320.00'  line_total = '1280.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000009' order_id = '0000000001' item_no = '0020' part_code = '100003' quantity = 1  unit_code = lv_piece_uom unit_price = '780.00'  line_total = '780.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )
      ( vehicle_id = '0000000009' order_id = '0000000001' item_no = '0030' part_code = '200001' quantity = 1  unit_code = lv_hour_uom  unit_price = '750.00'  line_total = '750.00'   currency_code = 'TRY' local_last_changed_at = lv_ts )

      " Araç 10 - Emir 01 (Toplam: 1800.00)
      ( vehicle_id = '0000000010' order_id = '0000000001' item_no = '0010' part_code = '200002' quantity = 2  unit_code = lv_hour_uom  unit_price = '900.00'  line_total = '1800.00'  currency_code = 'TRY' local_last_changed_at = lv_ts )
    ).
    INSERT zfleet_item_06 FROM TABLE @lt_items.

    COMMIT WORK AND WAIT.
    out->write( |Veriler yüklendi -> Tesis: { lines( lt_plants ) }, Parça: { lines( lt_parts ) }, Araç: { lines( lt_vehicles ) }, İş Emri: { lines( lt_orders ) }, Kalem: { lines( lt_items ) }| ).
  ENDMETHOD.
ENDCLASS.
