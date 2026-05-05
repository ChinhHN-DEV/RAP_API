CLASS lhc_product IMPLEMENTATION.

  " ─────────────────────────────────────────────────────────────
  " FEATURE CONTROL
  " SoftDelete chỉ khả dụng khi IsDeleted = false
  " Restore    chỉ khả dụng khi IsDeleted = true
  " ─────────────────────────────────────────────────────────────
  METHOD get_instance_features.

    READ ENTITIES OF zi_product IN LOCAL MODE
      ENTITY product
        FIELDS ( IsDeleted )
        WITH CORRESPONDING #( keys )
      RESULT DATA(products)
      FAILED failed.

    result = VALUE #(
      BASE result
      FOR product IN products
        LET is_del = product-IsDeleted IN
        ( %tky               = product-%tky
          %action-SoftDelete = COND #( WHEN is_del = abap_false
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
          %action-Restore    = COND #( WHEN is_del = abap_true
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
        )
    ).

  ENDMETHOD.

  " ─────────────────────────────────────────────────────────────
  " VALIDATION: Mã sản phẩm không được rỗng
  " ─────────────────────────────────────────────────────────────
  METHOD validate_product_id.

    READ ENTITIES OF zi_product IN LOCAL MODE
      ENTITY product
        FIELDS ( ProductId )
        WITH CORRESPONDING #( keys )
      RESULT DATA(products)
      FAILED failed.

    LOOP AT products INTO DATA(product).
      IF product-ProductId IS INITIAL.
        APPEND VALUE #( %tky = product-%tky ) TO failed-product.
        APPEND VALUE #(
          %tky               = product-%tky
          %state_area        = 'VALIDATE_PRODUCT_ID'
          %msg               = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Mã sản phẩm (ProductId) không được để trống' )
          %element-ProductId = if_abap_behv=>mk-on
        ) TO reported-product.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  " ─────────────────────────────────────────────────────────────
  " VALIDATION: Mô tả không được rỗng
  " ─────────────────────────────────────────────────────────────
  METHOD validate_description.

    READ ENTITIES OF zi_product IN LOCAL MODE
      ENTITY product
        FIELDS ( Description )
        WITH CORRESPONDING #( keys )
      RESULT DATA(products)
      FAILED failed.

    LOOP AT products INTO DATA(product).
      IF product-Description IS INITIAL.
        APPEND VALUE #( %tky = product-%tky ) TO failed-product.
        APPEND VALUE #(
          %tky                 = product-%tky
          %state_area          = 'VALIDATE_DESCRIPTION'
          %msg                 = new_message_with_text(
                                   severity = if_abap_behv_message=>severity-error
                                   text     = 'Mô tả (Description) không được để trống' )
          %element-Description = if_abap_behv=>mk-on
        ) TO reported-product.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  " ─────────────────────────────────────────────────────────────
  " ACTION: SoftDelete — đánh dấu IsDeleted = true
  " ─────────────────────────────────────────────────────────────
  METHOD soft_delete.

    READ ENTITIES OF zi_product IN LOCAL MODE
      ENTITY product
        FIELDS ( ProductId IsDeleted )
        WITH CORRESPONDING #( keys )
      RESULT DATA(products)
      FAILED failed.

    MODIFY ENTITIES OF zi_product IN LOCAL MODE
      ENTITY product
        UPDATE FIELDS ( IsDeleted )
        WITH VALUE #(
          FOR product IN products
            ( %tky      = product-%tky
              IsDeleted = abap_true )
        )
      REPORTED DATA(reported_upd).

    APPEND LINES OF reported_upd-product TO reported-product.

    result = VALUE #(
      FOR product IN products
        ( %tky   = product-%tky
          %param = product )
    ).

  ENDMETHOD.

  " ─────────────────────────────────────────────────────────────
  " ACTION: Restore — xóa đánh dấu, IsDeleted = false
  " ─────────────────────────────────────────────────────────────
  METHOD restore.

    READ ENTITIES OF zi_product IN LOCAL MODE
      ENTITY product
        FIELDS ( ProductId IsDeleted )
        WITH CORRESPONDING #( keys )
      RESULT DATA(products)
      FAILED failed.

    MODIFY ENTITIES OF zi_product IN LOCAL MODE
      ENTITY product
        UPDATE FIELDS ( IsDeleted )
        WITH VALUE #(
          FOR product IN products
            ( %tky      = product-%tky
              IsDeleted = abap_false )
        )
      REPORTED DATA(reported_upd).

    APPEND LINES OF reported_upd-product TO reported-product.

    result = VALUE #(
      FOR product IN products
        ( %tky   = product-%tky
          %param = product )
    ).

  ENDMETHOD.

ENDCLASS.
