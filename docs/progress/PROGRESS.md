# PROGRESS.md — JSP → Vue3 전환 작업 진척 추적

> 기반 문서: [MIGRATION_PLAN.md](../MIGRATION_PLAN.md) | API 스펙: [API_SPEC.md](../API_SPEC.md) | 구조: [ARCHITECTURE.md](../ARCHITECTURE.md)

---

## 현황 요약

| 항목 | 값 |
|------|-----|
| 현재 Phase | Phase 1 |
| 전체 Task 수 | 23 |
| 담당자 A 완료 | 0 / 13 |
| 담당자 B 완료 | 0 / 10 |
| 전체 완료 | 0 / 23 |

---

## Phase 구조

각 Phase는 **목표(Goal)** 를 가지며, 하위에 **Task**가 있고, Task는 **Subtask**를 가집니다.
Task 종료 시 **통과 기준(Pass Criteria)** 으로 완료 여부를 테스트 기반으로 측정합니다.

병렬 작업 원칙:
- 담당자 A와 B가 동시에 작업 가능한 Task는 서로 독립적으로 배치
- 의존성이 있어 순차 수행이 필요한 Task는 명시적으로 표기 (`⛓️ 선행: Task X.Y`)

---

## Phase 1: 기반 인프라 (Foundation)

**목표:** 인증 전략 확정, 응답/페이징 표준화, Vue3 프로젝트 스캐폴딩, 백엔드 REST 전환 기반 마련.
**의존성:** 모든 후속 Phase에 영향을 주는 최우선 작업.

---

### Task 1.1: 인증 전략 확정 (세션 유지 vs JWT)

- **담당자:** A
- **의존성:** 없음 (최우선 선행 작업)
- **Subtask:**
  - [x] 1.1.1 현재 세션 기반 인증 구조 분석 (`HttpSession`, `LoginInterceptor`)
  - [x] 1.1.2 JWT vs 세션쿠키 비교표 작성 (장단점, 구현 비용, 보안)
  - [x] 1.1.3 최종 전략 결정 및 문서화 (`docs/decisions/AUTH_STRATEGY.md`)
  - [ ] 1.1.4 `LoginInterceptor` 등록/설계 (미등록 상태 → 활성화)
  - [ ] 1.1.5 CORS + `withCredentials` 또는 JWT 헤더 처리 정책 확정
- **통과 기준:**
  - [ ] `AUTH_STRATEGY.md` 문서에 최종 결정이 명시되어 있고, 결정 근거가 3건 이상 기술되어 있다.
  - [ ] `LoginInterceptor`가 `web.xml` 또는 `@Configuration`에 등록되어 있고, 미인증 요청 시 401을 반환하는 통합 테스트가 통과한다.
  - [ ] `axios` 클라이언트 설정(기초)이 Vue3 프로젝트에 반영되어 있고, 인증 헤더/쿠키가 정상 전송되는지 확인하는 테스트가 통과한다.

---

### Task 1.2: 응답/페이징 표준화

- **담당자:** B
- **의존성:** 없음 (1.1과 병렬 가능)
- **Subtask:**
  - [ ] 1.2.1 현재 3종 응답 형식(`ResponseResult`/`PageInfo`/엔티티) 인벤토리 작성
  - [ ] 1.2.2 표준 응답 래퍼 설계: `{code, message, data}` + `Page{list, pageNum, pageSize, total, pages}`
  - [ ] 1.2.3 공통 예외 처리(`@ControllerAdvice`) 설계
  - [ ] 1.2.4 `ResponseResult` → 표준 래퍼 마이그레이션 가이드 작성
  - [ ] 1.2.5 PageHelper `PageInfo` → 표준 `Page` 구조 매핑 규칙 정의
- **통과 기준:**
  - [ ] 표준 응답 래퍼 클래스가 `src/main/java/com/bean/` 또는 `com/common/`에 존재하고, 단위 테스트에서 `{code, message, data}` 구조를 검증한다.
  - [ ] `@ControllerAdvice` 기반 예외 처리가 등록되어 있고, 의도적 예외 발생 시 표준 JSON 응답이 반환되는 통합 테스트가 통과한다.
  - [ ] `PageInfo` → `Page` 변환 테스트가 통과하며, `list/pageNum/pageSize/total/pages` 필드가 정확히 매핑된다.

---

### Task 1.3: Vue3 프로젝트 스캐폴딩

- **담당자:** A
- **의존성:** 없음 (1.2와 병렬 가능)
- **Subtask:**
  - [ ] 1.3.1 Vue3 + Vite 프로젝트 생성 (`frontend/` 또는 별도 repo)
  - [ ] 1.3.2 라우터 구조 설계 (`vue-router`, 페이지별 라우트 정의)
  - [ ] 1.3.3 `axios` API 클라이언트 초안 생성 (baseURL, 인터셉터, 에러 핸들링)
  - [ ] 1.3.4 상태 관리 전략 결정 (Pinia vs Composable) 및 초기 store 설정
  - [ ] 1.3.5 공통 레이아웃/컴포넌트 골격 (헤더, 푸터, 사이드바)
- **통과 기준:**
  - [ ] `npm run dev`로 Vue3 개발 서버가 정상 기동하며, `/` 라우트에서 홈 페이지가 렌더링된다.
  - [ ] `vue-router`에 최소 5개 라우트(홈, 매물목록, 매물상세, 로그인, 마이페이지)가 정의되어 있고, 라우트 이동 테스트가 통과한다.
  - [ ] `axios` 클라이언트가 baseURL 설정, 401 인터셉터, 에러 핸들링을 포함하고, 모의 서버 대상 요청/응답 테스트가 통과한다.

---

### Task 1.4: 백엔드 @RestController 전환 기반

