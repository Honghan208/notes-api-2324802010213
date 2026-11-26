#!/usr/bin/env bash
# Bài 4 – kiểm thử bảo mật: đăng ký/đăng nhập, 401, NoSQL injection, kiểm thử chéo, 429
H='Content-Type: application/json'
B=localhost:3000
W='  → HTTP %{http_code}\n'
tok() { node -pe "JSON.parse(require('fs').readFileSync(0)).token"; }

echo "## 1. Đăng ký và đăng nhập sv1"
curl -s -w "$W" -X POST $B/auth/register -H "$H" -d '{"email":"sv1@tdmu.edu.vn","password":"matkhau123"}'
TOKEN=$(curl -s -X POST $B/auth/login -H "$H" -d '{"email":"sv1@tdmu.edu.vn","password":"matkhau123"}' | tok)
echo "TOKEN=${TOKEN:0:25}... (độ dài ${#TOKEN})"

echo; echo "## 2. Không token -> 401; có token -> 200"
curl -s -o /dev/null -w "Không token: %{http_code}\n" $B/notes
curl -s -o /dev/null -w "Có token:    %{http_code}\n" $B/notes -H "Authorization: Bearer $TOKEN"
curl -s -o /dev/null -w "Token giả:   %{http_code}\n" $B/notes -H "Authorization: Bearer abc.def.ghi"

echo; echo "## 3. NoSQL injection: gửi đối tượng thay cho chuỗi"
curl -s -w "$W" -X POST $B/auth/login -H "$H" -d '{"email":{"$gt":""},"password":"x"}'

echo; echo "## 4. Kiểm thử chéo: sv1 tạo ghi chú, sv2 đọc/sửa/xóa"
ID=$(curl -s -X POST $B/notes -H "$H" -H "Authorization: Bearer $TOKEN" \
  -d '{"title":"Ghi chú riêng của sv1","tags":["bai4"]}' | node -pe "JSON.parse(require('fs').readFileSync(0))._id")
echo "ID ghi chú của sv1 = $ID"
curl -s -o /dev/null -w "sv1 GET /notes/\$ID: %{http_code}\n" $B/notes/$ID -H "Authorization: Bearer $TOKEN"
curl -s -w "$W" -X POST $B/auth/register -H "$H" -d '{"email":"sv2@tdmu.edu.vn","password":"matkhau456"}'
TOKEN2=$(curl -s -X POST $B/auth/login -H "$H" -d '{"email":"sv2@tdmu.edu.vn","password":"matkhau456"}' | tok)
echo -n "sv2 GET /notes/\$ID:    "; curl -s -w "$W" $B/notes/$ID -H "Authorization: Bearer $TOKEN2"
echo -n "sv2 PUT /notes/\$ID:    "; curl -s -w "$W" -X PUT $B/notes/$ID -H "$H" -H "Authorization: Bearer $TOKEN2" -d '{"title":"hack"}'
echo -n "sv2 DELETE /notes/\$ID: "; curl -s -w "$W" -X DELETE $B/notes/$ID -H "Authorization: Bearer $TOKEN2"
echo -n "sv2 GET /notes (danh sách): "; curl -s -w "$W" $B/notes -H "Authorization: Bearer $TOKEN2"

