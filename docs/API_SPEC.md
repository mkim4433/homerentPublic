# API_SPEC.md — REST API 상세 스펙 (Vue3 전환용)

Vue3 SPA 전환을 위한 **제안 REST API 스펙**입니다. 현재 백엔드는 JSP 렌더링 + `@Controller` 기반이므로, 아래 스펙은 **전환 목표 설계안**입니다.
(현재 구현 매핑은 [MIGRATION_PLAN.md](./MIGRATION_PLAN.md) 4장 참고)

---

## 1. 공통 규약

### 1-1. Base URL / 버전
- `http://localhost:9999/api` (예: `/api/rentouts`)

### 1-2. 인증
- **결정: 세션 기반 인증 유지** (→ [decisions/AUTH_STRATEGY.md](./decisions/AUTH_STRATEGY.md)). `axios.defaults.withCredentials = true`, 서버 CORS `allowCredentials(true)` + 명시 origin. 로그인 후 세션 쿠키(`JSESSIONID`) 유지.
- (참고/대안, 미채택) JWT: `POST /api/auth/login` → `{ token }`, `Authorization: Bearer <token>` — 이번 마이그레이션에서는 사용하지 않음.
- 인증이 필요한 엔드포인트는 `401` 반환. 관리자 전용은 `403`.

### 1-3. 공통 응답 래퍼 (제안)
```json
{ "code": 0, "message": "OK", "data": { } }
```
- `code`: `0` = 성공, `0`이 아니면 오류(또는 HTTP 상태코드 병행).
- **하위호환:** 현재 `ResponseResult{ state: 1|0, message }` 를 그대로 쓰는 API가 있으므로, 전환기에는 래퍼를 병행하거나 매핑 계층을 둡니다.

### 1-4. 페이징 응답 (제안)
```json
{
  "content": [ /* 항목들 */ ],
  "page": 1,
  "size": 15,
  "totalElements": 123,
  "totalPages": 9
}
```
> 현재는 PageHelper `PageInfo`(`list, pageNum, pageSize, total, pages`)를 반환 → 필드명 매핑 필요.

### 1-5. 오류 응답 (제안)
```json
{ "code": 400, "message": "잘못된 요청입니다", "errors": [ { "field": "phone", "message": "필수" } ] }
```

### 1-6. 날짜/타입
- 날짜: `yyyy-MM-dd` (일부 `yyyy-MM-dd HH:mm:ss`). 현재 `@InitBinder`가 `yyyy-MM-dd` 처리.
- 금액/가격: `Double` (`roomPrice`, `minPrice`, `maxPrice`). 면적/층/나이: `Integer`.

---

## 2. Auth (인증)

| Method | Path | 요청 | 응답 data | 현재 매핑 |
|--------|------|------|-----------|-----------|
| POST | `/api/auth/register` | `{ username, password, phone }` | `{ id, username }` | `POST /user/reg` |
| GET | `/api/auth/check-username` | query `username` | `{ available: true }` | `POST /user/checkUsername` |
| GET | `/api/auth/check-phone` | query `phone` | `{ available: true }` | `POST /user/checkPhone` |
| POST | `/api/auth/sms` | `{ phone }` | `{ sent: true }` | `POST /user/sendMessage` |
| POST | `/api/auth/login` | `{ username, password }` | `{ token }` 또는 세션쿠키 | `POST /user/login` |
| POST | `/api/auth/logout` | - | `{}` | `GET /user/logout` |
| GET | `/api/auth/me` | - | `TUser`(세션 사용자) | 세션 `user` |
| POST | `/api/auth/password/verify-code` | `{ phone, code }` | `{ verified: true }` | `GET /user/updatePwd1` |
| PUT | `/api/auth/password` | `{ id, password }` | `{}` | `POST /user/updatePwd2` |

> 비밀번호는 현재 `Md5Util.MD5` 저장. 로그인 시 MD5 비교.

---

## 3. Users (사용자)

