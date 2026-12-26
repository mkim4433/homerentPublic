# VUE3_CONVENTIONS.md — Vue3 프론트엔드 코딩 규약

> 이 문서는 **Vue3 SPA 전환 시 프론트엔드 개발자가 반드시 따라야 할 표준**입니다.
> 백엔드 규약은 [AGENTS.md](./AGENTS.md), API 스펙은 [API_SPEC.md](./API_SPEC.md) 참고.

---

## 1. 프로젝트 구조

```
frontend/
├── index.html
├── vite.config.ts
├── tsconfig.json
├── package.json
├── .env.development          # VITE_API_BASE_URL=http://localhost:9999/api
├── .env.production
├── public/
│   └── favicon.ico
├── src/
│   ├── main.ts               # 앱 진입점
│   ├── App.vue               # 루트 컴포넌트
│   ├── router/
│   │   └── index.ts          # 라우터 정의
│   ├── stores/               # Pinia 상태 관리
│   │   ├── auth.ts           # 인증 상태
│   │   ├── rentout.ts        # 매물 상태
│   │   ├── rentget.ts        # 구하기 상태
│   │   ├── message.ts        # 메시지 상태
│   │   └── ui.ts             # UI 공통 상태 (토스트, 모달 등)
│   ├── api/                  # API 클라이언트 레이어
│   │   ├── client.ts         # axios 인스턴스 + 인터셉터
│   │   ├── auth.ts           # 인증 관련 API 함수
│   │   ├── users.ts          # 사용자 관련 API 함수
│   │   ├── rentouts.ts       # 매물 관련 API 함수
│   │   ├── rentgets.ts       # 구하기 관련 API 함수
│   │   ├── messages.ts       # 메시지 관련 API 함수
│   │   ├── owners.ts         # 임대인 관련 API 함수
│   │   ├── stats.ts          # 통계 관련 API 함수
│   │   └── admin.ts          # 관리자 관련 API 함수
│   ├── views/                # 페이지 레벨 컴포넌트 (라우터 연결)
│   │   ├── HomePage.vue
│   │   ├── RentoutListPage.vue
│   │   ├── RentoutDetailPage.vue
│   │   ├── RentgetListPage.vue
│   │   ├── RentgetDetailPage.vue
│   │   ├── MapSearchPage.vue
│   │   ├── LoginPage.vue
│   │   ├── RegisterPage.vue
│   │   ├── PasswordVerifyPage.vue
│   │   ├── PasswordVerifyNextPage.vue
│   │   ├── ProfilePage.vue
│   │   ├── SafePage.vue
│   │   ├── MyRentoutsPage.vue
│   │   ├── MyRentgetsPage.vue
│   │   ├── MyMessagesPage.vue
│   │   ├── OwnerApplyPage.vue
│   │   ├── ContractPage.vue
│   │   ├── QuestionsPage.vue
│   │   ├── StatsPage.vue
│   │   ├── admin/
│   │   │   ├── AdminUsersPage.vue
│   │   │   ├── AdminRentoutsPage.vue
│   │   │   ├── AdminRentgetsPage.vue
│   │   │   ├── AdminMessagesPage.vue
│   │   │   └── AdminOwnerApplicationsPage.vue
│   │   └── NotFoundPage.vue
│   ├── components/           # 재사용 컴포넌트
│   │   ├── common/           # 공통 UI 컴포넌트
│   │   │   ├── AppHeader.vue
│   │   │   ├── AppFooter.vue
│   │   │   ├── AppSidebar.vue
│   │   │   ├── PaginationBar.vue
│   │   │   ├── SearchFilter.vue
│   │   │   ├── ConfirmModal.vue
│   │   │   ├── ToastNotification.vue
│   │   │   └── LoadingSpinner.vue
│   │   ├── rentout/          # 매물 관련 컴포넌트
│   │   │   ├── RentoutCard.vue
│   │   │   ├── RentoutSearchForm.vue
│   │   │   ├── RentoutDetailInfo.vue
│   │   │   └── RentoutPhotoGallery.vue
│   │   ├── rentget/          # 구하기 관련 컴포넌트
│   │   │   ├── RentgetCard.vue
│   │   │   ├── RentgetSearchForm.vue
│   │   │   └── RentgetDetailModal.vue
│   │   ├── message/          # 메시지 관련 컴포넌트
│   │   │   ├── MessageCard.vue
│   │   │   └── MessageWriteForm.vue
│   │   └── map/              # 지도 관련 컴포넌트
│   │       ├── MapWidget.vue
│   │       └── MapMarker.vue
│   ├── composables/          # 재사용 로직 (Composition API)
│   │   ├── useAuth.ts        # 인증 로직
│   │   ├── usePagination.ts  # 페이지네이션 로직
│   │   ├── useSearch.ts      # 검색 로직
│   │   └── useFileUpload.ts  # 파일 업로드 로직
│   ├── types/                # TypeScript 타입 정의
│   │   ├── auth.ts
│   │   ├── user.ts
│   │   ├── rentout.ts
│   │   ├── rentget.ts
│   │   ├── message.ts
│   │   ├── owner.ts
│   │   ├── stats.ts
│   │   └── common.ts         # ApiResponse, Page<T> 등 공통 타입
│   ├── utils/                # 유틸리티 함수
│   │   ├── format.ts         # 날짜/금액 포맷팅
│   │   ├── validators.ts     # 폼 유효성 검사
│   │   └── constants.ts      # 상수 (상태 코드, 라우트 경로 등)
│   └── assets/               # 정적 자산 (로고, 아이콘 등)
│       ├── styles/
│       │   ├── main.css      # 전역 스타일
│       │   ├── variables.css # CSS 변수 (색상, 간격 등)
│       │   └── reset.css     # 브라우저 리셋
│       └── images/
└── tests/                    # 테스트
    ├── unit/                 # 단위 테스트 (Vitest)
    ├── integration/          # 통합 테스트
    └── e2e/                  # E2E 테스트 (Playwright/Cypress)
```