- **담당자:** B
- **의존성:** ⛓️ 선행: Task 1.2 (표준 응답 래퍼 필요)
- **Subtask:**
  - [ ] 1.4.1 뷰 이름 반환 메서드 인벤토리 (`findRentOut`, `findAllUser` 등)
  - [ ] 1.4.2 `@Controller` → `@RestController` 전환 대상 목록 작성
  - [ ] 1.4.3 HTTP 메서드 미구분(`@RequestMapping`) → `@GetMapping`/`@PostMapping` 등 분리 규칙
  - [ ] 1.4.4 파일 업로드 경로 재설계 (`webapp/upload/` → REST 업로드 API + 정적 서빙)
  - [ ] 1.4.5 페이지 파라미터 명명 통일 규칙 (`pageNo/pageSize` 혼용 → `page/size`)
- **통과 기준:**
  - [ ] 전환 대상 컨트롤러 목록이 문서화되어 있고, 각 메서드의 현재 반환 타입과 목표 REST 응답이 매핑되어 있다.
  - [ ] 샘플 컨트롤러 1개(예: `RentOutController.findRentOut`)가 `@RestController` + `@GetMapping`으로 전환되어, JSON 응답을 반환하는 통합 테스트가 통과한다.
  - [ ] 업로드 API가 `multipart/form-data`를 수신하고, 업로드된 파일이 `/uploads/**` 경로로 정적 서빙되는지 확인하는 테스트가 통과한다.

---

### Task 1.6: 정적 내비게이션 라우팅 수정 (Whitelabel Error Page 해결)

- **담당자:** A
- **의존성:** ⛓️ 선행: Task 1.3 (Vue3 스캐폴딩) — 단, 백엔드 라우팅 수정은 1.3 없이도 선행 가능
- **배경:** `index.html`의 내비게이션 링크가 `room.html`, `questions.html`, `asForlianjia.html`, `login.html`, `register.html` 등 정적 `.html` 경로를 참조하나, 해당 파일이 `src/main/webapp/`에 존재하지 않음. 실제 페이지는 `WEB-INF/view/`의 JSP이며 Spring MVC 컨트롤러 매핑(`/rentout/findRentOut`, `/main/toShowQuestions` 등)으로 서빙됨. 결과적으로 `http://localhost:9999/room.html` 접속 시 Whitelabel Error Page(404) 발생.
- **Subtask:**
  - [ ] 1.6.1 `index.html` 내비게이션 링크 인벤토리 작성 (현재 `.html` 링크 → 실제 컨트롤러 경로 매핑표)
  - [ ] 1.6.2 `index.html`의 `.html` 링크를 올바른 Spring MVC 컨트롤러 경로로 수정 (예: `room.html` → `/rentout/findRentOut`, `questions.html` → `/main/toShowQuestions`)
  - [ ] 1.6.3 누락된 정적 리소스 확인 및 처리 (`../img/`, `../css/`, `../js/` 상대 경로 문제 점검)
  - [ ] 1.6.4 다른 메뉴(하단 footer 링크, 사이드바 링크 등) 일괄 점검 및 수정
  - [ ] 1.6.5 Vue3 라우터 전환 시 동일 라우팅 문제 재발 방지 가이드 작성
- **통과 기준:**
  - [ ] `http://localhost:9999/` 접속 후 내비게이션의 모든 링크가 Whitelabel Error 없이 정상 페이지로 이동하는지 확인하는 수동/E2E 테스트가 통과한다.
  - [ ] 매핑표 문서에 각 `.html` 링크 → 컨트롤러 경로 → JSP 뷰 이름 매핑이 100% 기술되어 있다.
  - [ ] `index.html`의 CSS/JS/이미지 상대 경로(`../css/`, `../js/`, `../img/`)가 실제 파일 위치와 일치하는지 확인하는 테스트가 통과한다.

---

### Task 1.7: JSP 공통 레이아웃 누락 파일 복구 (header.jsp / footer.jsp)

- **담당자:** A
- **의존성:** ⛓️ 선행: Task 1.6 (내비게이션 라우팅 수정)
- **배경:** `WEB-INF/view/`의 다수 JSP가 `<jsp:include page="header.jsp">` 및 `<jsp:include page="footer.jsp">`를 참조하나, 해당 파일이 존재하지 않아 500 Internal Server Error 발생. `room.jsp`, `roomInfo.jsp`, `roomMap.jsp`, `questions.jsp`, `rentGetInfo.jsp`, `room_hetong.jsp` 등 최소 6개 JSP가 영향을 받음.
- **Subtask:**
  - [ ] 1.7.1 `header.jsp` / `footer.jsp` 누락 파일 인벤토리 및 참조 JSP 목록 작성
  - [ ] 1.7.2 `header.jsp` 신규 생성 (내비게이션 바, 로고, 로그인/회원가입 링크 포함)
  - [ ] 1.7.3 `footer.jsp` 신규 생성 (푸터, 저작권, 하단 내비게이션 포함)
  - [ ] 1.7.4 `user_left.jsp` 존재 여부 확인 및 필요 시 복구
  - [ ] 1.7.5 재빌드 후 `/rentout/findRentOut`, `/main/toShowQuestions` 등 주요 경로 200 확인
- **통과 기준:**
  - [ ] `header.jsp`와 `footer.jsp`가 `WEB-INF/view/`에 존재하고, 참조 JSP들이 500 없이 정상 렌더링되는지 확인하는 통합 테스트가 통과한다.
  - [ ] `http://localhost:9999/rentout/findRentOut` 접속 시 Whitelabel Error 없이 매물 목록 페이지가 표시되는지 확인하는 E2E 테스트가 통과한다.
  - [ ] `http://localhost:9999/main/toShowQuestions` 접속 시 정상 페이지가 표시되는지 확인하는 테스트가 통과한다.

