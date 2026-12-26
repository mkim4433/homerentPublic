# ROADMAP.md — 의존성 기반 작업 우선순위

JSP → Vue3 + REST 전환과 현재 가동 이슈를 **의존성 기준**으로 정렬한 작업 로드맵입니다.
원칙: **결정(Decision) → 공통 인프라 → 도메인 API → 프론트 스캐폴딩 → 화면 → 정리/검증**.
(상세 배경은 [MIGRATION_PLAN.md](./MIGRATION_PLAN.md), [API_SPEC.md](./API_SPEC.md), [ARCHITECTURE.md](./ARCHITECTURE.md) 참고)

---

## 1. 의존성 그래프 (요약)

```
[Phase 0 즉시조치: 누락 JSP 복원/가동 확인]
        │  (현재 앱을 '레퍼런스'로 삼기 위함, 독립적·병렬 가능)
        ▼
[Phase 1 설계 결정]  ← 모든 후속 작업을 막는(blocking) 결정들
   ├─ D1 인증 전략 (세션 유지 vs JWT)
   ├─ D2 응답/페이징 표준 ({code,message,data} + Page)
   ├─ D3 파일 업로드/정적 리소스 전략
   └─ D4 실행 환경 확정 (JDK / MySQL / 커넥터)
        │
        ▼
[Phase 2 백엔드 공통 인프라]  (D1·D2·D3 의존)
   공통 응답 래퍼, 전역 예외 처리, CORS, 인증 필터/인터셉터 등록, 페이징 유틸
        │
        ▼
[Phase 3 도메인 REST API]  (Phase 2 의존, 서로는 대체로 독립 → 병렬 가능)
   Auth → Users → RentOuts → RentGets → Messages → Owners → Stats → Admin
        │
        ├──────────────────────────────┐
        ▼                              ▼
[Phase 4 Vue3 스캐폴딩]        (D1·D2 의존)   [누락 화면 스펙 확정]
   Vite/router/pinia/axios, 인증 store/가드
        │
        ▼
[Phase 5 화면 구현]  (해당 도메인 API + Phase 4 의존)
   공개 → 인증 → 마이페이지 → 관리자(신규)
        │
        ▼
[Phase 6 정리·검증]  (버그픽스, RBAC, 보안, 회귀 테스트)
```

---

## 2. 우선순위 단계

### Phase 0 — 즉시 조치 (저비용·독립, 병렬 가능)
현재 앱을 화면/API의 **레퍼런스**로 쓰기 위해 먼저 막힌 화면을 뚫습니다.
- [ ] `WEB-INF/view/header.jsp` 복원 (없어서 `room/roomInfo/rentGetInfo/roomMap/room_hetong/questions` 6개가 500)
- [ ] `WEB-INF/view/index.jsp` 추가(또는 `/main/toIndex`를 `webapp/index.jsp`로 연결) → 404 해소
- [ ] 기동 환경 확정 반영 (JDK 12, MySQL 3307, connector 8.0.33) — `docs/DATABASE.md` 6장 기준

### Phase 1 — 설계 결정 (Blocking: 모든 후속 작업의 전제)
- [x] **D1 인증 전략**: **세션 유지**로 확정([AUTH_STRATEGY.md](./decisions/AUTH_STRATEGY.md)) — `withCredentials` + CORS. → 영향: Phase 2 인증필터, Phase 4 가드/스토어, 전 API
- [ ] **D2 응답/페이징 표준**: `{code,message,data}` + `Page{content,page,size,totalElements,totalPages}`. → 영향: 전 컨트롤러, axios 클라이언트
- [ ] **D3 파일 업로드/정적 서빙**: 로컬 `webapp/upload/` → `/uploads/**` vs 오브젝트 스토리지. → 영향: 프로필/매물/임대인신청 업로드
- [ ] **D4 실행 환경**: 타깃 JDK(8 유지 vs 12), MySQL 버전/커넥터, 빌드 산출물(jar) 정책 확정

### Phase 2 — 백엔드 공통 인프라 (D1·D2·D3 의존)
- [ ] 공통 응답 래퍼 + 전역 예외 처리(`@ControllerAdvice`)
- [ ] CORS 설정 + 인증 필터/인터셉터 등록(`LoginInterceptor` 실제 등록)
- [ ] 페이징 변환 유틸(`PageInfo` → `Page` DTO)
- [ ] 파일 업로드 서비스/정적 핸들러(스토리지)

### Phase 3 — 도메인 REST API (Phase 2 의존, 도메인 간 대체로 독립)
권장 순서(의존 많은 것부터): **Auth → Users → RentOuts → RentGets → Messages → Owners → Stats → Admin**
- [ ] Auth: register/login/logout/me/check-*/sms/password
- [ ] Users: 조회/수정, `/users/{id}/rentouts|rentgets|messages`
- [ ] RentOuts: 목록/상세/등록/수정/상태/삭제
- [ ] RentGets: 목록/상세/등록/중복검사/수정/삭제
- [ ] Messages: 목록/상세/작성/수정/삭제
- [ ] Owners: 신청/조회/관리/승인/반려
- [ ] Stats: 월별 통계
- [ ] Admin: 사용자/매물/구하기/메시지/임대인신청 관리

