# MIGRATION_PLAN.md — JSP → Vue3 전환 조사/계획

JSP 기반 화면을 **Vue3 SPA**로, 서버 렌더링/AJAX 호출을 **REST API**로 전환하기 위한 조사 결과와 계획입니다.

> 관련 문서: 시스템 구조는 [ARCHITECTURE.md](./ARCHITECTURE.md), 상세 API 스펙은 [API_SPEC.md](./API_SPEC.md), 작업 규약은 [AGENTS.md](./AGENTS.md).

---

## 1. 목표 / 범위

- **목표:** 모든 JSP 화면을 Vue3 페이지로, 모든 백엔드 호출을 REST API로 전환.
- **범위:** 공개(매물/구하기/안내) · 인증/회원 · 마이페이지 · 관리자 화면.
- **핵심 과제:**
  1. 서버 사이드 렌더링(JSTL `Model`) → JSON API + Vue 상태로 전환
  2. ~~세션 인증 → 토큰(JWT) 또는 세션쿠키 유지 전략 결정~~ → **세션 유지로 확정** ([AUTH_STRATEGY.md](./decisions/AUTH_STRATEGY.md))
  3. 응답 형식 3종 혼재(`ResponseResult` / `PageInfo` / 엔티티) → 표준화
  4. 누락된 JSP 화면(관리자/등록) 신규 개발

---

## 2. 마이그레이션 관점의 현재 구조 요약

- **렌더링:** 대부분 서버 사이드 JSP 렌더링. 일부만 `$.ajax/$.post`로 JSON 수신.
- **인증:** 세션 기반(`session.getAttribute("user")`). **세션 유지로 확정**([AUTH_STRATEGY.md](./decisions/AUTH_STRATEGY.md)) → SPA는 `axios withCredentials` + CORS(`allowCredentials`)로 세션 쿠키 사용.
- **응답 혼재:** ① 뷰 이름 반환 ② `@ResponseBody ResponseResult{state,message}` ③ `@ResponseBody` 엔티티/`PageInfo`.
- **페이징:** PageHelper `PageInfo` (`list`, `pageNum`, `pageSize`, `total`, `pages` ...).
- **파일 업로드:** `MultipartFile` + 로컬 `webapp/upload/` 저장 + `UUID.jpg`.
- **HTTP 메서드 미구분:** 컨트롤러가 모두 `@RequestMapping` (GET/POST 구분 없음).
- **인증 인터셉터:** `LoginInterceptor`는 미등록(실동작 안 함) → 인증 가드 새로 설계 필요.

---

## 3. 화면(JSP) 인벤토리

### 3-A. 실제 존재하는 JSP (22개)

