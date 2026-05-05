@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Product Projection View'
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZC_PRODUCT
  provider contract transactional_query
  as projection on ZI_PRODUCT
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
  key ProductId,

      @Search.defaultSearchElement: true
      Description,

      @UI.selectionField: [{ position: 10 }]
      ProductType,

      Unit,

      @UI.selectionField: [{ position: 20 }]
      ProductGroup,

      Weight,
      CreatedAt,
      LocalLastChangedAt,
      IsDeleted
}
