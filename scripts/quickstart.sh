#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="254"
SKILL_SLUG="xnk-lc-letter-of-credit-checker"
REPO_URL="https://github.com/vbc-official/xnk-lc-letter-of-credit-checker.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Bản điện L/C (MT700) và các Tu chỉnh (MT707)" "Toàn bộ các trường từ 20, 31C, 31D, 32B, 40A, 41D, 43P, 43T, 44A-F, 45A, 46A, 47A, 48, 49, 71D."
  printf '  - %s: %s\n' "Hợp đồng ngoại thương (Sales Contract)" "Để đối chiếu tính khớp đúng giữa thỏa thuận thương mại và L/C."
  printf '  - %s: %s\n' "Bộ chứng từ dự thảo (nếu kiểm tra xuất trình)" "Draft B/L, Commercial Invoice, Packing List, C/O, Insurance Policy, Bill of Exchange, Giấy chứng nhận khác."
  printf '  - %s: %s\n' "Lịch trình tàu & Thời hạn sản xuất" "Ngày dự kiến giao hàng (ETD), cảng xếp/dỡ để đánh giá tính khả thi của trường 44C và 31D."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Báo cáo rà soát Draft L/C chỉ rõ từng trường cần tu chỉnh và lý do."
  printf '%s\n' "2. [ ] Bảng đối chiếu chéo (Cross-check Matrix) giữa L/C với từng chứng từ (Invoice, P/L, B/L, C/O, Hối phiếu)."
  printf '%s\n' "3. [ ] Danh sách sai biệt tiềm ẩn và hướng dẫn chỉnh sửa trước khi nộp ngân hàng."
  printf '%s\n' "4. [ ] Checklist kiểm soát mốc thời gian (Timeline) sản xuất - giao hàng - xuất trình."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Kiểm tra tính hiệu lực và điều kiện cốt lõi của L/C (MT700)"
  printf '   - %s\n' "Xác nhận trường 40A là Irrevocable (Không hủy ngang) và ngân hàng phát hành có uy tín (hoặc có xác nhận Confirmation ở trường 49 nếu cần)."
  printf '   - %s\n' "Kiểm tra trường 31D (Ngày & nơi hết hạn), 44C (Ngày giao hàng muộn nhất), 48 (Thời hạn xuất trình chứng từ - mặc định 21 ngày sau ngày giao hàng nếu không ghi)."
  printf '%s\n' "2. Săn tìm 'điều khoản mềm' (Soft Clauses) và yêu cầu bất khả thi"
  printf '   - %s\n' "Rà soát trường 46A và 47A xem có điều khoản phụ thuộc vào ý chí người mua (ví dụ: phải có Inspection Certificate do người mua ký, hoặc chứng từ phải ghi tên tàu do người mua chỉ định nhưng người mua không chỉ định)."
  printf '   - %s\n' "Kiểm tra các yêu cầu chứng từ không phù hợp Incoterms (ví dụ: bán FOB nhưng L/C đòi Insurance Policy)."
  printf '%s\n' "3. Lập yêu cầu Tu chỉnh L/C (L/C Amendment)"
  printf '   - %s\n' "Liệt kê các điểm sai lệch so với Hợp đồng hoặc điều khoản bất khả thi để yêu cầu người mở L/C tu chỉnh trước khi sản xuất/giao hàng."
  printf '   - %s\n' "Xác định rõ bên chịu phí tu chỉnh (trường 71D)."
  printf '%s\n' "4. Kiểm tra chéo bộ chứng từ theo chuẩn ISBP 821"
  printf '   - %s\n' "Đối chiếu chính tả tên hàng (45A) trên Invoice (phải khớp hoàn toàn L/C) và trên các chứng từ khác (cho phép mô tả chung nhưng không được mâu thuẫn)."
  printf '   - %s\n' "Kiểm tra số lượng, trọng lượng, số container/seal, ký mã hiệu (Shipping Marks), ngày ký phát (không sau ngày hết hạn, không trước ngày mở L/C nếu bị cấm), chữ ký và số bản gốc/bản sao (3/3 Original B/L)."
  printf '%s\n' "5. Xử lý sai biệt (nếu phát sinh)"
  printf '   - %s\n' "Phân loại sai biệt có thể sửa ngay tại chỗ (thay Invoice/Packing List) hay phải xin chấp nhận sai biệt (Waiver) hoặc tu chỉnh L/C."
  printf '   - %s\n' "Theo dõi phản hồi điện MT734/MT754 từ ngân hàng phát hành để kịp thời giải phóng hàng và thu tiền đúng hạn."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Ngân hàng chỉ giao dịch trên chứng từ, không giao dịch trên hàng hóa (Điều 5 UCP 600): đúng hàng nhưng sai một dấu phẩy trên chứng từ vẫn bị từ chối thanh toán."
  printf '  * %s\n' "Thời hạn ngân hàng kiểm tra chứng từ tối đa là 5 ngày làm việc ngân hàng tiếp theo ngày xuất trình (Điều 14b UCP 600)."
  printf '  * %s\n' "Kiểm tra logic ngày tháng: Ngày mở L/C <= Ngày Invoice/C/O <= Ngày giao hàng (On-board date) <= Ngày muộn nhất 44C <= Ngày xuất trình <= Ngày hết hạn 31D."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
