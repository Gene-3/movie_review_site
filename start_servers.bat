@echo off
title MovieReview API Servers

echo ============================================
echo   MovieReview API Server Launcher
echo ============================================
echo.

echo [1/2] Starting Face API (port 8000)...
start "Face API (port 8000)" cmd /k "cd /d D:\Lecture\spring-workspace\movie-review-site\face-api && .venv\Scripts\uvicorn.exe main:app --host 0.0.0.0 --port 8000"

echo [2/2] Starting Movie Recommend API (port 5000)...
start "Movie Recommend API (port 5000)" cmd /k "cd /d D:\Lecture\_AIService26\movie_recommender && C:\Users\User\anaconda3\envs\aiservice26\python.exe api_server.py"

echo.
echo ============================================
echo   All servers started!
echo   - Face API: http://localhost:8000
echo   - Recommend API: http://localhost:5000
echo ============================================
echo.
pause
