@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Araç Filosu CDS'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_FLEET_VEH_06
  as select from zfleet_veh_06
  composition [0..*] of ZR_FLEET_MNT_06      as _Orders
  association [0..1] to ZI_FLEET_PLANT_VH_06 as _Plant on $projection.Plant = _Plant.Plant
{
  key vehicle_id            as VehicleId,
      plate_number          as PlateNumber,
      vehicle_type          as VehType,
      plant                 as Plant,
      current_km            as CurrentKm,
      status                as Status,
      created_by            as CreatedBy,
      created_at            as CreatedAt,
      last_changed_by       as LastChangedBy,
      last_changed_at       as LastChangedAt,
      local_last_changed_at as LocalLastChangedAt,

      case status
      when 'AV' then 3
      when 'MT' then 2
      when 'OO' then 1
      else 0
      end                   as StatusCriticality,



      case status
      when 'AV' then cast ( 'MUSAIT' as abap.char(10) )
      when 'MT' then cast ( 'BAKIMDA' as abap.char(10) )
      when 'OO' then cast ( 'SRVS DISI' as abap.char(10) )
      else cast ( 'UNKNOWN' as abap.char(10) )
      end                   as StatusText,
      _Orders,
      _Plant
}