### Phase 4 — Vue3 스캐폴딩 (D1·D2 의존)
- [ ] Vite + Vue3 + router + pinia + axios 스캐폴딩
- [ ] axios 인스턴스(인터셉터·인증 처리) + 인증 store/라우터 가드
- [ ] 공통 레이아웃(헤더/좌측 메뉴 `user_left` 대체)

### Phase 5 — 화면 구현 (해당 도메인 API + Phase 4 의존)
- [ ] 공개: 홈 / 매물 목록·상세 / 구하기 / 지도 / 통계 / 정적(계약서·안내)
- [ ] 인증: 회원가입 / 로그인 / 비밀번호 변경
- [ ] 마이페이지: 프로필 / 마이센터 / 내 구하기 / 내 메시지 / 임대인 신청
- [ ] 관리자(신규): 사용자/매물/구하기/메시지/임대인신청 관리

### Phase 6 — 정리·검증
- [ ] 누락 화면 복원 검증, 버그픽스(`findMyMessage` 등)
- [ ] RBAC(`t_role/t_user_role`) 적용 검토, 보안 개선(MD5→BCrypt, 인증코드 동시성)
- [ ] 회귀/통합 테스트, 중복 의존성 정리

---

## 3. 작업별 의존성 매트릭스

| 작업 | 선행 의존성 | 이 작업에 의존하는 후속 | 우선순위 |
|------|-------------|--------------------------|----------|
| Phase 0 누락 JSP(header/index) 복원 | 없음 | 현재 앱 검증·레퍼런스 | **P0 (즉시)** |
| D1 인증 전략 | 없음 | Phase 2 인증필터, Phase 4 가드, 전 API | **P1 (blocking)** |
| D2 응답/페이징 표준 | 없음 | Phase 2 래퍼, 전 API, axios 클라이언트 | **P1 (blocking)** |
| D3 업로드/정적 서빙 | 없음 | Phase 2 업로드, 업로드 API/화면 | **P1 (blocking)** |
| D4 실행 환경 확정 | 없음 | 빌드/배포 전반 | **P1 (blocking)** |
| Phase 2 공통 인프라 | D1, D2, D3 | 모든 도메인 API | P2 |
| Auth API | Phase 2 | Users 이후 전부, Phase 4 인증 | P3 (최우선 도메인) |
| Users API | Phase 2, Auth | 마이페이지, Admin, 상세 연동 | P3 |
| RentOuts API | Phase 2, Auth, Users | 홈/목록/상세/통계, Admin | P3 |
| RentGets API | Phase 2, Auth, Users | 구하기 화면, Admin | P3 |
| Messages API | Phase 2, Auth, Users | 메시지/내 메시지, Admin | P3 |
| Owners API | Phase 2, Auth, Users | 임대인 신청/승인, Admin | P3 |
| Stats API | Phase 2, RentOuts | 통계 화면 | P3 |
| Admin API | Phase 2 + 각 도메인 API | 관리자 화면 | P3(도메인 후행) |
| Phase 4 Vue3 스캐폴딩 | D1, D2 | Phase 5 모든 화면 | P4 |
| Phase 5 공개 화면 | Phase 4, RentOuts/RentGets/Stats | - | P5 |
| Phase 5 인증 화면 | Phase 4, Auth API | 마이페이지 | P5 |
| Phase 5 마이페이지 | Phase 4, Users/RentOuts/RentGets/Messages/Owners | - | P5 |
| Phase 5 관리자 화면 | Phase 4, Admin API | - | P5(후행) |
| Phase 6 정리·검증 | 전 단계 | - | P6 |

---

## 4. 크리티컬 패스 / 병렬화

- **크리티컬 패스(최장 경로):**
  `D1·D2 결정 → Phase 2 공통 인프라 → Auth API → Phase 4 Vue3 스캐폴딩 → 인증 화면`
  → 이 경로가 전체 일정을 좌우하므로 **D1·D2를 가장 먼저 확정**해야 합니다.
- **병렬화 가능:**
  - Phase 0(누락 JSP 복원)은 Phase 1과 **동시 진행 가능**.
  - Phase 3의 도메인 API들(RentOuts/RentGets/Messages/Owners/Stats)은 공통 인프라만 끝나면 **서로 독립적으로 병렬**.
  - Phase 5 화면은 해당 도메인 API가 완료되는 대로 **화면 단위로 병렬** 가능.
- **직렬(선행 필수):** Auth/Users API가 있어야 마이페이지·인증 화면 착수 가능.

---

## 5. 현재 진행 상태 (이 저장소 기준)

| 항목 | 상태 |
|------|------|
| 문서(AGENTS/ARCHITECTURE/DATABASE/MIGRATION_PLAN/API_SPEC) | ✅ 완료 |
| DB 생성·복원, 로컬 기동(MySQL 3307 / 앱 9999, JDK 12) | ✅ 완료 |
| Phase 0 `header.jsp` / `index.jsp` 복원 | ⬜ 미착수 (현재 500/404 원인) |
| Phase 1 결정(D1~D4) | 🟡 D1(인증 전략=세션 유지) 완료, D2~D4 미착수 |
| Phase 2~6 | ⬜ 미착수 |

> **다음 액션 제안:** Phase 1의 **D1(인증 전략) · D2(응답/페이징 표준)** 결정을 먼저 내리고, 그와 병행해 Phase 0의 `header.jsp`/`index.jsp`를 복원해 현재 앱을 검증 가능한 레퍼런스로 만드는 것.
