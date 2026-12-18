<#
.SYNOPSIS
PowerShell runner for standalone skill repository xnk-lc-letter-of-credit-checker.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/xnk-lc-letter-of-credit-checker'
)

$ErrorActionPreference = 'Stop'
$SkillId = '254'
$SkillSlug = 'xnk-lc-letter-of-credit-checker'
$RepoUrl = 'https://github.com/vbc-official/xnk-lc-letter-of-credit-checker.git'

$RequiredInputs = @(
    @{ Field = 'Bản điện L/C (MT700) và các Tu chỉnh (MT707)'; Detail = 'Toàn bộ các trường từ 20, 31C, 31D, 32B, 40A, 41D, 43P, 43T, 44A-F, 45A, 46A, 47A, 48, 49, 71D.' },
    @{ Field = 'Hợp đồng ngoại thương (Sales Contract)'; Detail = 'Để đối chiếu tính khớp đúng giữa thỏa thuận thương mại và L/C.' },
    @{ Field = 'Bộ chứng từ dự thảo (nếu kiểm tra xuất trình)'; Detail = 'Draft B/L, Commercial Invoice, Packing List, C/O, Insurance Policy, Bill of Exchange, Giấy chứng nhận khác.' },
    @{ Field = 'Lịch trình tàu & Thời hạn sản xuất'; Detail = 'Ngày dự kiến giao hàng (ETD), cảng xếp/dỡ để đánh giá tính khả thi của trường 44C và 31D.' }
)
$Checklist = @(
    'Báo cáo rà soát Draft L/C chỉ rõ từng trường cần tu chỉnh và lý do.',
    'Bảng đối chiếu chéo (Cross-check Matrix) giữa L/C với từng chứng từ (Invoice, P/L, B/L, C/O, Hối phiếu).',
    'Danh sách sai biệt tiềm ẩn và hướng dẫn chỉnh sửa trước khi nộp ngân hàng.',
    'Checklist kiểm soát mốc thời gian (Timeline) sản xuất - giao hàng - xuất trình.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Kiểm tra điều khoản Thư tín dụng (L/C) và rà soát sai biệt chứng từ'
            Category = 'Xuất Nhập Khẩu, Hải quan & Logistics'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
