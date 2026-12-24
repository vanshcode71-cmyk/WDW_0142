@echo off
setlocal
rem Usage: push40.bat [count]
set "COUNT=%~1"
if "%COUNT%"=="" set "COUNT=40"
echo %COUNT%| findstr /r "^[1-9][0-9]*$" >nul || (echo Error: count must be a positive number& goto fail)

git rev-parse --is-inside-work-tree 2>nul | findstr /x "true" >nul || (echo Error: not inside a Git repository& goto fail)
set "BRANCH="
for /f "delims=" %%b in ('git symbolic-ref --quiet --short HEAD') do set "BRANCH=%%b"
if not defined BRANCH (echo Error: detached HEAD, check out a branch first& goto fail)
git diff --cached --quiet || (echo Error: you have staged changes, commit or unstage them first& goto fail)

set "REMOTE=origin"
for /f "delims=" %%r in ('git config "branch.%BRANCH%.remote"') do set "REMOTE=%%r"
git remote get-url "%REMOTE%" >nul 2>&1 || (echo Error: remote %REMOTE% not found& goto fail)

for /l %%i in (1,1,%COUNT%) do (
    git commit --quiet --allow-empty -m "Automated push %%i/%COUNT%" || goto fail
    git push --quiet -u "%REMOTE%" "%BRANCH%" || goto fail
    echo Pushed %%i/%COUNT%
)

echo Done: %COUNT% pushes to %REMOTE%/%BRANCH%
pause
exit /b 0

:fail
echo Stopped.
pause
exit /b 1