CLASS zcl_bp_product_test DEFINITION
  PUBLIC
  FINAL
  FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    CLASS-DATA: go_env TYPE REF TO if_botd_txbufdbl_bo_test_env.

    CLASS-METHODS: class_setup   RAISING cx_static_check.
    CLASS-METHODS: class_teardown.
    METHODS:       setup.

    " ── Happy path ──────────────────────────────────────────
    METHODS test_create_product          FOR TESTING RAISING cx_static_check.
    METHODS test_update_description      FOR TESTING RAISING cx_static_check.
    METHODS test_created_at_auto_set     FOR TESTING RAISING cx_static_check.

    " ── Validation errors ───────────────────────────────────
    METHODS test_create_missing_id       FOR TESTING RAISING cx_static_check.
    METHODS test_create_missing_desc     FOR TESTING RAISING cx_static_check.

    " ── Actions ─────────────────────────────────────────────
    METHODS test_soft_delete_action      FOR TESTING RAISING cx_static_check.
    METHODS test_restore_action          FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS zcl_bp_product_test IMPLEMENTATION.

  METHOD class_setup.
    " Khởi tạo test double cho managed BO ZI_PRODUCT
    go_env = cl_botd_txbufdbl_bo_test_env=>create(
      i_root_name = 'ZI_PRODUCT'
    ).
  ENDMETHOD.

  METHOD class_teardown.
    go_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    " Reset buffer giữa các test case để tránh side effect
    go_env->clear( ).
  ENDMETHOD.


  " ═══════════════════════════════════════════════════════════
  " TEST: Tạo sản phẩm hợp lệ
  " ═══════════════════════════════════════════════════════════
  METHOD test_create_product.
    " Arrange & Act
    MODIFY ENTITIES OF zi_product
      ENTITY product
        CREATE FIELDS ( ProductId Description ProductType Unit ProductGroup Weight )
        WITH VALUE #(
          ( %cid        = 'CID_001'
            ProductId   = 'PROD_001'
            Description = 'Sản phẩm kiểm tra số 1'
            ProductType = 'TYPE1'
            Unit        = 'KG'
            ProductGroup = 'GRP01'
            Weight      = '12.500' )
        )
      MAPPED   DATA(mapped)
      FAILED   DATA(failed)
      REPORTED DATA(reported).

    COMMIT ENTITIES RESPONSE OF zi_product
      FAILED   DATA(commit_failed)
      REPORTED DATA(commit_reported).

    " Assert
    cl_abap_unit_assert=>assert_initial(
      act = commit_failed-product
      msg = 'Tạo sản phẩm hợp lệ không được có lỗi' ).

    cl_abap_unit_assert=>assert_not_initial(
      act = mapped-product
      msg = 'Mapped result phải có dữ liệu sau khi tạo thành công' ).
  ENDMETHOD.


  " ═══════════════════════════════════════════════════════════
  " TEST: Cập nhật mô tả sản phẩm
  " ═══════════════════════════════════════════════════════════
  METHOD test_update_description.
    " Arrange: tạo trước
    MODIFY ENTITIES OF zi_product
      ENTITY product
        CREATE FIELDS ( ProductId Description )
        WITH VALUE #(
          ( %cid        = 'CID_002'
            ProductId   = 'PROD_002'
            Description = 'Mô tả ban đầu' )
        )
      MAPPED   DATA(mapped)
      FAILED   DATA(fc)
      REPORTED DATA(rc).
    COMMIT ENTITIES RESPONSE OF zi_product FAILED DATA(cfc) REPORTED DATA(crc).

    " Act: cập nhật Description
    MODIFY ENTITIES OF zi_product
      ENTITY product
        UPDATE FIELDS ( Description )
        WITH VALUE #(
          ( %key-ProductId = 'PROD_002'
            Description    = 'Mô tả đã được cập nhật' )
        )
      MAPPED   DATA(mapped_u)
      FAILED   DATA(failed_u)
      REPORTED DATA(rep_u).

    COMMIT ENTITIES RESPONSE OF zi_product
      FAILED   DATA(commit_fu)
      REPORTED DATA(commit_ru).

    " Assert
    cl_abap_unit_assert=>assert_initial(
      act = commit_fu-product
      msg = 'Cập nhật mô tả không được có lỗi' ).
  ENDMETHOD.


  " ═══════════════════════════════════════════════════════════
  " TEST: CreatedAt phải được tự động gán (không rỗng)
  " ═══════════════════════════════════════════════════════════
  METHOD test_created_at_auto_set.
    MODIFY ENTITIES OF zi_product
      ENTITY product
        CREATE FIELDS ( ProductId Description )
        WITH VALUE #(
          ( %cid        = 'CID_003'
            ProductId   = 'PROD_003'
            Description = 'Test CreatedAt tự động' )
        )
      MAPPED   DATA(mapped)
      FAILED   DATA(fc)
      REPORTED DATA(rc).

    COMMIT ENTITIES RESPONSE OF zi_product FAILED DATA(cfc) REPORTED DATA(crc).

    READ ENTITIES OF zi_product
      ENTITY product
        FIELDS ( CreatedAt )
        WITH VALUE #( ( %key-ProductId = 'PROD_003' ) )
      RESULT DATA(products)
      FAILED DATA(read_failed).

    cl_abap_unit_assert=>assert_not_initial(
      act = products[ 1 ]-CreatedAt
      msg = 'CreatedAt phải được tự động gán khi tạo, không được rỗng' ).
  ENDMETHOD.


  " ═══════════════════════════════════════════════════════════
  " TEST: Validation — ProductId rỗng phải báo lỗi
  " ═══════════════════════════════════════════════════════════
  METHOD test_create_missing_id.
    MODIFY ENTITIES OF zi_product
      ENTITY product
        CREATE FIELDS ( ProductId Description )
        WITH VALUE #(
          ( %cid        = 'CID_004'
            ProductId   = ''
            Description = 'Mô tả hợp lệ' )
        )
      MAPPED   DATA(mapped)
      FAILED   DATA(failed)
      REPORTED DATA(reported).

    COMMIT ENTITIES RESPONSE OF zi_product
      FAILED   DATA(commit_failed)
      REPORTED DATA(commit_reported).

    " Assert: phải có lỗi validation
    cl_abap_unit_assert=>assert_not_initial(
      act = commit_failed-product
      msg = 'Phải có lỗi validation khi ProductId rỗng' ).
  ENDMETHOD.


  " ═══════════════════════════════════════════════════════════
  " TEST: Validation — Description rỗng phải báo lỗi
  " ═══════════════════════════════════════════════════════════
  METHOD test_create_missing_desc.
    MODIFY ENTITIES OF zi_product
      ENTITY product
        CREATE FIELDS ( ProductId Description )
        WITH VALUE #(
          ( %cid        = 'CID_005'
            ProductId   = 'PROD_005'
            Description = '' )
        )
      MAPPED   DATA(mapped)
      FAILED   DATA(failed)
      REPORTED DATA(reported).

    COMMIT ENTITIES RESPONSE OF zi_product
      FAILED   DATA(commit_failed)
      REPORTED DATA(commit_reported).

    cl_abap_unit_assert=>assert_not_initial(
      act = commit_failed-product
      msg = 'Phải có lỗi validation khi Description rỗng' ).
  ENDMETHOD.


  " ═══════════════════════════════════════════════════════════
  " TEST: Action SoftDelete — đặt IsDeleted = true
  " ═══════════════════════════════════════════════════════════
  METHOD test_soft_delete_action.
    " Arrange: tạo sản phẩm bình thường
    MODIFY ENTITIES OF zi_product
      ENTITY product
        CREATE FIELDS ( ProductId Description )
        WITH VALUE #(
          ( %cid        = 'CID_006'
            ProductId   = 'PROD_006'
            Description = 'Sản phẩm cần xóa mềm' )
        )
      MAPPED   DATA(mapped)
      FAILED   DATA(fc)
      REPORTED DATA(rc).
    COMMIT ENTITIES RESPONSE OF zi_product FAILED DATA(cfc) REPORTED DATA(crc).

    " Act: gọi SoftDelete action
    MODIFY ENTITIES OF zi_product
      ENTITY product
        EXECUTE SoftDelete
          FROM VALUE #( ( %key-ProductId = 'PROD_006' ) )
      MAPPED   DATA(mapped_a)
      FAILED   DATA(failed_a)
      REPORTED DATA(rep_a).

    COMMIT ENTITIES RESPONSE OF zi_product
      FAILED   DATA(commit_fa)
      REPORTED DATA(commit_ra).

    " Assert 1: không có lỗi
    cl_abap_unit_assert=>assert_initial(
      act = commit_fa-product
      msg = 'SoftDelete action không được có lỗi' ).

    " Assert 2: IsDeleted = true
    READ ENTITIES OF zi_product
      ENTITY product
        FIELDS ( IsDeleted )
        WITH VALUE #( ( %key-ProductId = 'PROD_006' ) )
      RESULT DATA(products)
      FAILED DATA(read_failed).

    cl_abap_unit_assert=>assert_equals(
      exp = abap_true
      act = products[ 1 ]-IsDeleted
      msg = 'IsDeleted phải là TRUE sau khi gọi SoftDelete' ).
  ENDMETHOD.


  " ═══════════════════════════════════════════════════════════
  " TEST: Action Restore — đặt lại IsDeleted = false
  " ═══════════════════════════════════════════════════════════
  METHOD test_restore_action.
    " Arrange: tạo → soft delete → restore
    MODIFY ENTITIES OF zi_product
      ENTITY product
        CREATE FIELDS ( ProductId Description )
        WITH VALUE #(
          ( %cid        = 'CID_007'
            ProductId   = 'PROD_007'
            Description = 'Sản phẩm cần khôi phục' )
        )
      MAPPED   DATA(mapped)
      FAILED   DATA(fc)
      REPORTED DATA(rc).
    COMMIT ENTITIES RESPONSE OF zi_product FAILED DATA(cfc) REPORTED DATA(crc).

    MODIFY ENTITIES OF zi_product
      ENTITY product
        EXECUTE SoftDelete FROM VALUE #( ( %key-ProductId = 'PROD_007' ) )
      MAPPED DATA(m2) FAILED DATA(f2) REPORTED DATA(r2).
    COMMIT ENTITIES RESPONSE OF zi_product FAILED DATA(cf2) REPORTED DATA(cr2).

    " Act: Restore
    MODIFY ENTITIES OF zi_product
      ENTITY product
        EXECUTE Restore
          FROM VALUE #( ( %key-ProductId = 'PROD_007' ) )
      MAPPED   DATA(mapped_r)
      FAILED   DATA(failed_r)
      REPORTED DATA(rep_r).

    COMMIT ENTITIES RESPONSE OF zi_product
      FAILED   DATA(commit_fr)
      REPORTED DATA(commit_rr).

    " Assert 1: không có lỗi
    cl_abap_unit_assert=>assert_initial(
      act = commit_fr-product
      msg = 'Restore action không được có lỗi' ).

    " Assert 2: IsDeleted = false
    READ ENTITIES OF zi_product
      ENTITY product
        FIELDS ( IsDeleted )
        WITH VALUE #( ( %key-ProductId = 'PROD_007' ) )
      RESULT DATA(products)
      FAILED DATA(read_failed).

    cl_abap_unit_assert=>assert_equals(
      exp = abap_false
      act = products[ 1 ]-IsDeleted
      msg = 'IsDeleted phải là FALSE sau khi gọi Restore' ).
  ENDMETHOD.

ENDCLASS.