---

### Task 1.8: 누락 JSP 뷰 파일 복구 및 정적 경로 라우팅 최종 점검

- **담당자:** A
- **의존성:** ⛓️ 선행: Task 1.6 (내비게이션 라우팅 수정), Task 1.7 (header.jsp/footer.jsp 복구)
- **배경:** 재빌드 후 URL 테스트 결과, `/room.html`은 정적 파일이 `src/main/webapp/`에 존재하지 않아 404 발생 (올바른 경로는 `/rentout/findRentOut`). `/main/toShowPushMessage`은 `IndexController`가 `push_message` 뷰를 반환하나 `WEB-INF/view/push_message.jsp`가 미존재하여 404 발생. 컨트롤러에서 참조하는 JSP 뷰 파일 중 다수가 누락된 상태: `push_message.jsp`, `pushRent.jsp`, `bill.jsp`, `pushRoom.jsp`, `pushRoomSuccess.jsp`, `list_rentOut.jsp` 등.
- **Subtask:**
  - [ ] 1.8.1 컨트롤러 뷰 이름 반환 메서드 전수 조사 → `WEB-INF/view/` 실제 파일 존재 여부 대조표 작성
  - [ ] 1.8.2 누락 JSP 파일 목록 확정 및 우선순위 부여 (메인 내비게이션 영향도 기준)
  - [ ] 1.8.3 `push_message.jsp` 신규 생성 (留言建议/投诉公示 페이지)
  - [ ] 1.8.4 기타 누락 JSP 파일 생성 또는 컨트롤러 경로 재매핑 (`/room.html` → `/rentout/findRentOut` 등)
  - [ ] 1.8.5 전체 메뉴 URL 재테스트 (전부 200 확인)
- **통과 기준:**
  - [ ] 대조표 문서에 모든 컨트롤러 메서드의 뷰 이름 → JSP 파일 존재 여부가 100% 기술되어 있다.
  - [ ] `http://localhost:9999/main/toShowPushMessage` 접속 시 404 없이 정상 페이지가 표시되는지 확인하는 테스트가 통과한다.
  - [ ] `http://localhost:9999/` 내비게이션의 모든 링크(상단 GNB, 하단 footer, 사이드바)가 404/500 없이 정상 페이지로 이동하는지 확인하는 E2E 테스트가 통과한다.

---

### Task 1.5: 인증 가드/인터셉터 설계

- **담당자:** A
- **의존성:** ⛓️ 선행: Task 1.1 (인증 전략 확정)
- **Subtask:**
  - [ ] 1.5.1 프론트엔드 라우트 가드 설계 (미인증 시 로그인 리다이렉트)
  - [ ] 1.5.2 백엔드 인증 인터셉터/필터 재설계 (URL 패턴별 인증 필요/불필요)
  - [ ] 1.5.3 관리자 권한 가드 (역할 기반 접근 제어)
  - [ ] 1.5.4 토큰 만료/리프레시 정책 (JWT 선택 시) 또는 세션 무효화 정책
- **통과 기준:**
  - [ ] Vue3 라우터 가드가 미인증 사용자를 `/login`으로 리다이렉트하는 테스트가 통과한다.
  - [ ] 백엔드에서 인증이 필요한 엔드포인트에 미인증 요청 시 401, 인증된 요청 시 200을 반환하는 통합 테스트가 통과한다.
  - [ ] 관리자 엔드포인트에 비관리자 사용자가 접근 시 403을 반환하는 테스트가 통과한다.

---

## Phase 2: 공개 조회 화면 (Public Browsing)

**목표:** 매물/구하기 조회 화면을 Vue3 SPA + REST API로 전환. 정적 페이지 이관.
**의존성:** Phase 1 완료 필요. Phase 3, 4의 기반이 되는 화면.

---

### Task 2.1: 홈(메인) 화면

- **담당자:** A
- **의존성:** ⛓️ 선행: Task 1.3 (Vue3 스캐폴딩), Task 1.4 (REST 전환)
- **Subtask:**
  - [ ] 2.1.1 `GET /api/rentouts?featured=true` API 구현/검증
  - [ ] 2.1.2 `GET /api/auth/me` 연동 (로그인 상태 표시)
  - [ ] 2.1.3 Vue3 `HomePage.vue` 컴포넌트 개발 (추천 매물 카드 그리드)
  - [ ] 2.1.4 기존 `index.jsp`의 JSTL `rooms` 모델 → API 데이터 바인딩 전환
  - [ ] 2.1.5 반응형 레이아웃 및 SEO 메타태그
- **통과 기준:**
  - [ ] `/` 라우트에서 추천 매물 카드가 API 응답 기반으로 렌더링되는지 확인하는 E2E 테스트가 통과한다.
  - [ ] 로그인/비로그인 상태에 따라 헤더 UI가 달라지는지 확인하는 컴포넌트 테스트가 통과한다.
  - [ ] API 응답이 비어 있을 때(추천 매물 없음) 빈 상태 UI가 표시되는지 확인하는 테스트가 통과한다.

---

### Task 2.2: 매물 목록/검색 화면

- **담당자:** B
- **의존성:** ⛓️ 선행: Task 1.4 (REST 전환)
- **Subtask:**
  - [ ] 2.2.1 `GET /api/rentouts` 검색 파라미터 매핑표 작성 (`Info, PriceBegin/End, roomAreaStart/End, roomAgeStart/End, isFloor, renovationint, roomAddress, phone, rgName, dateStart, finalTime, page, size`)
  - [ ] 2.2.2 Vue3 검색 폼 컴포넌트 개발 (필터/정렬/페이지네이션)
  - [ ] 2.2.3 매물 목록 카드/리스트 컴포넌트 개발
  - [ ] 2.2.4 PageHelper `PageInfo` → 표준 `Page` 연동 (무한스크롤 또는 페이지 번호)
  - [ ] 2.2.5 URL 쿼리스트링 ↔ Vue 상태 동기화 (`vue-router` query)