| # | JSP 파일 | 화면 | 반환 경로 |
|---|----------|------|-----------|
| 1 | `webapp/index.jsp` | 홈(메인) | `GET /main/toIndex` |
| 2 | `view/room.jsp` | 매물 목록/검색(我要租房) | `GET /rentout/findRentOut` |
| 3 | `view/roomInfo.jsp` | 매물 상세 | `GET /rentout/findRoomById/{rgId}` |
| 4 | `view/rentGetInfo.jsp` | 구하기 목록/검색(求租列表) | `GET /rentget/findRentget` |
| 5 | `view/roomMap.jsp` | 지도 검색 | `GET /main/toShowMap` |
| 6 | `view/room_hetong.jsp` | 계약서/계약 템플릿(정적) | `GET /main/toShowHT` |
| 7 | `view/questions.jsp` | 임대 안내(정적) | `GET /main/toShowQuestions` |
| 8 | `view/room_Echart.jsp` | 데이터 통계(차트) | `GET /main/toShowEchart` |
| 9 | `view/register.jsp` | 회원가입 | `GET /main/toShowReg` |
| 10 | `view/password-verify.jsp` | 비밀번호 변경 1단계(SMS) | `GET /main/toShowPwdVerify` |
| 11 | `view/password-verify-next.jsp` | 비밀번호 변경 2단계 | `GET /main/toShowPwdVerifyNext` |
| 12 | `view/password-verify-success.jsp` | 변경 성공(정적) | `GET /main/toShowPwdVerifySuccess` |
| 13 | `view/password-verify-false.jsp` | 변경 실패(정적) | `GET /main/toShowPwdVerifyFalse` |
| 14 | `view/profile.jsp` | 개인정보 수정 | `GET /main/toShowUserInfo` |
| 15 | `view/safe.jsp` | 계정 설정(링크만) | `GET /main/toShowSafe` |
| 16 | `view/ucenter.jsp` | 마이센터(내 매물) | `GET /userFind/toShowUserCenter/{userId}` |
| 17 | `view/userRentGet.jsp` | 내 구하기 | `GET /userFind/findId/{userId}` |
| 18 | `view/userMessage.jsp` | 내 메시지함 | `GET /userFind/findUserMessageById/{userId}` |
| 19 | `view/request_ownerInfo.jsp` | 임대인 신청 폼 | `GET /owner/pushRequestOwner` |
| 20 | `view/requestSuccess.jsp` | 임대인 신청 완료(정적) | `POST /owner/addRequestOwner` 성공 시 |
| 21 | `view/user_left.jsp` | 좌측 메뉴(공용 include 프래그먼트) | 여러 화면에서 `<jsp:include>` |
| 22 | `view/Test.jsp` | 관리자-사용자 관리(테스트 성격) | `GET /user/findAllUser` |

> ⚠️ `index.jsp`는 `webapp/` 루트에만 있고 `WEB-INF/view/`에는 없음(뷰 리졸버 prefix와 불일치).

### 3-B. 컨트롤러가 참조하지만 JSP가 없는 화면 (신규 개발 필요)

| 반환 뷰 이름 | 트리거 엔드포인트 | 용도 |
|--------------|-------------------|------|
| `login` | `GET /main/toShowLogin` | 로그인 화면 |
| `asForlianjia` | `GET /main/toShowAsFor` | 소개(关于恋家) |
| `push_message` | `GET /main/toShowPushMessage` | 메시지/문의 작성 |
| `pushRent` | `GET /main/toShowPushRent` | 매물 등록 폼 |
| `pushRoom` / `pushRoomSuccess` | `GET /rentout/pushRoom`, `POST /rentout/addRentOut` | 매물 등록 폼/성공 |
| `bill` | `GET /main/toShowBill` | 내 청구서 |
| `ownerInfo` | `GET /owner/findOwnerInfo` | 임대인 정보 |
| `list_user` | `GET /user/findAllUser`, `GET /message/findMyMessage` | 관리자-사용자 관리 |
| `list_rentOut` | `GET /rentout/findAllRentOut` | 관리자-매물 관리 |
| `list_rentGet` | `GET /rentget/findAllRentget` | 관리자-구하기 관리 |
| `list_message` | `GET /message/findAllMessage` | 관리자-메시지 관리 |
| `list_Owner` | `GET /owner/findAllOwner` | 관리자-임대인 신청 관리 |
| `error` | `GET /rentout/findRoomById/{rgId}` (fallback) | 오류 |

> 이 공개 저장소에는 **관리자 CRUD 화면과 매물/구하기/메시지 등록 화면 JSP가 대부분 빠져** 있어, Vue3 전환 시 **신규 페이지로 개발**해야 합니다.

---

## 4. 화면별 API 목록

### 4-A. 공개/조회 화면

