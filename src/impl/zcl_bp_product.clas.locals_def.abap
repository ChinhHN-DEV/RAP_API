"! Local handler class for ZI_PRODUCT RAP Business Object
CLASS lhc_product DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    " Feature control: bật/tắt action theo trạng thái IsDeleted
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys     REQUEST requested_features FOR product
      RESULT    result.

    " Validations
    METHODS validate_product_id FOR VALIDATE ON SAVE
      IMPORTING keys FOR product~ValidateProductId.

    METHODS validate_description FOR VALIDATE ON SAVE
      IMPORTING keys FOR product~ValidateDescription.

    " Actions
    METHODS soft_delete FOR MODIFY
      IMPORTING keys FOR ACTION product~SoftDelete  RESULT result.

    METHODS restore FOR MODIFY
      IMPORTING keys FOR ACTION product~Restore  RESULT result.

ENDCLASS.
