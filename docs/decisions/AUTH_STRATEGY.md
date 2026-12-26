# AUTH_STRATEGY.md — 인증 전략 결정

> 상태: **DECIDED** · 결정일: 2026-12-26 · 담당: Task 1.1
> 관련: [PROGRESS.md](../progress/PROGRESS.md), [API_SPEC.md](../API_SPEC.md), [ARCHITECTURE.md](../ARCHITECTURE.md)

---

## 1. 결정 요약

**세션 기반 인증 유지 (Server-side `HttpSession` + `JSESSIONID` 쿠키 + CORS `withCredentials`)** 로 확정한다.
JWT는 이번 마이그레이션에서 채택하지 않는다(단, 확장/외부 클라이언트 요구 발생 시 재검토 — 8장).

- **백엔드:** `LoginInterceptor`를 `@Configuration(WebMvcConfigurer)`으로 등록, 미인증 요청 시 **401 JSON** 반환(기존 302 리다이렉트 폐기).
- **프론트(Vue3):** axios `withCredentials: true`, CORS `allowCredentials(true)` + **명시 origin**.
- **세션/로그인/로그아웃:** 기존 `HttpSession`(`session.setAttribute("user", TUser)`, `session.invalidate()`, timeout 86400)을 그대로 재사용.

---

## 2. 배경 / 현황

- **기존 인증:** 로그인 성공 시 `session.setAttribute("user", TUser)`.
  - 쓰기: `UserController.login/updateUserInfo/updatePwd2`, `UploadController.uploadHardIcon`
  - 읽기: `LoginInterceptor`, `OwnerController.addRequestOwner`, `UploadController.uploadHardIcon`
  - 로그아웃: `GET /user/logout` → `session.invalidate()`
- `LoginInterceptor`는 **미등록**(WebMvcConfigurer 없음), 미인증 시 302 리다이렉트 → SPA엔 401 필요.
- CORS 설정 없음. Spring Security 미도입. Java 8 / Spring Boot 2.1.7.
- Vue3 SPA는 별도 origin(Vite dev server 예: `http://localhost:5173`).

---

## 3. 옵션 비교 (1.1.2)

| 비교 항목 | 세션 유지 (Session Cookie) | JWT (Stateless Token) |
|-----------|---------------------------|------------------------|
| 저장/전송 | 서버 세션 + `JSESSIONID` 쿠키(자동 전송) | 클라이언트 저장(localStorage/httpOnly 쿠키) + `Authorization: Bearer` 헤더 |
| 상태 | 유상태(서버 세션 저장) | 무상태 |
| 확장성(다중 서버) | 세션 공유(스티키/Redis) 필요 | 서버 간 공유 불필요(토큰 자체 검증) |
| 보안(XSS) | httpOnly 쿠키 → XSS로 토큰 탈취 어려움 | localStorage 저장 시 XSS 취약 / httpOnly 쿠키면 완화 |
| CSRF | 쿠키 자동 전송 → CSRF 대비 필요(SameSite) | 헤더 방식이면 CSRF 영향 작음 |
| 만료/로그아웃 | `session.invalidate()`로 즉시 무효화 | 만료는 exp로 제어, 즉시 로그아웃은 블랙리스트/짧은 exp 필요 |
| SPA 적합성 | 적합(CORS `withCredentials` + dev proxy) | 적합(표준적 SPA 패턴) |
| 현재 코드 마이그레이션 비용 | **낮음**(기존 session 코드 재사용, 인터셉터 등록+CORS만) | **높음**(토큰 발급/파싱/필터/저장/만료·리프레시, session 사용처 전부 교체) |
| 외부/모바일 클라이언트 | 쿠키 기반 → 다소 불편 | 적합(토큰 헤더) |
| 의존성/구현 | 추가 라이브러리 불필요 | JWT 라이브러리 + 필터 직접 구현(Spring Security 미도입) |
| 요구 적합성(현 프로젝트) | 단일 모놀리식·소규모 팀 → 충분 | 무상태 이점의 실익 적음 |