- **통과 기준:**
  - [ ] 검색 폼의 각 파라미터가 API 요청 쿼리스트링으로 정확히 전송되는지 확인하는 단위 테스트가 통과한다.
  - [ ] 페이지네이션이 `page/size` 파라미터로 동작하며, 총 페이지 수(`pages`)가 정확히 표시되는지 확인하는 테스트가 통과한다.
  - [ ] 검색 결과 0건 시 빈 상태 UI가 표시되고, 필터 초기화 버튼이 동작하는지 확인하는 컴포넌트 테스트가 통과한다.

---

### Task 2.3: 매물 상세 화면

- **담당자:** A
- **의존성:** ⛓️ 선행: Task 2.2 (매물 목록에서 상세 진입)
- **Subtask:**
  - [ ] 2.3.1 `GET /api/rentouts/{id}` API 구현 (상세 + likes + newPush 포함)
  - [ ] 2.3.2 Vue3 `RoomDetailPage.vue` 개발 (매물 정보, 사진 갤러리, 지도)
  - [ ] 2.3.3 `Likes`(3건) 및 `newPush`(5건) 데이터 렌더링
  - [ ] 2.3.4 문의하기/예약 모달 연동 (`POST /api/messages`)
  - [ ] 2.3.5 404/오류 fallback 처리 (기존 `error` 뷰 대체)
- **통과 기준:**
  - [ ] 존재하는 매물 ID로 상세 페이지가 렌더링되고, likes/newPush 섹션이 표시되는지 확인하는 E2E 테스트가 통과한다.
  - [ ] 존재하지 않는 매물 ID 접근 시 404 페이지가 표시되는지 확인하는 테스트가 통과한다.
  - [ ] 문의하기 모달에서 메시지 전송 API가 호출되고 성공 응답을 처리하는지 확인하는 컴포넌트 테스트가 통과한다.

---

### Task 2.4: 구하기 목록/검색 화면

- **담당자:** B
- **의존성:** ⛓️ 선행: Task 1.4 (REST 전환)
- **Subtask:**
  - [ ] 2.4.1 `GET /api/rentgets` 검색 파라미터 매핑표 (`Info, phone, userName, roomAddress, rgName, minPriceBegin/End, maxPriceBegin/End, startLiveTime, endLiveTime, page, size`)
  - [ ] 2.4.2 Vue3 구하기 검색 폼 + 목록 컴포넌트 개발
  - [ ] 2.4.3 구하기 단건 모달 (`GET /api/rentgets/{id}`)
  - [ ] 2.4.4 페이지네이션 연동
  - [ ] 2.4.5 URL 쿼리스트링 동기화
- **통과 기준:**
  - [ ] 구하기 검색 폼의 파라미터가 API 쿼리스트링으로 정확히 매핑되는지 확인하는 단위 테스트가 통과한다.
  - [ ] 목록에서 항목 클릭 시 단건 모달이 열리고, `GET /api/rentgets/{id}` 응답이 렌더링되는지 확인하는 컴포넌트 테스트가 통과한다.
  - [ ] 페이지네이션이 정상 동작하고, 검색 결과 0건 시 빈 상태가 표시되는지 확인하는 테스트가 통과한다.

---

### Task 2.5: 지도 검색 화면

- **담당자:** A
- **의존성:** ⛓️ 선행: Task 2.2 (매물 목록 API 재사용)
- **Subtask:**
  - [ ] 2.5.1 `GET /api/rentouts?bbox=...` 좌표 기반 API 구현/검증
  - [ ] 2.5.2 지도 위젯(Vue3 + Leaflet/Google Maps) 연동
  - [ ] 2.5.3 지도 마커 ↔ 매물 카드 연동 (클릭 시 상세/목록)
  - [ ] 2.5.4 기존 `roomMap.jsp`의 `data-url` AJAX 로직 → Vue3 전환
  - [ ] 2.5.5 지도 영역 변경 시 API 재호출 (debounce)
- **통과 기준:**
  - [ ] 지도에서 영역을 드래그/줌하면 `bbox` 파라미터로 API가 재호출되는지 확인하는 테스트가 통과한다.
  - [ ] 마커 클릭 시 해당 매물 상세 정보(또는 모달)가 표시되는지 확인하는 컴포넌트 테스트가 통과한다.
  - [ ] API 응답이 비어 있을 때 지도에 마커가 표시되지 않고 안내 문구가 뜨는지 확인하는 테스트가 통과한다.

---

### Task 2.6: 정적 페이지 이관 (계약서/임대안내/통계)

- **담당자:** B
- **의존성:** ⛓️ 선행: Task 1.3 (Vue3 스캐폴딩)
- **Subtask:**
  - [ ] 2.6.1 계약서 페이지(`room_hetong.jsp`) → Vue3 정적 라우트 전환
  - [ ] 2.6.2 임대 안내 페이지(`questions.jsp`) → Vue3 정적 라우트 전환
  - [ ] 2.6.3 통계/차트 페이지(`room_Echart.jsp`) → `GET /api/stats/rentouts-by-month` + ECharts Vue3 연동
  - [ ] 2.6.4 정적 페이지 SEO/메타태그 설정
  - [ ] 2.6.5 기존 JSP 정적 내용 → Vue3 템플릿 마이그레이션
