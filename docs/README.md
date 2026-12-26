# 프로젝트 문서 (docs)

`loveHome-Rent` (주택 임대 관리 시스템) 프로젝트의 공식 문서 모음입니다.

## 문서 목록

| 문서 | 설명 |
|------|------|
| [AGENTS.md](./AGENTS.md) | **LLM 에이전트/개발자가 매 작업 시 지켜야 할 프로젝트 표준** (코딩 규약, 구조, 작업 절차) |
| [ARCHITECTURE.md](./ARCHITECTURE.md) | 현재 시스템 설계 (아키텍처, 계층, 데이터 모델, 요청 흐름, 설정) |
| [DATABASE.md](./DATABASE.md) | DB(`home_rent`) 생성 및 테이블/데이터 복원 절차 |
| [MIGRATION_PLAN.md](./MIGRATION_PLAN.md) | JSP → Vue3 전환 조사 결과 (화면 목록, 화면별 API 목록, REST 자원, 고려사항) |
| [API_SPEC.md](./API_SPEC.md) | Vue3 전환을 위한 REST API 상세 스펙 (엔드포인트, 파라미터, 응답 스키마) |
| [ROADMAP.md](./ROADMAP.md) | 의존성 기준 작업 우선순위 (Phase 0~6, 의존성 매트릭스, 크리티컬 패스) |
| [decisions/AUTH_STRATEGY.md](./decisions/AUTH_STRATEGY.md) | 인증 전략 결정 (세션 유지 확정, 비교표·근거) |

## 먼저 읽을 문서

- **작업을 시작하는 에이전트/개발자** → [AGENTS.md](./AGENTS.md)
- **시스템 구조를 이해하려는 경우** → [ARCHITECTURE.md](./ARCHITECTURE.md)
- **DB를 새로 세팅/복원하려는 경우** → [DATABASE.md](./DATABASE.md)
- **Vue3 마이그레이션 작업** → [MIGRATION_PLAN.md](./MIGRATION_PLAN.md) → [API_SPEC.md](./API_SPEC.md)
- **다음에 무엇을 할지(우선순위)** → [ROADMAP.md](./ROADMAP.md)
- **인증/보안 결정 사항** → [decisions/AUTH_STRATEGY.md](./decisions/AUTH_STRATEGY.md)

## 프로젝트 빠른 정보

- **기술 스택:** Java 8, Spring Boot 2.1.7, MyBatis, MySQL, JSP/JSTL + jQuery, Maven
- **실행:** `Application.java` 실행 (기본 포트 `9999`)
- **DB:** MySQL `home_rent` (`src/main/resources/home_rent.sql`)
- **로그인 URL:** `http://localhost:9999/main/toIndex`
