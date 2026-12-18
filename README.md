# Kiểm tra điều khoản Thư tín dụng (L/C) và rà soát sai biệt chứng từ

> **Nhóm chuyên môn:** Xuất Nhập Khẩu, Hải quan & Logistics | **Kho độc lập:** `vbc-official/xnk-lc-letter-of-credit-checker` | **Giấy phép:** MIT

Kiểm tra điện MT700 mở L/C theo chuẩn UCP 600 và ISBP 821, phát hiện điều khoản bẫy/bất khả thi trước khi giao hàng và đối chiếu chéo bộ chứng từ xuất trình để loại bỏ sai biệt (Discrepancy).

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Kiểm tra điều khoản Thư tín dụng (L/C) và rà soát sai biệt chứng từ** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Ngay khi nhận được bản nháp L/C (Draft L/C) hoặc điện MT700 chính thức từ ngân hàng thông báo.
- Trước khi chốt bộ chứng từ (Invoice, Packing List, B/L, C/O, Hối phiếu) để gửi ngân hàng chiết khấu.
- Khi ngân hàng phát hành thông báo có sai biệt chứng từ (Discrepancy Notice) cần phương án xử lý hoặc sửa đổi L/C (Amendment).

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `xnk-lc-letter-of-credit-checker` để thực hiện: Kiểm tra điều khoản Thư tín dụng (L/C) và rà soát sai biệt chứng từ."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Kiểm tra điều khoản Thư tín dụng (L/C) và rà soát sai biệt chứng từ."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Kiểm tra điều khoản Thư tín dụng (L/C) và rà soát sai biệt chứng từ."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Quy tắc và Thực hành thống nhất về Tín dụng chứng từ UCP 600 (ICC Publication No. 600).
- Tập quán ngân hàng tiêu chuẩn quốc tế kiểm tra chứng từ theo L/C - ISBP 821 (2023).
- Thông lệ điện chuẩn SWIFT MT700 / MT707.

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Bản điện L/C (MT700) và các Tu chỉnh (MT707)** | Toàn bộ các trường từ 20, 31C, 31D, 32B, 40A, 41D, 43P, 43T, 44A-F, 45A, 46A, 47A, 48, 49, 71D. |
| **Hợp đồng ngoại thương (Sales Contract)** | Để đối chiếu tính khớp đúng giữa thỏa thuận thương mại và L/C. |
| **Bộ chứng từ dự thảo (nếu kiểm tra xuất trình)** | Draft B/L, Commercial Invoice, Packing List, C/O, Insurance Policy, Bill of Exchange, Giấy chứng nhận khác. |
| **Lịch trình tàu & Thời hạn sản xuất** | Ngày dự kiến giao hàng (ETD), cảng xếp/dỡ để đánh giá tính khả thi của trường 44C và 31D. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Bản điện L/C (MT700) và các Tu chỉnh (MT707)": "<Toàn bộ các trường từ 20, 31C, 31D, 32B, 40A, 41>",
  "Hợp đồng ngoại thương (Sales Contract)": "<Để đối chiếu tính khớp đúng giữa thỏa thuận thươ>",
  "Bộ chứng từ dự thảo (nếu kiểm tra xuất trình)": "<Draft B/L, Commercial Invoice, Packing List, C/O>",
  "Lịch trình tàu & Thời hạn sản xuất": "<Ngày dự kiến giao hàng (ETD), cảng xếp/dỡ để đán>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Kiểm tra tính hiệu lực và điều kiện cốt lõi của L/C (MT700)
  - Xác nhận trường 40A là Irrevocable (Không hủy ngang) và ngân hàng phát hành có uy tín (hoặc có xác nhận Confirmation ở trường 49 nếu cần).
  - Kiểm tra trường 31D (Ngày & nơi hết hạn), 44C (Ngày giao hàng muộn nhất), 48 (Thời hạn xuất trình chứng từ - mặc định 21 ngày sau ngày giao hàng nếu không ghi).