- **통과 기준:**
  - [ ] `/contract`, `/questions` 라우트에서 정적 콘텐츠가 렌더링되는지 확인하는 E2E 테스트가 통과한다.
  - [ ] `/stats` 라우트에서 `GET /api/stats/rentouts-by-month` 응답으로 ECharts 차트가 렌더링되는지 확인하는 테스트가 통과한다.
  - [ ] API 응답 실패 시 차트 영역에 오류/재시도 UI가 표시되는지 확인하는 테스트가 통과한다.

---

## Phase 3: 인증/회원 (Auth & Membership)

**목표:** 회원가입, 로그인, 비밀번호 변경, 개인정보 수정을 Vue3 + REST로 전환.
**의존성:** Phase 1(인증 전략), Phase 2(기초 화면) 완료 필요.

---

### Task 3.1: 회원가입 화면

- **담당자:** A
- **의존성:** ⛓️ 선행: Task 1.1 (인증 전략), Task 1.3 (Vue3)
- **Subtask:**
  - [ ] 3.1.1 `GET /api/auth/check-username` / `GET /api/auth/check-phone` API 구현/검증
  - [ ] 3.1.2 `POST /api/auth/sms` SMS 인증 API 연동
  - [ ] 3.1.3 `POST /api/auth/register` 회원가입 API 구현/검증
  - [ ] 3.1.4 Vue3 `RegisterPage.vue` 폼 개발 (유효성 검사, SMS 인증 코드 입력)
  - [ ] 3.1.5 기존 `register.jsp`의 `checkUsername/checkPhone/sendMessage/reg` 로직 전환
- **통과 기준:**
  - [ ] 중복 사용자명/전화번호 입력 시 API가 중복 여부를 반환하고, 폼에 오류가 표시되는지 확인하는 컴포넌트 테스트가 통과한다.
  - [ ] SMS 인증 코드 입력 → 검증 → 회원가입 완료 플로우가 E2E 테스트로 통과한다.
  - [ ] 회원가입 성공 시 자동 로그인 또는 로그인 페이지로 리다이렉트되는지 확인하는 테스트가 통과한다.

---

### Task 3.2: 로그인 화면 (신규 개발)

- **담당자:** B
- **의존성:** ⛓️ 선행: Task 1.1 (인증 전략), Task 1.3 (Vue3)
- **Subtask:**
  - [ ] 3.2.1 `POST /api/auth/login` API 구현/검증 (기존 `POST /user/login` 세션 기반)
  - [ ] 3.2.2 `POST /api/auth/logout` API 구현/검증
  - [ ] 3.2.3 `GET /api/auth/me` API 구현/검증 (현재 로그인 사용자 조회)
  - [ ] 3.2.4 Vue3 `LoginPage.vue` 개발 (아이디/비밀번호, remember me)
  - [ ] 3.2.5 로그인 실패/계정 비활성화 상태 처리
- **통과 기준:**
  - [ ] 올바른 자격 증명 입력 시 로그인 성공 후 보호 라우트로 이동하는 E2E 테스트가 통과한다.
  - [ ] 잘못된 자격 증명 입력 시 오류 메시지가 표시되고, 재시도 가능한지 확인하는 컴포넌트 테스트가 통과한다.
  - [ ] 비활성화 계정(`jihuoUser` 미완료)으로 로그인 시도 시 적절한 오류가 표시되는지 확인하는 테스트가 통과한다.

---

### Task 3.3: 비밀번호 변경 플로우

- **담당자:** A
- **의존성:** ⛓️ 선행: Task 3.2 (로그인 상태 필요)
- **Subtask:**
  - [ ] 3.3.1 `POST /api/auth/sms` + `POST /api/auth/password/verify-code` API 연동 (1단계)
  - [ ] 3.3.2 `PUT /api/users/{id}/password` API 구현/검증 (2단계)
  - [ ] 3.3.3 Vue3 비밀번호 변경 1단계 화면 (SMS 인증)
  - [ ] 3.3.4 Vue3 비밀번호 변경 2단계 화면 (새 비밀번호 입력)
  - [ ] 3.3.5 성공/실패 결과 화면 (`password-verify-success/false.jsp` 대체)
- **통과 기준:**
  - [ ] SMS 인증 코드 검증 → 새 비밀번호 설정 → 성공 화면 표시 플로우가 E2E 테스트로 통과한다.
  - [ ] 인증 코드 불일치 시 실패 화면이 표시되고, 재시도 가능한지 확인하는 테스트가 통과한다.
  - [ ] 비밀번호 변경 후 새 비밀번호로 로그인 가능한지 확인하는 통합 테스트가 통과한다.

---

### Task 3.4: 개인정보 수정 / 계정 설정

- **담당자:** B
- **의존성:** ⛓️ 선행: Task 3.2 (로그인 상태 필요)
- **Subtask:**
  - [ ] 3.4.1 `PUT /api/users/{id}` API 구현/검증
  - [ ] 3.4.2 `POST /api/files/avatar` (multipart) API 구현/검증
  - [ ] 3.4.3 Vue3 `ProfilePage.vue` 개발 (개인정보 폼, 아바타 업로드)
  - [ ] 3.4.4 `safe.jsp` → Vue3 라우터 링크 전환 (계정 설정 → 비밀번호 변경 등)
  - [ ] 3.4.5 기존 `updateUserInfo` / `uploadHardIcon` 로직 전환
- **통과 기준:**
  - [ ] 개인정보 수정 폼에서 변경 사항이 `PUT /api/users/{id}`로 전송되고, 성공 응답 후 화면이 갱신되는지 확인하는 컴포넌트 테스트가 통과한다.
  - [ ] 아바타 이미지 업로드가 `multipart/form-data`로 전송되고, 업로드된 이미지가 `/uploads/**`에서 서빙되는지 확인하는 통합 테스트가 통과한다.
  - [ ] `/safe` 라우트에서 비밀번호 변경 등 관련 링크로 이동 가능한지 확인하는 라우터 테스트가 통과한다.