---

## 2. 네이밍 규칙

### 2-1. 파일/폴더 네이밍

| 대상 | 규칙 | 예시 |
|------|------|------|
| Vue 컴포넌트 파일 | PascalCase + `.vue` | `RentoutCard.vue`, `HomePage.vue` |
| 페이지 컴포넌트 | PascalCase + `Page` 접미사 | `RentoutListPage.vue`, `LoginPage.vue` |
| TypeScript 파일 | camelCase + `.ts` | `client.ts`, `useAuth.ts` |
| CSS 파일 | kebab-case + `.css` | `main.css`, `variables.css` |
| 폴더 | camelCase 또는 kebab-case | `stores/`, `rentout/`, `common/` |
| 테스트 파일 | 대상 파일명 + `.test.ts` | `RentoutCard.test.ts`, `useAuth.test.ts` |

### 2-2. 컴포넌트/변수 네이밍

| 대상 | 규칙 | 예시 |
|------|------|------|
| 컴포넌트 이름 | PascalCase, 도메인 + 역할 | `RentoutCard`, `SearchFilter`, `PaginationBar` |
| Props | camelCase | `rentoutId`, `pageSize`, `isLoading` |
| Emit 이벤트 | kebab-case | `@update:status`, `@delete-item` |
| ref/reactive 변수 | camelCase | `rentoutList`, `searchParams`, `currentPage` |
| computed | camelCase, 명사형 | `filteredRentouts`, `totalPages` |
| 메서드/함수 | camelCase, 동사형 | `fetchRentouts()`, `handleDelete()`, `validateForm()` |
| Pinia store | camelCase, 도메인명 | `useAuthStore()`, `useRentoutStore()` |
| API 함수 | 동사 + 리소스 | `getRentouts()`, `createRentout()`, `deleteRentout()` |
| 상수 | UPPER_SNAKE_CASE | `API_BASE_URL`, `MAX_PAGE_SIZE` |
| 타입/인터페이스 | PascalCase | `Rentout`, `ApiResponse<T>`, `Page<T>` |

### 2-3. 라우터 네이밍

| 대상 | 규칙 | 예시 |
|------|------|------|
| 라우트 경로 | kebab-case | `/rentouts`, `/rentouts/:id`, `/admin/users` |
| 라우트 이름(name) | camelCase | `rentoutList`, `rentoutDetail`, `adminUsers` |
| 중첩 라우트 | 부모/자식 구조 | `/admin` → `/admin/users`, `/admin/rentouts` |

---

## 3. Vue3 코딩 스타일

### 3-1. 컴포넌트 구조 (SFC)

