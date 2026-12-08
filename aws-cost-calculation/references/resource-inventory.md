# 리소스 기반 월 런레이트 인벤토리

이 문서는 Cost Explorer를 사용할 수 없을 때만 사용한다. 결과는 실제 이번 달 사용료가 아니라 공개 온디맨드 단가 기준의 월간 하한선이다.

## 우선 수집 대상

각 활성 리전에서 아래 서비스의 `Describe`/`List` API로 현재 구성을 확인한다.

- EC2: 실행 상태, 인스턴스 유형, 운영체제, tenancy, EBS 볼륨 유형·용량, Elastic IP, NAT Gateway
- ELBv2: 활성 ALB/NLB 수. LCU/NLCU는 별도로 둔다.
- RDS/Aurora: 엔진, DB 클래스, 배포 옵션, 인스턴스 상태. Aurora/RDS 저장·백업·I/O는 별도다.
- ElastiCache/MemoryDB/OpenSearch/Redshift: 노드 유형, 수, 상태, 스토리지 구성
- EKS: 클러스터 수. ECS/Fargate·Lambda·Glue·EMR·Batch는 실행 시간 또는 사용량 지표가 있어야 산정한다.
- S3, EBS/RDS 스냅샷, CloudWatch Logs: 실제 저장량·증분량·보존 기간이 필요하다. 리소스 개수나 원본 볼륨 크기로 비용을 추정하지 않는다.

글로벌 서비스와 모든 opt-in 리전을 포함해야 하는 요청이면, 리전별 인벤토리 호출과 별도의 글로벌 서비스 호출을 모두 수행한다. 권한 오류와 조회되지 않은 리전은 결과의 미포함 범위로 적는다.

## 단가와 산식

- AWS Pricing API로 공개 단가를 조회하며, Price List 응답의 publication/effective date와 필터를 기록한다.
- 상시 시간당 리소스: `시간당 USD × 수량 × 730`.
- 프로비저닝 스토리지: `GiB-월 단가 × 현재 할당 GiB`.
- 처리량 단가(NAT GB, LCU/NLCU, 요청 수, 전송 GB)는 CloudWatch 또는 서비스 사용량 데이터가 있을 때만 포함한다.
- 예약 인스턴스, Savings Plans, EDP, 크레딧은 Cost Explorer 또는 청구 권한으로 실제 적용값을 확인할 때만 반영한다.

## 결과 검토

높은 비용 항목에는 리소스 수·유형·산식을 함께 보이고, 정지 인스턴스는 컴퓨팅 시간 비용에서 제외하되 연결된 스토리지는 별도로 포함한다. 금액 합계는 포함 범위의 하한선이며, 미포함 사용량 기반 비용이 클 수 있음을 눈에 띄게 표기한다.
