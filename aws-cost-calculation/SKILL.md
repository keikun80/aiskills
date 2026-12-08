---
name: aws-cost-calculation
description: "Estimate AWS month-to-date or monthly run-rate costs using Cost Explorer when available, or a clearly bounded resource-based fallback when it is not. Use for AWS cost estimation, not cost-changing actions."
---

# AWS 비용 계산

AWS 비용의 실제 누적액 또는 월 예상액을 안전하게 산정한다. 비용 조회와 인벤토리는 읽기 전용이며, 이 스킬은 리소스 변경·중지·삭제를 승인하지 않는다.

## 범위와 접근 확인

- 시작 전에 대상 계정·환경, 기준일, 요청값(이번 달 누적, 월말 예상, 월간 런레이트)을 확인한다. 범위가 명확하면 다시 묻지 않는다.
- `aws configure list-profiles`로 후보를 확인하고, `default`, `mfa` 및 사용자가 지정한 제외 프로필은 후보에서 제외한다. 자격 증명 파일 또는 비밀값을 출력하지 않는다.
- 프로필별로 `aws sts get-caller-identity --profile <profile>`을 먼저 실행해 계정과 호출자를 확인한다. 리전별 호출에는 `--region`을 명시한다.
- 조회 권한이 없거나 SCP explicit deny가 있으면 우회하거나 반복 시도하지 말고, 실패한 API·계정·필요한 권한을 보고한다.

## 우선 방법: Cost Explorer

Cost Explorer가 허용되면 `ce:GetCostAndUsage`로 기간별 비용을 읽는다. 종료일은 배타적이므로 기준일 다음 날을 사용한다. 비용 데이터 지연과 `Estimated` 여부를 결과에 명시한다.

- 월말 단순 추정은 `누적 비용 ÷ 비용이 확인된 경과 일수 × 해당 월 일수`로 계산한다.
- 비용 지표(`UnblendedCost`, `AmortizedCost` 등), 통화, 세금·할인 포함 여부를 사용자 요구에 맞게 명시한다.
- Cost Explorer의 월 누적액은 실제 사용료에 가장 가까운 값이다. 리소스 기반 추정으로 대체했다고 같은 의미라고 표현하지 않는다.

## 대체 방법: 리소스 기반 런레이트

Cost Explorer를 사용할 수 없으면 현재 리소스 구성과 AWS Price List API의 공개 온디맨드 단가로 **월간 하한선/런레이트**를 만든다. 이 방법으로 이번 달 실제 누적 비용을 계산할 수 없음을 먼저 분명히 한다.

1. 활성 리전을 확인하고, 해당 리전의 과금 리소스를 직접 서비스 API로 수집한다. Resource Explorer는 인덱싱 지연·페이지 제한·미색인 리소스가 있으므로 보조 발견 수단으로만 사용한다.
2. 정액 산정 가능 항목은 현재 수량·할당용량·시간당 단가를 사용한다. 상시 실행 항목의 월 시간은 730시간으로 통일하고, 산식을 남긴다.
3. AWS Pricing API에서 리전·운영체제·배포 옵션·인스턴스 유형에 맞는 SKU의 최신 공개 단가를 조회한다. 계약 단가나 할인율을 추정하지 않는다.
4. 사용량이 필요한 비용은 0으로 간주하지 말고 `미포함`으로 별도 열거한다. CloudWatch 사용량을 조회할 권한과 사용자 범위가 있으면 그 기간의 실제 지표를 보완할 수 있다.

리소스 유형별 수집과 산정 기준은 [리소스 인벤토리 기준](references/resource-inventory.md)을 필요할 때 읽는다.

## 결과 형식

- 대상 프로필, 확인된 계정 ID, 리전, 기준 시각, 단가 기준일과 통화를 제시한다.
- 계정별·서비스별 금액과 합계를 분리하고, `실제 누적`, `월말 추정`, `리소스 기반 하한선` 중 결과 성격을 제목에 명시한다.
- 하한선에는 포함 항목, 미포함 항목, 권한 실패 및 핵심 가정을 적는다.
- Savings Plans/RI, 조직 할인, 크레딧, 세금, 데이터 전송 및 요청·처리량 기반 비용은 실제 데이터를 확인하지 못하면 합계에 포함하지 않는다.