```vue
<script setup lang="ts">
// 1. 임포트 (외부 라이브러리 → 내부 모듈 → 타입)
import { ref, computed, onMounted } from 'vue'
import { useRentoutStore } from '@/stores/rentout'
import type { Rentout } from '@/types/rentout'

// 2. Props 정의
const props = defineProps<{
  rentoutId: number
}>()

// 3. Emit 정의
const emit = defineEmits<{
  (e: 'delete-item', id: number): void
}>()

// 4. 상태/로직
const store = useRentoutStore()
const rentout = ref<Rentout | null>(null)
const isLoading = ref(false)

// 5. computed
const displayPrice = computed(() =>
  rentout.value ? `${rentout.value.roomPrice}만원` : ''
)

// 6. 메서드
async function fetchDetail() {
  isLoading.value = true
  try {
    rentout.value = await store.fetchRentout(props.rentoutId)
  } finally {
    isLoading.value = false
  }
}

// 7. 생명주기
onMounted(fetchDetail)
</script>

<template>
  <!-- 템플릿 -->
</template>

<style scoped>
/* 스타일 */
</style>
```

**규칙:**
- `<script setup lang="ts">` 사용 (Options API 지양)
- SFC 섹션 순서: `<script setup>` → `<template>` → `<style scoped>`
- 스타일은 반드시 `scoped` (전역 스타일은 `assets/styles/main.css`에서만)
- `v-if`/`v-for`에서 `key` 필수

### 3-2. Composition API / Composable

```typescript
// composables/usePagination.ts
export function usePagination(initialPage = 1, initialSize = 15) {
  const page = ref(initialPage)
  const size = ref(initialSize)
  const totalElements = ref(0)
  const totalPages = computed(() => Math.ceil(totalElements.value / size.value))

  function nextPage() {
    if (page.value < totalPages.value) page.value++
  }

  function prevPage() {
    if (page.value > 1) page.value--
  }

  function goToPage(n: number) {
    if (n >= 1 && n <= totalPages.value) page.value = n
  }

  return { page, size, totalElements, totalPages, nextPage, prevPage, goToPage }
}
```

**규칙:**
- Composable 파일명: `use<도메인>.ts`
- 반환값은 객체 (destructuring 지원)
- 사이드 이펙트(네트워크 요청)는 store 또는 API 레이어에서 처리

### 3-3. 상태 관리 (Pinia)

```typescript
// stores/rentout.ts
import { defineStore } from 'pinia'
import { getRentouts, getRentoutById } from '@/api/rentouts'
import type { Rentout, RentoutSearchParams } from '@/types/rentout'

export const useRentoutStore = defineStore('rentout', () => {
  // State
  const list = ref<Rentout[]>([])
  const current = ref<Rentout | null>(null)
  const totalElements = ref(0)
  const totalPages = ref(0)
  const loading = ref(false)
  const error = ref<string | null>(null)

  // Actions
  async function fetchList(params: RentoutSearchParams) {
    loading.value = true
    error.value = null
    try {
      const res = await getRentouts(params)
      list.value = res.data.content
      totalElements.value = res.data.totalElements
      totalPages.value = res.data.totalPages
    } catch (e: any) {
      error.value = e.message
    } finally {
      loading.value = false
    }
  }

  async function fetchById(id: number) {
    loading.value = true
    try {
      const res = await getRentoutById(id)
      current.value = res.data
    } catch (e: any) {
      error.value = e.message
    } finally {
      loading.value = false
    }
  }

  return { list, current, totalElements, totalPages, loading, error, fetchList, fetchById }
})
```

**규칙:**
- Setup Store 문법 사용 (`defineStore('id', () => { ... })`)
- State는 `ref()`, Actions는 `async function`
- Store 이름: 도메인명 (camelCase), 파일명과 일치
- 컴포넌트에서 직접 API 호출하지 않고, store action을 통해 호출

---

## 4. API 클라이언트 레이어 규약

### 4-1. axios 인스턴스 (`api/client.ts`)

```typescript
import axios from 'axios'

const apiClient = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL,  // http://localhost:9999/api
  timeout: 10000,
  withCredentials: true,  // 세션 기반 인증 시
})

// 요청 인터셉터: JWT 토큰 자동 첨부 (JWT 전략 선택 시)
apiClient.interceptors.request.use((config) => {
  const token = localStorage.getItem('token')
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
})

// 응답 인터셉터: 401 → 로그인 리다이렉트, 공통 에러 처리
apiClient.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // 로그인 페이지로 리다이렉트
      window.location.href = '/login'
    }
    return Promise.reject(error)
  }
)

export default apiClient
```