---

## Phase 4: 마이페이지 (My Page)

**목표:** 마이센터(내 매물), 내 구하기, 내 메시지함, 임대인 신청을 Vue3 + REST로 전환.
**의존성:** Phase 3(인증/회원) 완료 필요.

---

### Task 4.1: 마이센터(내 매물 관리)

- **담당자:** A
- **의존성:** ⛓️ 선행: Task 3.2 (로그인), Task 2.2 (매물 API 재사용)
- **Subtask:**
  - [ ] 4.1.1 `GET /api/users/{id}/rentouts` API 구현/검증
  - [ ] 4.1.2 `DELETE /api/rentouts/{id}` API 구현/검증
  - [ ] 4.1.3 Vue3 `MyRentoutsPage.vue` 개발 (내 매물 목록, 삭제, 상태 관리)
  - [ ] 4.1.4 매물 등록 폼(`pushRent`/`pushRoom` 누락 화면) 신규 개발
  - [ ] 4.1.5 매물 등록 성공 화면(`pushRoomSuccess` 누락) 신규 개발
- **통과 기준:**
  - [ ] 로그인한 사용자의 내 매물 목록이 `GET /api/users/{id}/rentouts`로 렌더링되는지 확인하는 E2E 테스트가 통과한다.
  - [ ] 매물 삭제 시 확인 모달 → `DELETE /api/rentouts/{id}` → 목록 갱신 플로우가 테스트로 통과한다.
  - [ ] 매물 등록 폼에서 `POST /api/rentouts`(multipart)로 등록 성공 후 성공 화면이 표시되는지 확인하는 E2E 테스트가 통과한다.

---

### Task 4.2: 내 구하기 관리

- **담당자:** B
- **의존성:** ⛓️ 선행: Task 3.2 (로그인), Task 2.4 (구하기 API 재사용)
- **Subtask:**
  - [ ] 4.2.1 `GET /api/users/{id}/rentgets` API 구현/검증
  - [ ] 4.2.2 `DELETE /api/rentgets/{id}` API 구현/검증
  - [ ] 4.2.3 Vue3 `MyRentgetsPage.vue` 개발 (내 구하기 목록, 삭제)
  - [ ] 4.2.4 구하기 등록 폼(`push_message` 누락 화면) 신규 개발
  - [ ] 4.2.5 구하기 중복 검증(`POST /api/rentgets/check-duplicate`) 연동
- **통과 기준:**
  - [ ] 내 구하기 목록이 API 응답 기반으로 렌더링되고, 삭제 시 목록에서 제거되는지 확인하는 E2E 테스트가 통과한다.
  - [ ] 구하기 등록 시 중복 검증 API가 호출되고, 중복 시 오류가 표시되는지 확인하는 컴포넌트 테스트가 통과한다.
  - [ ] 구하기 등록 성공 후 내 구하기 목록에 새 항목이 추가되는지 확인하는 E2E 테스트가 통과한다.

---

### Task 4.3: 내 메시지함

- **담당자:** A
- **의존성:** ⛓️ 선행: Task 3.2 (로그인)
- **Subtask:**
  - [ ] 4.3.1 `GET /api/users/{id}/messages` API 구현/검증
  - [ ] 4.3.2 `DELETE /api/messages/{id}` API 구현/검증
  - [ ] 4.3.3 `POST /api/messages` (문의/메시지 작성) API 구현/검증
  - [ ] 4.3.4 Vue3 `MyMessagesPage.vue` 개발 (메시지 목록, 삭제, 작성)
  - [ ] 4.3.5 `MessageController.findMyMessage` 버그(사용자 목록 반환) 정리 및 API 재설계
- **통과 기준:**
  - [ ] 내 메시지함에서 메시지 목록이 렌더링되고, 삭제 시 목록에서 제거되는지 확인하는 E2E 테스트가 통과한다.
  - [ ] 메시지 작성 폼에서 `POST /api/messages`로 전송 성공 후 목록에 새 메시지가 추가되는지 확인하는 테스트가 통과한다.
  - [ ] `findMyMessage` 버그가 수정되어, 사용자 목록이 아닌 메시지 목록이 반환되는지 확인하는 통합 테스트가 통과한다.

---

### Task 4.4: 임대인 신청

- **담당자:** B
- **의존성:** ⛓️ 선행: Task 3.2 (로그인)
- **Subtask:**
  - [ ] 4.4.1 `POST /api/owners/apply` (multipart) API 구현/검증
  - [ ] 4.4.2 `GET /api/owners/{id}` API 구현/검증
  - [ ] 4.4.3 Vue3 임대인 신청 폼(`request_ownerInfo.jsp` 대체) 개발
  - [ ] 4.4.4 신청 완료 화면(`requestSuccess.jsp` 대체) 개발
  - [ ] 4.4.5 임대인 정보 조회 화면(`ownerInfo` 누락) 신규 개발
- **통과 기준:**
  - [ ] 임대인 신청 폼에서 `POST /api/owners/apply`(multipart)로 신청 성공 후 완료 화면이 표시되는지 확인하는 E2E 테스트가 통과한다.
  - [ ] 필수 파일(부동산 서류 등) 미첨부 시 폼 유효성 오류가 표시되는지 확인하는 컴포넌트 테스트가 통과한다.
  - [ ] 임대인 정보 조회 화면에서 `GET /api/owners/{id}` 응답이 렌더링되는지 확인하는 테스트가 통과한다.

---

