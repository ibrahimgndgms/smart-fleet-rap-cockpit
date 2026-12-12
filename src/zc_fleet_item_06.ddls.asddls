@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Parça ve İşçilik Projection View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_FLEET_ITEM_06
   as projection on zr_fleet_item_06
{
    key VehicleId,
    key OrderId,
    key ItemNo,
      @Consumption.valueHelpDefinition: [{ entity:{name:'ZI_FLEET_PART_VH_06' ,element: 'PartCode'},
    useForValidation: true }]
       @ObjectModel.text.element: [ 'PartDesc' ]
    PartCode,
    _Part.PartDesc as PartDesc,
    @Semantics.quantity.unitOfMeasure: 'UnitCode'
    Quantity,
    @Consumption.valueHelpDefinition: [{ entity:{name:'I_UnitOfMeasureStdVH' ,element: 'UnitOfMeasure'},
    useForValidation: true }]
    UnitCode,
    @Semantics.amount.currencyCode: 'CurrencyCode'
    UnitPrice,
    @Semantics.amount.currencyCode: 'CurrencyCode'
    LineTotal,
    CurrencyCode,
    LocalLastChangedAt,
    /* Associations */
    _Order: redirected to parent ZC_FLEET_MNT_06,
    _Part,
    _Vehicle : redirected to ZC_FLEET_VEH_06
}
