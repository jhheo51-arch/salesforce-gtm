---
title: 문제 해결
nav: 문제 해결
order: 31
---
## 자주 막히는 지점

| 증상 | 원인 | 조치 |
|---|---|---|
| fields being inaccessible | API 68.0 Apex는 사용자 모드 | GTM 권한 세트 할당 |
| 테스트에서만 권한 오류 | 권한 캐시 | 할당 후 System.runAs 안에서 실행 |
| Campaign Member 상태 추가 시 DUPLICATE_VALUE | SortOrder 1·2는 기본 상태가 사용 | 3부터 추가 |
| Prompt Template 배포 실패 | 사용자 정의 입력 5개 제한 | 입력 합치기 |
| Agent가 성공했다고 하지만 레코드 없음 | 액션 미호출 | 추적 로그 확인, 지시 수정, 레코드 재조회 |
| 권한 세트 배포가 Agent를 못 찾음 | 게시 전 참조 | 게시 후 post-publish 배포 |
| Slack 액션이 Flow Builder에 없음 | 연결·플랜·권한 없음 | BLOCKED 기록, 조건 확보 |

## 재시도 안전성

등록은 요청 ID, 챌린지 제출은 요청 키로 중복을 막는다. 초안 생성은 호출할 때마다 새 Draft가 생기므로 반복 호출 전에 기존 Draft를 확인한다.
