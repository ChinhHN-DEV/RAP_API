@EndUserText.label : 'Product Master Table'
@AbapCatalog.enhancement.category : #EXTENSIBLE_CHARACTER_NUMERIC
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table ztb_product {
  key client                : abap.clnt not null;
  key product_id            : abap.char(18) not null;
  description               : abap.char(100);
  product_type              : abap.char(4);
  unit                      : abap.unit(3);
  product_group             : abap.char(9);
  weight                    : abap.dec(13,3);
  created_at                : abp_creation_tstmpl;
  local_last_changed_at     : abp_locinst_lastchange_tstmpl;
  is_deleted                : abap_boolean;
}
