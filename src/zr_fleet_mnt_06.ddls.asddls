@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bakım İş Emirleri CDS'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZR_FLEET_MNT_06
  as select from zfleet_mnt_06
  association to parent ZR_FLEET_VEH_06  as _Vehicle on $projection.VehicleId = _Vehicle.VehicleId
  composition [0..*] of zr_fleet_item_06 as _Items
{
  key vehicle_id            as VehicleId,
  key order_id              as OrderId,
      maint_type            as MaintType,
      planned_date          as PlannedDate,
      completion_date       as CompletionDate,
      closing_note          as ClosingNote,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      total_cost            as TotalCost,
      currency_code         as CurrencyCode,
      order_status          as OrderStatus,
      local_last_changed_at as LocalLastChangedAt,
      case order_status
      when 'CL' then 3
      when 'IP' then 2
      when 'OP' then 5
      else 0
      end                   as OrderStatusCriticality,
      _Items,
      _Vehicle
}
