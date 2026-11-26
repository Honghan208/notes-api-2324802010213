#!/usr/bin/env bash
# Chạy ngay sau khi khởi động lại server (bộ đếm rate limit nằm trong bộ nhớ)
echo "## 25 lần đăng nhập sai liên tiếp (giới hạn 20 / 15 phút)"
for i in $(seq 1 25); do curl -s -o /dev/null -w "%{http_code} " -X POST localhost:3000/auth/login \
  -H "Content-Type: application/json" -d '{"email":"a@b.cc","password":"saimatkhau"}'; done; echo
echo "Header của lần cuối:"
curl -s -D - -o /dev/null -X POST localhost:3000/auth/login -H "Content-Type: application/json" \
  -d '{"email":"a@b.cc","password":"saimatkhau"}' | grep -iE "^HTTP|ratelimit|retry-after"