## Phase 5: 관리자 화면 신규 개발 (Admin — Missing Views)

**목표:** JSP가 누락된 관리자 CRUD 화면을 신규 Vue 페이지 + REST API로 개발.
**의존성:** Phase 1~4 완료 필요. 관리자 권한 가드(Task 1.5) 필수.

---

### Task 5.1: 사용자 관리

- **담당자:** A
- **의존성:** ⛓️ 선행: Task 1.5 (관리자 권한 가드), Task 1.4 (REST 전환)
- **Subtask:**
  - [ ] 5.1.1 `GET /api/admin/users` API 구현/검증 (기존 `GET /user/findAllUser`)
  - [ ] 5.1.2 `GET /api/users/{id}` / `PUT /api/users/{id}` API 구현/검증
  - [ ] 5.1.3 `PATCH /api/users/{id}/status` (활성화/비활성화) API 구현/검증
  - [ ] 5.1.4 `DELETE /api/users/{id}` API 구현/검증
  - [ ] 5.1.5 Vue3 `AdminUsersPage.vue` 개발 (목록, 검색, 수정, 삭제, 활성화)
  - [ ] 5.1.6 기존 `Test.jsp` → 정식 관리자 화면으로 전환
- **통과 기준:**
  - [ ] 관리자 권한으로 `/admin/users` 접근 시 사용자 목록이 렌더링되는지 확인하는 E2E 테스트가 통과한다.
  - [ ] 비관리자 사용자가 `/admin/users` 접근 시 403 또는 접근 거부 UI가 표시되는지 확인하는 테스트가 통과한다.
  - [ ] 사용자 수정/삭제/활성화 토글이 API 호출 후 목록에 반영되는지 확인하는 컴포넌트 테스트가 통과한다.

---

### Task 5.2: 매물 관리

- **담당자:** B
- **의존성:** ⛓️ 선행: Task 1.5 (관리자 권한 가드), Task 1.4 (REST 전환)
- **Subtask:**
  - [ ] 5.2.1 `GET /api/admin/rentouts` API 구현/검증 (기존 `GET /rentout/findAllRentOut`)
  - [ ] 5.2.2 `PUT /api/rentouts/{id}` / `PATCH /api/rentouts/{id}/status` API 구현/검증
  - [ ] 5.2.3 `DELETE /api/rentouts/{id}` API 구현/검증
  - [ ] 5.2.4 `GET /api/rentouts/{id}` (관리자 상세) API 구현/검증
  - [ ] 5.2.5 Vue3 `AdminRentoutsPage.vue` 개발 (목록, 수정, 삭제, 활성화)
- **통과 기준:**
  - [ ] 관리자 권한으로 `/admin/rentouts` 접근 시 매물 목록이 렌더링되는지 확인하는 E2E 테스트가 통과한다.
  - [ ] 매물 수정 폼에서 `PUT /api/rentouts/{id}`로 변경 저장 후 목록에 반영되는지 확인하는 테스트가 통과한다.
  - [ ] 매물 삭제/활성화 토글이 API 호출 후 UI에 반영되는지 확인하는 컴포넌트 테스트가 통과한다.

---

### Task 5.3: 구하기 관리

- **담당자:** A
- **의존성:** ⛓️ 선행: Task 1.5 (관리자 권한 가드), Task 1.4 (REST 전환)
- **Subtask:**
  - [ ] 5.3.1 `GET /api/admin/rentgets` API 구현/검증 (기존 `GET /rentget/findAllRentget`)
  - [ ] 5.3.2 `PUT /api/rentgets/{id}` / `PATCH /api/rentgets/{id}/status` API 구현/검증
  - [ ] 5.3.3 `DELETE /api/rentgets/{id}` API 구현/검증
  - [ ] 5.3.4 `GET /api/rentgets/{id}` (관리자 상세) API 구현/검증
  - [ ] 5.3.5 Vue3 `AdminRentgetsPage.vue` 개발 (목록, 수정, 삭제, 활성화)
- **통과 기준:**
  - [ ] 관리자 권한으로 `/admin/rentgets` 접근 시 구하기 목록이 렌더링되는지 확인하는 E2E 테스트가 통과한다.
  - [ ] 구하기 수정/삭제/활성화 토글이 API 호출 후 목록에 반영되는지 확인하는 컴포넌트 테스트가 통과한다.
  - [ ] 비관리자 접근 시 403이 반환되는지 확인하는 통합 테스트가 통과한다.

---

### Task 5.4: 메시지 관리

- **담당자:** B
- **의존성:** ⛓️ 선행: Task 1.5 (관리자 권한 가드), Task 1.4 (REST 전환)
- **Subtask:**
  - [ ] 5.4.1 `GET /api/admin/messages` API 구현/검증 (기존 `GET /message/findAllMessage`)
  - [ ] 5.4.2 `PUT /api/messages/{id}` / `DELETE /api/messages/{id}` API 구현/검증
  - [ ] 5.4.3 `POST /api/messages` (관리자 메시지 작성) API 구현/검증
  - [ ] 5.4.4 `GET /api/messages/{id}` (관리자 상세) API 구현/검증
  - [ ] 5.4.5 Vue3 `AdminMessagesPage.vue` 개발 (목록, 수정, 삭제, 작성)
- **통과 기준:**
  - [ ] 관리자 권한으로 `/admin/messages` 접근 시 메시지 목록이 렌더링되는지 확인하는 E2E 테스트가 통과한다.
  - [ ] 메시지 수정/삭제/작성이 API 호출 후 목록에 반영되는지 확인하는 컴포넌트 테스트가 통과한다.
  - [ ] 비관리자 접근 시 403이 반환되는지 확인하는 통합 테스트가 통과한다.

---

