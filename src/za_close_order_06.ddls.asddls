@EndUserText.label: 'İş Emri Kapat Pop Up'
define abstract entity ZA_CLOSE_ORDER_06
{
    @EndUserText.label: 'Tamamlanma Tarihi'
    completion_date:abap.dats;
    @EndUserText.label: 'Kapanış Notu'
    closing_note: abap.char(120);
    
}
