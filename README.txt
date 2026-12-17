BMX 4 공유 캘린더
1. Supabase 새 프로젝트의 SQL Editor에 setup.sql을 붙여넣습니다. REPLACE_WITH_LONG_RANDOM_ROOM_CODE 및 REPLACE_WITH_ADMIN_PASSWORD를 서로 다른 충분히 긴 임의 문자열로 바꾼 뒤 실행하세요. 이 SQL 파일은 공개 저장소에 올리지 마세요.
2. config.js에 프로젝트 URL, publishable 또는 anon key(절대 service_role 키 금지), 위 room 문자열을 입력합니다.
3. index.html과 config.js를 비공개 접근이 가능한 호스팅에 올리세요. 공개 GitHub Pages에 올리면 room 문자열이 공개되어 외부인도 접근할 수 있습니다. Vercel 배포 보호 등 접근 제한을 권장합니다. 관리자 비밀번호는 config.js에 넣지 마세요.
4. 가족들에게 동일 주소를 공유합니다. 각자 이름 선택 후 주말 날짜 클릭, 가능 버튼을 누릅니다. 4명이 체크하면 핑크색입니다. 관리자는 날짜 선택 후 일정 관리에서 비밀번호 입력, 시간/장소 등록.
5. 이름 선택 방식은 개인 인증이 아니므로 참여자가 다른 사람의 체크도 변경할 수 있습니다. 신뢰하는 네 가족용입니다. 변경은 10초마다 갱신됩니다. 미설정 시 기기별 미리보기로만 동작합니다. 실제 서버 연결은 직접 설정 후 확인해야 합니다.
