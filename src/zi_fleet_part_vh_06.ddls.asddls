@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Yedek Parça Value Help CDS View'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZI_FLEET_PART_VH_06
  as select from zfleet_part_t
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @ObjectModel.text.element: [ 'PartDesc' ]
      key part_code      as PartCode,
      part_desc      as PartDesc,
      default_unit   as DefaultUnit,
      @Semantics.amount.currencyCode:'CurrencyCode'
      standart_price as StandartPrice,
      currency_code  as CurrencyCode
}
