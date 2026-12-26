# ARCHITECTURE.md — 시스템 설계

`loveHome-Rent` (주택 임대 관리 시스템)의 현재 아키텍처/설계를 정리한 문서입니다.

---

## 1. 개요

- **유형:** Java + Spring Boot 기반 모놀리식 MVC 웹 애플리케이션 (서버 사이드 JSP 렌더링 + 일부 AJAX)
- **도메인:** 방/주택 임대 관리. 사용자(User) · 임대인/집주인(Owner) · 관리자(Admin) 3개 역할
- **기술 스택:** Spring Boot 2.1.7, MyBatis, MySQL, Druid, JSP/JSTL, jQuery, Maven
- **배포 단위:** 실행 가능한 JAR (`target/houserent.jar`, 포트 9999)

---

## 2. 레이어드 아키텍처

```
┌──────────────────────────────────────────────────────────┐
│  View (JSP/JSTL + jQuery/AJAX)  ·  src/main/webapp/        │
│  - WEB-INF/view/*.jsp, 정적 리소스(css/js/fonts/plugins)   │
└───────────────────────────┬──────────────────────────────┘
                            │ HTTP (GET/POST, @RequestMapping)
┌───────────────────────────▼──────────────────────────────┐
│  Controller  ·  com.controller.*Controller                │
│  - 파라미터 수집, Model/@ResponseBody 반환, 뷰 이름 반환   │
└───────────────────────────┬──────────────────────────────┘
                            │ @Autowired
┌───────────────────────────▼──────────────────────────────┐
│  Service  ·  com.service.I*Service / com.service.impl.*   │
│  - 비즈니스 로직, 트랜잭션 경계                             │
└───────────────────────────┬──────────────────────────────┘
                            │ @Autowired
┌───────────────────────────▼──────────────────────────────┐
│  Mapper  ·  com.mappers.T*Mapper (interface)              │
│           + resources/mappers/T*Mapper.xml (SQL)          │
└───────────────────────────┬──────────────────────────────┘
                            │ JDBC
┌───────────────────────────▼──────────────────────────────┐
│  MySQL  ·  schema `home_rent`  (Druid DataSource)         │
└──────────────────────────────────────────────────────────┘
```

### 2-1. 각 레이어 규약
- **Controller:** `@Controller` + `@RequestMapping("/도메인")`. JSON 응답은 `@ResponseBody`. 뷰 이동은 뷰 이름 문자열.
- **Service:** 인터페이스(`I*Service`) + 구현(`*ServiceImpl`, `@Service`). 필드 주입.
- **Mapper:** `@Repository` 인터페이스 + XML. `T*Example`로 동적 WHERE, `selectAllByParams(Map)`로 다조건 검색.
- **bean:** `T*` 엔티티(연관 컬렉션 포함: `TUser`가 `rentgets/rentouts/messages` 보유), `T*Example`, 공통 응답 `ResponseResult<T>`, 통계용 `TimeDO/TimeVO`.

---

## 3. 요청 처리 흐름

### 3-1. 화면 렌더링형 (예: 매물 목록)
```
GET /rentout/findRentOut?Info=..&PriceBegin=..&pageNo=1&pageSize=15
  → RentOutController.findRentget(...)            # 파라미터를 Map에 수집
  → PageHelper.startPage(pageNo, pageSize)
  → rentOutService.selectAllByParams(map)         # IRentOutService
  → rentOutMapper.selectAllByParams(map)          # TRentoutMapper + XML
  → model.addAttribute("pageRentoutInfo", page)   # PageInfo
  → return "room"  →  /WEB-INF/view/room.jsp
```

### 3-2. AJAX/JSON형 (예: 회원가입 검증)
```
POST /user/checkUsername  (username=..)
  → UserController.checkUsername(...)  @ResponseBody
  → userService.checkUsername(username)
  → ResponseResult{ state:1, message:"用户名不存在" }  (JSON)
```

### 3-3. 리다이렉트형 (예: 관리자 삭제)
```
GET/POST /user/deleteUser/{ids}
  → ... service 처리 ...
  → return "redirect:/user/findAllUser"
```

---

## 4. 인증 / 세션 설계

- **로그인:** `POST /user/login` → `Md5Util.MD5(password)` 비교 → 성공 시 `session.setAttribute("user", TUser)`.
- **세션 타임아웃:** `application.yml` `server.servlet.session.timeout: 86400` (초).
- **JSP 접근:** `${user.xxx}` (세션의 `user` 속성).
- **로그아웃:** `GET /user/logout` → `session.invalidate()` → `/main/toIndex` 리다이렉트.
- **인증 전략(확정):** **세션 기반 유지** — [decisions/AUTH_STRATEGY.md](./decisions/AUTH_STRATEGY.md). Vue3 SPA는 `axios withCredentials` + CORS(`allowCredentials`, 명시 origin)로 세션 쿠키(`JSESSIONID`) 사용.
- **LoginInterceptor:** `com.interceptor.LoginInterceptor`는 `preHandle`에서 세션 `user` 확인 후 없으면 `/main/toShowLogin` 리다이렉트.
  - ⚠️ 현재 `WebMvcConfigurer`에 **등록되어 있지 않아** 실질적으로 적용되지 않습니다 → Task 1.1.4에서 `@Configuration` 등록 + 미인증 시 **401 JSON** 전환 예정.