### 4-2. API 함수 정의 규칙

```typescript
// api/rentouts.ts
import apiClient from './client'
import type { ApiResponse, Page } from '@/types/common'
import type { Rentout, RentoutSearchParams } from '@/types/rentout'

/** 매물 목록 조회 (검색 + 페이징) */
export function getRentouts(params: RentoutSearchParams) {
  return apiClient.get<ApiResponse<Page<Rentout>>>('/rentouts', { params })
}

/** 매물 상세 조회 */
export function getRentoutById(id: number) {
  return apiClient.get<ApiResponse<Rentout>>(`/rentouts/${id}`)
}

/** 매물 등록 (multipart) */
export function createRentout(formData: FormData) {
  return apiClient.post<ApiResponse<{ id: number }>>('/rentouts', formData, {
    headers: { 'Content-Type': 'multipart/form-data' },
  })
}

/** 매물 수정 */
export function updateRentout(id: number, data: Partial<Rentout>) {
  return apiClient.put<ApiResponse<void>>(`/rentouts/${id}`, data)
}

/** 매물 상태 변경 (활성화/비활성화) */
export function patchRentoutStatus(id: number, outStatus: number) {
  return apiClient.patch<ApiResponse<void>>(`/rentouts/${id}/status`, { outStatus })
}

/** 매물 삭제 */
export function deleteRentout(id: number) {
  return apiClient.delete<ApiResponse<void>>(`/rentouts/${id}`)
}
```

**규칙:**
- 함수명: `get`/`create`/`update`/`patch`/`delete` + 리소스명 (camelCase)
- 각 함수에 JSDoc 주석 필수
- 경로 파라미터는 템플릿 리터럴 (`` `/rentouts/${id}` ``)
- 쿼리 파라미터는 `{ params }` 옵션
- multipart는 `FormData` + `Content-Type: multipart/form-data` 헤더

### 4-3. HTTP 메서드 사용 규약 (REST)

| HTTP 메서드 | 용도 | 예시 |
|-------------|------|------|
| `GET` | 조회 (단건/목록/검색) | `GET /api/rentouts`, `GET /api/rentouts/{id}` |
| `POST` | 생성 (리소스 등록, 액션 트리거) | `POST /api/rentouts`, `POST /api/auth/login` |
| `PUT` | 전체 수정 (리소스 전체 교체) | `PUT /api/rentouts/{id}` |
| `PATCH` | 부분 수정 (특정 필드만 변경) | `PATCH /api/rentouts/{id}/status` |
| `DELETE` | 삭제 | `DELETE /api/rentouts/{id}` |

**추가 규칙:**
- 조회는 반드시 `GET` (부작용 없음, 캐시 가능)
- 생성은 `POST` (201 Created 반환)
- 수정은 `PUT`(전체) 또는 `PATCH`(부분) 구분
- 삭제는 `DELETE` (204 No Content 반환)
- 액션(승인/거절 등)은 `POST /api/owner-applications/{id}/approve` 패턴
- 중복 검증 등 부수 조회는 `POST` 허용 (`POST /api/rentgets/check-duplicate`)

### 4-4. 컨트롤러 명명 (백엔드 REST 전환 시)

| 리소스 | 컨트롤러 클래스명 | Base Path |
|--------|-------------------|-----------|
| Auth | `AuthController` | `/api/auth` |
| Users | `UserController` | `/api/users` |
| RentOuts | `RentOutController` | `/api/rentouts` |
| RentGets | `RentGetController` | `/api/rentgets` |
| Messages | `MessageController` | `/api/messages` |
| Owners | `OwnerController` | `/api/owners` |
| Stats | `StatsController` | `/api/stats` |
| Files | `FileController` | `/api/files` |
| Admin | `AdminController` | `/api/admin` |

**규칙:**
- `@RestController` 사용 (뷰 이름 반환 금지)
- `@GetMapping`, `@PostMapping`, `@PutMapping`, `@PatchMapping`, `@DeleteMapping` 사용
- 기존 `@RequestMapping` (메서드 미구분) → 위 어노테이션으로 분리
- 경로 변수: `@PathVariable`, 쿼리: `@RequestParam`, 바디: `@RequestBody`

