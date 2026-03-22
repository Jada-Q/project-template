#!/bin/bash
# ============================================
# Open Source Publish Readiness Check
# Run before pushing to GitHub
# ============================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'
BOLD='\033[1m'

pass=0
fail=0
warn=0

check_pass() {
  echo -e "  ${GREEN}✓${NC} $1"
  ((pass++))
}

check_fail() {
  echo -e "  ${RED}✗${NC} $1"
  ((fail++))
}

check_warn() {
  echo -e "  ${YELLOW}!${NC} $1"
  ((warn++))
}

echo ""
echo -e "${BOLD}🔍 Open Source Publish Check${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# 1. LICENSE
echo -e "\n${BOLD}[1/7] LICENSE${NC}"
if [ -f "LICENSE" ] || [ -f "LICENSE.md" ]; then
  check_pass "LICENSE file exists"
else
  check_fail "LICENSE file missing — add MIT, Apache-2.0, etc."
fi

# 2. README
echo -e "\n${BOLD}[2/7] README${NC}"
if [ -f "README.md" ]; then
  lines=$(wc -l < README.md | tr -d ' ')
  if [ "$lines" -gt 5 ]; then
    check_pass "README.md exists ($lines lines)"
  else
    check_warn "README.md exists but too short ($lines lines)"
  fi
else
  check_fail "README.md missing"
fi

# 3. .gitignore
echo -e "\n${BOLD}[3/7] .gitignore${NC}"
if [ -f ".gitignore" ]; then
  check_pass ".gitignore exists"
  for pattern in "node_modules" ".env" "dist"; do
    if grep -q "$pattern" .gitignore 2>/dev/null; then
      check_pass "  ignores $pattern"
    else
      check_fail "  missing rule: $pattern"
    fi
  done
else
  check_fail ".gitignore missing"
fi

# 4. .env.example
echo -e "\n${BOLD}[4/7] Environment${NC}"
if [ -f ".env" ] || [ -f ".env.local" ]; then
  if [ -f ".env.example" ]; then
    check_pass ".env.example exists (guides contributors)"
  else
    check_fail ".env found but .env.example missing — contributors won't know what to set"
  fi
else
  check_pass "No .env file (not needed or already in .gitignore)"
fi

# 5. Sensitive info in git history
echo -e "\n${BOLD}[5/7] Security Scan${NC}"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  leaks=$(git log --all -p 2>/dev/null | grep -iE "(sk-[a-zA-Z0-9]{20,}|AKIA[A-Z0-9]{16}|ghp_[a-zA-Z0-9]{36}|password\s*=\s*['\"][^'\"]+)" | head -5)
  if [ -z "$leaks" ]; then
    check_pass "No obvious secrets in git history"
  else
    check_fail "Possible secrets found in git history:"
    echo "$leaks" | while read -r line; do
      echo -e "    ${RED}→${NC} ${line:0:80}..."
    done
  fi
else
  check_warn "Not a git repo — skipping history scan"
fi

# 6. package.json fields
echo -e "\n${BOLD}[6/7] package.json${NC}"
pkg=""
if [ -f "package.json" ]; then
  pkg="package.json"
elif [ -f "server/package.json" ]; then
  pkg="server/package.json"
fi

if [ -n "$pkg" ]; then
  check_pass "$pkg found"
  for field in "description" "license" "repository"; do
    val=$(grep -o "\"$field\"" "$pkg" 2>/dev/null)
    if [ -n "$val" ]; then
      check_pass "  has \"$field\" field"
    else
      check_warn "  missing \"$field\" field"
    fi
  done
else
  check_warn "No package.json found"
fi

# 7. Git remote
echo -e "\n${BOLD}[7/7] Git Remote${NC}"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  remote=$(git remote get-url origin 2>/dev/null)
  if [ -n "$remote" ]; then
    check_pass "Remote: $remote"
  else
    check_warn "No git remote set — run: git remote add origin <url>"
  fi
else
  check_warn "Not a git repo — run: git init"
fi

# Summary
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${BOLD}Results:${NC} ${GREEN}$pass passed${NC}  ${RED}$fail failed${NC}  ${YELLOW}$warn warnings${NC}"

if [ "$fail" -gt 0 ]; then
  echo -e "\n${RED}${BOLD}✗ NOT READY${NC} — fix the failures above before publishing"
  exit 1
else
  echo -e "\n${GREEN}${BOLD}✓ READY TO PUBLISH${NC}"
  exit 0
fi