---

## 4. 결정 및 근거 (3건 이상)

**결정: 세션 기반 인증 유지.**

1. **기존 코드 재사용으로 변경 비용 최소** — `session.setAttribute/getAttribute("user")`, `session.invalidate()`(로그아웃), `session.timeout=86400` 설정이 이미 동작한다. JWT로 가면 로그인 응답 토큰 발급, 필터/인터셉터 토큰 파싱, 토큰 저장소, 만료/리프레시, 로그아웃 무효화까지 새로 구현해야 한다.
2. **구현 리스크/공수** — Spring Security 미도입 + Java 8 / Spring Boot 2.1.7 제약에서 JWT는 라이브러리 호환성 확인과 커스텀 필터 구현이 필요하다. 세션 유지는 `WebMvcConfigurer` 등록 + CORS(`withCredentials`) + 401 처리로 소규모 변경으로 끝난다.
3. **요구사항 부합** — 단일 모놀리식 백엔드, 2인 소규모 팀, 수평 확장/다중 서버/모바일·외부 API 클라이언트 요구가 없다. JWT 최대 장점(무상태)의 실익이 이 프로젝트에서는 작다.
4. **보안 특성** — `JSESSIONID`는 httpOnly 쿠키(기본)라 localStorage 토큰보다 XSS 노출이 적고, `SameSite` 속성으로 CSRF를 완화할 수 있다.
5. (보조) **개발 편의** — Vite dev proxy로 same-origin 구성 시 CORS 복잡도를 최소화할 수 있다.

---

## 5. 영향 범위

| 영역 | 영향 |
|------|------|
| 백엔드 인증 | `LoginInterceptor` 401 응답으로 변경, `WebMvcConfig` 신설(인터셉터 등록 + CORS + 인증 제외 경로) |
| 컨트롤러 | `session.getAttribute("user")` 사용처 **유지**(변경 최소) |
| 응답 형식 | 미인증 시 401 — Task 1.2 표준 래퍼와 정합 |
| 프론트 | axios `withCredentials: true`(Task 1.3/1.1.5), 라우터 가드(Phase 4) |
| 인증 제외 경로 | `/main/toIndex`, `/main/toShowReg`, `/main/toShowLogin`, `/user/login`, `/user/reg`, `/user/checkUsername`, `/user/checkPhone`, `/user/sendMessage`, `/upload/**`, `/count/**`, 정적 리소스 |

---

## 6. 후속 작업

- **1.1.4** `LoginInterceptor` 등록 + 302→401 전환 + 통합 테스트
- **1.1.5** CORS(`allowCredentials` + 명시 origin) + axios `withCredentials` 정책
- **Phase 2** 인증 필터/공통 인프라(인증 제외 경로, 예외 처리)
- **Phase 4** axios 인터셉터 + 라우터 가드
- (별도) CSRF: `SameSite=Lax/Strict` 적용, 민감 요청 토큰 검토

---

## 7. 리스크 / 완화

- **CORS + credentials:** `allowCredentials(true)`에서는 `allowedOrigins("*")` 불가 → 명시 origin 또는 dev proxy 사용.
- **세션 확장성:** 단일 인스턴스에선 문제 없음. 다중 서버 확장 시 세션 공유(Redis) 또는 JWT 재검토.
- **CSRF:** 쿠키 자동 전송 특성 → `SameSite` + 민감 요청 보호 검토.
- **401 형식 정합:** Task 1.2(응답 래퍼) 확정 전까지 `ResponseResult` 호환/최소 JSON으로 시작.

---

## 8. 재검토 트리거 (JWT 전환 고려 시점)

- 다중 서버/수평 확장 또는 세션 공유(Redis)가 필요해질 때
- 모바일 앱/외부 API 클라이언트에 API를 공개할 때
- 무상태·토큰 기반 인증이 명시적 요구사항이 될 때