| 화면 | 현재 호출 | 현재 데이터 | Vue3 REST 제안 |
|------|-----------|-------------|----------------|
| **홈(index)** | 서버 렌더링(`/main/toIndex`) | 추천 매물 `rooms` | `GET /api/rentouts?featured=true` + `GET /api/auth/me` |
| **매물 목록(room)** | `GET /rentout/findRentOut` | `pageRentoutInfo` (PageInfo\<TRentout\>) | `GET /api/rentouts` (query: `Info, PriceBegin, PriceEnd, roomAreaStart/End, roomAgeStart/End, isFloor, renovationint, roomAddress, phone, rgName, dateStart, finalTime, page, size`) |
| **매물 상세(roomInfo)** | `GET /rentout/findRoomById/{rgId}` | `rentOut`, `Likes`(3), `newPush`(5) | `GET /api/rentouts/{id}` (상세 + likes + newPush 포함) |
| **구하기 목록(rentGetInfo)** | `GET /rentget/findRentget`, `GET /rentget/findById/{id}` | `pageRentgetInfo`, 단건(모달) | `GET /api/rentgets` (query: `Info, phone, userName, roomAddress, rgName, minPriceBegin/End, maxPriceBegin/End, startLiveTime, endLiveTime, page, size`) / `GET /api/rentgets/{id}` |
| **지도 검색(roomMap)** | `data-url` 기반 AJAX(지도 위젯) + `findRentOut` | 지도/매물 | `GET /api/rentouts?bbox=...` (좌표 기반) |
| **계약서(room_hetong)** | 없음(정적) | - | 정적 페이지 |
| **임대 안내(questions)** | 없음(정적) | - | 정적 페이지 |
| **통계(room_Echart)** | `GET /count/findTime` | `TimeVO{name[], value[]}` | `GET /api/stats/rentouts-by-month` |

### 4-B. 인증/회원 화면

| 화면 | 현재 호출 | 데이터 | Vue3 REST 제안 |
|------|-----------|--------|----------------|
| **회원가입(register)** | `POST /user/checkUsername`, `POST /user/checkPhone`, `POST /user/sendMessage`, `POST /user/reg` | state/message | `GET /api/auth/check-username`, `GET /api/auth/check-phone`, `POST /api/auth/sms`, `POST /api/auth/register` |
| **로그인(login·누락)** | `POST /user/login`, `GET /user/logout` | session user | `POST /api/auth/login`, `POST /api/auth/logout`, `GET /api/auth/me` |
| **비번변경 1단계(password-verify)** | `POST /user/sendMessage`, `GET /user/updatePwd1` | 인증코드 세션 검증 | `POST /api/auth/sms`, `POST /api/auth/password/verify-code` |
| **비번변경 2단계(password-verify-next)** | `POST /user/updatePwd2` | state/message | `PUT /api/users/{id}/password` |
| **비번변경 결과(success/false)** | 없음(정적) | - | 결과 UI |

### 4-C. 마이페이지/계정 화면

| 화면 | 현재 호출 | 데이터 | Vue3 REST 제안 |
|------|-----------|--------|----------------|
| **개인정보 수정(profile)** | `POST /user/updateUserInfo`, `POST /upload/uploadHardIcon` | user | `PUT /api/users/{id}`, `POST /api/files/avatar`(multipart) |
| **계정 설정(safe)** | 링크만 | - | 라우터 링크 |
| **마이센터(ucenter)** | `GET /userFind/toShowUserCenter/{userId}`, `POST /userFind/deleteRentOut/{ids}` | `userRentOutByid`(rentouts) | `GET /api/users/{id}/rentouts`, `DELETE /api/rentouts/{id}` |
| **내 구하기(userRentGet)** | `GET /userFind/findId/{userId}`, `POST /userFind/deleteRentGet/{ids}` | `userRentGetByid`(rentgets) | `GET /api/users/{id}/rentgets`, `DELETE /api/rentgets/{id}` |
| **내 메시지함(userMessage)** | `GET /userFind/findUserMessageById/{userId}`, `POST /userFind/deleteMessage/{ids}` | `userMessageByid`(messages) | `GET /api/users/{id}/messages`, `DELETE /api/messages/{id}` |
| **임대인 신청(request_ownerInfo)** | `POST /owner/addRequestOwner` | owner 등록 | `POST /api/owners/apply`(multipart) |
| **신청 완료(requestSuccess)** | 없음(정적) | - | 결과 UI |