---

## 5. TypeScript 타입 규약

### 5-1. 공통 타입 (`types/common.ts`)

```typescript
/** 표준 API 응답 */
export interface ApiResponse<T> {
  code: number       // 0 = 성공
  message: string
  data: T
}

/** 표준 페이징 응답 */
export interface Page<T> {
  content: T[]
  page: number
  size: number
  totalElements: number
  totalPages: number
}

/** 오류 응답 */
export interface ApiError {
  code: number
  message: string
  errors?: Array<{ field: string; message: string }>
}
```

### 5-2. 도메인 타입

- 백엔드 엔티티(`TUser`, `TRentout` 등)의 필드를 camelCase로 매핑
- API 응답에서 숨김 처리된 필드(password 등)는 타입에서 `optional` 또는 제외
- 검색 파라미터 타입: `RentoutSearchParams`, `RentgetSearchParams` 등

---

## 6. 라우터 규약

### 6-1. 라우트 정의

```typescript
// router/index.ts
import { createRouter, createWebHistory } from 'vue-router'

const routes = [
  { path: '/', name: 'home', component: () => import('@/views/HomePage.vue') },
  { path: '/rentouts', name: 'rentoutList', component: () => import('@/views/RentoutListPage.vue') },
  { path: '/rentouts/:id', name: 'rentoutDetail', component: () => import('@/views/RentoutDetailPage.vue') },
  { path: '/rentgets', name: 'rentgetList', component: () => import('@/views/RentgetListPage.vue') },
  { path: '/rentgets/:id', name: 'rentgetDetail', component: () => import('@/views/RentgetDetailPage.vue') },
  { path: '/map', name: 'mapSearch', component: () => import('@/views/MapSearchPage.vue') },
  { path: '/login', name: 'login', component: () => import('@/views/LoginPage.vue') },
  { path: '/register', name: 'register', component: () => import('@/views/RegisterPage.vue') },
  {
    path: '/mypage',
    component: () => import('@/views/MyPageLayout.vue'),
    meta: { requiresAuth: true },
    children: [
      { path: 'rentouts', name: 'myRentouts', component: () => import('@/views/MyRentoutsPage.vue') },
      { path: 'rentgets', name: 'myRentgets', component: () => import('@/views/MyRentgetsPage.vue') },
      { path: 'messages', name: 'myMessages', component: () => import('@/views/MyMessagesPage.vue') },
      { path: 'profile', name: 'profile', component: () => import('@/views/ProfilePage.vue') },
      { path: 'safe', name: 'safe', component: () => import('@/views/SafePage.vue') },
    ],
  },
  {
    path: '/admin',
    component: () => import('@/views/admin/AdminLayout.vue'),
    meta: { requiresAuth: true, requiresAdmin: true },
    children: [
      { path: 'users', name: 'adminUsers', component: () => import('@/views/admin/AdminUsersPage.vue') },
      { path: 'rentouts', name: 'adminRentouts', component: () => import('@/views/admin/AdminRentoutsPage.vue') },
      { path: 'rentgets', name: 'adminRentgets', component: () => import('@/views/admin/AdminRentgetsPage.vue') },
      { path: 'messages', name: 'adminMessages', component: () => import('@/views/admin/AdminMessagesPage.vue') },
      { path: 'owner-applications', name: 'adminOwnerApplications', component: () => import('@/views/admin/AdminOwnerApplicationsPage.vue') },
    ],
  },
  { path: '/contract', name: 'contract', component: () => import('@/views/ContractPage.vue') },
  { path: '/questions', name: 'questions', component: () => import('@/views/QuestionsPage.vue') },
  { path: '/stats', name: 'stats', component: () => import('@/views/StatsPage.vue') },
  { path: '/:pathMatch(.*)*', name: 'notFound', component: () => import('@/views/NotFoundPage.vue') },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
})

// 전역 가드
router.beforeEach((to, from, next) => {
  const authStore = useAuthStore()
  if (to.meta.requiresAuth && !authStore.isLoggedIn) {
    next({ name: 'login', query: { redirect: to.fullPath } })
  } else if (to.meta.requiresAdmin && !authStore.isAdmin) {
    next({ name: 'home' })
  } else {
    next()
  }
})

export default router
```