### Task 5.5: 임대인 신청 관리

- **담당자:** A
- **의존성:** ⛓️ 선행: Task 1.5 (관리자 권한 가드), Task 1.4 (REST 전환)
- **Subtask:**
  - [ ] 5.5.1 `GET /api/admin/owner-applications` API 구현/검증 (기존 `GET /owner/findAllOwner`)
  - [ ] 5.5.2 `PUT /api/owner-applications/{id}` API 구현/검증
  - [ ] 5.5.3 `POST /api/owner-applications/{id}/approve` API 구현/검증
  - [ ] 5.5.4 `POST /api/owner-applications/{id}/reject` API 구현/검증
  - [ ] 5.5.5 `GET /api/owner-applications/{id}` (관리자 상세) API 구현/검증
  - [ ] 5.5.6 Vue3 `AdminOwnerApplicationsPage.vue` 개발 (목록, 승인/거절, 수정)
- **통과 기준:**
  - [ ] 관리자 권한으로 `/admin/owner-applications` 접근 시 신청 목록이 렌더링되는지 확인하는 E2E 테스트가 통과한다.
  - [ ] 승인/거절 버튼 클릭 시 해당 API가 호출되고, 목록에서 상태가 변경되는지 확인하는 컴포넌트 테스트가 통과한다.
  - [ ] 비관리자 접근 시 403이 반환되는지 확인하는 통합 테스트가 통과한다.

---

## 병렬 작업 요약표

| Phase | A 담당 Task | B 담당 Task | 병렬 가능 여부 |
|-------|------------|------------|---------------|
| 1 | 1.1, 1.3, 1.5, 1.6 | 1.2, 1.4 | 1.1↔1.2 병렬, 1.3↔1.4 병렬, 1.5는 1.1 선행, 1.6은 1.3 선행(백엔드 수정은 독립) |
| 2 | 2.1, 2.3, 2.5 | 2.2, 2.4, 2.6 | 2.1↔2.2 병렬, 2.3↔2.4 병렬, 2.5↔2.6 병렬 |
| 3 | 3.1, 3.3 | 3.2, 3.4 | 3.1↔3.2 병렬, 3.3↔3.4 병렬 |
| 4 | 4.1, 4.3 | 4.2, 4.4 | 4.1↔4.2 병렬, 4.3↔4.4 병렬 |
| 5 | 5.1, 5.3, 5.5 | 5.2, 5.4 | 5.1↔5.2 병렬, 5.3↔5.4 병렬, 5.5는 A 단독 |

---

## Task 상태 관리

각 Task 폴더에는 다음 파일이 존재합니다:

| 파일 | 용도 | 생성 시점 |
|------|------|-----------|
| `사전조사.md` | Task 착수 전 조사/분석 내용 | 초기 생성 (빈 파일) → 작업 시 작성 |
| `진행상황.md` | 작업 진행 중 현황 기록 (중간 체크포인트) | 작업 시작 시 생성 |
| `작업결과.md` | Task 완료 시 결과물 및 통과 기준 검증 기록 | 작업 완료 시 생성 |

### 상태 값 정의

| 상태 | 의미 |
|------|------|
| `NOT_STARTED` | 착수 전 |
| `IN_PROGRESS` | 작업 중 |
| `BLOCKED` | 선행 Task 미완료로 대기 |
| `REVIEW` | 작업 완료, 통과 기준 검증 중 |
| `DONE` | 통과 기준 모두 충족, 완료 |

---

## 폴더 구조

```
docs/progress/
├── PROGRESS.md          ← 본 문서
├── phase1/
│   ├── task1.1/
│   │   ├── 사전조사.md
│   │   ├── 진행상황.md
│   │   └── 작업결과.md
│   ├── task1.2/
│   │   ├── 사전조사.md
│   │   ├── 진행상황.md
│   │   └── 작업결과.md
│   ├── task1.3/
│   │   ├── 사전조사.md
│   │   ├── 진행상황.md
│   │   └── 작업결과.md
│   ├── task1.4/
│   │   ├── 사전조사.md
│   │   ├── 진행상황.md
│   │   └── 작업결과.md
│   ├── task1.5/
│   │   ├── 사전조사.md
│   │   ├── 진행상황.md
│   │   └── 작업결과.md
│   └── task1.6/
│       ├── 사전조사.md
│       ├── 진행상황.md
│       └── 작업결과.md
├── phase2/
│   ├── task2.1/ ... task2.6/
│   │   ├── 사전조사.md
│   │   ├── 진행상황.md
│   │   └── 작업결과.md
├── phase3/
│   ├── task3.1/ ... task3.4/
│   │   ├── 사전조사.md
│   │   ├── 진행상황.md
│   │   └── 작업결과.md
├── phase4/
│   ├── task4.1/ ... task4.4/
│   │   ├── 사전조사.md
│   │   ├── 진행상황.md
│   │   └── 작업결과.md
└── phase5/
    ├── task5.1/ ... task5.5/
        ├── 사전조사.md
        ├── 진행상황.md
        └── 작업결과.md
```

---

## 변경 이력

| 날짜 | 변경 내용 |
|------|-----------|
| 2026-12-26 | 초기 문서 생성 |
| 2026-12-27 | Task 1.6 추가 (정적 내비게이션 라우팅 수정), Task 1.7 추가 (JSP 공통 레이아웃 누락 파일 복구), Task 1.8 추가 (누락 JSP 뷰 파일 복구 및 정적 경로 라우팅 최종 점검) |
| 2026-12-27 | header.jsp, footer.jsp, asForlianjia.jsp 신규 생성. request_ownerInfo.jsp에 GNB include 추가. questions.jsp target="_blank" 제거. 9999 포트 배포 확인. |