### 4-D. 관리자 화면 (대부분 JSP 누락 → 신규)

| 화면 | 현재 호출(컨트롤러 존재) | Vue3 REST 제안 |
|------|--------------------------|----------------|
| **사용자 관리(Test.jsp)** | `GET /user/findAllUser`, `GET /user/managerUser`(AJAX), `GET /user/findById/{id}`, `POST /user/updateManagerUserInfo`, `POST /user/deleteUser/{ids}`, `POST /user/jihuoUser/{ids}` | `GET /api/admin/users`, `GET /api/users/{id}`, `PUT /api/users/{id}`, `PATCH /api/users/{id}/status`, `DELETE /api/users/{id}` |
| **매물 관리(list_rentOut·누락)** | `GET /rentout/findAllRentOut`, `POST /rentout/updateManagerInfo`, `POST /rentout/delete/{ids}`, `POST /rentout/jihuo/{ids}`, `GET /rentout/findById/{rgId}` | `GET /api/admin/rentouts`, `PUT /api/rentouts/{id}`, `PATCH /api/rentouts/{id}/status`, `DELETE /api/rentouts/{id}` |
| **구하기 관리(list_rentGet·누락)** | `GET /rentget/findAllRentget`, `POST /rentget/updateManagerRentGetInfo`, `GET /rentget/deleteRentGet/{ids}`, `GET /rentget/jihuoRentGet/{ids}`, `GET /rentget/findById/{rgId}` | `GET /api/admin/rentgets`, `PUT /api/rentgets/{id}`, `PATCH /api/rentgets/{id}/status`, `DELETE /api/rentgets/{id}` |
| **메시지 관리(list_message·누락)** | `GET /message/findAllMessage`, `POST /message/updateManagerMessageInfo`, `GET /message/deleteMessage/{ids}`, `GET /message/findById/{messageId}`, `POST /message/addMessage` | `GET /api/admin/messages`, `PUT /api/messages/{id}`, `DELETE /api/messages/{id}`, `POST /api/messages` |
| **임대인 신청 관리(list_Owner·누락)** | `GET /owner/findAllOwner`, `POST /owner/updateManagerownerInfo`, `POST /owner/successInfo`, `POST /owner/falseInfo`, `GET /owner/findById/{ownerId}` | `GET /api/admin/owner-applications`, `PUT /api/owner-applications/{id}`, `POST /api/owner-applications/{id}/approve`, `POST /api/owner-applications/{id}/reject` |
| **내 메시지(findMyMessage)** | `GET /message/findMyMessage` (버그: 사용자 목록 반환) | `GET /api/users/{id}/messages` |

---

## 5. 전체 REST 자원(리소스)별 정리

마이그레이션 시 재사용할 **권장 REST 엔드포인트 그룹**입니다. 상세 스펙은 [API_SPEC.md](./API_SPEC.md) 참고.

```
Auth        : POST /api/auth/register, POST /api/auth/login, POST /api/auth/logout,
              GET  /api/auth/me, GET /api/auth/check-username, GET /api/auth/check-phone,
              POST /api/auth/sms, POST /api/auth/password/verify-code, PUT /api/auth/password
Users       : GET/PUT /api/users/{id}, GET /api/users/{id}/rentouts|rentgets|messages
RentOuts    : GET /api/rentouts (search+paging), GET /api/rentouts/{id},
              POST /api/rentouts (multipart), PUT /api/rentouts/{id}, DELETE /api/rentouts/{id},
              PATCH /api/rentouts/{id}/status
RentGets    : GET /api/rentgets, GET /api/rentgets/{id}, POST /api/rentgets,
              POST /api/rentgets/check-duplicate, PUT /api/rentgets/{id}, DELETE /api/rentgets/{id}
Messages    : GET /api/messages, GET /api/messages/{id}, POST /api/messages,
              PUT /api/messages/{id}, DELETE /api/messages/{id}
Owners      : POST /api/owners/apply (multipart), GET /api/owners/{id},
              GET /api/admin/owner-applications,
              POST /api/admin/owner-applications/{id}/approve|reject
Stats       : GET /api/stats/rentouts-by-month
Files       : POST /api/files/avatar (multipart)
Admin       : GET /api/admin/users | rentouts | rentgets | messages | owner-applications
```

