@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Yedek Parça ve İşçilik Kalemleri CDS'
@Metadata.ignorePropagatedAnnotations: true

define view entity zr_fleet_item_06 as select from zfleet_item_06
association to parent ZR_FLEET_MNT_06  as _Order on $projection.VehicleId = _Order.VehicleId 
and  $projection.OrderId = _Order.OrderId
association [1..1] to ZR_FLEET_VEH_06 as _Vehicle on $projection.VehicleId = _Vehicle.VehicleId
association [0..1]  to ZI_FLEET_PART_VH_06 as _Part on $projection.PartCode= _Part.PartCode
{
    key vehicle_id as VehicleId,
    key order_id as OrderId,
    key item_no as ItemNo,
    part_code as PartCode,
    @Semantics.quantity.unitOfMeasure: 'UnitCode'
    quantity as Quantity,
    unit_code as UnitCode,
    @Semantics.amount.currencyCode: 'CurrencyCode'
    unit_price as UnitPrice,
    @Semantics.amount.currencyCode: 'CurrencyCode'
    line_total as LineTotal,
    currency_code as CurrencyCode,
    local_last_changed_at as LocalLastChangedAt,
    _Vehicle,
    _Part,
    _Order
}
