# CLAUDE.md

## Môi trường làm việc

- **Platform**: SAP Public Cloud
- **Version**: 2602
- **Ngôn ngữ lập trình**: ABAP Cloud

## Quy tắc chung

- Viết code theo chuẩn **ABAP Cloud** (clean core, released APIs only).
- Không sử dụng các API cũ hoặc không được phép trong SAP Public Cloud (non-released APIs, classic Dynpro, classic BAPIs không được release).
- Tuân thủ nguyên tắc **ABAP RESTful Application Programming Model (RAP)**.
- Sử dụng **Released CDS Annotations** và **Released APIs** từ SAP S/4HANA Cloud.

## RAP (ABAP RESTful Application Programming Model)

- Thiết kế Business Object (BO) theo mô hình RAP: CDS View, Behavior Definition, Behavior Implementation.
- Sử dụng **managed scenario** khi có thể để giảm code boilerplate.
- Định nghĩa **Business Service** (Service Definition + Service Binding) cho mỗi BO.

## CDS Views

- Đặt tên theo convention: `Z<Name>` cho custom objects.
- Root view entity kế thừa từ các released base views của SAP khi cần.
- Sử dụng **Access Control (DCL)** để phân quyền dữ liệu.

## ABAP Classes & Interfaces

- Viết code theo hướng **Object-Oriented ABAP**.
- Đặt tên class: `ZCL_<Name>`, interface: `ZIF_<Name>`, exception: `ZCX_<Name>`.
- Áp dụng **ABAP Unit Test** cho các business logic quan trọng.

## Naming Convention

| Object | Prefix |
|---|---|
| Package | `Z...` |
| CDS View | `Z...` |
| Behavior Definition | `Z...` |
| ABAP Class | `ZCL_...` |
| ABAP Interface | `ZIF_...` |
| ABAP Exception | `ZCX_...` |
| Service Definition | `Z...` |
| Service Binding | `Z...` |

## Unit Test — Bắt buộc

> **QUAN TRONG**: Mọi thay đổi logic đều phải có ABAP Unit Test tương ứng. Không coi task là hoàn thành nếu chưa có test và chưa chạy kiểm tra kết quả.

### Yêu cầu bắt buộc

- Sau khi viết hoặc sửa bất kỳ method/class nào, **phải viết ABAP Unit Test** cho logic đó.
- **Chạy toàn bộ test suite** liên quan trước khi báo hoàn thành.
- Mọi test phải **PASS** — không được để test fail hoặc bỏ qua.
- Nếu test fail, **ưu tiên fix code chứ không fix test** (trừ khi test sai logic).

### Cấu trúc test class

- Đặt tên test class: `LTCL_<TestedClass>` (local test class trong cùng include).
- Mỗi method test bắt đầu bằng tiền tố `test_` hoặc mô tả hành vi rõ ràng.
- Dùng `cl_abap_unit_assert` để kiểm tra kết quả:
  - `assert_equals` — so sánh giá trị mong đợi và thực tế.
  - `assert_not_initial` — đảm bảo kết quả không rỗng.
  - `assert_true` / `assert_false` — kiểm tra điều kiện boolean.
  - `fail` — đánh dấu test thất bại có chủ đích khi exception không được throw.

### Checklist trước khi hoàn thành task

- [ ] Đã viết unit test cho toàn bộ logic mới/thay đổi.
- [ ] Chạy test bằng **ABAP Unit Test Runner** (ADT: chuột phải → Run As → ABAP Unit Test).
- [ ] Tất cả test case đều **GREEN** (pass).
- [ ] Không có **warning** hoặc **error** nào bị bỏ qua.
- [ ] Test bao gồm cả **happy path** và **error/edge case**.

### Ví dụ cấu trúc test

```abap
CLASS ltcl_example DEFINITION FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS test_calculate_price FOR TESTING.
    METHODS test_invalid_input    FOR TESTING.
ENDCLASS.

CLASS ltcl_example IMPLEMENTATION.
  METHOD test_calculate_price.
    " Arrange
    DATA(cut) = NEW zcl_price_calculator( ).
    " Act
    DATA(result) = cut->calculate( quantity = 2  unit_price = '100' ).
    " Assert
    cl_abap_unit_assert=>assert_equals(
      exp = '200'
      act = result
      msg = 'Price calculation incorrect' ).
  ENDMETHOD.

  METHOD test_invalid_input.
    DATA(cut) = NEW zcl_price_calculator( ).
    TRY.
        cut->calculate( quantity = 0  unit_price = '100' ).
        cl_abap_unit_assert=>fail( 'Exception expected for zero quantity' ).
      CATCH zcx_invalid_input.
        " Expected — test passes
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
```

## Lưu ý SAP Public Cloud 2602

- Chỉ sử dụng **ABAP language version: ABAP for Cloud Development**.
- Kiểm tra API status trước khi dùng: chỉ dùng các object có status **Released**.
- Không dùng `CALL FUNCTION` cho RFC modules không được release.
- Không dùng Dynamic SQL (`EXECUTE STATEMENT`) khi không cần thiết.
- Test trên **ABAP Cloud steampunk** / **SAP BTP ABAP Environment** tương thích.
