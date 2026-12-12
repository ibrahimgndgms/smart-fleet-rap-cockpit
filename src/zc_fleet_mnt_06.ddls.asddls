@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bakım İş Emirleri Projection View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_FLEET_MNT_06
  as projection on ZR_FLEET_MNT_06
{
    key VehicleId,
    key OrderId,
    MaintType,
    PlannedDate,
    CompletionDate,
    ClosingNote,
    @Semantics.amount.currencyCode: 'CurrencyCode'
    TotalCost,
    @Consumption.valueHelpDefinition: [{ entity :{name: 'I_CurrencyStdVH' ,element: 'Currency'} ,
    useForValidation: true }]
    CurrencyCode,
    OrderStatus,
    LocalLastChangedAt,
    OrderStatusCriticality,
    /* Associations */
    _Items : redirected to composition child ZC_FLEET_ITEM_06,
    _Vehicle : redirected to parent ZC_FLEET_VEH_06
}
