#!/usr/bin/env bash

set -euo pipefail

usage() {
    cat <<EOF
Flatten nested YAML values into dot-notation key-value pairs.

Usage:
  helm flatten-values -f <values-file> [options]

Options:
  -f, --values <file>    Path to values YAML file (required, can be specified multiple times)
  -s, --sort             Sort output alphabetically by key
  -h, --help             Show this help message

Example:
  helm flatten-values -f values.yaml
  helm flatten-values -f values.yaml --sort
  helm flatten-values -f base.yaml -f overrides.yaml
EOF
    exit 0
}

FILES=()
SORT_OUTPUT="false"

while [[ $# -gt 0 ]]; do
    case $1 in
        -f|--values)
            if [[ -z "${2:-}" ]]; then
                echo "Error: -f requires a file argument" >&2
                exit 1
            fi
            FILES+=("$2")
            shift 2
            ;;
        -s|--sort)
            SORT_OUTPUT="true"
            shift
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo "Unknown option: $1" >&2
            echo "Use -h for help" >&2
            exit 1
            ;;
    esac
done

if [[ ${#FILES[@]} -eq 0 ]]; then
    echo "Error: at least one values file is required (-f <file>)" >&2
    echo "Use -h for help" >&2
    exit 1
fi

for file in "${FILES[@]}"; do
    if [[ ! -f "$file" ]]; then
        echo "Error: file not found: $file" >&2
        exit 1
    fi
done

# Python script to flatten YAML
python3 - "$SORT_OUTPUT" "${FILES[@]}" <<'PYTHON_SCRIPT'
import sys
import yaml

def flatten(data, parent_key='', sep='.'):
    """Recursively flatten a nested dictionary."""
    items = []
    if isinstance(data, dict):
        for key, value in data.items():
            new_key = f"{parent_key}{sep}{key}" if parent_key else key
            if isinstance(value, dict) and value:
                items.extend(flatten(value, new_key, sep).items())
            elif isinstance(value, list):
                items.append((new_key, value))
            else:
                items.append((new_key, value))
    return dict(items)

def format_value(value):
    """Format a value for output."""
    if value is None:
        return "null"
    elif isinstance(value, bool):
        return "true" if value else "false"
    elif isinstance(value, str):
        if value == "":
            return '""'
        # Check if string needs quoting
        if any(c in value for c in [':', '#', '{', '}', '[', ']', ',', '&', '*', '?', '|', '-', '<', '>', '=', '!', '%', '@', '`']):
            return f'"{value}"'
        return value
    elif isinstance(value, (int, float)):
        return str(value)
    elif isinstance(value, list):
        # Format list as YAML inline array
        formatted_items = [format_value(item) for item in value]
        return "[" + ", ".join(formatted_items) + "]"
    else:
        return str(value)

def main():
    sort_output = sys.argv[1] == "true"
    files = sys.argv[2:]
    merged_data = {}

    for filepath in files:
        with open(filepath, 'r') as f:
            data = yaml.safe_load(f)
            if data:
                merged_data.update(data)

    if not merged_data:
        return

    flattened = flatten(merged_data)

    items = flattened.items()
    if sort_output:
        items = sorted(items, key=lambda x: x[0])

    for key, value in items:
        print(f"{key}: {format_value(value)}")

if __name__ == "__main__":
    main()
PYTHON_SCRIPT
