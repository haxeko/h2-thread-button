# Vỏ in 3D cho bo module-cr2450

Vỏ cho bo [`module-cr2450`](../README.md): **nút bấm ở mặt trên**, **pin CR2450 ở mặt sau**. Nắp sau tháo ra được để thay pin. Thành, mặt trên và mặt sau đều dày **1,6 mm**, không dùng vít hay chi tiết kim loại nào (gần anten).

![Hình tách lớp](case-exploded.png)

Kích thước ngoài **41,1 × 40,2 × 15,75 mm**, nút nhô thêm 1,0 mm.

## 1. File

| File | Nội dung |
|---|---|
| `case.scad` | mô hình OpenSCAD có tham số, nguồn duy nhất của ba file STL |
| `shell.stl` | thân trước: mặt trên có lỗ nút, bốn thành; các gờ bên trong tựa lên mặt trên bo. Đã xoay sẵn, mặt trên úp xuống bàn in |
| `cover.stl` | nắp sau: gài vào thân; 6 cột tựa vào mặt dưới bo; chữ "CR2450" khắc ở mặt ngoài. Mặt sau úp xuống bàn in |
| `button.stl` | núm nút: xuyên qua mặt trên, chân Ø3 mm tì lên SW1. Mặt núm úp xuống bàn in |
| `case-exploded.png` | hình tách lớp (thân, núm, bo, nắp sau) |

Sửa kích thước rồi xuất lại STL (OpenSCAD ≥ 2021.01):

```bash
openscad -D 'part="shell"' -o shell.stl case.scad
```

`part` nhận `shell`, `cover`, `button` (để in) hoặc `all`, `exploded`, `section` (để xem). OpenSCAD xuất STL dạng văn bản; dùng thẳng được, chỉ nặng hơn bản trong repo (đã đổi sang dạng nhị phân).

## 2. Cấu tạo

| Phần | Cách làm |
|---|---|
| Giữ bo | bo nằm lọt lòng vỏ, hở 0,25 mm mỗi cạnh, không cần lỗ bắt vít. Phía trên: gờ dọc mép trái, mép phải, mép dưới và đoạn mép trên bên trái module, đều là dải trống ở mặt trên bo. Phía dưới: 6 cột Ø2,5 mm của nắp sau tì vào chỗ trống ở mặt dưới (ngoài đế pin và pad test) |
| Nút | núm Ø13 mm qua lỗ Ø13,4 mm. Bên dưới có gờ côn 45° tựa vào lỗ vát ở mặt trong nên núm tự định tâm và không rơi ra ngoài. Chân núm cách SW1 0,05 mm khi nhả; đáy gờ cách đỉnh module 0,6 mm, hành trình SW1 0,25 mm |
| Đèn LED | D1 nằm dưới núm, cách tâm 4,5 mm. Mặt dưới núm có rãnh vòng (bán kính 3,4–5,6 mm), chỉ chừa 0,8 mm nhựa trên đỉnh. **In núm bằng PLA/PETG trắng hoặc trong** để đèn sáng thành vòng qua núm; quay núm thế nào cũng được |
| Nắp sau | thân có "váy" dày 0,8 mm thò xuống 3 mm ở cạnh trái, cạnh phải và cạnh anten. Nắp có lưỡi 0,7 mm cắm vào trong váy, khe 0,1 mm. Ba gờ khóa tam giác cao 0,3 mm (trái, phải, cạnh anten) lọt vào rãnh của váy |
| Thay pin | cạnh dưới không có váy: tháo nắp ra thì bên dưới bo không còn thành nào chặn. Pin trượt ra khỏi đế Keystone 3008 về phía cạnh dưới, đúng hướng mở của đế. Khe cạy (rộng 10 mm) nằm giữa cạnh dưới |
| Anten | không có kim loại; thành nhựa cách đầu anten 0,25 mm. Đo RSSI/LQI khi đã đóng vỏ ([checklist](../../../docs/test-checklist.md) mục C) |

Chiều cao, tính từ mặt dưới bo:

| Mốc | z (mm) |
|---|---|
| đỉnh module (cao nhất ở mặt trên, 3,2 mm) | 4,8 |
| đáy gờ núm khi nhả | 5,4 |
| mặt trong của mặt trên / mặt ngoài | 6,2 / 7,8 |
| đỉnh đế Keystone 3008 (5,85 mm, theo DigiKey) | −5,85 |
| mặt trong / mặt ngoài nắp sau | −6,35 / −7,95 |

## 3. In

- Vật liệu: PLA hoặc PETG cho thân và nắp. Núm in bằng **trắng hoặc trong** để thấy đèn.
- Đầu phun 0,4 mm, lớp 0,2 mm. **4 đường viền** (perimeter) để thành 1,6 mm đặc hoàn toàn. Không cần support, nhờ các mặt vát 45°.
- In thử nắp sau và thân trước: lắp chặt quá thì tăng `fit` (0,1 → 0,15), lỏng quá thì tăng `snap` (0,3 → 0,4). Bo vào chật thì tăng `gap`.
- Trước khi in, đo bo thật. Có ba tham số phụ thuộc linh kiện:
  - `holder_h`: chiều cao đế pin, mặc định 5,85 mm.
  - `top_parts`: linh kiện cao nhất ở mặt trên, mặc định 3,2 mm.
  - `sw_h`: chiều cao nút SW1, mặc định 2,5 mm.

## 4. Lắp ráp

1. Thả núm vào lỗ từ bên trong thân, mặt núm hướng ra ngoài.
2. Đặt bo vào thân, mặt có linh kiện hướng vào mặt trên: SW1 nằm ngay dưới chân núm, module và anten ở phía cạnh trên. Bo tựa lên các gờ.
3. Lắp pin CR2450: cực − áp vào bo, đẩy pin từ phía cạnh dưới vào dưới lá kẹp.
4. Ấn nắp sau vào cho tới khi nghe "tách", khe cạy ở cạnh dưới.

**Thay pin:** úp mặt nút xuống bàn, cạy nắp ở khe cạnh dưới. Bo vẫn nằm trong thân vì nắp sau không bám vào bo. Đẩy pin cũ trượt ra phía cạnh dưới, lắp pin mới, đóng nắp. Nạp firmware qua pad test ở mặt dưới bo cũng làm khi đã tháo nắp sau.