### Bước 2: Săn tìm 'điều khoản mềm' (Soft Clauses) và yêu cầu bất khả thi
  - Rà soát trường 46A và 47A xem có điều khoản phụ thuộc vào ý chí người mua (ví dụ: phải có Inspection Certificate do người mua ký, hoặc chứng từ phải ghi tên tàu do người mua chỉ định nhưng người mua không chỉ định).
  - Kiểm tra các yêu cầu chứng từ không phù hợp Incoterms (ví dụ: bán FOB nhưng L/C đòi Insurance Policy).

### Bước 3: Lập yêu cầu Tu chỉnh L/C (L/C Amendment)
  - Liệt kê các điểm sai lệch so với Hợp đồng hoặc điều khoản bất khả thi để yêu cầu người mở L/C tu chỉnh trước khi sản xuất/giao hàng.
  - Xác định rõ bên chịu phí tu chỉnh (trường 71D).

### Bước 4: Kiểm tra chéo bộ chứng từ theo chuẩn ISBP 821
  - Đối chiếu chính tả tên hàng (45A) trên Invoice (phải khớp hoàn toàn L/C) và trên các chứng từ khác (cho phép mô tả chung nhưng không được mâu thuẫn).
  - Kiểm tra số lượng, trọng lượng, số container/seal, ký mã hiệu (Shipping Marks), ngày ký phát (không sau ngày hết hạn, không trước ngày mở L/C nếu bị cấm), chữ ký và số bản gốc/bản sao (3/3 Original B/L).

### Bước 5: Xử lý sai biệt (nếu phát sinh)
  - Phân loại sai biệt có thể sửa ngay tại chỗ (thay Invoice/Packing List) hay phải xin chấp nhận sai biệt (Waiver) hoặc tu chỉnh L/C.
  - Theo dõi phản hồi điện MT734/MT754 từ ngân hàng phát hành để kịp thời giải phóng hàng và thu tiền đúng hạn.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Ngân hàng chỉ giao dịch trên chứng từ, không giao dịch trên hàng hóa (Điều 5 UCP 600): đúng hàng nhưng sai một dấu phẩy trên chứng từ vẫn bị từ chối thanh toán.
- Thời hạn ngân hàng kiểm tra chứng từ tối đa là 5 ngày làm việc ngân hàng tiếp theo ngày xuất trình (Điều 14b UCP 600).
- Kiểm tra logic ngày tháng: Ngày mở L/C <= Ngày Invoice/C/O <= Ngày giao hàng (On-board date) <= Ngày muộn nhất 44C <= Ngày xuất trình <= Ngày hết hạn 31D.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Chỉ kiểm tra số tiền và ngày giao hàng mà bỏ qua trường 47A (Additional Conditions) chứa các bẫy chứng từ.
- [!] Xuất trình chứng từ trễ quá thời hạn trường 48 (ví dụ 15 ngày hoặc 21 ngày sau ngày B/L) dẫn đến lỗi Late Presentation không thể sửa.
- [!] Ghi sai định dạng 'Freight Prepaid' hoặc 'Freight Collect' trên B/L ngược với điều kiện Incoterms và yêu cầu trong trường 46A.

### Checklist đầu ra bắt buộc
- [ ] Báo cáo rà soát Draft L/C chỉ rõ từng trường cần tu chỉnh và lý do.
- [ ] Bảng đối chiếu chéo (Cross-check Matrix) giữa L/C với từng chứng từ (Invoice, P/L, B/L, C/O, Hối phiếu).
- [ ] Danh sách sai biệt tiềm ẩn và hướng dẫn chỉnh sửa trước khi nộp ngân hàng.
- [ ] Checklist kiểm soát mốc thời gian (Timeline) sản xuất - giao hàng - xuất trình.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/xnk-lc-letter-of-credit-checker.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\xnk-lc-letter-of-credit-checker` (Windows) hoặc `~/.gemini/config/plugins/xnk-lc-letter-of-credit-checker` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/xnk-lc-letter-of-credit-checker/` vào `.agents/skills/xnk-lc-letter-of-credit-checker` hoặc `.claude/skills/xnk-lc-letter-of-credit-checker`.

### Cấu trúc tệp trong Repository
```text
xnk-lc-letter-of-credit-checker/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/xnk-lc-letter-of-credit-checker/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