| Method | Path | 요청 | 응답 data | 현재 매핑 |
|--------|------|------|-----------|-----------|
| GET | `/api/users/{id}` | - | `TUser` | `GET /user/findById/{userId}` |
| PUT | `/api/users/{id}` | `{ name, sex, age, job, address }` | `TUser` | `POST /user/updateUserInfo` |
| GET | `/api/users/{id}/rentouts` | - | `TUser`(rentouts 포함) | `GET /userFind/toShowUserCenter/{userId}` |
| GET | `/api/users/{id}/rentgets` | - | `TUser`(rentgets 포함) | `GET /userFind/findId/{userId}` |
| GET | `/api/users/{id}/messages` | - | `TUser`(messages 포함) | `GET /userFind/findUserMessageById/{userId}` |
| POST | `/api/files/avatar` | multipart `upload` | `{ hardIcon }` | `POST /upload/uploadHardIcon` |

### TUser 주요 필드
`id, username, password(숨김 권장), name, phone, sex(0/1), age, idcard, hardIcon, address, job, isOwner, status, lastlogin, createTime, rentgets[], rentouts[], messages[]`

---

## 4. RentOuts (임대 매물 / 房屋出租)

| Method | Path | 요청 | 응답 data | 현재 매핑 |
|--------|------|------|-----------|-----------|
| GET | `/api/rentouts` | query(검색·페이징) | Page\<TRentout\> | `GET /rentout/findRentOut` (outStatus=1) |
| GET | `/api/rentouts/{id}` | - | `{ rentOut, likes[], newPush[] }` | `GET /rentout/findRoomById/{rgId}` |
| POST | `/api/rentouts` | multipart(아래 필드 + `upload` 사진) | `{ id }` | `POST /rentout/addRentOut` |
| PUT | `/api/rentouts/{id}` | `{ rgName, rgPhone, outStatus, ... }` | `{}` | `POST /rentout/updateManagerInfo` |
| PATCH | `/api/rentouts/{id}/status` | `{ outStatus }` | `{}` | `POST /rentout/jihuo/{ids}` |
| DELETE | `/api/rentouts/{id}` | - | `{}` | `POST /rentout/delete/{ids}`, `POST /userFind/deleteRentOut/{ids}` |

**검색 query 파라미터 (`GET /api/rentouts`):**
`Info`(전체검색), `PriceBegin`, `PriceEnd`, `roomAreaStart`, `roomAreaEnd`, `roomAgeStart`, `roomAgeEnd`, `isFloor`, `renovationint`, `roomAddress`, `phone`, `rgName`, `dateStart`, `finalTime`, `page`, `size`

**등록 multipart 필드 (`POST /api/rentouts`):**
`uname(rgName)`, `phone`, `roomDesc`, `roomAddress`, `roomPrice`, `isFloor`, `allFloor`, `roomAge`, `renovationint`, `roomStructure`, `roomArea`, `userId`, `upload`(파일)

### TRentout 주요 필드
`rgId, rgName, rgPhone, roomAddress, roomPrice(Double), isFloor, allFloor, roomAge, roomStructure, roomDesc, roomArea, renovationint, roomPicture, outStatus, outCreateTime, isqualified, userId`

---

## 5. RentGets (구하기 / 求租)

| Method | Path | 요청 | 응답 data | 현재 매핑 |
|--------|------|------|-----------|-----------|
| GET | `/api/rentgets` | query(검색·페이징) | Page\<TRentget\> | `GET /rentget/findRentget` (getStatus=1) |
| GET | `/api/rentgets/{id}` | - | `TRentget` | `GET /rentget/findById/{rgId}` |
| POST | `/api/rentgets` | `{ title, name, phone, roomDesc, roomAddress, minPrice, maxPrice, liveTime, userId, roomArea }` | `{ id }` | `POST /rentget/addRentGet` |
| POST | `/api/rentgets/check-duplicate` | 동일 필드 | `{ duplicated: true|false }` | `POST /rentget/checkInfo` |
| PUT | `/api/rentgets/{id}` | `{ rgTitle, rgPhone, getStatus, rgName }` | `{}` | `POST /rentget/updateManagerRentGetInfo` |
| DELETE | `/api/rentgets/{id}` | - | `{}` | `GET /rentget/deleteRentGet/{ids}`, `POST /userFind/deleteRentGet/{ids}` |

