#!/usr/bin/env python3
"""Python runner and input validator for xnk-lc-letter-of-credit-checker."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "254",
  "slug": "xnk-lc-letter-of-credit-checker",
  "title": "Kiểm tra điều khoản Thư tín dụng (L/C) và rà soát sai biệt chứng từ",
  "description": "Kiểm tra điện MT700 mở L/C theo chuẩn UCP 600 và ISBP 821, phát hiện điều khoản bẫy/bất khả thi trước khi giao hàng và đối chiếu chéo bộ chứng từ xuất trình để loại bỏ sai biệt (Discrepancy).",
  "category": "Xuất Nhập Khẩu, Hải quan & Logistics",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Bản điện L/C (MT700) và các Tu chỉnh (MT707)",
      "detail": "Toàn bộ các trường từ 20, 31C, 31D, 32B, 40A, 41D, 43P, 43T, 44A-F, 45A, 46A, 47A, 48, 49, 71D."
    },
    {
      "field": "Hợp đồng ngoại thương (Sales Contract)",
      "detail": "Để đối chiếu tính khớp đúng giữa thỏa thuận thương mại và L/C."
    },
    {
      "field": "Bộ chứng từ dự thảo (nếu kiểm tra xuất trình)",
      "detail": "Draft B/L, Commercial Invoice, Packing List, C/O, Insurance Policy, Bill of Exchange, Giấy chứng nhận khác."
    },
    {
      "field": "Lịch trình tàu & Thời hạn sản xuất",
      "detail": "Ngày dự kiến giao hàng (ETD), cảng xếp/dỡ để đánh giá tính khả thi của trường 44C và 31D."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Kiểm tra tính hiệu lực và điều kiện cốt lõi của L/C (MT700)",
      "actions": [
        "Xác nhận trường 40A là Irrevocable (Không hủy ngang) và ngân hàng phát hành có uy tín (hoặc có xác nhận Confirmation ở trường 49 nếu cần).",
        "Kiểm tra trường 31D (Ngày & nơi hết hạn), 44C (Ngày giao hàng muộn nhất), 48 (Thời hạn xuất trình chứng từ - mặc định 21 ngày sau ngày giao hàng nếu không ghi)."
      ]
    },
    {
      "stepTitle": "Săn tìm 'điều khoản mềm' (Soft Clauses) và yêu cầu bất khả thi",
      "actions": [
        "Rà soát trường 46A và 47A xem có điều khoản phụ thuộc vào ý chí người mua (ví dụ: phải có Inspection Certificate do người mua ký, hoặc chứng từ phải ghi tên tàu do người mua chỉ định nhưng người mua không chỉ định).",
        "Kiểm tra các yêu cầu chứng từ không phù hợp Incoterms (ví dụ: bán FOB nhưng L/C đòi Insurance Policy)."
      ]
    },
    {
      "stepTitle": "Lập yêu cầu Tu chỉnh L/C (L/C Amendment)",
      "actions": [
        "Liệt kê các điểm sai lệch so với Hợp đồng hoặc điều khoản bất khả thi để yêu cầu người mở L/C tu chỉnh trước khi sản xuất/giao hàng.",
        "Xác định rõ bên chịu phí tu chỉnh (trường 71D)."
      ]
    },
    {
      "stepTitle": "Kiểm tra chéo bộ chứng từ theo chuẩn ISBP 821",
      "actions": [
        "Đối chiếu chính tả tên hàng (45A) trên Invoice (phải khớp hoàn toàn L/C) và trên các chứng từ khác (cho phép mô tả chung nhưng không được mâu thuẫn).",
        "Kiểm tra số lượng, trọng lượng, số container/seal, ký mã hiệu (Shipping Marks), ngày ký phát (không sau ngày hết hạn, không trước ngày mở L/C nếu bị cấm), chữ ký và số bản gốc/bản sao (3/3 Original B/L)."
      ]
    },
    {
      "stepTitle": "Xử lý sai biệt (nếu phát sinh)",
      "actions": [
        "Phân loại sai biệt có thể sửa ngay tại chỗ (thay Invoice/Packing List) hay phải xin chấp nhận sai biệt (Waiver) hoặc tu chỉnh L/C.",
        "Theo dõi phản hồi điện MT734/MT754 từ ngân hàng phát hành để kịp thời giải phóng hàng và thu tiền đúng hạn."
      ]
    }
  ],
  "rules": [
    "Ngân hàng chỉ giao dịch trên chứng từ, không giao dịch trên hàng hóa (Điều 5 UCP 600): đúng hàng nhưng sai một dấu phẩy trên chứng từ vẫn bị từ chối thanh toán.",
    "Thời hạn ngân hàng kiểm tra chứng từ tối đa là 5 ngày làm việc ngân hàng tiếp theo ngày xuất trình (Điều 14b UCP 600).",
    "Kiểm tra logic ngày tháng: Ngày mở L/C <= Ngày Invoice/C/O <= Ngày giao hàng (On-board date) <= Ngày muộn nhất 44C <= Ngày xuất trình <= Ngày hết hạn 31D."
  ],
  "pitfalls": [
    "Chỉ kiểm tra số tiền và ngày giao hàng mà bỏ qua trường 47A (Additional Conditions) chứa các bẫy chứng từ.",
    "Xuất trình chứng từ trễ quá thời hạn trường 48 (ví dụ 15 ngày hoặc 21 ngày sau ngày B/L) dẫn đến lỗi Late Presentation không thể sửa.",
    "Ghi sai định dạng 'Freight Prepaid' hoặc 'Freight Collect' trên B/L ngược với điều kiện Incoterms và yêu cầu trong trường 46A."
  ],
  "checklist": [
    "Báo cáo rà soát Draft L/C chỉ rõ từng trường cần tu chỉnh và lý do.",
    "Bảng đối chiếu chéo (Cross-check Matrix) giữa L/C với từng chứng từ (Invoice, P/L, B/L, C/O, Hối phiếu).",
    "Danh sách sai biệt tiềm ẩn và hướng dẫn chỉnh sửa trước khi nộp ngân hàng.",
    "Checklist kiểm soát mốc thời gian (Timeline) sản xuất - giao hàng - xuất trình."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
