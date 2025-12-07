# helm-flatten-values

A Helm plugin that flattens nested YAML values into dot-notation key-value pairs.

## Installation

```bash
helm plugin install https://github.com/leestro/helm-flatten-values
```

## Usage

```bash
helm flatten-values -f <values-file> [options]
```

### Options

| Flag | Description |
|------|-------------|
| `-f, --values <file>` | Path to values YAML file (required, can be specified multiple times) |
| `-s, --sort` | Sort output alphabetically by key |
| `-h, --help` | Show help message |

## Examples

### Basic usage

Given a `values.yaml` file:

```yaml
alertmanager:
  enabled: false
  namespaceOverride: ""
  annotations:
    snooze: true
  apiVersion: v2
```

Run:

```bash
helm flatten-values -f values.yaml
```

Output:

```
alertmanager.enabled: false
alertmanager.namespaceOverride: ""
alertmanager.annotations.snooze: true
alertmanager.apiVersion: v2
```

### Sorted output

```bash
helm flatten-values -f values.yaml --sort
```

Output:

```
alertmanager.annotations.snooze: true
alertmanager.apiVersion: v2
alertmanager.enabled: false
alertmanager.namespaceOverride: ""
```

### Multiple files

Merge and flatten multiple values files:

```bash
helm flatten-values -f base.yaml -f overrides.yaml
```

## Requirements

- Python 3 with PyYAML (`pip install pyyaml`)
