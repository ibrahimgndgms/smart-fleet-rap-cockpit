# Smart Fleet & Maintenance Logistics Cockpit (SAP BTP ABAP Cloud & RAP)

**[English](#english-overview) | [Türkçe](#türkçe-açıklama)**

![SAP BTP](https://img.shields.io/badge/SAP%20BTP-ABAP%20Cloud-0070F2?style=flat-square)
![Architecture](https://img.shields.io/badge/Architecture-3--Level%20Managed%20RAP-2B7D2B?style=flat-square)
![Protocol](https://img.shields.io/badge/Protocol-OData%20V4-0A6ED1?style=flat-square)
![Standard](https://img.shields.io/badge/Standard-Clean%20Core%200%20Errors-107E3E?style=flat-square)

---

## English Overview

An end-to-end **Smart Fleet & Maintenance Logistics** application built on **SAP BTP ABAP Environment / S/4HANA** using the **ABAP RESTful Application Programming Model (Managed RAP)** and **SAP Fiori Elements (OData V4)**.

### Key Technical Implementation

* **3-Level Composite Data Model & Draft Handling:** Hierarchical `composition [0..*]` structure across `ZR_FLEET_VEH_06` (Vehicle), `ZR_FLEET_MNT_06` (Maintenance Orders), and `ZR_FLEET_ITEM_06` (Spare Parts & Labor Items) built under `strict ( 2 )` BDEF guidelines with stateful **Draft** persistence (`zfleet_veh_06_d`, `zfleet_mnt_06_d`, `zfleet_item_06_d`) and optimistic concurrency control via `Total ETag` / `Local ETag`.
* **Early Numbering & Factory Action:** Conflict-free sequential business ID generation (`VehicleId`, `OrderId`, `ItemNo`) across active and draft tables inside `earlynumbering_create` and `earlynumbering_cba_*`, paired with a one-click `CopyVehicle` factory action.
* **Cross-Entity EML Business Logic & Side Effects:**
  * **Determinations (`IN LOCAL MODE`):** Automatically populates part defaults (`setPartDefaults`), calculates line totals (`calculateLineTotal`), aggregates item costs into parent order `TotalCost` (`calculateOrderTotal`), and synchronizes vehicle status (`MT` / `AV`) via `syncVehicleStatus` with real-time UI updates configured through BDEF **Side Effects**.
  * **Validations (`on save` / `Prepare`):** Enforces business integrity by preventing mileage rollbacks, blocking duplicate open periodic maintenance orders, and validating completion dates and part catalog entries via `%tky`, `failed`, and `reported` structures backed by Clean Core Message Class `ZMC_FLEET_06`.
* **Parameterized Actions & Dynamic Feature Control:**
  * Custom `CompleteOrder` and `setOutOfService` actions; `CompleteOrder` leverages a transient **Abstract Entity** (`ZA_CLOSE_ORDER_06`) to render a Fiori pop-up dialog and capture `%param` completion dates and closing notes.
  * Instance-level UI locking (`get_instance_features`) dynamically disables edit, delete, and child creation actions (`fc-o-disabled`) when a vehicle is out of service (`OO`) or an order is closed (`CL`).
* **Multi-Layered Security (DCL & Instance Authorization):** Combines plant-based row-level security via **CDS Access Control (`DEFINE ROLE`)** on `ZR_FLEET_VEH_06` with dynamic `AUTHORITY-CHECK` validation inside `get_instance_authorizations` using custom Authorization Object `ZAO_FLEET` (`ZAF_PLANT` and `ACTVT`).
* **Value Helps, Seed Data & Clean Core Quality:** Master data F4 helps (`@Consumption.valueHelpDefinition`) for plants (`ZI_FLEET_PLANT_VH_06`) and spare parts (`ZI_FLEET_PART_VH_06`), automated test data generation via `ZCL_FLEET_SEED_06` (`if_oo_adt_classrun`), and **0 Errors / 0 Warnings** under **ABAP Test Cockpit (ATC)** checks.

---

## Türkçe Açıklama

**SAP BTP ABAP Environment / S/4HANA** üzerinde **Managed RAP** mimarisi ve **SAP Fiori Elements (OData V4)** kullanılarak uçtan uca geliştirilmiş **Akıllı Filo ve Bakım Lojistiği Yönetimi** uygulaması.

### Öne Çıkan Teknik Detaylar

* **3 Seviyeli Composite Veri Modeli ve Draft Yönetimi:** `ZR_FLEET_VEH_06` (Araç), `ZR_FLEET_MNT_06` (Bakım İş Emirleri) ve `ZR_FLEET_ITEM_06` (Yedek Parça ve İşçilik Kalemleri) varlıkları arasında hiyerarşik `composition [0..*]` ilişkisi kurulmuş; `strict ( 2 )` BDEF standartlarıyla **Draft** tabloları (`zfleet_veh_06_d`, `zfleet_mnt_06_d`, `zfleet_item_06_d`) ve `Total ETag` / `Local ETag` eşzamanlılık kontrolleri yapılandırılmıştır.
* **Early Numbering ve Factory Action:** Aktif ve taslak tabloları birlikte kontrol ederek çakışmasız ardışık iş numarası (`VehicleId`, `OrderId`, `ItemNo`) üreten `earlynumbering` metotları ile tek tıkla araç kopyalayan `CopyVehicle` factory aksiyonu geliştirilmiştir.
* **Zincirleme EML İş Mantığı ve Side Effects:**
  * **Determinations (`IN LOCAL MODE`):** Parça varsayılanlarının atanması (`setPartDefaults`), satır tutarı (`calculateLineTotal`) ve üst iş emri toplam maliyetinin (`calculateOrderTotal`) canlı hesaplanması ile açık iş emrine göre araç durumunun (`MT` / `AV`) otomatik senkronizasyonu (`syncVehicleStatus`) BDEF **Side Effects** entegrasyonuyla sağlanmıştır.
  * **Validations (`on save` / `Prepare`):** Mevcut kilometreden düşük değer girişini engelleyen, aynı araca mükerrer periyodik bakım açılmasını durduran ve parça kataloğu tutarlılığını denetleyen doğrulamalar Clean Core uyumlu `ZMC_FLEET_06` mesaj sınıfı ile kodlanmıştır.
* **Parametreli Aksiyonlar ve Dinamik Özellik Kontrolü:**
  * `CompleteOrder` ve `setOutOfService` aksiyonları geliştirilmiş; iş emri kapatma işleminde **Abstract Entity** (`ZA_CLOSE_ORDER_06`) kullanılarak Fiori pop-up penceresi üzerinden `%param` ile tamamlanma tarihi ve kapanış notu alınmıştır.
  * `get_instance_features` metoduyla hizmet dışı (`OO`) araçların ve kapanan (`CL`) iş emirlerinin düzenleme, silme ve alt kayıt oluşturma butonları (`fc-o-disabled`) dinamik olarak kilitlenmiştir.
* **Çok Katmanlı Yetkilendirme (DCL & Instance Authorization):** `ZR_FLEET_VEH_06` üzerinde üretim yeri (`Plant`) bazlı satır güvenliği sağlayan **CDS Access Control (`DCL`)** ile `get_instance_authorizations` içinde özel yetkilendirme nesnesi (`ZAO_FLEET`) üzerinden `AUTHORITY-CHECK` kontrolleri uygulanmıştır.
* **Value Help (F4), Seed Verisi ve Clean Core Güvencesi:** Tesis (`ZI_FLEET_PLANT_VH_06`) ve parça kataloğu (`ZI_FLEET_PART_VH_06`) için `@Consumption.valueHelpDefinition` tanımlanmış, `ZCL_FLEET_SEED_06` ile otomatik örnek veri üretici oluşturulmuş ve **ATC** kontrolünde **0 Error, 0 Warning** sonucu alınmıştır.

---

## Application Preview / Ekran Görüntüleri

### 1. List Report (Criticality & Filters)
![List Report Overview](images/01_list_report_overview.png)

### 2. Vehicle Object Page & Maintenance Orders (Level 1 → Level 2)
![Vehicle Object Page](images/02_object_page_3level.png)

### 3. Maintenance Order & Spare Parts Items (Level 2 → Level 3)
![Order & Spare Parts](images/02_object_page_3level_2.png)

### 4. Parameterized Pop-up Action (`CompleteOrder`)
![Complete Order Pop-up](images/03_popup_action_validation.png)

### 5. Business Rule Validation (`ZMC_FLEET_06` Mileage Check)
![Mileage Validation](images/03_popup_action_validation_2.png)
