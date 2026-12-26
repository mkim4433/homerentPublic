# AGENTS.md — 프로젝트 표준 (LLM 에이전트 작업 규약)

> 이 문서는 **LLM 에이전트(및 개발자)가 이 저장소에서 작업할 때마다 반드시 따라야 할 표준**입니다.
> 작업을 시작하기 전에 이 문서를 먼저 읽고, 변경 후에는 [작업 완료 검증 체크리스트](#9-작업-완료-검증-체크리스트)를 확인하세요.

---

## 1. 프로젝트 한 줄 정의

Java + Spring Boot 기반 **주택/방 임대 관리 시스템** (`loveHome-Rent`).
사용자(User) · 임대인/집주인(Owner) · 관리자(Admin) 3개 역할. JSP 기반 MVC 웹 애플리케이션.

- **언어/런타임:** Java 8 (`maven.compiler.source/target = 1.8`)
- **프레임워크:** Spring Boot `2.1.7.RELEASE`, Spring MVC
- **ORM/DB:** MyBatis (`mybatis-spring-boot-starter 2.2.0`), MySQL, Druid
- **뷰:** JSP + JSTL + jQuery/AJAX (`tomcat-embed-jasper`)
- **빌드:** Maven (`pom.xml`, `finalName=houserent`)
- **포트:** `9999` (`src/main/resources/application.yml`)

---

## 2. 디렉토리 / 패키지 표준

```
src/main/java/com/
├─ Application.java          # @SpringBootApplication, @MapperScan("com.mappers")
├─ bean/                     # 엔티티(T*) + MyBatis Example + 공통 응답/뷰 객체
├─ controller/               # *Controller (@Controller, @RequestMapping)
├─ service/                  # I*Service (인터페이스)
│  └─ impl/                  # *ServiceImpl (@Service)
├─ mappers/                  # T*Mapper (MyBatis Mapper 인터페이스, @Repository)
├─ interceptor/              # LoginInterceptor
├─ exception/                # MyException
├─ utils/                    # Md5Util, ImageUtil, SendMessageUtil
└─ test/                     # DAO 테스트 예제

src/main/resources/
├─ application.yml           # 서버/DB/MyBatis/뷰 리졸버 설정
├─ db.properties
├─ home_rent.sql             # DB 스키마 + 초기 데이터
├─ log4j.properties
└─ mappers/*Mapper.xml       # SQL 매핑 XML (인터페이스와 1:1)

src/main/webapp/
├─ index.jsp, index.html     # 웰컴 페이지
├─ css/ js/ fonts/ plugins/  # 정적 리소스
└─ WEB-INF/
   ├─ web.xml
   └─ view/*.jsp             # 뷰 (prefix=/WEB-INF/view/, suffix=.jsp)
```

**규칙**
- 새 파일은 **기존 패키지 구조와 레이어를 그대로 따릅니다.**(예: 새 도메인 로직은 `bean`/`mappers`/`service`/`service.impl`/`controller`에 각각 추가)
- `docs/` 에 문서를 둡니다. 문서는 한국어로 작성합니다.

---

## 3. 네이밍 표준

| 대상 | 규칙 | 예시 |
|------|------|------|
| 엔티티 | `T` 접두사 + 도메인 (PascalCase) | `TUser`, `TRentout`, `TRentget`, `TMessage`, `TOwner` |
| MyBatis Example | `T<도메인>Example` | `TUserExample` |
| Mapper 인터페이스 | `T<도메인>Mapper` | `TUserMapper` |
| Mapper XML | `T<도메인>Mapper.xml` (`resources/mappers/`) | `TUserMapper.xml` |
| 서비스 인터페이스 | `I<도메인>Service` | `IUserService` |
| 서비스 구현 | `<도메인>ServiceImpl` | `UserServiceImpl` |
| 컨트롤러 | `<도메인>Controller` | `UserController` |
| 공통 응답 | `ResponseResult` | `ResponseResult<T>` |
| DB 테이블 | `t_` 접두사 + snake_case | `t_user`, `t_rentout`, `t_rent_get` |
| DB 컬럼 | snake_case, Java 필드는 camelCase (`resultMap`으로 매핑) | `hard_icon` ↔ `hardIcon` |
| 패키지 | 전부 소문자 | `com.controller`, `com.service.impl` |

---

## 4. 레이어 책임 / 호출 흐름

```
[JSP / AJAX] → Controller → Service(I*) → ServiceImpl → Mapper(T*Mapper) → Mapper XML → MySQL
```

- **Controller:** 요청 파라미터 수집, `Model`/`@ResponseBody` 반환, 뷰 이름 반환. 비즈니스 로직은 넣지 않습니다.
- **Service(I*/Impl):** 비즈니스 로직, 트랜잭션 경계. `@Service`.
- **Mapper:** SQL 접근만. `@Repository` 인터페이스 + XML.
- **bean:** 데이터 홀더. `T*Example`은 MyBatis 동적 쿼리 조건 객체.

**규칙**
- 의존성 주입은 **필드 주입(`@Autowired`)** 을 사용합니다(기존 코드 스타일 유지).
- 컨트롤러는 기존 `@Controller` + `@RequestMapping("/prefix")` 패턴을 따릅니다.
  - AJAX/JSON 응답은 `@ResponseBody` + `ResponseResult` 또는 엔티티/`PageInfo` 반환.
  - 화면 이동은 뷰 이름 문자열 반환(`return "room";`) 또는 `redirect:/...`.
- 예외는 기존처럼 `throws Exception`을 허용합니다(과도한 리팩터링 지양).

---

## 5. 공통 응답 / 페이징 표준

### 5-1. `ResponseResult<T>` (현재 표준)
```java
public class ResponseResult<T> {
    private int state;      // 1 = 성공, 0 = 실패 (일부 로직은 12 = 중복 등 특수 코드)
    private String message; // 사용자 메시지(중국어)
}
```
- 생성: `new ResponseResult()` 후 `setState(1)` / `setMessage("...")`.
- 기존 코드/프론트가 `state`, `message` 필드명에 의존하므로 **필드명 변경 금지**(하위호환).

### 5-2. 페이징 (`PageHelper` + `PageInfo`)
```java
PageHelper.startPage(pageNo, pageSize);            // pageNo 기본 1, pageSize 기본 8/15/16 등
List<TUser> list = userService.selectAllByParams(map);
PageInfo<TUser> page = new PageInfo<>(list, 3);    // navigatePages=3
model.addAttribute("pageInfo", page);
```
- 검색 조건은 `Map<String, ...> map` 에 담아 Mapper에 전달합니다(`selectAllByParams(map)`).

### 5-3. 뷰 리졸버
- `spring.mvc.view.prefix=/WEB-INF/view/`, `suffix=.jsp`.
- 컨트롤러가 `"room"` 반환 → `/WEB-INF/view/room.jsp`.

---

## 6. 설정 / 실행 표준

- **설정 파일:** `src/main/resources/application.yml`
  - datasource: `jdbc:mysql://localhost:3306/home_rent`, `root/root` (로컬 개발 기본값)
  - `mybatis.mapper-locations: classpath*:mappers/*Mapper.xml`
  - `mybatis.type-aliases-package: com.mappers`
  - multipart: `max-file-size: 2MB`, `max-request-size: 20MB`
- **빌드/실행:**
  - IDE: `com.Application` 실행
  - CLI: `mvn clean package` → `target/houserent.jar`
  - 로그인 URL: `http://localhost:9999/main/toIndex`
- **테스트 계정:** admin/admin, 123456/123456(임대인), 123132/123456(사용자)

---

## 7. 코딩 스타일 표준

- Java 8 문법. 기존 코드처럼 **명시적 getter/setter**(Lombok은 의존성만 있고 실사용 안 함 → 새 코드도 명시적 접근자 권장).
- 들여쓰기 4 spaces. 클래스/메서드에 중국어/한국어 주석 허용.
- `System.out.println` 로깅이 다수 존재 → 새 코드는 가능하면 log4j/slf4j 사용.
- 날짜 파라미터 바인딩은 `@InitBinder` + `yyyy-MM-dd` 패턴을 사용(컨트롤러에 이미 존재).
- 비밀번호는 `Md5Util.MD5(...)` 사용(현행 유지). **보안 개선은 별도 이슈로 다룹니다.**

---

## 8. Git / 커밋 표준

- 브랜치: 기본 `master` (원격 `origin`).
- 커밋 메시지: `type: 요약` (Conventional Commits 스타일)
  - 예: `docs: ...`, `feat: ...`, `fix: ...`, `refactor: ...`, `chore: ...`
- 커밋 전 `git status`로 의도치 않은 파일 포함 여부 확인.
- **푸시는 인증이 필요**할 수 있으므로 실패 시 사용자에게 보고합니다(무리한 우회 금지).
- `git user.name/user.email`이 미설정이면 저장소 로컬에만 설정합니다.

---

## 9. 작업 완료 검증 체크리스트

작업을 마치기 전에 항상 확인합니다.

1. [ ] 변경 파일이 의도한 범위와 일치하는가? (`git status` / `git diff`)
2. [ ] 기존 네이밍/레이어 규약을 따랐는가? (T*, I*Service, *ServiceImpl, T*Mapper)
3. [ ] 컴파일 가능한가? (`mvn -q -DskipTests compile` 또는 IDE 빌드)
4. [ ] 응답 형식(`ResponseResult`/`PageInfo`)·필드명 하위호환을 깨지 않았는가?
5. [ ] 뷰 이름 / URL 경로가 실제 JSP·매핑과 일치하는가?
6. [ ] 문서(`docs/`)가 변경 사항과 일관되는가?
7. [ ] 민감정보(비밀번호/토큰)를 코드·문서에 남기지 않았는가?

---

## 10. 알려진 주의사항 (Gotchas)

에이전트가 자주 실수하는 지점입니다. 작업 전 반드시 인지하세요.

- **뷰 누락:** 컨트롤러가 반환하는 `login`, `list_user`, `list_rentOut`, `list_rentGet`, `list_message`, `list_Owner`, `pushRent`, `pushRoom`, `push_message`, `bill`, `asForlianjia`, `ownerInfo`, `error` 등의 JSP가 `WEB-INF/view/`에 **없습니다**. 관련 화면을 만들거나 수정할 때 주의.
- **`index.jsp` 위치:** `index.jsp`는 `webapp/` 루트에만 있고 `WEB-INF/view/`에는 없습니다. 뷰 리졸버(prefix=`/WEB-INF/view/`)와 어긋날 수 있습니다.
- **`LoginInterceptor` 미등록:** 클래스는 있으나 `WebMvcConfigurer` 등록이 없어 실제로 동작하지 않을 수 있습니다. 인증 처리를 추가/수정할 때 확인. (인증 전략은 **세션 유지**로 확정 — `docs/decisions/AUTH_STRATEGY.md`; Task 1.1.4에서 `@Configuration` 등록 + 401 전환 예정)
- **`web.xml` 레거시:** `applicationContext-*.xml`을 참조하지만 해당 파일이 없습니다(Spring Boot JavaConfig 방식). `web.xml`은 레거시로 간주.
- **중복 의존성:** `pom.xml`에 `fastjson`, `mysql-connector-java`, `druid` 등이 중복 선언되어 있습니다. 의존성 추가/정리 시 주의.
- **응답/메서드 혼재:** `@RequestMapping`에 HTTP 메서드 구분이 없고 GET/POST가 혼용됩니다. REST 전환 시 메서드 설계 필요.
- **`MessageController.findMyMessage`** 는 이름과 달리 사용자 목록을 반환합니다(버그성).
- **파일 업로드:** `webapp/upload/` 로컬 저장 + `UUID.jpg`. 업로드 API 수정 시 저장 경로/서빙 경로를 함께 확인.
- **세션 인증(확정 유지):** 로그인 성공 시 `session.setAttribute("user", TUser)`. JSP는 `${user.xxx}`로 참조. 인증 전략 = 세션 유지(`docs/decisions/AUTH_STRATEGY.md`).

---

## 11. 문서화 표준

- 설계/아키텍처 변경 → `docs/ARCHITECTURE.md` 갱신.
- 화면/API 변경 → `docs/MIGRATION_PLAN.md`, `docs/API_SPEC.md` 갱신.
- 작업 규약 변경 → 이 문서(`docs/AGENTS.md`) 갱신.
- 모든 문서는 **한국어**로 작성하고, 코드 식별자/경로/필드명은 원문 그대로 표기합니다.
