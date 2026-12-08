# AI Skills

Codex에서 사용할 수 있는 AWS 운영 및 서버 부트스트랩 스킬 모음입니다. 각 스킬의 상세 지침은 해당 디렉터리의 `SKILL.md`를 참고하세요.

## 스킬 목록

| 스킬 | 소개 |
| --- | --- |
| [aws-auto-tagging](aws-auto-tagging/SKILL.md) | AWS 리소스 생성 시 확인된 프로젝트, 운영자, 생성일 등의 태그를 적용하고 검증합니다. |
| [aws-cost-calculation](aws-cost-calculation/SKILL.md) | Cost Explorer를 이용해 AWS 비용을 조회하거나, 사용이 불가능하면 리소스와 공개 단가를 바탕으로 제한된 월 런레이트를 추정합니다. |
| [create-snapshot](create-snapshot/SKILL.md) | EBS 스냅샷의 대상과 태그를 계획하고, 환경별 승인을 거쳐 생성 및 검증합니다. |
| [shell-bootstrap](shell-bootstrap/SKILL.md) | 대상 서버에 맞춰 로깅, IPA 클라이언트 등록, faillock 설정을 포함하는 Bash 부트스트랩 스크립트를 작성합니다. |

## 사용 전 설정

스킬을 사용할 때 에이전트는 요청과 확인된 설정에서 필요한 값을 찾고, 누락된 개인화 항목은 사용자에게 질문합니다. 자리표시자나 예시 값을 실제 환경에 그대로 사용하지 마세요. 비밀번호나 토큰은 대화에 입력하지 말고 승인된 비밀정보 관리 방식을 사용하세요.

스킬은 각각의 작업 범위와 승인 절차를 따릅니다. 특히 스냅샷 생성과 서버 인증 설정 변경 전에는 대상과 영향을 확인하세요.