**규칙:**
- `meta.requiresAuth` / `meta.requiresAdmin`로 가드 제어
- 라우트 컴포넌트는 lazy loading (`() => import(...)`)
- 중첩 라우트는 레이아웃 컴포넌트 + `children` 사용
- 404는 `/:pathMatch(.*)*` catch-all

---

## 7. 스타일 규약

- CSS 변수 사용: `assets/styles/variables.css`에 색상/간격/폰트 정의
- 컴포넌트 스타일: `<style scoped>` 필수
- 전역 스타일: `main.css`에서만 정의 (리셋, 공통 유틸리티 클래스)
- BEM 네이밍 권장: `.rentout-card__title`, `.rentout-card--active`
- 반응형: 모바일 우선 (mobile-first), `@media` breakpoint 정의

---

## 8. 테스트 규약

| 유형 | 도구 | 위치 | 네이밍 |
|------|------|------|--------|
| 단위 테스트 | Vitest | `tests/unit/` | `<대상>.test.ts` |
| 컴포넌트 테스트 | Vitest + @vue/test-utils | `tests/unit/` | `<Component>.test.ts` |
| API 모의 | MSW (Mock Service Worker) | `tests/` | `handlers.ts` |
| E2E 테스트 | Playwright | `tests/e2e/` | `<시나리오>.spec.ts` |

**규칙:**
- 통과 기준에 명시된 테스트는 반드시 `tests/`에 존재해야 함
- API 함수는 MSW로 모킹하여 네트워크 없이 테스트
- 컴포넌트 테스트: 렌더링, props, emit, 사용자 인터랙션 검증
- E2E: 핵심 플로우(로그인, 매물 조회, 등록, 삭제) 시나리오

---

## 9. Git / 커밋 규약 (프론트엔드)

- 백엔드와 동일: Conventional Commits (`feat:`, `fix:`, `refactor:`, `docs:`, `chore:`)
- 프론트엔드 변경 시 scope 추가 권장: `feat(rentout): 매물 목록 페이지네이션 추가`
- 브랜치: `feature/<도메인>-<기능>` (예: `feature/rentout-search-pagination`)

---

## 10. 작업 완료 검증 체크리스트 (프론트엔드)

1. [ ] 컴포넌트/파일 네이밍이 본 문서 규약을 따르는가?
2. [ ] `<script setup lang="ts">` + `<style scoped>` 패턴을 따르는가?
3. [ ] API 호출이 `api/` 레이어를 경유하는가? (컴포넌트에서 직접 axios 호출 금지)
4. [ ] 상태 변경이 Pinia store action을 경유하는가?
5. [ ] HTTP 메서드가 REST 규약(GET/POST/PUT/PATCH/DELETE)에 맞는가?
6. [ ] 라우터 가드(`requiresAuth`, `requiresAdmin`)가 적용된 라우트에 정상 동작하는가?
7. [ ] TypeScript 타입이 `types/`에 정의되고, `any` 남용을 피했는가?
8. [ ] 통과 기준에 명시된 테스트가 작성되고 통과하는가?
9. [ ] `npm run build`가 에러 없이 통과하는가?
10. [ ] 민감정보(토큰/비밀번호)를 localStorage 외 안전한 곳에 저장했는가?

---

## 11. 백엔드 연동 시 주의사항

- **하위호환:** 기존 `ResponseResult{state, message}`를 쓰는 API가 전환기에는 병행됨. 프론트에서 `code`/`state` 매핑 계층을 두어 양쪽 모두 처리.
- **세션 vs JWT:** Task 1.1에서 확정된 전략에 따라 `withCredentials` 또는 `Authorization: Bearer` 헤더를 `client.ts`에서 일관되게 처리.
- **파일 업로드:** `FormData`로 전송, 응답의 `hardIcon`/`roomPicture` 경로는 `/uploads/**` 정적 서빙 경로로 표시.
- **날짜 포맷:** `yyyy-MM-dd` (백엔드 `@InitBinder`와 일치). 프론트에서 `Date` 객체 → `format.ts`로 문자열 변환 후 전송.
- **중국어 메시지:** 기존 `ResponseResult.message`가 중국어인 경우, 프론트에서 한국어 매핑 테이블(`utils/constants.ts`)로 변환.

---

## 변경 이력

| 날짜 | 변경 내용 |
|------|-----------|
| 2026-12-26 | 초기 문서 생성 |