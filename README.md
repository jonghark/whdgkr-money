# whdgkr

API와 Web을 하나의 저장소에서 관리하는 monorepo입니다.

## 구조

- `api/` - Spring Boot API 서버
- `web/` - React/Vite Web 클라이언트

## 실행

API와 Web은 각각 별도의 프로세스로 실행합니다.

```bash
# API
cd api
./gradlew bootRun

# Web (별도 터미널)
cd web
npm install
npm run dev
```

기존 API와 Web의 Git 커밋 이력은 통합 저장소에 보존되어 있습니다.
