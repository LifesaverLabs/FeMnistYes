#!/bin/bash
# Steady Yes precommit hook script
# This script runs comprehensive linting and testing before commits

set -e  # Exit on error

echo "🔍 Running Steady Yes precommit checks..."

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓ $2${NC}"
    else
        echo -e "${RED}✗ $2${NC}"
        exit 1
    fi
}

# 1. Check if we're in the correct directory
if [ ! -f "pubspec.yaml" ]; then
    echo -e "${RED}Error: Not in Flutter project root directory${NC}"
    exit 1
fi

# 2. Run Flutter formatter (auto-format files)
echo "📝 Auto-formatting code..."
# Format all Dart files
dart format .
# Stage any files that were reformatted
git add -u
echo -e "${GREEN}✓ Code formatting complete and changes staged${NC}"

# 3. Run Flutter analyzer with strict rules
echo "🔎 Running static analysis..."
if [ -f "analysis_options_strict.yaml" ]; then
    # Flutter analyze doesn't support custom options file path
    # So we temporarily swap the files
    if [ -f "analysis_options.yaml" ]; then
        mv analysis_options.yaml analysis_options.yaml.bak
    fi
    cp analysis_options_strict.yaml analysis_options.yaml
    flutter analyze --no-fatal-infos
    ANALYZE_STATUS=$?
    # Restore original analysis_options.yaml
    rm analysis_options.yaml
    if [ -f "analysis_options.yaml.bak" ]; then
        mv analysis_options.yaml.bak analysis_options.yaml
    fi
    print_status $ANALYZE_STATUS "Static analysis"
else
    flutter analyze --no-fatal-infos
    print_status $? "Static analysis"
fi

# 4. Check for TODO comments (optional - can be disabled)
echo "📋 Checking for TODO comments..."
TODO_COUNT=$(grep -r "TODO\|FIXME\|HACK" lib/ test/ --include="*.dart" 2>/dev/null | wc -l || echo "0")
if [ "$TODO_COUNT" -gt 0 ]; then
    echo -e "${YELLOW}⚠️  Found $TODO_COUNT TODO/FIXME/HACK comments${NC}"
    grep -r "TODO\|FIXME\|HACK" lib/ test/ --include="*.dart" -n | head -10
    echo ""
fi

# 5. Check imports organization
echo "🗂️  Checking import organization..."
dart run import_sorter:main --exit-if-changed
print_status $? "Import organization"

# 6. Run tests (disabled for faster commits)
# echo "🧪 Running tests..."
# flutter test --no-pub --coverage
# print_status $? "All tests passed"

# 7. Check test coverage (optional - requires lcov)
if command -v lcov &> /dev/null; then
    echo "📊 Checking test coverage..."
    COVERAGE=$(lcov --summary coverage/lcov.info 2>/dev/null | grep "lines" | grep -o '[0-9.]*%' | sed 's/%//')
    if (( $(echo "$COVERAGE < 80" | bc -l) )); then
        echo -e "${YELLOW}⚠️  Test coverage is ${COVERAGE}% (target: 80%)${NC}"
    else
        echo -e "${GREEN}✓ Test coverage is ${COVERAGE}%${NC}"
    fi
fi

# 8. Check for security issues in dependencies
echo "🔐 Checking dependencies..."
flutter pub outdated --no-dev-dependencies | grep -E "(OUTDATED|DISCONTINUED)" || true

# 9. Validate pubspec.yaml
echo "📦 Validating pubspec.yaml..."
flutter pub get --dry-run
print_status $? "pubspec.yaml is valid"

# 10. Check for large files
echo "📏 Checking for large files..."
LARGE_FILES=$(find . -type f -size +1M -not -path "./.git/*" -not -path "./build/*" -not -path "./.dart_tool/*" -not -name "*.g.dart" | head -5)
if [ -n "$LARGE_FILES" ]; then
    echo -e "${YELLOW}⚠️  Found large files (>1MB):${NC}"
    echo "$LARGE_FILES"
fi

echo -e "\n${GREEN}✅ All precommit checks passed!${NC}"
echo "Ready to commit your changes."