**검색 query 파라미터:**
`Info`, `phone`, `userName`, `roomAddress`, `rgName`, `minPriceBegin`, `minPriceEnd`, `maxPriceBegin`, `maxPriceEnd`, `startLiveTime`, `endLiveTime`, `page`, `size`

### TRentget 주요 필드
`rgId, rgName, rgPhone, rgTitle, minPrice(Double), maxPrice(Double), liveTime(Date), roomAddress, roomDesc, roomArea, renovationint, getStatus, getCreateTime, userId`

---

## 6. Messages (메시지/게시판)

| Method | Path | 요청 | 응답 data | 현재 매핑 |
|--------|------|------|-----------|-----------|
| GET | `/api/messages` | query(`Info, phone, createName, mStatus, dateStart, finalTime, page, size`) | Page\<TMessage\> | `GET /message/findAllMessage` |
| GET | `/api/messages/{id}` | - | `TMessage` | `GET /message/findById/{messageId}` |
| POST | `/api/messages` | `{ uname(createName), title, content, uid, phone }` | `{ id }` | `POST /message/addMessage` |
| PUT | `/api/messages/{id}` | `{ title, content, mphone, mStatus, createName }` | `{}` | `POST /message/updateManagerMessageInfo` |
| DELETE | `/api/messages/{id}` | - | `{}` | `GET /message/deleteMessage/{ids}`, `POST /userFind/deleteMessage/{ids}` |

### TMessage 주요 필드
`messageId, createName, title, content, mPhone, mStatus, createTime, userId`

---

## 7. Owners (임대인 신청)

| Method | Path | 요청 | 응답 data | 현재 매핑 |
|--------|------|------|-----------|-----------|
| POST | `/api/owners/apply` | multipart `{ upload(사진), ownerName, ownerIdcard, requestDesc }` | `{ ownerId }` | `POST /owner/addRequestOwner` |
| GET | `/api/owners/{id}` | - | `TOwner` | `GET /owner/findById/{ownerId}` |
| GET | `/api/admin/owner-applications` | query(`Info, userName, getStatus, ownerIssuccess, ownerName, ownerIdcard, dateStart, finalTime, page, size`) | Page\<TOwner\> | `GET /owner/findAllOwner` |
| PUT | `/api/owner-applications/{id}` | `{ ownerName, ownerIdcard, requestDesc, mStatus }` | `{}` | `POST /owner/updateManagerownerInfo` |
| POST | `/api/owner-applications/{id}/approve` | `{ uid, ownerIdcard }` | `{}` | `POST /owner/successInfo` |
| POST | `/api/owner-applications/{id}/reject` | `{ ownerIssuccess }` | `{}` | `POST /owner/falseInfo` |

### TOwner 주요 필드
`ownerId, ownerName, ownerIdcard, ownerRoomPhoto, requestDesc, ownerStatus, ownerIssuccess, ownerUserId`

---

## 8. Stats (통계)

| Method | Path | 요청 | 응답 data | 현재 매핑 |
|--------|------|------|-----------|-----------|
| GET | `/api/stats/rentouts-by-month` | - | `{ name: string[], value: number[] }` | `GET /count/findTime` (`TimeVO`) |

---

## 9. Admin (관리자)

| Method | Path | 요청 | 응답 data | 현재 매핑 |
|--------|------|------|-----------|-----------|
| GET | `/api/admin/users` | query(`usernameOrphone, isOwner, sex, status, Info, page, size`) | Page\<TUser\> | `GET /user/findAllUser`, `GET /user/managerUser` |
| PUT | `/api/users/{id}` (관리자 수정) | `{ username, uname, sex, age, phone, status, isOwner }` | `{}` | `POST /user/updateManagerUserInfo` |
| PATCH | `/api/users/{id}/status` | `{ status }` | `{}` | `POST /user/deleteUser/{ids}`, `POST /user/jihuoUser/{ids}` |
| GET | `/api/admin/rentouts` | query(매물 검색·페이징) | Page\<TRentout\> | `GET /rentout/findAllRentOut` |
| GET | `/api/admin/rentgets` | query(구하기 검색·페이징) | Page\<TRentget\> | `GET /rentget/findAllRentget` |
| GET | `/api/admin/messages` | query(메시지 검색·페이징) | Page\<TMessage\> | `GET /message/findAllMessage` |
| GET | `/api/admin/owner-applications` | query(신청 검색·페이징) | Page\<TOwner\> | `GET /owner/findAllOwner` |

