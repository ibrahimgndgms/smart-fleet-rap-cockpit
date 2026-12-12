@AccessControl.authorizationCheck:  #NOT_REQUIRED
@EndUserText.label: 'Araç Filosu Projection View - Root'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_FLEET_VEH_06
  provider contract transactional_query as projection on ZR_FLEET_VEH_06
  
{
    key VehicleId,
    PlateNumber,
    VehType,
    @Consumption.valueHelpDefinition: [{ entity : {name: 'ZI_FLEET_PLANT_VH_06' , element: 'Plant'},
    useForValidation: true }]
    @ObjectModel.text.element: [ 'PlantName' ]
    Plant,
   _Plant.PlantName as PlantName,
    CurrentKm,
    @ObjectModel.text.element: [ 'StatusText' ]
    Status,
    CreatedBy,
    CreatedAt,
    LastChangedBy,
    LastChangedAt,
    LocalLastChangedAt,
    StatusCriticality,
    StatusText,
    /* Associations */
    _Orders : redirected to composition child ZC_FLEET_MNT_06, 
    _Plant
}
