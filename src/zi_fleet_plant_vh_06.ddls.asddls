@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tesis/Bölge Value Help CDS View'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZI_FLEET_PLANT_VH_06 as select from zfleet_plant_t
{
    @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.8
    @ObjectModel.text.element: [ 'PlantName' ]
    key plant as Plant,
    plant_name as PlantName,
    region as Region
}