> 관리자 판별: 현재는 `user.username == 'admin'` 문자열 비교. 전환 시 `t_role/t_user_role`(RBAC) 활용 검토 권장.

---

## 10. 현재 엔드포인트 → 신규 REST 매핑 요약

| 현재(컨트롤러) | 신규 REST |
|----------------|-----------|
| `POST /user/login` | `POST /api/auth/login` |
| `GET /user/logout` | `POST /api/auth/logout` |
| `POST /user/reg` | `POST /api/auth/register` |
| `POST /user/checkUsername` | `GET /api/auth/check-username` |
| `POST /user/checkPhone` | `GET /api/auth/check-phone` |
| `POST /user/sendMessage` | `POST /api/auth/sms` |
| `GET /user/updatePwd1` | `POST /api/auth/password/verify-code` |
| `POST /user/updatePwd2` | `PUT /api/auth/password` |
| `POST /user/updateUserInfo` | `PUT /api/users/{id}` |
| `POST /upload/uploadHardIcon` | `POST /api/files/avatar` |
| `GET /rentout/findRentOut` | `GET /api/rentouts` |
| `GET /rentout/findRoomById/{id}` | `GET /api/rentouts/{id}` |
| `POST /rentout/addRentOut` | `POST /api/rentouts` |
| `POST /rentout/updateManagerInfo` | `PUT /api/rentouts/{id}` |
| `POST /rentout/jihuo/{ids}` | `PATCH /api/rentouts/{id}/status` |
| `POST /rentout/delete/{ids}` | `DELETE /api/rentouts/{id}` |
| `GET /rentget/findRentget` | `GET /api/rentgets` |
| `POST /rentget/addRentGet` | `POST /api/rentgets` |
| `POST /rentget/checkInfo` | `POST /api/rentgets/check-duplicate` |
| `GET /message/findAllMessage` | `GET /api/messages` |
| `POST /message/addMessage` | `POST /api/messages` |
| `POST /owner/addRequestOwner` | `POST /api/owners/apply` |
| `POST /owner/successInfo` | `POST /api/owner-applications/{id}/approve` |
| `POST /owner/falseInfo` | `POST /api/owner-applications/{id}/reject` |
| `GET /count/findTime` | `GET /api/stats/rentouts-by-month` |

---

## 11. HTTP 상태코드 (권장)

| 코드 | 의미 | 예시 |
|------|------|------|
| 200 | 성공 | 조회/수정 성공 |
| 201 | 생성됨 | 회원가입, 매물 등록 |
| 204 | 내용 없음 | 삭제 성공 |
| 400 | 잘못된 요청 | 파라미터 검증 실패 |
| 401 | 인증 필요 | 미로그인 |
| 403 | 권한 없음 | 관리자 전용 접근 |
| 404 | 없음 | 존재하지 않는 리소스 |
| 409 | 충돌 | 중복 회원가입/중복 요청 |

---

## 12. 참고 / 미결 사항

- **인증 방식은 세션 유지로 확정**(→ [decisions/AUTH_STRATEGY.md](./decisions/AUTH_STRATEGY.md)). `axios` withCredentials/인터셉터·라우터 가드 설계는 Phase 4에서 진행.
- **파일 업로드** 저장/서빙 경로(로컬 `webapp/upload/` → `/uploads/**` 또는 오브젝트 스토리지) 확정 필요.
- **응답 래퍼** 도입 시 기존 `ResponseResult{state,message}`와의 하위호환/마이그레이션 계획 필요.
- **누락 화면**(관리자/등록)은 신규 API 동작 검증이 필요합니다(현재 JSP 없음).


