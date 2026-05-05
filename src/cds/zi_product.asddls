@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Product Interface View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
  serviceQuality: #X,
  sizeCategory: #S,
  dataClass: #MIXED
}
define root view entity ZI_PRODUCT
  as select from ztb_product
{
  key product_id                                      as ProductId,
      description                                     as Description,
      product_type                                    as ProductType,
      unit                                            as Unit,
      product_group                                   as ProductGroup,
      weight                                          as Weight,
      @Semantics.systemDateTime.createdAt: true
      created_at                                      as CreatedAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at                           as LocalLastChangedAt,
      is_deleted                                      as IsDeleted
}