- **권한 구분:** JSP에서 `user.username == 'admin'` 이면 관리자 메뉴 노출(`user_left.jsp`). 별도 RBAC 미들웨어는 미구현(테이블 `t_role/t_permission/t_user_role`은 존재하나 컨트롤러에서 미사용).

---

## 5. 데이터 모델 (DB 스키마)

스키마: `home_rent` (`src/main/resources/home_rent.sql`)

> DB 생성 및 테이블/데이터 복원 절차는 [DATABASE.md](./DATABASE.md) 참고.

| 테이블 | 의미 | 대표 필드(컬럼) |
|--------|------|-----------------|
| `t_user` | 사용자 | id, username, password(MD5), name, phone, sex, age, idcard, hard_icon, address, job, is_owner, status, lastlogin, create_time |
| `t_rentout` | 임대 매물(집주인 방 내놓기) | rg_id, rg_name, rg_phone, room_address, room_price, is_floor, all_floor, room_age, room_structure, room_desc, room_area, renovationint, room_picture, out_status, out_create_time, isqualified, user_id |
| `t_rentget` | 구하기(임차인 요청) | rg_id, rg_name, rg_phone, rg_title, min_price, max_price, live_time, room_address, room_desc, room_area, renovationint, get_status, get_create_time, user_id |
| `t_message` | 메시지/게시판 | message_id, create_name, title, content, m_phone, m_status, create_time, user_id |
| `t_owner` | 임대인 신청 | owner_id, owner_name, owner_idcard, owner_room_photo, request_desc, owner_status, owner_issuccess, owner_user_id |
| `t_contract` | 계약 | con_num, ... |
| `t_order` | 주문/결제 | ... |
| `t_collect` | 찜/컬렉션 | col_id, user_id, rentout_id |
| `t_count` | 통계 | ... |
| `t_role` / `t_permission` / `t_user_role` | 권한(RBAC) | role/permission 매핑 (현재 코드 미사용) |

### 5-1. 관계/조회 패턴
- `TUser`는 `rentgets`, `rentouts`, `messages` 컬렉션을 `resultMap`의 `<collection>`으로 조인 조회합니다.
  - `findById2RentOut`(매물 포함), `findById`(구하기 포함), `findById2Message`(메시지 포함).
- 상태값 관례: `status`(0=비활성/미인증, 1=활성), `out_status`/`get_status`(1=노출), `owner_issuccess`(임대인 승인 결과).

---

## 6. 설정 (application.yml 요약)

| 항목 | 값 |
|------|----|
| server.port | 9999 |
| datasource | `com.alibaba.druid.pool.DruidDataSource`, `jdbc:mysql://localhost:3306/home_rent` (root/root) |
| mybatis.mapper-locations | `classpath*:mappers/*Mapper.xml` |
| mybatis.type-aliases-package | `com.mappers` |
| spring.mvc.view | prefix `/WEB-INF/view/`, suffix `.jsp` |
| multipart | max-file-size 2MB, max-request-size 20MB |
| session.timeout | 86400 |

---

## 7. 외부 연동 / 유틸

- **SMS 인증:** 알리바바 SMS SDK(`SendMessageUtil.sendSms`) — `UserController.sendMessage`에서 인증코드 발송, 코드는 세션에 `{phone}code`로 저장.
- **이메일:** `oh-my-email` 의존성(사용처 제한적).
- **파일 업로드:** `UploadController.uploadHardIcon`(프로필 이미지), `RentOutController.addRentOut`(매물 사진), `OwnerController.addRequestOwner`(임대인 신청 사진) → `webapp/upload/`에 `UUID.jpg` 저장.
- **통계/차트:** `CountController.findTime` → `TimeVO{name[], value[]}` → 프론트 ECharts(`room_Echart.jsp`). JFreeChart 의존성도 포함.
- **유틸:** `Md5Util`(비밀번호 해시), `ImageUtil`, `SendMessageUtil`.

---

## 8. 현재 설계의 한계 / 개선 지점

- 인증 인터셉터 미등록(등록·401 전환 예정), 세션 기반 인증 유지로 확정(SPA엔 CORS + `withCredentials` 필요).
- 응답 형식 3종 혼재(`ResponseResult` / `PageInfo` / 엔티티 직접 반환), HTTP 메서드 미구분.
- 뷰(JSP) 누락 다수(관리자/등록 화면).
- `web.xml` 레거시 설정, 중복 의존성.
- 비밀번호 MD5(무솔트), SMS 인증코드 `static` 필드 공유(동시성 위험), 일부 인증검증 주석 처리.
- 권한 테이블(RBAC) 미사용, 관리자 판별이 username 문자열 비교.

> Vue3 + REST 전환 관점의 상세 내용은 [MIGRATION_PLAN.md](./MIGRATION_PLAN.md), [API_SPEC.md](./API_SPEC.md) 참고.