---

## 6. 마이그레이션 시 핵심 고려사항

1. **인증 전략 (확정):** **세션 유지**로 확정([AUTH_STRATEGY.md](./decisions/AUTH_STRATEGY.md)). 현재 모든 컨트롤러가 `HttpSession`의 `user` 사용 → SPA(Vue3)는 `axios withCredentials` + CORS(`allowCredentials`, 명시 origin)로 세션 쿠키 사용. `LoginInterceptor`는 미등록 → `@Configuration` 등록 + 미인증 시 401 JSON으로 전환.
2. **응답 형식 통일:** `ResponseResult{state,message}` / `PageInfo` / 엔티티 직접 반환 3종 혼재 → `{code, message, data}` + `Page` 구조로 표준화 권장.
3. **컨트롤러 반환값 분리:** 뷰 이름 문자열을 반환하는 메서드(예: `findRentOut`, `findAllUser`)는 Vue3에선 **JSON만 반환**하도록 `@RestController`(또는 `@ResponseBody`)로 전환. 뷰 라우팅은 프론트 라우터가 담당.
4. **누락 화면 다수:** 관리자 CRUD 및 등록 화면 JSP가 저장소에 없어 **신규 Vue 페이지 + 신규 API 검증** 필요(3-B 참고).
5. **파일 업로드/정적 경로:** `webapp/upload/` 로컬 저장 → REST에선 업로드 API + `/uploads/**` 정적 서빙(또는 오브젝트 스토리지)로 재설계.
6. **페이지 파라미터 명명 불일치:** 컨트롤러마다 `pageNo/pageSize` 혼용, 검색 파라미터도 `Info`(전체검색)·`phone`·`rgName` 등 제각각 → Vue 검색 폼과 1:1 매핑표를 4장 기준으로 관리.
7. **소소한 버그/혼선:** `MessageController.findMyMessage`가 사용자 목록 반환, `Test.jsp`(관리자 화면이 테스트 이름), `index.jsp` 위치(루트 vs `WEB-INF/view`), `addRentGet/checkInfo` 중복검증 로직 → 이관 시 정리 대상.

---

## 7. 다음 단계 제안

| 옵션 | 내용 |
|------|------|
| **(A)** | 이 조사/계획을 `docs/` 문서로 정리 저장 → **본 문서(MIGRATION_PLAN.md)로 완료** |
| **(B)** | 화면별/리소스별 **상세 API 스펙(요청 파라미터·응답 JSON 스키마 포함)** 작성 → **[API_SPEC.md](./API_SPEC.md)** |
| **(C)** | Vue3 프로젝트 스캐폴딩 + `axios` API 클라이언트 초안 생성(우선순위 화면부터) |
| **(D)** | 백엔드를 `@RestController`/REST 엔드포인트로 리팩터링 시작 |

### 권장 진행 순서
1. ~~인증 전략 확정 (세션 유지 vs JWT)~~ → **세션 유지로 확정**([AUTH_STRATEGY.md](./decisions/AUTH_STRATEGY.md)) — 모든 화면에 영향
2. **응답/페이징 표준 확정** → 백엔드 공통 래퍼/예외 처리
3. **공개 조회 화면부터** (홈 → 매물 목록/상세 → 구하기) Vue3 + REST 전환
4. **인증/마이페이지** 전환
5. **관리자 화면 신규 개발** (누락 뷰 복원)


