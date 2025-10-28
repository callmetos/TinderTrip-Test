#!/bin/bash

# Color output
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Function to print colored messages
print_message() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if virtual environment exists
if [ ! -d "venv" ]; then
    print_error "Virtual environment not found!"
    print_message "Creating virtual environment..."
    python3 -m venv venv
    source venv/bin/activate
    pip install --upgrade pip
    pip install -r requirements.txt
else
    source venv/bin/activate
fi

# Default values
ENV="dev"
SUITE="tests/"
TAGS=""
OUTPUT_DIR="results"
INCLUDE_TAGS=""
EXCLUDE_TAGS=""

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -e|--env)
            ENV="$2"
            shift 2
            ;;
        -s|--suite)
            SUITE="$2"
            shift 2
            ;;
        -i|--include)
            INCLUDE_TAGS="--include $2"
            shift 2
            ;;
        -x|--exclude)
            EXCLUDE_TAGS="--exclude $2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  -e, --env ENV        Environment to run tests (dev/staging/prod). Default: dev"
            echo "  -s, --suite SUITE    Test suite to run. Default: tests/"
            echo "  -i, --include TAG    Include tests with tag"
            echo "  -x, --exclude TAG    Exclude tests with tag"
            echo "  -h, --help          Show this help message"
            echo ""
            echo "Examples:"
            echo "  $0                                    # Run all tests in dev"
            echo "  $0 -e staging                         # Run all tests in staging"
            echo "  $0 -i smoke                           # Run smoke tests only"
            echo "  $0 -s tests/auth/login_tests.robot    # Run login tests only"
            echo "  $0 -e prod -i smoke                   # Run smoke tests in production"
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            echo "Use -h or --help for usage information"
            exit 1
            ;;
    esac
done

# Print configuration
print_message "Test Configuration:"
echo "  Environment: $ENV"
echo "  Suite: $SUITE"
[ -n "$INCLUDE_TAGS" ] && echo "  Include Tags: $INCLUDE_TAGS"
[ -n "$EXCLUDE_TAGS" ] && echo "  Exclude Tags: $EXCLUDE_TAGS"
echo ""

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Run tests
print_message "Running tests..."
robot \
    --outputdir "$OUTPUT_DIR" \
    --variable ENV:"$ENV" \
    $INCLUDE_TAGS \
    $EXCLUDE_TAGS \
    "$SUITE"

# Capture exit code
EXIT_CODE=$?

# Print results
echo ""
if [ $EXIT_CODE -eq 0 ]; then
    print_message "✅ All tests passed!"
else
    print_warning "⚠️  Some tests failed. Check results for details."
fi

print_message "Test results available at:"
echo "  Report: $OUTPUT_DIR/report.html"
echo "  Log:    $OUTPUT_DIR/log.html"
echo "  Output: $OUTPUT_DIR/output.xml"

exit $EXIT_CODE


